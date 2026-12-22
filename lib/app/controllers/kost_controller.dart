import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/kost_model.dart';
import '../services/location_service.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';

class KostBookingRecord {
  final String kostId;
  final String kostName;
  final String area;
  final int pricePerMonth;
  final String imageAsset;
  final String status;
  final String createdAt;

  const KostBookingRecord({
    required this.kostId,
    required this.kostName,
    required this.area,
    required this.pricePerMonth,
    required this.imageAsset,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'kostId': kostId,
        'kostName': kostName,
        'area': area,
        'pricePerMonth': pricePerMonth,
        'imageAsset': imageAsset,
        'status': status,
        'createdAt': createdAt,
      };

  factory KostBookingRecord.fromJson(Map<String, dynamic> json) {
    return KostBookingRecord(
      kostId: (json['kostId'] ?? '').toString(),
      kostName: (json['kostName'] ?? '').toString(),
      area: (json['area'] ?? '').toString(),
      pricePerMonth: (json['pricePerMonth'] is int)
          ? json['pricePerMonth'] as int
          : int.tryParse('${json['pricePerMonth']}') ?? 0,
      imageAsset: (json['imageAsset'] ?? 'assets/images/kost_room.jpg').toString(),
      status: (json['status'] ?? 'Menunggu Konfirmasi').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class KostController extends GetxController {
  static const double minAllowedPrice = 500000;
  static const double maxAllowedPrice = 3000000;
  static const String _favoritesKey = 'kostku_favorite_ids';
  static const String _bookingsKey = 'kostku_bookings';

  final LocationService locationService;
  final bool autoFetchLocation;
  final bool enableLocalStorage;

  KostController({
    LocationService? locationService,
    this.autoFetchLocation = true,
    this.enableLocalStorage = true,
  }) : locationService = locationService ?? LocationService();

  final searchController = TextEditingController();
  final searchQuery = ''.obs;
  final selectedType = KostType.semua.obs;
  final selectedAreas = <String>{}.obs;
  final minPrice = minAllowedPrice.obs;
  final maxPrice = maxAllowedPrice.obs;
  final selectedFacilities = <String>{}.obs;

  final favoriteIds = <String>{}.obs;
  final bookings = <KostBookingRecord>[].obs;
  final currentTab = 0.obs;
  final selectedMapKostId = kSurabayaKostList.first.id.obs;

  final locationStatus = LocationFetchStatus.idle.obs;
  final currentLat = kSurabayaDefaultLat.obs;
  final currentLng = kSurabayaDefaultLng.obs;
  final locationShortLabel = 'Gubeng & Surabaya'.obs;
  final locationFullAddress = 'Kec. Gubeng, Kota Surabaya, Jawa Timur'.obs;
  final locationMessage = RxnString();
  final isFromGps = false.obs;

  GetStorage? get _box {
    if (!enableLocalStorage) return null;
    try {
      return GetStorage();
    } catch (_) {
      return null;
    }
  }

  @override
  void onInit() {
    super.onInit();
    _loadLocalData();
    if (autoFetchLocation) {
      detectLocation();
    }
  }

  void _loadLocalData() {
    try {
      final box = _box;
      if (box == null) return;
      final storedFavs = box.read<List<dynamic>>(_favoritesKey);
      if (storedFavs != null) {
        favoriteIds.assignAll(storedFavs.map((e) => e.toString()));
      }
      final storedBookings = box.read<List<dynamic>>(_bookingsKey);
      if (storedBookings != null) {
        bookings.assignAll(
          storedBookings
              .whereType<Map>()
              .map((e) => KostBookingRecord.fromJson(Map<String, dynamic>.from(e))),
        );
      }
    } catch (_) {
      // Aman diabaikan jika GetStorage belum diinisialisasi saat test.
    }
  }

  void _saveFavorites() {
    try {
      _box?.write(_favoritesKey, favoriteIds.toList());
    } catch (_) {}
  }

  void _saveBookings() {
    try {
      _box?.write(
        _bookingsKey,
        bookings.map((e) => e.toJson()).toList(),
      );
    } catch (_) {}
  }

  /// Mendeteksi lokasi GPS perangkat, menangani status izin dengan aman,
  /// lalu mengubah koordinat menjadi alamat (reverse geocoding).
  Future<void> detectLocation({bool showFeedback = false}) async {
    locationStatus.value = LocationFetchStatus.loading;
    locationMessage.value = null;

    final result = await locationService.getCurrentLocationWithAddress();
    locationStatus.value = result.status;
    currentLat.value = result.latitude;
    currentLng.value = result.longitude;
    locationShortLabel.value = result.shortLabel;
    locationFullAddress.value = result.fullAddress;
    locationMessage.value = result.message;
    isFromGps.value = result.isFromGps;

    // Pilih kost terdekat secara otomatis di peta saat GPS berhasil didapat.
    if (result.isFromGps && filteredKosts.isNotEmpty) {
      selectedMapKostId.value = filteredKosts.first.id;
    }

    if (!showFeedback) return;

    if (result.status == LocationFetchStatus.granted) {
      showKostkuSuccessSnackbar(
        title: 'Lokasi GPS Ditemukan',
        message: result.fullAddress,
      );
    } else if (result.status == LocationFetchStatus.denied ||
        result.status == LocationFetchStatus.deniedForever ||
        result.status == LocationFetchStatus.serviceDisabled) {
      await _showLocationPermissionDialog(result);
    } else if (result.message != null) {
      showKostkuSuccessSnackbar(
        title: 'Info Lokasi',
        message: result.message!,
      );
    }
  }

  Future<void> _showLocationPermissionDialog(LocationResult result) async {
    if (Get.key.currentContext == null) return;

    final isForever = result.status == LocationFetchStatus.deniedForever;
    final isServiceOff = result.status == LocationFetchStatus.serviceDisabled;

    await Get.dialog<void>(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: KostkuColors.ivoryCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: KostkuColors.cardBorder, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: KostkuColors.errorBackground,
                  ),
                  child: Icon(
                    isServiceOff
                        ? Icons.location_off_rounded
                        : Icons.gps_off_rounded,
                    color: KostkuColors.errorText,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isServiceOff
                      ? 'GPS Tidak Aktif'
                      : isForever
                          ? 'Izin Lokasi Ditolak Permanen'
                          : 'Izin Lokasi Ditolak',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: KostkuColors.espressoBrown,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  result.message ??
                      'Aktifkan izin lokasi untuk melihat kost terdekat dari posisimu di Surabaya.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: KostkuColors.secondaryText,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (Get.isDialogOpen ?? false) Get.back<void>();
                      if (isServiceOff) {
                        await locationService.openLocationSettings();
                      } else if (isForever) {
                        await locationService.openAppSettings();
                      } else {
                        await detectLocation(showFeedback: false);
                      }
                    },
                    child: Text(
                      isServiceOff
                          ? 'Aktifkan GPS'
                          : isForever
                              ? 'Buka Pengaturan'
                              : 'Coba Minta Izin Lagi',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    if (Get.isDialogOpen ?? false) Get.back<void>();
                  },
                  child: const Text(
                    'Lanjut dengan Area Default Surabaya',
                    style: TextStyle(
                      color: KostkuColors.caramelAccent,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<KostModel> get filteredKosts {
    final query = searchQuery.value.trim().toLowerCase();
    final filtered = kSurabayaKostList.where((kost) {
      if (selectedType.value != KostType.semua &&
          kost.type != selectedType.value) {
        return false;
      }
      if (selectedAreas.isNotEmpty && !selectedAreas.contains(kost.area)) {
        return false;
      }
      if (kost.pricePerMonth < minPrice.value ||
          kost.pricePerMonth > maxPrice.value) {
        return false;
      }
      if (selectedFacilities.isNotEmpty &&
          !selectedFacilities.every((f) => kost.facilities.contains(f))) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${kost.name} ${kost.area} ${kost.cityRegion} ${kost.address} ${kost.landmarkNote}'
                .toLowerCase();
        if (!haystack.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();

    filtered.sort(
      (a, b) => distanceKmFor(a).compareTo(distanceKmFor(b)),
    );
    return filtered;
  }

  List<KostModel> get favoriteKosts => kSurabayaKostList
      .where((kost) => favoriteIds.contains(kost.id))
      .toList();

  KostModel get selectedMapKost {
    final list = filteredKosts.isNotEmpty ? filteredKosts : kSurabayaKostList;
    return list.firstWhere(
      (k) => k.id == selectedMapKostId.value,
      orElse: () => list.first,
    );
  }

  int get activeFilterCount {
    var count = 0;
    if (selectedType.value != KostType.semua) count++;
    count += selectedAreas.length;
    if (minPrice.value > minAllowedPrice || maxPrice.value < maxAllowedPrice) {
      count++;
    }
    count += selectedFacilities.length;
    return count;
  }

  double distanceKmFor(KostModel kost) {
    return locationService.distanceKm(
      currentLat.value,
      currentLng.value,
      kost.latitude,
      kost.longitude,
    );
  }

  String formattedDistanceFor(KostModel kost) {
    final km = distanceKmFor(kost);
    if (km < 1) {
      return '${(km * 1000).round()} m';
    }
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  }

  String get locationSubtitle {
    switch (locationStatus.value) {
      case LocationFetchStatus.loading:
        return 'Mendeteksi lokasi GPS...';
      case LocationFetchStatus.denied:
        return 'Izin lokasi ditolak • Ketuk untuk atur';
      case LocationFetchStatus.deniedForever:
        return 'Izin ditolak permanen • Buka pengaturan';
      case LocationFetchStatus.serviceDisabled:
        return 'GPS nonaktif • Menampilkan default Surabaya';
      case LocationFetchStatus.granted:
      case LocationFetchStatus.idle:
      case LocationFetchStatus.error:
        return '${filteredKosts.length} kost tersedia di dekatmu';
    }
  }

  void updateSearchQuery(String value) {
    searchQuery.value = value;
  }

  void setType(KostType type) {
    selectedType.value = type;
  }

  void toggleArea(String area) {
    if (selectedAreas.contains(area)) {
      selectedAreas.remove(area);
    } else {
      selectedAreas.add(area);
    }
  }

  void toggleFacility(String facility) {
    if (selectedFacilities.contains(facility)) {
      selectedFacilities.remove(facility);
    } else {
      selectedFacilities.add(facility);
    }
  }

  void setPriceRange(double min, double max) {
    minPrice.value = min;
    maxPrice.value = max;
  }

  void resetFilters() {
    selectedType.value = KostType.semua;
    selectedAreas.clear();
    minPrice.value = minAllowedPrice;
    maxPrice.value = maxAllowedPrice;
    selectedFacilities.clear();
    searchQuery.value = '';
    searchController.clear();
  }

  void toggleFavorite(String kostId) {
    if (favoriteIds.contains(kostId)) {
      favoriteIds.remove(kostId);
    } else {
      favoriteIds.add(kostId);
    }
    _saveFavorites();
  }

  bool isFavorite(String kostId) => favoriteIds.contains(kostId);

  void selectMapKost(String kostId) {
    selectedMapKostId.value = kostId;
  }

  void bookKost(KostModel kost) {
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    bookings.insert(
      0,
      KostBookingRecord(
        kostId: kost.id,
        kostName: kost.name,
        area: '${kost.area}, ${kost.cityRegion}',
        pricePerMonth: kost.pricePerMonth,
        imageAsset: kost.imageAsset,
        status: 'Menunggu Konfirmasi Admin',
        createdAt: dateStr,
      ),
    );
    _saveBookings();
    showKostkuSuccessSnackbar(
      title: 'Booking Berhasil Diajukan',
      message: '${kost.name} menunggu konfirmasi pemilik kost.',
    );
  }

  static String formatRupiah(num value) {
    final s = value.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buffer.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  static String formatShortPrice(num value) {
    if (value >= 1000000) {
      final jt = value / 1000000;
      final formatted = jt % 1 == 0
          ? jt.toInt().toString()
          : jt.toStringAsFixed(1).replaceAll('.', ',');
      return 'Rp $formatted jt';
    }
    return 'Rp ${(value / 1000).round()} rb';
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
