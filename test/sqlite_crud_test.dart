import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_nav_app/app/controllers/auth_controller.dart';
import 'package:get_nav_app/app/controllers/kost_controller.dart';
import 'package:get_nav_app/app/middlewares/auth_middleware.dart';
import 'package:get_nav_app/app/models/kost_model.dart';
import 'package:get_nav_app/app/models/kostku_role.dart';
import 'package:get_nav_app/app/routes/app_routes.dart';
import 'package:get_nav_app/app/services/auth_service.dart';
import 'package:get_nav_app/app/services/location_service.dart';
import 'package:get_nav_app/app/theme/kostku_theme.dart';
import 'package:get_nav_app/app/views/database_inspector_view.dart';
import 'package:get_nav_app/app/views/home_view.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _StubLocationService extends LocationService {
  @override
  Future<LocationResult> getCurrentLocationWithAddress() async {
    return LocationResult.surabayaDefault();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    Get.testMode = true;
    Get.reset();
    tempDir = await Directory.systemTemp.createTemp('kostku_sqlite_test_');
  });

  tearDown(() async {
    Get.reset();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('KostDatabaseHelper & Migrasi SQLite', () {
    test('CRUD tabel kost, favorites, dan bookings bekerja dan bertahan setelah restart',
        () async {
      final dbPath = p.join(tempDir.path, 'kostku_persist.db');
      final db1 = KostDatabaseHelper(
        customPath: dbPath,
        customFactory: databaseFactoryFfiNoIsolate,
      );

      await db1.seedDefaultKostsIfEmpty();
      final initialKosts = await db1.getAllKosts();
      expect(initialKosts.length, kSurabayaKostList.length);

      // CREATE kost
      const newKost = KostModel(
        id: 'k_custom_1',
        name: 'Kost Melati Baru',
        type: KostType.putri,
        area: 'Gubeng',
        cityRegion: 'Surabaya Timur',
        address: 'Jl. Dharmawangsa No. 88',
        landmarkNote: 'Dekat Kampus B UNAIR',
        latitude: -7.2701,
        longitude: 112.7555,
        pricePerMonth: 1400000,
        rating: 4.9,
        reviewCount: 5,
        remainingRooms: 3,
        facilities: ['WiFi Cepat', 'AC'],
        imageAsset: 'assets/images/kost_room.jpg',
        description: 'Kost baru bersih dan tenang.',
      );
      await db1.insertKost(newKost);

      // UPDATE kost
      final updatedKost = KostModel(
        id: newKost.id,
        name: 'Kost Melati Baru Renovasi',
        type: newKost.type,
        area: newKost.area,
        cityRegion: newKost.cityRegion,
        address: newKost.address,
        landmarkNote: newKost.landmarkNote,
        latitude: newKost.latitude,
        longitude: newKost.longitude,
        pricePerMonth: 1550000,
        rating: newKost.rating,
        reviewCount: newKost.reviewCount,
        remainingRooms: 2,
        facilities: newKost.facilities,
        imageAsset: newKost.imageAsset,
        description: newKost.description,
      );
      await db1.updateKost(updatedKost);

      // CREATE favorite
      await db1.addFavorite(newKost.id);

      // CREATE & UPDATE booking
      final bookingId = await db1.insertBooking(
        const KostBookingRecord(
          kostId: 'k_custom_1',
          kostName: 'Kost Melati Baru Renovasi',
          area: 'Gubeng, Surabaya Timur',
          pricePerMonth: 1550000,
          imageAsset: 'assets/images/kost_room.jpg',
          status: 'Menunggu Konfirmasi Admin',
          createdAt: '29/12/2026',
          checkInDate: '01/01/2027',
          durationMonths: 3,
          notes: 'Kamar lantai 2',
        ),
      );
      expect(bookingId, greaterThan(0));

      var bookings = await db1.getBookings();
      expect(bookings.length, 1);
      await db1.updateBooking(
        bookings.first.copyWith(status: 'Dikonfirmasi', durationMonths: 6),
      );

      // Tutup database (simulasi aplikasi ditutup)
      await db1.close();

      // Buka ulang database (simulasi aplikasi dibuka kembali)
      final db2 = KostDatabaseHelper(
        customPath: dbPath,
        customFactory: databaseFactoryFfiNoIsolate,
      );
      final reloadedKosts = await db2.getAllKosts();
      final reloadedFavs = await db2.getFavoriteIds();
      final reloadedBookings = await db2.getBookings();

      final foundKost =
          reloadedKosts.firstWhere((k) => k.id == 'k_custom_1');
      expect(foundKost.name, 'Kost Melati Baru Renovasi');
      expect(foundKost.pricePerMonth, 1550000);
      expect(reloadedFavs, contains('k_custom_1'));
      expect(reloadedBookings.length, 1);
      expect(reloadedBookings.first.status, 'Dikonfirmasi');
      expect(reloadedBookings.first.durationMonths, 6);
      expect(reloadedBookings.first.notes, 'Kamar lantai 2');

      // DELETE booking & DELETE kost
      await db2.deleteBooking(reloadedBookings.first.id!);
      await db2.deleteKost('k_custom_1');

      expect(await db2.getBookings(), isEmpty);
      expect(
        (await db2.getAllKosts()).any((k) => k.id == 'k_custom_1'),
        isFalse,
      );
      expect(await db2.getFavoriteIds(), isNot(contains('k_custom_1')));

      await db2.close();
    });

    test('onUpgrade dari v1 ke v2 mempertahankan data lama dan menambah kolom baru',
        () async {
      final dbPath = p.join(tempDir.path, 'kostku_v1_upgrade.db');

      // 1. Buat database versi 1 dengan skema lama
      final v1Db = await databaseFactoryFfiNoIsolate.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''
              CREATE TABLE ${KostDatabaseHelper.tableKost} (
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
                description TEXT NOT NULL
              )
            ''');
            await db.execute('''
              CREATE TABLE ${KostDatabaseHelper.tableFavorites} (
                kost_id TEXT PRIMARY KEY,
                created_at TEXT NOT NULL
              )
            ''');
            await db.execute('''
              CREATE TABLE ${KostDatabaseHelper.tableBookings} (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                kost_id TEXT NOT NULL,
                kost_name TEXT NOT NULL,
                area TEXT NOT NULL,
                price_per_month INTEGER NOT NULL,
                image_asset TEXT NOT NULL,
                status TEXT NOT NULL,
                created_at TEXT NOT NULL
              )
            ''');
          },
        ),
      );

      await v1Db.insert(
        KostDatabaseHelper.tableKost,
        {
          'id': 'k_v1',
          'name': 'Kost Lama V1',
          'type': 'putra',
          'area': 'Ketintang',
          'city_region': 'Surabaya Selatan',
          'address': 'Jl. Ketintang No. 1',
          'landmark_note': 'Dekat UNESA',
          'latitude': -7.31,
          'longitude': 112.72,
          'price_per_month': 900000,
          'rating': 4.5,
          'review_count': 10,
          'remaining_rooms': 2,
          'facilities': '["WiFi Cepat"]',
          'image_asset': 'assets/images/kost_modern.jpg',
          'description': 'Data dari versi 1.',
        },
      );
      await v1Db.insert(
        KostDatabaseHelper.tableBookings,
        {
          'kost_id': 'k_v1',
          'kost_name': 'Kost Lama V1',
          'area': 'Ketintang, Surabaya Selatan',
          'price_per_month': 900000,
          'image_asset': 'assets/images/kost_modern.jpg',
          'status': 'Menunggu Konfirmasi Admin',
          'created_at': '20/12/2026',
        },
      );
      await v1Db.close();

      // 2. Buka lagi lewat KostDatabaseHelper (version 2 + onUpgrade)
      final helperV2 = KostDatabaseHelper(
        customPath: dbPath,
        customFactory: databaseFactoryFfiNoIsolate,
      );
      final kosts = await helperV2.getAllKosts();
      final bookings = await helperV2.getBookings();

      expect(kosts.length, 1);
      expect(kosts.first.name, 'Kost Lama V1');
      expect(bookings.length, 1);
      expect(bookings.first.kostName, 'Kost Lama V1');
      expect(bookings.first.checkInDate, 'Segera');
      expect(bookings.first.durationMonths, 1);

      // Pastikan kolom baru v2 bisa diisi
      await helperV2.updateBooking(
        bookings.first.copyWith(
          checkInDate: '05/01/2027',
          durationMonths: 3,
          notes: 'Migrasi sukses',
        ),
      );
      final updated = (await helperV2.getBookings()).first;
      expect(updated.checkInDate, '05/01/2027');
      expect(updated.durationMonths, 3);
      expect(updated.notes, 'Migrasi sukses');

      await helperV2.close();
    });
  });

  group('Integrasi CRUD SQLite pada UI KostKu', () {
    testWidgets(
        'Tambah Kost dan Booking tersimpan di SQLite dan tetap ada saat controller dimuat ulang',
        (tester) async {
      final dbPath = p.join(tempDir.path, 'kostku_ui_crud.db');
      final dbHelper = KostDatabaseHelper(
        customPath: dbPath,
        customFactory: databaseFactoryFfiNoIsolate,
      );

      final auth = AuthController();
      auth.token.value = 'test-token';
      auth.userName.value = 'Nadia Kusuma';
      Get.put<AuthController>(auth, permanent: true);

      final controller1 = KostController(
        locationService: _StubLocationService(),
        databaseHelper: dbHelper,
        autoFetchLocation: false,
      );
      await tester.runAsync(() => controller1.loadAllFromDatabase());
      Get.put<KostController>(controller1, permanent: true);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          home: const HomeView(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tambah Kost baru melalui tombol Tambah di Beranda
      await tester.ensureVisible(find.text('Tambah'));
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Kost Baru'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Kost SQLite Harmoni',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Jl. Mulyorejo No. 77',
      );
      await tester.ensureVisible(find.text('Simpan Kost ke SQLite'));
      await tester.tap(find.text('Simpan Kost ke SQLite'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle(const Duration(seconds: 4));

      expect(find.text('Kost SQLite Harmoni'), findsOneWidget);

      // 2. Tutup controller & DB, lalu buat controller baru dari file SQLite yang sama
      await tester.runAsync(() => dbHelper.close());
      Get.delete<KostController>(force: true);

      final dbHelperReopened = KostDatabaseHelper(
        customPath: dbPath,
        customFactory: databaseFactoryFfiNoIsolate,
      );
      final controller2 = KostController(
        locationService: _StubLocationService(),
        databaseHelper: dbHelperReopened,
        autoFetchLocation: false,
      );
      await tester.runAsync(() => controller2.loadAllFromDatabase());

      expect(
        controller2.allKosts.any((k) => k.name == 'Kost SQLite Harmoni'),
        isTrue,
      );

      controller2.onClose();
      await tester.runAsync(() => dbHelperReopened.close());
    });

    testWidgets('DatabaseInspectorView menampilkan tabel SQLite kostku_local.db',
        (tester) async {
      final dbPath = p.join(tempDir.path, 'kostku_inspector.db');
      final dbHelper = KostDatabaseHelper(
        customPath: dbPath,
        customFactory: databaseFactoryFfiNoIsolate,
      );

      final auth = AuthController();
      auth.token.value = 'test-token';
      auth.userRole.value = KostkuRole.admin;
      Get.put<AuthController>(auth, permanent: true);

      final controller = KostController(
        locationService: _StubLocationService(),
        databaseHelper: dbHelper,
        autoFetchLocation: false,
      );
      await tester.runAsync(() => controller.loadAllFromDatabase());
      Get.put<KostController>(controller, permanent: true);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          home: const DatabaseInspectorView(),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(find.text('kostku_local.db (v3)'), findsOneWidget);
      expect(find.text('Kost Gubeng Asri'), findsOneWidget);

      await tester.runAsync(() => dbHelper.close());
    });

    testWidgets(
        'Menu Lihat Database SQLite hanya muncul untuk Admin dan diblokir untuk User',
        (tester) async {
      final auth = AuthController();
      auth.token.value = 'test-token';
      auth.userRole.value = KostkuRole.user;
      Get.put<AuthController>(auth, permanent: true);

      final controller = KostController(
        locationService: _StubLocationService(),
        autoFetchLocation: false,
        enableLocalStorage: false,
      );
      Get.put<KostController>(controller, permanent: true);

      // Verifikasi AdminMiddleware memblokir User biasa
      final adminMiddleware = AdminMiddleware();
      expect(
        adminMiddleware.redirect(AppRoutes.databaseInspector)?.name,
        AppRoutes.home,
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          home: const HomeView(),
        ),
      );
      await tester.pumpAndSettle();

      // Buka tab Profil sebagai User biasa
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Lihat Database SQLite'), findsNothing);

      // Ubah peran menjadi Admin -> menu Database SQLite langsung muncul
      auth.userRole.value = KostkuRole.admin;
      await tester.pumpAndSettle();
      expect(find.text('Lihat Database SQLite'), findsOneWidget);
      expect(adminMiddleware.redirect(AppRoutes.databaseInspector), isNull);
    });

    test('Register dan login dengan email Gmail tersimpan di SQLite users',
        () async {
      FlutterSecureStorage.setMockInitialValues({});
      final dbPath = p.join(tempDir.path, 'kostku_custom_email.db');
      final dbHelper = KostDatabaseHelper(
        customPath: dbPath,
        customFactory: databaseFactoryFfiNoIsolate,
      );

      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({'error': 'Note: Only defined users succeed registration'}),
          400,
        );
      });

      final auth = AuthController(
        authService: AuthService(client: client),
        databaseHelper: dbHelper,
      );

      final regOk = await auth.register(
        name: 'Elsa',
        phone: '0812345678',
        email: 'elsa.punya@gmail.com',
        password: 'password123',
      );
      expect(regOk, isTrue);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.userEmail.value, 'elsa.punya@gmail.com');

      await auth.logout();
      expect(auth.isAuthenticated, isFalse);

      // Login dengan kata sandi salah harus ditolak
      final badLogin = await auth.login(
        email: 'elsa.punya@gmail.com',
        password: 'salah',
      );
      expect(badLogin, isFalse);

      // Login dengan kata sandi benar berhasil dari SQLite lokal
      final okLogin = await auth.login(
        email: 'elsa.punya@gmail.com',
        password: 'password123',
      );
      expect(okLogin, isTrue);
      expect(auth.userName.value, 'Elsa');

      await dbHelper.close();
    });
  });
}
