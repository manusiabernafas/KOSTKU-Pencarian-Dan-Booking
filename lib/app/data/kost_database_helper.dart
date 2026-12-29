import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import '../models/kost_model.dart';

/// Record pemesanan kost yang disimpan secara permanen di SQLite (`bookings`).
class KostBookingRecord {
  final int? id;
  final String kostId;
  final String kostName;
  final String area;
  final int pricePerMonth;
  final String imageAsset;
  final String status;
  final String createdAt;
  final String checkInDate;
  final int durationMonths;
  final String notes;

  const KostBookingRecord({
    this.id,
    required this.kostId,
    required this.kostName,
    required this.area,
    required this.pricePerMonth,
    required this.imageAsset,
    required this.status,
    required this.createdAt,
    this.checkInDate = 'Segera',
    this.durationMonths = 1,
    this.notes = '',
  });

  int get totalPrice => pricePerMonth * durationMonths;

  KostBookingRecord copyWith({
    int? id,
    String? status,
    String? checkInDate,
    int? durationMonths,
    String? notes,
  }) {
    return KostBookingRecord(
      id: id ?? this.id,
      kostId: kostId,
      kostName: kostName,
      area: area,
      pricePerMonth: pricePerMonth,
      imageAsset: imageAsset,
      status: status ?? this.status,
      createdAt: createdAt,
      checkInDate: checkInDate ?? this.checkInDate,
      durationMonths: durationMonths ?? this.durationMonths,
      notes: notes ?? this.notes,
    );
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'kost_id': kostId,
        'kost_name': kostName,
        'area': area,
        'price_per_month': pricePerMonth,
        'image_asset': imageAsset,
        'status': status,
        'created_at': createdAt,
        'check_in_date': checkInDate,
        'duration_months': durationMonths,
        'notes': notes,
      };

  factory KostBookingRecord.fromMap(Map<String, Object?> map) {
    return KostBookingRecord(
      id: map['id'] is int ? map['id'] as int : int.tryParse('${map['id']}'),
      kostId: (map['kost_id'] ?? '').toString(),
      kostName: (map['kost_name'] ?? '').toString(),
      area: (map['area'] ?? '').toString(),
      pricePerMonth: map['price_per_month'] is int
          ? map['price_per_month'] as int
          : int.tryParse('${map['price_per_month']}') ?? 0,
      imageAsset:
          (map['image_asset'] ?? 'assets/images/kost_room.jpg').toString(),
      status: (map['status'] ?? 'Menunggu Konfirmasi Admin').toString(),
      createdAt: (map['created_at'] ?? '').toString(),
      checkInDate: (map['check_in_date'] ?? 'Segera').toString(),
      durationMonths: map['duration_months'] is int
          ? map['duration_months'] as int
          : int.tryParse('${map['duration_months']}') ?? 1,
      notes: (map['notes'] ?? '').toString(),
    );
  }
}

/// Helper SQLite lokal KostKu dengan tabel `kost`, `favorites`, `bookings`,
/// dan `users`, serta migrasi skema `onUpgrade` hingga versi 3.
class KostDatabaseHelper {
  static final KostDatabaseHelper shared = KostDatabaseHelper();

  static const String databaseName = 'kostku_local.db';
  static const int databaseVersion = 3;

  static const String tableKost = 'kost';
  static const String tableFavorites = 'favorites';
  static const String tableBookings = 'bookings';
  static const String tableUsers = 'users';

  static bool _factoryInitialized = false;

  final String? customPath;
  final DatabaseFactory? customFactory;

  Database? _database;

  KostDatabaseHelper({
    this.customPath,
    this.customFactory,
  });

