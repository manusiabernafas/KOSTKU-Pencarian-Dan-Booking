import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../models/kostku_role.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'kost_controller.dart';

/// Controller autentikasi global Kostku dengan penyimpanan token aman
/// menggunakan [FlutterSecureStorage] dan dukungan akun lokal di SQLite
/// agar semua email (seperti Gmail) dapat mendaftar dan login.
class AuthController extends GetxController {
  static const String tokenKey = 'kostku_auth_token';
  static const String nameKey = 'kostku_user_name';
  static const String emailKey = 'kostku_user_email';
  static const String phoneKey = 'kostku_user_phone';
  static const String roleKey = 'kostku_user_role';
  static const String propertyKey = 'kostku_property_name';

  final FlutterSecureStorage _storage;
  final AuthService _authService;
  final KostDatabaseHelper? _customDbHelper;
  final FirestoreService? _customFirestore;

  AuthController({
    FlutterSecureStorage? storage,
    AuthService? authService,
    KostDatabaseHelper? databaseHelper,
    FirestoreService? firestoreService,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _authService = authService ?? AuthService(),
        _customDbHelper = databaseHelper,
        _customFirestore = firestoreService;

  FirestoreService? _resolveFirestore() {
    if (_customFirestore != null) return _customFirestore;
    if (Get.testMode) return null;
    return FirestoreService.shared;
  }

  KostDatabaseHelper? _resolveOrCreateDbHelper() {
    if (_customDbHelper != null) return _customDbHelper;
    if (Get.isRegistered<KostController>()) {
      return Get.find<KostController>().databaseHelper;
    }
    if (Get.testMode) return null;
    return KostDatabaseHelper.shared;
  }

  final token = RxnString();
  final userName = RxnString();
  final userEmail = RxnString();
  final userPhone = RxnString();
  final userRole = KostkuRole.user.obs;
  final propertyName = RxnString();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  bool get isAuthenticated => token.value != null && token.value!.isNotEmpty;

  /// Membaca token dan informasi profil dari [FlutterSecureStorage].
  Future<bool> checkAuthStatus() async {
    try {
      final storedToken = await _storage.read(key: tokenKey);
      final storedName = await _storage.read(key: nameKey);
      final storedEmail = await _storage.read(key: emailKey);
      final storedPhone = await _storage.read(key: phoneKey);
      final storedRole = await _storage.read(key: roleKey);
      final storedProperty = await _storage.read(key: propertyKey);

      token.value = (storedToken != null && storedToken.isNotEmpty)
          ? storedToken
          : null;
      userName.value = storedName;
      userEmail.value = storedEmail;
      userPhone.value = storedPhone;
      userRole.value = KostkuRole.fromStorage(storedRole);
      propertyName.value = storedProperty;
    } catch (_) {
      token.value = null;
    }
    return isAuthenticated;
  }

  /// Menghapus pesan error aktif sebelum aksi baru dijalankan.
  void clearError() {
    errorMessage.value = null;
  }

  /// Login pengguna melalui akun lokal SQLite (jika terdaftar) atau [AuthService],
  /// lalu menyimpan token di [FlutterSecureStorage].
  ///
  /// Akun test ReqRes: `eve.holt@reqres.in` / `cityslicka`.
  Future<bool> login({
    required String email,
    required String password,
    KostkuRole role = KostkuRole.user,
  }) async {
    clearError();
    isLoading.value = true;
    try {
      final normalizedEmail = email.trim();

      // 1. Cek akun lokal yang terdaftar di SQLite (mendukung semua email, mis. Gmail).
      final db = _resolveOrCreateDbHelper();
      if (db != null) {
        try {
          final existingLocal = await db.findUserByEmail(normalizedEmail);
          if (existingLocal != null) {
            final verified = await db.authenticateLocalUser(
              email: normalizedEmail,
              password: password,
            );
            if (verified == null) {
              errorMessage.value =
                  'Email atau kata sandi tidak sesuai. Silakan periksa kembali data masukmu.';
              return false;
            }

            final storedRole = KostkuRole.fromStorage(
              verified['role']?.toString(),
            );
            await _persistSession(
              newToken:
                  'kostku_local_${DateTime.now().millisecondsSinceEpoch}',
              name: verified['name']?.toString(),
              phone: verified['phone']?.toString(),
              email: normalizedEmail,
              role: storedRole,
              property: verified['property_name']?.toString(),
            );
            return true;
          }
        } catch (_) {
          // Jika SQLite belum siap, lanjut ke AuthService.
        }
      }

      // 2. Cek akun yang tersimpan di Cloud Firestore (lintas perangkat/browser).
      final fs = _resolveFirestore();
      if (fs != null && fs.isAvailable) {
        final cloudUser = await fs.findUserByEmail(normalizedEmail);
        if (cloudUser != null) {
          final storedHash = (cloudUser['password_hash'] ?? '').toString();
          if (storedHash != KostDatabaseHelper.hashPassword(password)) {
            errorMessage.value =
                'Email atau kata sandi tidak sesuai. Silakan periksa kembali data masukmu.';
            return false;
          }

          final storedRole = KostkuRole.fromStorage(
            cloudUser['role']?.toString(),
          );
          await _persistSession(
            newToken: 'kostku_cloud_${DateTime.now().millisecondsSinceEpoch}',
            name: cloudUser['name']?.toString(),
            phone: cloudUser['phone']?.toString(),
            email: normalizedEmail,
            role: storedRole,
            property: cloudUser['property_name']?.toString(),
          );
          return true;
        }
      }

      // 3. Fallback ke AuthService (ReqRes API).
      final result = await _authService.login(
        email: normalizedEmail,
        password: password,
      );

      if (result.success && result.token != null) {
        await _persistSession(
          newToken: result.token!,
          email: normalizedEmail,
          role: role,
        );
        return true;
      }

      errorMessage.value =
          result.message ?? 'Login gagal. Periksa kembali kredensial Anda.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Mendaftarkan akun baru dengan email apa saja.
  ///
  /// Mencoba [AuthService.register] terlebih dahulu; jika ReqRes menolak karena
  /// pembatasan email demo (`Only defined users succeed registration`), akun tetap
  /// didaftarkan secara lokal ke SQLite tabel `users` dan token disimpan aman di
  /// [FlutterSecureStorage].
  Future<bool> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    KostkuRole role = KostkuRole.user,
    String? property,
  }) async {
    clearError();
    isLoading.value = true;
    try {
      final normalizedEmail = email.trim();

      // Cek apakah email sudah pernah didaftarkan di SQLite lokal.
      final db = _resolveOrCreateDbHelper();
      if (db != null) {
        try {
          final existing = await db.findUserByEmail(normalizedEmail);
          if (existing != null) {
            errorMessage.value =
                'Email sudah terdaftar. Silakan masuk dengan akun tersebut.';
            return false;
          }
        } catch (_) {}
      }

      final result = await _authService.register(
        name: name,
        phone: phone,
        email: normalizedEmail,
        password: password,
      );

      if (result.success && result.token != null) {
        if (db != null) {
          try {
            await db.registerLocalUser(
              name: name,
              phone: phone,
              email: normalizedEmail,
              password: password,
              role: role.storageValue,
              propertyName: property,
            );
          } catch (_) {}
        }

        await _resolveFirestore()?.upsertUser(
          name: name,
          phone: phone,
          email: normalizedEmail,
          passwordHash: KostDatabaseHelper.hashPassword(password),
          role: role.storageValue,
          propertyName: property,
        );

        await _persistSession(
          newToken: result.token!,
          name: name.trim(),
          phone: phone.trim(),
          email: normalizedEmail,
          role: role,
          property: property?.trim(),
        );
        return true;
      }

      if (result.isDemoEmailRestriction && db != null) {
        try {
          await db.registerLocalUser(
            name: name,
            phone: phone,
            email: normalizedEmail,
            password: password,
            role: role.storageValue,
            propertyName: property,
          );
          await _resolveFirestore()?.upsertUser(
            name: name,
            phone: phone,
            email: normalizedEmail,
            passwordHash: KostDatabaseHelper.hashPassword(password),
            role: role.storageValue,
            propertyName: property,
          );
          await _persistSession(
            newToken: 'kostku_local_${DateTime.now().millisecondsSinceEpoch}',
            name: name.trim(),
            phone: phone.trim(),
            email: normalizedEmail,
            role: role,
            property: property?.trim(),
          );
          return true;
        } catch (_) {
          errorMessage.value =
              'Gagal menyimpan akun ke database lokal. Silakan coba lagi.';
          return false;
        }
      }

      errorMessage.value =
          result.message ?? 'Pendaftaran gagal. Silakan coba lagi.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Menghapus token & data sesi dari [FlutterSecureStorage] lalu mengarahkan ke Login.
  Future<void> logout() async {
    isLoading.value = true;
    try {
      await Future.wait([
        _storage.delete(key: tokenKey),
        _storage.delete(key: nameKey),
        _storage.delete(key: emailKey),
        _storage.delete(key: phoneKey),
        _storage.delete(key: roleKey),
        _storage.delete(key: propertyKey),
      ]);
    } catch (_) {
      // Tetap bersihkan state lokal meskipun storage gagal diakses.
    } finally {
      token.value = null;
      userName.value = null;
      userEmail.value = null;
      userPhone.value = null;
      userRole.value = KostkuRole.user;
      propertyName.value = null;
      errorMessage.value = null;
      isLoading.value = false;
    }

    if (Get.key.currentState != null) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<void> _persistSession({
    required String newToken,
    String? name,
    String? phone,
    String? email,
    KostkuRole? role,
    String? property,
  }) async {
    await _storage.write(key: tokenKey, value: newToken);
    if (name != null && name.isNotEmpty) {
      await _storage.write(key: nameKey, value: name);
      userName.value = name;
    }
    if (phone != null && phone.isNotEmpty) {
      await _storage.write(key: phoneKey, value: phone);
      userPhone.value = phone;
    }
    if (email != null && email.isNotEmpty) {
      await _storage.write(key: emailKey, value: email);
      userEmail.value = email;
    }
    if (role != null) {
      await _storage.write(key: roleKey, value: role.storageValue);
      userRole.value = role;
    }
    if (property != null && property.isNotEmpty) {
      await _storage.write(key: propertyKey, value: property);
      propertyName.value = property;
    }
    token.value = newToken;
  }
}
