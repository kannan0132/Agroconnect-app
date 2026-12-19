import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class AppAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserProfile? _profile;
  bool _isLoading = false;
  bool _initializing = true;
  String? _error;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get initializing => _initializing;
  String? get error => _error;
  bool get isAuthenticated => _authService.currentUser != null && _profile != null;
  bool get isAdmin => _profile?.isAdmin ?? false;

  AppAuthProvider() {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((User? user) async {
      if (user == null) {
        _profile = null;
        _initializing = false;
        notifyListeners();
        return;
      }
      await refreshProfile();
      _initializing = false;
      notifyListeners();
    });
  }

  Future<void> refreshProfile() async {
    final user = _authService.currentUser;
    if (user == null) return;
    try {
      _profile = await _authService.getUserProfile(user.uid);
      final token = await NotificationService.getToken();
      if (token != null && _profile != null && _profile!.fcmToken != token) {
        await _authService.updateFcmToken(user.uid, token);
        _profile = _profile!.copyWith(fcmToken: token);
      }
    } catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      _profile = await _authService.login(email: email, password: password);
      if (_profile == null) {
        _error = 'User profile not found in database.';
        _setLoading(false);
        return false;
      }
      final token = await NotificationService.getToken();
      if (token != null) {
        try {
          await _authService.updateFcmToken(_profile!.uid, token);
        } catch (_) {}
      }
      _initializing = false;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Authentication failed.';
      _setLoading(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String village,
    required String district,
    required String state,
    required double farmSizeAcres,
    required List<String> primaryCrops,
    String role = 'farmer',
  }) async {
    _setLoading(true);
    _error = null;
    try {
      _profile = await _authService.registerFarmer(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        village: village,
        district: district,
        state: state,
        farmSizeAcres: farmSizeAcres,
        primaryCrops: primaryCrops,
        role: role,
      );
      final token = await NotificationService.getToken();
      if (token != null && _profile != null) {
        await _authService.updateFcmToken(_profile!.uid, token);
      }
      _setLoading(false);
      return _profile != null;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Registration failed.';
      _setLoading(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.sendPasswordReset(email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Could not send reset email.';
      _setLoading(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProfile(UserProfile updated) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.updateUserProfile(updated);
      _profile = updated;
      return true;
    } catch (e) {
      _error = 'Could not sync to cloud (${e.toString()}). Saved locally.';
      _profile = updated;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _profile = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