  /// Menginisialisasi factory SQLite sesuai platform (Web, Desktop, atau Mobile).
  static void initDatabaseFactory() {
    if (_factoryInitialized) return;
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    } else if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    _factoryInitialized = true;
  }

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    if (customFactory == null) {
      initDatabaseFactory();
    }
    final factory = customFactory ?? databaseFactory;
    final String path;
    if (customPath != null) {
      path = customPath!;
    } else if (kIsWeb) {
      path = databaseName;
    } else {
      final dbDir = await factory.getDatabasesPath();
      path = p.join(dbDir, databaseName);
    }

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onCreate: onCreate,
        onUpgrade: onUpgrade,
      ),
    );
  }

  /// Membuat skema awal tabel v2 ketika database baru pertama kali dibuat.
  @visibleForTesting
  static Future<void> onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableKost (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        area TEXT NOT NULL,
        city_region TEXT NOT NULL,
        address TEXT NOT NULL,
        landmark_note TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        price_per_month INTEGER NOT NULL,
        rating REAL NOT NULL,
        review_count INTEGER NOT NULL,
        remaining_rooms INTEGER NOT NULL,
        facilities TEXT NOT NULL,
        image_asset TEXT NOT NULL,
        description TEXT NOT NULL,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableFavorites (
        kost_id TEXT PRIMARY KEY,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableBookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kost_id TEXT NOT NULL,
        kost_name TEXT NOT NULL,
        area TEXT NOT NULL,
        price_per_month INTEGER NOT NULL,
        image_asset TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        check_in_date TEXT NOT NULL DEFAULT 'Segera',
        duration_months INTEGER NOT NULL DEFAULT 1,
        notes TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_bookings_kost_id ON $tableBookings(kost_id)',
    );

    await _createUsersTable(db);
  }

  static Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableUsers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user',
        property_name TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  /// Migrasi struktur tabel ketika aplikasi naik dari versi database lama.
  @visibleForTesting
  static Future<void> onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _addColumnIfMissing(db, tableKost, 'updated_at', 'TEXT');
      await _addColumnIfMissing(
        db,
        tableBookings,
        'check_in_date',
        "TEXT NOT NULL DEFAULT 'Segera'",
      );
      await _addColumnIfMissing(
        db,
        tableBookings,
        'duration_months',
        'INTEGER NOT NULL DEFAULT 1',
      );
      await _addColumnIfMissing(
        db,
        tableBookings,
        'notes',
        "TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_bookings_kost_id ON $tableBookings(kost_id)',
      );
    }
    if (oldVersion < 3) {
      await _createUsersTable(db);
    }
  }

  static Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String columnName,
    String definition,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    final exists = columns.any((col) => col['name'] == columnName);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $columnName $definition');
    }
  }

  /// Mengisi data awal kost Surabaya jika tabel `kost` masih kosong.
  Future<void> seedDefaultKostsIfEmpty() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $tableKost'),
        ) ??
        0;
    if (count > 0) return;

    final batch = db.batch();
    for (final kost in kSurabayaKostList) {
      batch.insert(
        tableKost,
        kostToMap(kost),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // CRUD Tabel `kost`
  // ---------------------------------------------------------------------------

  Future<List<KostModel>> getAllKosts() async {
    final db = await database;
    final rows = await db.query(tableKost);
    return rows.map(kostFromMap).toList();
  }

  Future<void> insertKost(KostModel kost) async {
    final db = await database;
    await db.insert(
      tableKost,
      kostToMap(kost),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateKost(KostModel kost) async {
    final db = await database;
    final data = kostToMap(kost);
    data['updated_at'] = DateTime.now().toIso8601String();
    return db.update(
      tableKost,
      data,
      where: 'id = ?',
      whereArgs: [kost.id],
    );
  }

  Future<int> deleteKost(String id) async {
    final db = await database;
    await db.delete(tableFavorites, where: 'kost_id = ?', whereArgs: [id]);
    return db.delete(tableKost, where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // CRUD Tabel `favorites`
  // ---------------------------------------------------------------------------

  Future<Set<String>> getFavoriteIds() async {
    final db = await database;
    final rows = await db.query(tableFavorites, columns: ['kost_id']);
    return rows.map((r) => (r['kost_id'] ?? '').toString()).toSet();
  }

  Future<void> addFavorite(String kostId) async {
    final db = await database;
    await db.insert(
      tableFavorites,
      {
        'kost_id': kostId,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavorite(String kostId) async {
    final db = await database;
    await db.delete(tableFavorites, where: 'kost_id = ?', whereArgs: [kostId]);
  }

  // ---------------------------------------------------------------------------
  // CRUD Tabel `bookings`
  // ---------------------------------------------------------------------------

  Future<List<KostBookingRecord>> getBookings() async {
    final db = await database;
    final rows = await db.query(tableBookings, orderBy: 'id DESC');
    return rows.map(KostBookingRecord.fromMap).toList();
  }

  Future<int> insertBooking(KostBookingRecord record) async {
    final db = await database;
    return db.insert(tableBookings, record.toMap());
  }

  Future<int> updateBooking(KostBookingRecord record) async {
    if (record.id == null) return 0;
    final db = await database;
    return db.update(
      tableBookings,
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteBooking(int id) async {
    final db = await database;
    return db.delete(tableBookings, where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // CRUD Tabel `users` (Akun Lokal untuk Semua Email)
  // ---------------------------------------------------------------------------

  static int _mul32(int a, int b) {
    final aLow = a & 0xffff;
    final aHigh = (a >> 16) & 0xffff;
    final bLow = b & 0xffff;
    final bHigh = (b >> 16) & 0xffff;
    final low = aLow * bLow;
    final mid = (aLow * bHigh + aHigh * bLow) & 0xffff;
    return (low + (mid << 16)) & 0xffffffff;
  }

  static String hashPassword(String password) {
    // Hash 32-bit ganda yang aman di Dart VM maupun JavaScript (Flutter Web).
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    final bytes = utf8.encode('kostku_salt_2026:$password');
    for (final b in bytes) {
      h1 = _mul32(h1 ^ b, 0x01000193);
      h2 = _mul32(h2 ^ (b + 31), 0x85ebca6b);
    }
    return h1.toRadixString(16).padLeft(8, '0') +
        h2.toRadixString(16).padLeft(8, '0');
  }

  Future<Map<String, Object?>?> findUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      tableUsers,
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> registerLocalUser({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String role,
    String? propertyName,
  }) async {
    final db = await database;
    return db.insert(
      tableUsers,
      {
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim().toLowerCase(),
        'password_hash': hashPassword(password),
        'role': role,
        'property_name': propertyName?.trim(),
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<Map<String, Object?>?> authenticateLocalUser({
    required String email,
    required String password,
  }) async {
    final user = await findUserByEmail(email);
    if (user == null) return null;
    final storedHash = (user['password_hash'] ?? '').toString();
    if (storedHash != hashPassword(password)) return null;
    return user;
  }

  /// Mengambil ringkasan metadata & isi mentah tiap tabel SQLite untuk inspeksi.
  Future<Map<String, List<Map<String, Object?>>>> inspectAllTables() async {
    final db = await database;
    final kostRows = await db.query(tableKost);
    final favRows = await db.query(tableFavorites);
    final bookingRows = await db.query(tableBookings, orderBy: 'id DESC');
    final userRows = await db.query(
      tableUsers,
      columns: ['id', 'name', 'phone', 'email', 'role', 'property_name', 'created_at'],
      orderBy: 'id DESC',
    );
    return {
      tableKost: kostRows,
      tableUsers: userRows,
      tableFavorites: favRows,
      tableBookings: bookingRows,
    };
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }

  // ---------------------------------------------------------------------------
  // Mapping Helpers
  // ---------------------------------------------------------------------------

  static Map<String, Object?> kostToMap(KostModel kost) {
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
      'facilities': jsonEncode(kost.facilities),
      'image_asset': kost.imageAsset,
      'description': kost.description,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  static KostModel kostFromMap(Map<String, Object?> map) {
    final rawFacilities = (map['facilities'] ?? '[]').toString();
    List<String> facilities = const [];
    try {
      final decoded = jsonDecode(rawFacilities);
      if (decoded is List) {
        facilities = decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}

    final typeName = (map['type'] ?? 'campur').toString();
    final kostType = KostType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => KostType.campur,
    );

    return KostModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      type: kostType,
      area: (map['area'] ?? 'Gubeng').toString(),
      cityRegion: (map['city_region'] ?? 'Surabaya').toString(),
      address: (map['address'] ?? '').toString(),
      landmarkNote: (map['landmark_note'] ?? '').toString(),
      latitude: (map['latitude'] as num?)?.toDouble() ?? kSurabayaDefaultLat,
      longitude: (map['longitude'] as num?)?.toDouble() ?? kSurabayaDefaultLng,
      pricePerMonth: (map['price_per_month'] as num?)?.toInt() ?? 1000000,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: (map['review_count'] as num?)?.toInt() ?? 0,
      remainingRooms: (map['remaining_rooms'] as num?)?.toInt() ?? 1,
      facilities: facilities,
      imageAsset:
          (map['image_asset'] ?? 'assets/images/kost_modern.jpg').toString(),
      description: (map['description'] ?? '').toString(),
    );
  }
}
