import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_notification.dart';
import '../models/crop_info.dart';
import '../models/crop_price.dart';
import '../models/farming_tip.dart';
import '../models/market_location.dart';
import '../models/user_profile.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Crop Prices
  Stream<List<CropPrice>> streamCropPrices() {
    return _db
        .collection('crop_prices')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => CropPrice.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> saveCropPrice(CropPrice price, {String? docId}) async {
    if (docId == null || docId.isEmpty) {
      await _db
          .collection('crop_prices')
          .add(price.toMap())
          .timeout(const Duration(seconds: 10));
    } else {
      await _db
          .collection('crop_prices')
          .doc(docId)
          .set(price.toMap())
          .timeout(const Duration(seconds: 10));
    }
  }

  Future<void> deleteCropPrice(String id) async {
    await _db
        .collection('crop_prices')
        .doc(id)
        .delete()
        .timeout(const Duration(seconds: 10));
  }

  // Crop Info
  Stream<List<CropInfo>> streamCropInfo() {
    return _db.collection('crop_info').orderBy('name').snapshots().map(
          (snap) => snap.docs
              .map((doc) => CropInfo.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> saveCropInfo(CropInfo info, {String? docId}) async {
    if (docId == null || docId.isEmpty) {
      await _db
          .collection('crop_info')
          .add(info.toMap())
          .timeout(const Duration(seconds: 10));
    } else {
      await _db
          .collection('crop_info')
          .doc(docId)
          .set(info.toMap())
          .timeout(const Duration(seconds: 10));
    }
  }

  Future<void> deleteCropInfo(String id) async {
    await _db
        .collection('crop_info')
        .doc(id)
        .delete()
        .timeout(const Duration(seconds: 10));
  }

  // Farming Tips & Fertilizer
  Stream<List<FarmingTip>> streamFarmingTips() {
    return _db.collection('farming_tips').orderBy('title').snapshots().map(
          (snap) => snap.docs
              .map((doc) => FarmingTip.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> saveFarmingTip(FarmingTip tip, {String? docId}) async {
    if (docId == null || docId.isEmpty) {
      await _db
          .collection('farming_tips')
          .add(tip.toMap())
          .timeout(const Duration(seconds: 10));
    } else {
      await _db
          .collection('farming_tips')
          .doc(docId)
          .set(tip.toMap())
          .timeout(const Duration(seconds: 10));
    }
  }

  Future<void> deleteFarmingTip(String id) async {
    await _db
        .collection('farming_tips')
        .doc(id)
        .delete()
        .timeout(const Duration(seconds: 10));
  }

  // Market Locations
  Stream<List<MarketLocation>> streamMarkets() {
    return _db.collection('market_locations').orderBy('name').snapshots().map(
          (snap) => snap.docs
              .map((doc) => MarketLocation.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> saveMarket(MarketLocation market, {String? docId}) async {
    if (docId == null || docId.isEmpty) {
      await _db
          .collection('market_locations')
          .add(market.toMap())
          .timeout(const Duration(seconds: 10));
    } else {
      await _db
          .collection('market_locations')
          .doc(docId)
          .set(market.toMap())
          .timeout(const Duration(seconds: 10));
    }
  }

  // Farmer Accounts (Admin)
  Stream<List<UserProfile>> streamFarmers() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'farmer')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => UserProfile.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> setFarmerActiveStatus(String uid, bool isActive) async {
    await _db
        .collection('users')
        .doc(uid)
        .update({'isActive': isActive})
        .timeout(const Duration(seconds: 10));
  }

  // Notifications
  Stream<List<AppNotification>> streamNotifications() {
    return _db
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => AppNotification.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> sendNotification(AppNotification notification) async {
    await _db
        .collection('notifications')
        .add(notification.toMap())
        .timeout(const Duration(seconds: 10));
  }
}
