import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Hasil pemanggilan API autentikasi Kostku.
class AuthResponse {
  final bool success;
  final String? token;
  final String? message;
  final bool isDemoEmailRestriction;

  const AuthResponse({
    required this.success,
    this.token,
    this.message,
    this.isDemoEmailRestriction = false,
  });
}

/// Layanan autentikasi HTTP untuk Kostku.
///
/// Sementara menggunakan ReqRes API (`https://reqres.in/api`) hingga backend
/// produksi Kostku tersedia.
///
/// Akun test ReqRes API:
/// - Email: `eve.holt@reqres.in`
/// - Password: `cityslicka`
class AuthService {
  static const String baseUrl = 'https://reqres.in/api';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  AuthService({http.Client? client}) : _client = client ?? http.Client();

  /// Melakukan login ke `POST /login`.
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return _postAuth(
      endpoint: '/login',
      body: {
        'email': email.trim(),
        'password': password,
      },
      defaultErrorMessage: 'Login gagal. Periksa email dan kata sandi Anda.',
    );
  }

  /// Melakukan registrasi akun baru ke `POST /register`.
  Future<AuthResponse> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    return _postAuth(
      endpoint: '/register',
      body: {
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'password': password,
      },
      defaultErrorMessage:
          'Pendaftaran gagal. Pastikan data yang dimasukkan valid.',
    );
  }

  Future<AuthResponse> _postAuth({
    required String endpoint,
    required Map<String, dynamic> body,
    required String defaultErrorMessage,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(_timeout);

      final Map<String, dynamic> data = _tryDecodeMap(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final token = data['token']?.toString();
        if (token != null && token.isNotEmpty) {
          return AuthResponse(success: true, token: token);
        }
        return const AuthResponse(
          success: false,
          message: 'Token autentikasi tidak ditemukan pada respons server.',
        );
      }

      final rawError = data['error']?.toString() ?? data['message']?.toString();
      final isDemoRestriction = (rawError ?? '')
          .toLowerCase()
          .contains('only defined users succeed registration');
      return AuthResponse(
        success: false,
        message: _mapServerError(rawError, response.statusCode, defaultErrorMessage),
        isDemoEmailRestriction: isDemoRestriction,
      );
    } on TimeoutException {
      return const AuthResponse(
        success: false,
        message: 'Koneksi ke server habis waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      return const AuthResponse(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    } catch (_) {
      return const AuthResponse(
        success: false,
        message: 'Terjadi kesalahan saat menghubungi server. Coba lagi nanti.',
      );
    }
  }

  Map<String, dynamic> _tryDecodeMap(String source) {
    if (source.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(source);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Abaikan jika respons bukan JSON valid.
    }
    return const {};
  }

  String _mapServerError(
    String? rawError,
    int statusCode,
    String fallback,
  ) {
    if (rawError == null || rawError.trim().isEmpty) {
      if (statusCode == 429) {
        return 'Terlalu banyak permintaan ke server. Tunggu sebentar lalu coba lagi.';
      }
      return '$fallback (Kode: $statusCode)';
    }

    final normalized = rawError.toLowerCase();
    if (normalized.contains('user not found')) {
      return "Akun tidak ditemukan. Silakan daftar lewat 'Daftar Sekarang' dengan email Anda, atau gunakan akun demo (eve.holt@reqres.in).";
    }
    if (normalized.contains('only defined users succeed registration')) {
      return 'Registrasi demo ReqRes hanya menerima email terdaftar (contoh: eve.holt@reqres.in).';
    }
    if (normalized.contains('missing password')) {
      return 'Kata sandi wajib diisi.';
    }
    if (normalized.contains('missing email')) {
      return 'Email wajib diisi.';
    }
    if (normalized.contains('api key') || normalized.contains('unauthorized')) {
      return 'Permintaan ditolak server autentikasi ($rawError).';
    }

    return rawError;
  }
}
