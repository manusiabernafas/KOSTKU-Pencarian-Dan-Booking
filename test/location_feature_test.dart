import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_nav_app/app/controllers/auth_controller.dart';
import 'package:get_nav_app/app/controllers/kost_controller.dart';
import 'package:get_nav_app/app/models/kost_model.dart';
import 'package:get_nav_app/app/routes/app_routes.dart';
import 'package:get_nav_app/app/services/location_service.dart';
import 'package:get_nav_app/app/theme/kostku_theme.dart';
import 'package:get_nav_app/app/views/home_view.dart';
import 'package:get_nav_app/app/views/kost_map_view.dart';

class _FakeLocationService extends LocationService {
  LocationResult nextResult;
  bool openedAppSettings = false;
  bool openedLocationSettings = false;

  _FakeLocationService(this.nextResult);

  @override
  Future<LocationResult> getCurrentLocationWithAddress() async => nextResult;

  @override
  Future<bool> openAppSettings() async {
    openedAppSettings = true;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    openedLocationSettings = true;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
    Get.reset();
    final auth = AuthController();
    auth.token.value = 'test-token';
    auth.userName.value = 'Nadia Kusuma';
    Get.put<AuthController>(auth, permanent: true);
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets(
      'GPS granted menampilkan alamat reverse geocoding Surabaya dan mengurutkan kost terdekat',
      (tester) async {
    final fakeLocation = _FakeLocationService(
      const LocationResult(
        status: LocationFetchStatus.granted,
        latitude: -7.2824,
        longitude: 112.7945,
        shortLabel: 'Keputih, Surabaya',
        fullAddress: 'Jl. Keputih Tegal Timur, Sukolilo, Kota Surabaya',
        isFromGps: true,
      ),
    );
    final controller = KostController(
      locationService: fakeLocation,
      autoFetchLocation: false,
      enableLocalStorage: false,
    );
    Get.put<KostController>(controller, permanent: true);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: KostkuTheme.lightTheme,
        initialRoute: AppRoutes.home,
        getPages: [
          GetPage(name: AppRoutes.home, page: () => const HomeView()),
          GetPage(name: AppRoutes.map, page: () => const KostMapView()),
        ],
      ),
    );

    await controller.detectLocation();
    await tester.pumpAndSettle();

    expect(find.text('Keputih, Surabaya'), findsOneWidget);
    expect(controller.filteredKosts.first.name, 'Kost ITS Harmony');
    expect(find.text('Kost ITS Harmony'), findsOneWidget);
  });

  testWidgets(
      'Izin lokasi ditolak ditangani dengan aman tanpa crash dan menampilkan pesan peringatan',
      (tester) async {
    final fakeLocation = _FakeLocationService(
      LocationResult.surabayaDefault(
        status: LocationFetchStatus.denied,
        message:
            'Izin lokasi ditolak. Menampilkan rekomendasi area default Surabaya.',
      ),
    );
    final controller = KostController(
      locationService: fakeLocation,
      autoFetchLocation: false,
      enableLocalStorage: false,
    );
    Get.put<KostController>(controller, permanent: true);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: KostkuTheme.lightTheme,
        home: const HomeView(),
      ),
    );

    await controller.detectLocation();
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Izin lokasi ditolak'),
      findsWidgets,
    );
    expect(find.text('Izinkan'), findsOneWidget);
    expect(controller.isFromGps.value, isFalse);
  });

  testWidgets(
      'Izin lokasi ditolak permanen menampilkan tombol Atur dan tidak crash saat ditekan',
      (tester) async {
    final fakeLocation = _FakeLocationService(
      LocationResult.surabayaDefault(
        status: LocationFetchStatus.deniedForever,
        message:
            'Izin lokasi ditolak permanen. Buka Pengaturan aplikasi untuk mengizinkan GPS.',
      ),
    );
    final controller = KostController(
      locationService: fakeLocation,
      autoFetchLocation: false,
      enableLocalStorage: false,
    );
    Get.put<KostController>(controller, permanent: true);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: KostkuTheme.lightTheme,
        home: const HomeView(),
      ),
    );

    await controller.detectLocation();
    await tester.pumpAndSettle();

    expect(find.text('Atur'), findsOneWidget);
    await tester.tap(find.text('Atur'));
    await tester.pumpAndSettle();
    expect(fakeLocation.openedAppSettings, isTrue);
  });

  testWidgets('Filter Pencarian Surabaya memfilter tipe dan area dengan benar',
      (tester) async {
    final fakeLocation = _FakeLocationService(LocationResult.surabayaDefault());
    final controller = KostController(
      locationService: fakeLocation,
      autoFetchLocation: false,
      enableLocalStorage: false,
    );
    Get.put<KostController>(controller, permanent: true);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: KostkuTheme.lightTheme,
        home: const HomeView(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Filter Pencarian'), findsOneWidget);
    expect(find.text('Area Surabaya Populer'), findsOneWidget);

    await tester.tap(find.text('Gubeng'));
    await tester.pumpAndSettle();

    expect(controller.selectedAreas, contains('Gubeng'));
    expect(controller.filteredKosts.every((k) => k.area == 'Gubeng'), isTrue);
    expect(
      find.text('Tampilkan ${controller.filteredKosts.length} Kost'),
      findsOneWidget,
    );

    await tester.tap(find.text('Tampilkan ${controller.filteredKosts.length} Kost'));
    await tester.pumpAndSettle();

    expect(controller.selectedType.value, KostType.semua);
    expect(find.text('Kost Gubeng Asri'), findsOneWidget);
  });

  testWidgets(
      'KostMapView tampil rapi tanpa overflow di layar mobile, compact, dan desktop',
      (tester) async {
    final fakeLocation = _FakeLocationService(LocationResult.surabayaDefault());
    final controller = KostController(
      locationService: fakeLocation,
      autoFetchLocation: false,
      enableLocalStorage: false,
    );
    Get.put<KostController>(controller, permanent: true);

    Future<void> pumpAtSize(Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          home: const KostMapView(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // Mobile portrait
    await pumpAtSize(const Size(390, 844));
    expect(find.text('Gubeng & Surabaya'), findsOneWidget);
    expect(find.text('Lihat Detail'), findsOneWidget);

    // Short / compact viewport
    await pumpAtSize(const Size(390, 360));
    expect(find.text('Lihat Detail'), findsOneWidget);

    // Desktop / Web split layout
    await pumpAtSize(const Size(1200, 720));
    expect(find.text('Kost Gubeng Asri'), findsOneWidget);
    expect(find.text('Lihat Detail'), findsWidgets);
  });
}
