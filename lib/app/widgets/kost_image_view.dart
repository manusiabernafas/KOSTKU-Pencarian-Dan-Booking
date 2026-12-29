import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/kostku_theme.dart';

/// Widget gambar serbaguna untuk KostKu yang mendukung:
/// - Asset bawaan (`assets/images/...`)
/// - Data URI Base64 hasil kamera / galeri (`data:image/...;base64,...`)
/// - URL jaringan (`http://` / `https://`)
class KostImageView extends StatelessWidget {
  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;

  const KostImageView({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  static bool isCustomImage(String source) {
    final trimmed = source.trim();
    return trimmed.startsWith('data:image/') ||
        trimmed.startsWith('http://') ||
        trimmed.startsWith('https://');
  }

  static Uint8List? decodeDataUri(String source) {
    final commaIndex = source.indexOf(',');
    if (commaIndex == -1 || commaIndex + 1 >= source.length) {
      return null;
    }
    try {
      return base64Decode(source.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = source.trim();

    if (trimmed.startsWith('data:image/')) {
      final bytes = decodeDataUri(trimmed);
      if (bytes != null && bytes.isNotEmpty) {
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => _fallback(context),
        );
      }
      return _fallback(context);
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(context),
      );
    }

    if (trimmed.isEmpty) {
      return _fallback(context);
    }

    return Image.asset(
      trimmed,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _fallback(context),
    );
  }

  Widget _fallback(BuildContext context) {
    final c = context.kostkuColors;
    return Container(
      width: width,
      height: height,
      color: c.inputFill,
      child: Center(
        child: Icon(
          Icons.home_rounded,
          size: 32,
          color: c.accent,
        ),
      ),
    );
  }
}
