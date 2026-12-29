import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

enum PickImageStatus {
  success,
  cancelled,
  permissionDenied,
  error,
}

class PickedImageResult {
  final PickImageStatus status;
  final String? dataUri;
  final String? fileName;
  final String? message;

  const PickedImageResult({
    required this.status,
    this.dataUri,
    this.fileName,
    this.message,
  });

  bool get isSuccess => status == PickImageStatus.success && dataUri != null;
}

/// Service pemilihan foto kost dari Kamera atau Galeri yang aman di
/// Android, iOS, Desktop, maupun Web.
///
/// Mengembalikan gambar dalam format Data URI Base64 terkompresi agar dapat
/// langsung disimpan di kolom SQLite `image_asset` tanpa migrasi skema.
class KostImagePickerService {
  final ImagePicker _picker;

  KostImagePickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  Future<PickedImageResult> pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (file == null) {
        return const PickedImageResult(status: PickImageStatus.cancelled);
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        return const PickedImageResult(
          status: PickImageStatus.error,
          message: 'File gambar kosong. Silakan coba foto lain.',
        );
      }

      final mime = _detectMimeType(file.name, file.mimeType);
      final encoded = base64Encode(bytes);
      return PickedImageResult(
        status: PickImageStatus.success,
        dataUri: 'data:$mime;base64,$encoded',
        fileName: file.name,
      );
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('access_denied') || code.contains('permission')) {
        final target =
            source == ImageSource.camera ? 'kamera' : 'galeri foto';
        return PickedImageResult(
          status: PickImageStatus.permissionDenied,
          message:
              'Izin akses $target ditolak. Aktifkan izin di pengaturan perangkat agar bisa mengganti foto kost.',
        );
      }
      final target = source == ImageSource.camera ? 'Kamera' : 'Galeri';
      return PickedImageResult(
        status: PickImageStatus.error,
        message: '$target tidak tersedia di perangkat ini (${e.code}).',
      );
    } catch (_) {
      final target = source == ImageSource.camera ? 'kamera' : 'galeri';
      return PickedImageResult(
        status: PickImageStatus.error,
        message: 'Gagal membuka $target. Coba pilih dari galeri atau gunakan foto bawaan.',
      );
    }
  }

  String _detectMimeType(String fileName, String? mimeType) {
    if (mimeType != null && mimeType.startsWith('image/')) {
      return mimeType;
    }
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
