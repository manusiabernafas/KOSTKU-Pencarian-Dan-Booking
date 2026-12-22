import 'dart:convert';
import 'dart:math' as math;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/kost_model.dart';

enum LocationFetchStatus {
  idle,
  loading,
  granted,
  serviceDisabled,
  denied,
  deniedForever,
  error,
}

class LocationResult {
  final LocationFetchStatus status;
  final double latitude;
  final double longitude;
  final String shortLabel;
  final String fullAddress;
  final String? message;
  final bool isFromGps;

  const LocationResult({
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.shortLabel,
    required this.fullAddress,
    this.message,
    this.isFromGps = false,
  });

  factory LocationResult.surabayaDefault({
    LocationFetchStatus status = LocationFetchStatus.idle,
    String? message,
  }) {
    return LocationResult(
      status: status,
      latitude: kSurabayaDefaultLat,
      longitude: kSurabayaDefaultLng,
      shortLabel: 'Gubeng & Surabaya',
      fullAddress: 'Kec. Gubeng, Kota Surabaya, Jawa Timur',
      message: message,
      isFromGps: false,
    );
  }
}

/// Service lokasi GPS dengan permission handling lengkap dan reverse geocoding.
class LocationService {
  /// Mengecek layanan GPS, meminta izin secara aman, lalu mengubah koordinat
  /// menjadi alamat yang dapat dibaca (reverse geocoding).
  Future<LocationResult> getCurrentLocationWithAddress() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationResult.surabayaDefault(
          status: LocationFetchStatus.serviceDisabled,
          message:
              'Layanan GPS tidak aktif. Aktifkan lokasi di perangkat untuk hasil terdekat.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return LocationResult.surabayaDefault(
            status: LocationFetchStatus.denied,
            message:
                'Izin lokasi ditolak. Menampilkan rekomendasi area default Surabaya.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return LocationResult.surabayaDefault(
          status: LocationFetchStatus.deniedForever,
          message:
              'Izin lokasi ditolak permanen. Buka Pengaturan aplikasi untuk mengizinkan GPS.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final addressInfo = await reverseGeocode(
        position.latitude,
        position.longitude,
      );

      return LocationResult(
        status: LocationFetchStatus.granted,
        latitude: position.latitude,
        longitude: position.longitude,
        shortLabel: addressInfo.$1,
        fullAddress: addressInfo.$2,
        isFromGps: true,
      );
    } catch (e) {
      return LocationResult.surabayaDefault(
        status: LocationFetchStatus.error,
        message:
            'Tidak dapat membaca lokasi GPS saat ini. Menampilkan area default Surabaya.',
      );
    }
  }

  /// Mengubah koordinat (latitude, longitude) menjadi alamat yang mudah dibaca.
  /// Mengembalikan record `(shortLabel, fullAddress)`.
  Future<(String, String)> reverseGeocode(double lat, double lng) async {
    try {
      final geocoding = Geocoding();
      final placemarks = await geocoding
          .placemarkFromCoordinates(lat, lng)
          .timeout(const Duration(seconds: 8));
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[
          if ((p.street ?? '').trim().isNotEmpty) p.street!.trim(),
          if ((p.subLocality ?? '').trim().isNotEmpty) p.subLocality!.trim(),
          if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
          if ((p.subAdministrativeArea ?? '').trim().isNotEmpty)
            p.subAdministrativeArea!.trim(),
          if ((p.administrativeArea ?? '').trim().isNotEmpty)
            p.administrativeArea!.trim(),
        ];

        final shortParts = <String>[
          if ((p.subLocality ?? '').trim().isNotEmpty)
            p.subLocality!.trim()
          else if ((p.street ?? '').trim().isNotEmpty)
            p.street!.trim(),
          if ((p.subAdministrativeArea ?? '').trim().isNotEmpty)
            p.subAdministrativeArea!.trim()
          else if ((p.locality ?? '').trim().isNotEmpty)
            p.locality!.trim(),
        ];

        final shortLabel = shortParts.isNotEmpty
            ? shortParts.join(', ')
            : _nearestSurabayaFallback(lat, lng).$1;
        final fullAddress = parts.isNotEmpty
            ? parts.toSet().join(', ')
            : _nearestSurabayaFallback(lat, lng).$2;
        return (shortLabel, fullAddress);
      }
    } catch (_) {
      // Fallback ke Nominatim OpenStreetMap (khususnya untuk Flutter Web).
    }

    final nominatim = await _nominatimReverseGeocode(lat, lng);
    if (nominatim != null) {
      return nominatim;
    }

    return _nearestSurabayaFallback(lat, lng);
  }

  Future<(String, String)?> _nominatimReverseGeocode(
    double lat,
    double lng,
  ) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lng&accept-language=id',
      );
      final response = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) return null;
      final address = data['address'];
      if (address is Map<String, dynamic>) {
        final sub = (address['suburb'] ??
                address['village'] ??
                address['town'] ??
                address['city_district'] ??
                '')
            .toString()
            .trim();
        final city = (address['city'] ??
                address['county'] ??
                address['state_district'] ??
                address['state'] ??
                '')
            .toString()
            .trim();
        final shortParts = <String>[
          if (sub.isNotEmpty) sub,
          if (city.isNotEmpty && city != sub) city,
        ];
        final displayName = (data['display_name'] ?? '').toString().trim();
        if (shortParts.isNotEmpty || displayName.isNotEmpty) {
          return (
            shortParts.isNotEmpty ? shortParts.join(', ') : displayName,
            displayName.isNotEmpty ? displayName : shortParts.join(', '),
          );
        }
      }
    } catch (_) {
      // Abaikan bila offline atau timeout.
    }
    return null;
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  /// Menghitung jarak dalam kilometer antara dua koordinat.
  double distanceKm(double startLat, double startLng, double endLat, double endLng) {
    try {
      return Geolocator.distanceBetween(startLat, startLng, endLat, endLng) /
          1000.0;
    } catch (_) {
      return _haversineKm(startLat, startLng, endLat, endLng);
    }
  }

  (String, String) _nearestSurabayaFallback(double lat, double lng) {
    // Jika masih di sekitar Surabaya, tampilkan area terdekat.
    final distToSby = _haversineKm(
      lat,
      lng,
      kSurabayaDefaultLat,
      kSurabayaDefaultLng,
    );
    if (distToSby <= 35) {
      KostModel nearest = kSurabayaKostList.first;
      var best = double.infinity;
      for (final kost in kSurabayaKostList) {
        final d = _haversineKm(lat, lng, kost.latitude, kost.longitude);
        if (d < best) {
          best = d;
          nearest = kost;
        }
      }
      return (
        '${nearest.area}, Surabaya',
        '${nearest.area}, ${nearest.cityRegion}, Kota Surabaya (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})',
      );
    }
    return (
      '${lat.toStringAsFixed(3)}, ${lng.toStringAsFixed(3)}',
      'Koordinat GPS (${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)})',
    );
  }

  double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLng = _degToRad(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _degToRad(double deg) => deg * (math.pi / 180.0);
}
