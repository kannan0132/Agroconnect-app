import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class AuthService {
  static const String adminEmail = 'admin@agroconnect.com';
  static const String _adminPassword = 'AgroAdmin@2026';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserProfile?> registerFarmer({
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
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == adminEmail) {
      throw FirebaseAuthException(
        code: 'email-already-in-use',
        message: 'This email is reserved for the system administrator.',
      );
    }

    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) return null;

    await user.updateDisplayName(fullName.trim());

    final profile = UserProfile(
      uid: user.uid,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      village: village.trim(),
      district: district.trim(),
      state: state.trim(),
      farmSizeAcres: farmSizeAcres,
      primaryCrops: primaryCrops,
      role: 'farmer', // Only farmers can register; admin is single fixed ID.
      isActive: true,
      createdAt: DateTime.now(),
    );

    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .set(profile.toMap())
          .timeout(const Duration(seconds: 8));
    } catch (_) {}
    await saveLocalProfile(profile);
    return profile;
  }

  Future<UserProfile?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == adminEmail) {
      return _loginSingleAdmin(password);
    }

    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) return null;

    UserProfile? profile;
    try {
      profile = await getUserProfile(user.uid);
    } catch (_) {}

    if (profile != null && !profile.isActive) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'user-disabled',
        message: 'Your account has been deactivated by an administrator.',
      );
    }

    return profile ??
        await getLocalProfile(user.uid) ??
        UserProfile(
          uid: user.uid,
          fullName: user.displayName ?? 'Farmer',
          email: user.email ?? email.trim(),
          phone: '',
          village: '',
          district: '',
          state: '',
          farmSizeAcres: 0,
          primaryCrops: const [],
          role: 'farmer',
          isActive: true,
          createdAt: DateTime.now(),
        );
  }

  Future<UserProfile?> _loginSingleAdmin(String password) async {
    if (password != _adminPassword) {
      throw FirebaseAuthException(
        code: 'wrong-password',
        message: 'Invalid administrator password.',
      );
    }

    UserCredential cred;
    try {
      cred = await _auth.signInWithEmailAndPassword(
        email: adminEmail,
        password: _adminPassword,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        cred = await _auth.createUserWithEmailAndPassword(
          email: adminEmail,
          password: _adminPassword,
        );
      } else {
        rethrow;
      }
    }

    final user = cred.user;
    if (user == null) return null;

    final adminProfile = UserProfile(
      uid: user.uid,
      fullName: 'Agro Connect Admin',
      email: adminEmail,
      phone: '0000000000',
      village: 'HQ',
      district: 'Admin',
      state: 'India',
      farmSizeAcres: 0,
      primaryCrops: const [],
      role: 'admin',
      isActive: true,
      createdAt: DateTime.now(),
    );

    try {
      final existing = await getUserProfile(user.uid);
      if (existing != null) return existing;
      await _db.collection('users').doc(user.uid).set(adminProfile.toMap());
    } catch (_) {
      // Allow admin login even if Firestore database is not yet provisioned.
    }
    return adminProfile;
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      final doc = await _db
          .collection('users')
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 8));
      if (doc.exists && doc.data() != null) {
        final profile = UserProfile.fromMap(doc.data()!, doc.id);
        await saveLocalProfile(profile);
        return profile;
      }
    } catch (_) {
      return getLocalProfile(uid);
    }
    return getLocalProfile(uid);
  }

  Future<void> saveLocalProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonMap = {
      'uid': profile.uid,
      'fullName': profile.fullName,
      'email': profile.email,
      'phone': profile.phone,
      'village': profile.village,
      'district': profile.district,
      'state': profile.state,
      'farmSizeAcres': profile.farmSizeAcres,
      'primaryCrops': profile.primaryCrops,
      'role': profile.role,
      'isActive': profile.isActive,
      'fcmToken': profile.fcmToken,
      'createdAtMs': profile.createdAt.millisecondsSinceEpoch,
    };
    await prefs.setString('user_profile_${profile.uid}', jsonEncode(jsonMap));
  }

  Future<UserProfile?> getLocalProfile(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('user_profile_$uid');
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile(
        uid: uid,
        fullName: (map['fullName'] ?? '') as String,
        email: (map['email'] ?? '') as String,
        phone: (map['phone'] ?? '') as String,
        village: (map['village'] ?? '') as String,
        district: (map['district'] ?? '') as String,
        state: (map['state'] ?? '') as String,
        farmSizeAcres: ((map['farmSizeAcres'] ?? 0) as num).toDouble(),
        primaryCrops: List<String>.from(map['primaryCrops'] ?? const []),
        role: (map['role'] ?? 'farmer') as String,
        isActive: (map['isActive'] ?? true) as bool,
        fcmToken: map['fcmToken'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          (map['createdAtMs'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    await saveLocalProfile(profile);
    await _db
        .collection('users')
        .doc(profile.uid)
        .set(profile.toMap(), SetOptions(merge: true))
        .timeout(const Duration(seconds: 8));
  }

  Future<void> updateFcmToken(String uid, String token) async {
    await _db
        .collection('users')
        .doc(uid)
        .set({'fcmToken': token}, SetOptions(merge: true))
        .timeout(const Duration(seconds: 8));
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
