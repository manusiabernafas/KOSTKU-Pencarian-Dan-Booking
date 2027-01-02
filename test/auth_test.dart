import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_nav_app/app/bindings/auth_binding.dart';
import 'package:get_nav_app/app/controllers/auth_controller.dart';
import 'package:get_nav_app/app/controllers/kost_controller.dart';
import 'package:get_nav_app/app/controllers/settings_controller.dart';
import 'package:get_nav_app/app/controllers/splash_controller.dart';
import 'package:get_nav_app/app/middlewares/auth_middleware.dart';
import 'package:get_nav_app/app/routes/app_pages.dart';
import 'package:get_nav_app/app/routes/app_routes.dart';
import 'package:get_nav_app/app/services/auth_service.dart';
import 'package:get_nav_app/app/theme/kostku_theme.dart';
import 'package:get_nav_app/app/views/forgot_password_view.dart';
import 'package:get_nav_app/app/views/home_view.dart';
import 'package:get_nav_app/app/views/kost_map_view.dart';
import 'package:get_nav_app/app/views/login_view.dart';
import 'package:get_nav_app/app/views/notification_states_view.dart';
import 'package:get_nav_app/app/views/register_view.dart';
import 'package:get_nav_app/app/views/role_selection_view.dart';
import 'package:get_nav_app/app/views/splash_view.dart';
import 'package:get_nav_app/app/views/welcome_view.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
    Get.reset();
    FlutterSecureStorage.setMockInitialValues({});
  });

  tearDown(() {
    Get.reset();
  });

  group('AuthService', () {
    test('login mengembalikan token ketika API mengembalikan 200', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), '${AuthService.baseUrl}/login');
        expect(request.method, 'POST');
        return http.Response(
          jsonEncode({'token': 'QpwL5tke4Pnpja7X4'}),
          200,
        );
      });

      final service = AuthService(client: client);
      final result = await service.login(
        email: 'eve.holt@reqres.in',
        password: 'cityslicka',
      );

      expect(result.success, isTrue);
      expect(result.token, 'QpwL5tke4Pnpja7X4');
      expect(result.message, isNull);
    });

    test('login memetakan pesan error server ketika API gagal', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'user not found'}),
          400,
        );
      });

      final service = AuthService(client: client);
      final result = await service.login(
        email: 'unknown@kostku.id',
        password: 'salah',
      );

      expect(result.success, isFalse);
      expect(result.token, isNull);
      expect(result.message, contains('Akun tidak ditemukan'));
    });

    test('register mengembalikan token ketika API mengembalikan 200', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), '${AuthService.baseUrl}/register');
        return http.Response(
          jsonEncode({'id': 4, 'token': 'QpwL5tke4Pnpja7X4'}),
          200,
        );
      });

      final service = AuthService(client: client);
      final result = await service.register(
        name: 'Nadia Kusuma',
        phone: '+6281234567890',
        email: 'eve.holt@reqres.in',
        password: 'cityslicka',
      );

      expect(result.success, isTrue);
      expect(result.token, 'QpwL5tke4Pnpja7X4');
    });
  });

  group('AuthController & FlutterSecureStorage', () {
    test('checkAuthStatus membaca token dari FlutterSecureStorage', () async {
      FlutterSecureStorage.setMockInitialValues({
        AuthController.tokenKey: 'stored-token-123',
        AuthController.emailKey: 'eve.holt@reqres.in',
      });

      final auth = AuthController();
      final authenticated = await auth.checkAuthStatus();

      expect(authenticated, isTrue);
      expect(auth.token.value, 'stored-token-123');
      expect(auth.userEmail.value, 'eve.holt@reqres.in');
    });

    test('login menyimpan token ke FlutterSecureStorage dan logout menghapusnya',
        () async {
      final client = MockClient((_) async {
        return http.Response(jsonEncode({'token': 'tok-abc'}), 200);
      });
      const storage = FlutterSecureStorage();
      final auth = AuthController(
        storage: storage,
        authService: AuthService(client: client),
      );
      Get.put<AuthController>(auth, permanent: true);

      final success = await auth.login(
        email: 'eve.holt@reqres.in',
        password: 'cityslicka',
      );

      expect(success, isTrue);
      expect(auth.isAuthenticated, isTrue);
      expect(await storage.read(key: AuthController.tokenKey), 'tok-abc');

      await auth.logout();

      expect(auth.isAuthenticated, isFalse);
      expect(auth.token.value, isNull);
      expect(await storage.read(key: AuthController.tokenKey), isNull);
    });
  });

  group('AuthMiddleware', () {
    test('mengarahkan ke Login bila belum terautentikasi', () {
      Get.put<AuthController>(AuthController(), permanent: true);
      final middleware = AuthMiddleware();

      final redirect = middleware.redirect(AppRoutes.home);

      expect(redirect, isNotNull);
      expect(redirect!.name, AppRoutes.login);
    });

    test('mengizinkan akses bila sudah terautentikasi', () {
      final auth = AuthController();
      auth.token.value = 'valid-token';
      Get.put<AuthController>(auth, permanent: true);
      final middleware = AuthMiddleware();

      final redirect = middleware.redirect(AppRoutes.home);

      expect(redirect, isNull);
    });
  });

  group('Widget & Navigation Flow', () {
    setUp(() {
      Get.put<KostController>(
        KostController(
          autoFetchLocation: false,
          enableLocalStorage: false,
        ),
        permanent: true,
      );
    });

    List<GetPage<dynamic>> buildTestPages({
      Duration splashDelay = Duration.zero,
    }) {
      return [
        GetPage(
          name: AppRoutes.splash,
          page: () => const SplashView(),
          binding: BindingsBuilder(() {
            Get.put(SplashController(splashDelay: splashDelay));
          }),
        ),
        GetPage(
          name: AppRoutes.welcome,
          page: () => const WelcomeView(),
          binding: WelcomeBinding(),
        ),
        GetPage(
          name: AppRoutes.roleSelection,
          page: () => const RoleSelectionView(),
          binding: RoleSelectionBinding(),
        ),
        GetPage(
          name: AppRoutes.login,
          page: () => const LoginView(),
          binding: LoginBinding(),
        ),
        GetPage(
          name: AppRoutes.register,
          page: () => const RegisterView(),
          binding: RegisterBinding(),
        ),
        GetPage(
          name: AppRoutes.forgotPassword,
          page: () => const ForgotPasswordView(),
          binding: ForgotPasswordBinding(),
        ),
        GetPage(
          name: AppRoutes.home,
          page: () => const HomeView(),
          middlewares: [AuthMiddleware()],
        ),
        GetPage(
          name: AppRoutes.map,
          page: () => const KostMapView(),
          middlewares: [AuthMiddleware()],
        ),
        GetPage(
          name: AppRoutes.notifications,
          page: () => const NotificationStatesView(),
          middlewares: [AuthMiddleware()],
        ),
      ];
    }

    testWidgets(
        'SplashView mengarahkan ke WelcomeView bila token kosong lalu Masuk ke LoginView',
        (tester) async {
      Get.put<AuthController>(AuthController(), permanent: true);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          initialRoute: AppRoutes.splash,
          getPages: buildTestPages(),
        ),
      );

      expect(find.text('Temukan Kost Impianmu'), findsOneWidget);
      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang\ndi KostKu'), findsOneWidget);
      expect(find.text('Daftar Sekarang'), findsOneWidget);

      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
      expect(find.text('Masuk Sekarang'), findsOneWidget);
    });

    testWidgets('SplashView mengarahkan ke HomeView bila token tersedia',
        (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        AuthController.tokenKey: 'saved-token',
        AuthController.nameKey: 'Nadia Kusuma',
      });
      Get.put<AuthController>(AuthController(), permanent: true);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          initialRoute: AppRoutes.splash,
          getPages: buildTestPages(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang'), findsOneWidget);
      expect(find.text('Nadia Kusuma'), findsOneWidget);
    });

    testWidgets('Route middleware memblokir /home saat belum login',
        (tester) async {
      Get.put<AuthController>(AuthController(), permanent: true);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          initialRoute: AppRoutes.home,
          getPages: AppPages.pages,
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    });

    testWidgets(
        'Login gagal menampilkan popup Login Gagal dan Daftar Sekarang langsung ke form sesuai peran',
        (tester) async {
      final client = MockClient((_) async {
        return http.Response(jsonEncode({'error': 'user not found'}), 400);
      });
      Get.put<AuthController>(
        AuthController(authService: AuthService(client: client)),
        permanent: true,
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          initialRoute: AppRoutes.login,
          getPages: buildTestPages(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'salah@email.id',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'password123',
      );
      await tester.ensureVisible(find.text('Masuk Sekarang'));
      await tester.tap(find.text('Masuk Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('Login Gagal'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Akun tidak ditemukan'), findsOneWidget);

      // Default peran di Login adalah Pencari Kost -> langsung ke form Pencari Kost
      await tester.ensureVisible(find.text('Daftar Sekarang'));
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Peran Anda'), findsNothing);
      expect(find.text('Buat Akun Pencari Kost'), findsOneWidget);

      // Kembali ke Login, pilih Pemilik -> langsung ke form Pemilik Kost
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Pemilik'));
      await tester.tap(find.text('Pemilik'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Daftar Sekarang'));
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Peran Anda'), findsNothing);
      expect(find.text('Daftar Pemilik Kost'), findsOneWidget);
      expect(find.text('Nama Properti Kost'), findsOneWidget);
    });

    testWidgets(
        'Register berhasil menampilkan popup Registrasi Berhasil dan Logout kembali ke LoginView',
        (tester) async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({'id': 4, 'token': 'register-token'}),
          200,
        );
      });
      Get.put<SettingsController>(SettingsController(), permanent: true);
      Get.put<AuthController>(
        AuthController(authService: AuthService(client: client)),
        permanent: true,
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          initialRoute: AppRoutes.register,
          getPages: buildTestPages(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Nadia Kusuma');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        '+62 812-3456-7890',
      );
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'eve.holt@reqres.in',
      );
      await tester.enterText(find.byType(TextFormField).at(3), 'cityslicka');

      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Daftar Sekarang'));
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('Registrasi Berhasil'), findsOneWidget);
      expect(find.text('Mulai Sekarang'), findsOneWidget);

      await tester.tap(find.text('Mulai Sekarang'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Pendaftaran Berhasil'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 4));

      expect(find.text('Selamat Datang'), findsOneWidget);
      expect(find.text('Nadia Kusuma'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    });

    testWidgets(
        'Login berhasil menampilkan popup & notifikasi lalu masuk ke HomeView dan Popup & Notifikasi',
        (tester) async {
      final client = MockClient((_) async {
        return http.Response(jsonEncode({'token': 'login-token'}), 200);
      });
      Get.put<AuthController>(
        AuthController(authService: AuthService(client: client)),
        permanent: true,
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          initialRoute: AppRoutes.login,
          getPages: buildTestPages(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'eve.holt@reqres.in',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'cityslicka',
      );
      await tester.ensureVisible(find.text('Pemilik'));
      await tester.tap(find.text('Pemilik'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Masuk Sekarang'));
      await tester.tap(find.text('Masuk Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('Login Berhasil'), findsOneWidget);
      expect(find.text('Lanjutkan ke Beranda'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Selamat datang kembali di Kostku!'), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 4));
      expect(find.text('Selamat Datang'), findsOneWidget);
      expect(find.text('Pemilik Kost (Admin)'), findsOneWidget);
      expect(find.text('Temukan Kost Impianmu'), findsOneWidget);

      await tester.tap(find.byTooltip('Popup & Notifikasi'));
      await tester.pumpAndSettle();

      expect(find.text('4 Status'), findsOneWidget);
      expect(find.text('Booking Berhasil Diajukan'), findsOneWidget);
    });

    testWidgets('Lupa Kata Sandi menampilkan popup Kode OTP Terkirim',
        (tester) async {
      Get.put<AuthController>(AuthController(), permanent: true);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: KostkuTheme.lightTheme,
          initialRoute: AppRoutes.login,
          getPages: buildTestPages(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lupa Kata Sandi?'));
      await tester.pumpAndSettle();

      expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'nadia@kostku.id');
      await tester.ensureVisible(find.text('Kirim Kode OTP'));
      await tester.tap(find.text('Kirim Kode OTP'));
      await tester.pumpAndSettle();

      expect(find.text('Kode OTP Terkirim'), findsOneWidget);
      await tester.tap(find.text('Kembali ke Masuk Akun'));
      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    });
  });
}
