import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../data/kost_database_helper.dart';
import '../models/kost_model.dart';

/// Service sinkronisasi data KostKu ke Cloud Firestore (`kostku-4b330`).
///
/// Seluruh operasi bersifat aman/non-blocking: jika Firebase belum diinisialisasi,
/// perangkat offline, atau API Firestore belum diaktifkan, error ditangani
/// dengan rapi tanpa membuat aplikasi crash (SQLite lokal tetap berjalan).
class FirestoreService {
  static final FirestoreService shared = FirestoreService();

  static const String collectionKost = 'kost';
  static const String collectionUsers = 'users';
  static const String collectionFavorites = 'favorites';
  static const String collectionBookings = 'bookings';

  // Batas aman ukuran gambar Base64 untuk dokumen Firestore (batas keras 1 MB).
  static const int _maxFirestoreImageLength = 850000;
  static const Duration _timeout = Duration(seconds: 6);

  final FirebaseFirestore? _customFirestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _customFirestore = firestore;

  bool get isAvailable {
    if (_customFirestore != null) return true;
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseFirestore? get _db {
    if (!isAvailable) return null;
    return _customFirestore ?? FirebaseFirestore.instance;
  }

  String _safeImageForCloud(String imageAsset) {
    if (imageAsset.length > _maxFirestoreImageLength) {
      debugPrint(
        'FirestoreService: ukuran foto melebihi batas dokumen Firestore; memakai foto default di cloud.',
      );
      return 'assets/images/kost_modern.jpg';
    }
    return imageAsset;
  }

  // ---------------------------------------------------------------------------
  // Koleksi `kost`
  // ---------------------------------------------------------------------------

  Future<bool> seedDefaultKostsIfEmpty(List<KostModel> defaults) async {
    final db = _db;
    if (db == null) return false;
    try {
      final snap = await db.collection(collectionKost).limit(1).get().timeout(_timeout);
      if (snap.docs.isNotEmpty) return true;

      final batch = db.batch();
      for (final kost in defaults) {
        final ref = db.collection(collectionKost).doc(kost.id);
        batch.set(ref, _kostToFirestore(kost));
      }
      await batch.commit().timeout(_timeout);
      return true;
    } catch (e) {
      debugPrint('Firestore seed kost dilewati: $e');
      return false;
    }
  }

  Future<List<KostModel>?> fetchKosts() async {
    final db = _db;
    if (db == null) return null;
    try {
      final snap = await db.collection(collectionKost).get().timeout(_timeout);
      if (snap.docs.isEmpty) return const [];
      return snap.docs.map((doc) => _kostFromFirestore(doc.id, doc.data())).toList();
    } catch (e) {
      debugPrint('Firestore fetch kost gagal: $e');
      return null;
    }
  }

  Future<bool> upsertKost(KostModel kost) async {
    final db = _db;
    if (db == null) return false;
    try {
      await db
          .collection(collectionKost)
          .doc(kost.id)
          .set(_kostToFirestore(kost), SetOptions(merge: true))
          .timeout(_timeout);
      return true;
    } catch (e) {
      debugPrint('Firestore upsert kost gagal: $e');
      return false;
    }
  }

  Future<bool> deleteKost(String kostId) async {
    final db = _db;
    if (db == null) return false;
    try {
      await db.collection(collectionKost).doc(kostId).delete().timeout(_timeout);
      await db
          .collection(collectionFavorites)
          .doc(kostId)
          .delete()
          .timeout(_timeout);
      return true;
    } catch (e) {
      debugPrint('Firestore delete kost gagal: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Koleksi `favorites`
  // ---------------------------------------------------------------------------

  Future<Set<String>?> fetchFavoriteIds() async {
    final db = _db;
    if (db == null) return null;
    try {
      final snap =
          await db.collection(collectionFavorites).get().timeout(_timeout);
      return snap.docs.map((d) => d.id).toSet();
    } catch (e) {
      debugPrint('Firestore fetch favorites gagal: $e');
      return null;
    }
  }

  Future<bool> addFavorite(String kostId) async {
    final db = _db;
    if (db == null) return false;
    try {
      await db.collection(collectionFavorites).doc(kostId).set({
        'kost_id': kostId,
        'created_at': DateTime.now().toIso8601String(),
      }).timeout(_timeout);
      return true;
    } catch (e) {
      debugPrint('Firestore add favorite gagal: $e');
      return false;
    }
  }

  Future<bool> removeFavorite(String kostId) async {
    final db = _db;
    if (db == null) return false;
    try {
      await db
          .collection(collectionFavorites)
          .doc(kostId)
          .delete()
          .timeout(_timeout);
      return true;
    } catch (e) {
      debugPrint('Firestore remove favorite gagal: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Koleksi `bookings`
  // ---------------------------------------------------------------------------

  String _bookingDocId(KostBookingRecord record) {
    if (record.id != null) {
      return 'booking_${record.id}';
    }
    final cleanDate = record.createdAt.replaceAll('/', '-');
    return 'booking_${record.kostId}_$cleanDate';
  }

  Future<List<KostBookingRecord>?> fetchBookings() async {
    final db = _db;
    if (db == null) return null;
    try {
      final snap = await db
          .collection(collectionBookings)
          .orderBy('updated_at', descending: true)
          .get()
          .timeout(_timeout);
      return snap.docs
          .map((doc) => KostBookingRecord.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Firestore fetch bookings gagal: $e');
      return null;
    }
  }

  Future<bool> upsertBooking(KostBookingRecord record) async {
    final db = _db;
    if (db == null) return false;
    try {
      final data = Map<String, Object?>.from(record.toMap());
      data['image_asset'] = _safeImageForCloud(record.imageAsset);
      data['total_price'] = record.totalPrice;
      data['updated_at'] = DateTime.now().toIso8601String();
      await db
          .collection(collectionBookings)
          .doc(_bookingDocId(record))
          .set(data, SetOptions(merge: true))
          .timeout(_timeout);
      return true;
    } catch (e) {
      debugPrint('Firestore upsert booking gagal: $e');
      return false;
    }
  }

  Future<bool> deleteBooking(KostBookingRecord record) async {
    final db = _db;
    if (db == null) return false;
    try {
      await db
          .collection(collectionBookings)
          .doc(_bookingDocId(record))
          .delete()
          .timeout(_timeout);
      return true;
    } catch (e) {
      debugPrint('Firestore delete booking gagal: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Koleksi `users`
  // ---------------------------------------------------------------------------

  Future<Map<String, Object?>?> findUserByEmail(String email) async {
    final db = _db;
    if (db == null) return null;
    try {
      final key = email.trim().toLowerCase();
      final doc =
          await db.collection(collectionUsers).doc(key).get().timeout(_timeout);
      if (!doc.exists || doc.data() == null) return null;
      return Map<String, Object?>.from(doc.data()!);
    } catch (e) {
      debugPrint('Firestore find user gagal: $e');
      return null;
    }
  }

  Future<bool> upsertUser({
    required String name,
    required String phone,
    required String email,
    required String passwordHash,
    required String role,
    String? propertyName,
  }) async {
    final db = _db;
    if (db == null) return false;
    try {
      final normalizedEmail = email.trim().toLowerCase();
      await db.collection(collectionUsers).doc(normalizedEmail).set({
        'name': name.trim(),
        'phone': phone.trim(),
        'email': normalizedEmail,
        'password_hash': passwordHash,
        'role': role,
        'property_name': propertyName?.trim(),
        'created_at': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true)).timeout(_timeout);
      return true;
    } catch (e) {
      debugPrint('Firestore upsert user gagal: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Mapping Helpers
  // ---------------------------------------------------------------------------

  Map<String, Object?> _kostToFirestore(KostModel kost) {
    return {
      'id': kost.id,
      'name': kost.name,
      'type': kost.type.name,
      'area': kost.area,
      'city_region': kost.cityRegion,
      'address': kost.address,
      'landmark_note': kost.landmarkNote,
      'latitude': kost.latitude,
      'longitude': kost.longitude,
      'price_per_month': kost.pricePerMonth,
      'rating': kost.rating,
      'review_count': kost.reviewCount,
      'remaining_rooms': kost.remainingRooms,
      'facilities': kost.facilities,
      'image_asset': _safeImageForCloud(kost.imageAsset),
      'description': kost.description,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  KostModel _kostFromFirestore(String docId, Map<String, dynamic> data) {
    final rawFacilities = data['facilities'];
    final facilities = rawFacilities is List
        ? rawFacilities.map((e) => e.toString()).toList()
        : <String>[];

    final typeName = (data['type'] ?? 'campur').toString();
    final kostType = KostType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => KostType.campur,
    );

    return KostModel(
      id: (data['id'] ?? docId).toString(),
      name: (data['name'] ?? '').toString(),
      type: kostType,
      area: (data['area'] ?? 'Gubeng').toString(),
      cityRegion: (data['city_region'] ?? 'Surabaya').toString(),
      address: (data['address'] ?? '').toString(),
      landmarkNote: (data['landmark_note'] ?? '').toString(),
      latitude: (data['latitude'] as num?)?.toDouble() ?? kSurabayaDefaultLat,
      longitude: (data['longitude'] as num?)?.toDouble() ?? kSurabayaDefaultLng,
      pricePerMonth: (data['price_per_month'] as num?)?.toInt() ?? 1000000,
      rating: (data['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: (data['review_count'] as num?)?.toInt() ?? 0,
      remainingRooms: (data['remaining_rooms'] as num?)?.toInt() ?? 1,
      facilities: facilities,
      imageAsset:
          (data['image_asset'] ?? 'assets/images/kost_modern.jpg').toString(),
      description: (data['description'] ?? '').toString(),
    );
  }
}
