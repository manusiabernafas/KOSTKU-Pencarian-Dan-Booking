import 'package:flutter/material.dart';

/// Peran pengguna dalam aplikasi KostKu.
enum KostkuRole {
  user,
  admin;

  String get storageValue => name;

  String get label => switch (this) {
        KostkuRole.user => 'Pencari Kost (User)',
        KostkuRole.admin => 'Pemilik Kost (Admin)',
      };

  String get shortLabel => switch (this) {
        KostkuRole.user => 'Pencari Kost',
        KostkuRole.admin => 'Pemilik',
      };

  Color get badgeBackground => switch (this) {
        KostkuRole.user => const Color(0xFFE5F3EA),
        KostkuRole.admin => const Color(0xFFF9EAE4),
      };

  Color get badgeForeground => switch (this) {
        KostkuRole.user => const Color(0xFF237A4B),
        KostkuRole.admin => const Color(0xFFA04B2D),
      };

  IconData get badgeIcon => switch (this) {
        KostkuRole.user => Icons.person_outline_rounded,
        KostkuRole.admin => Icons.apartment_rounded,
      };

  static KostkuRole fromStorage(String? value) {
    if (value == KostkuRole.admin.storageValue) {
      return KostkuRole.admin;
    }
    return KostkuRole.user;
  }
}
