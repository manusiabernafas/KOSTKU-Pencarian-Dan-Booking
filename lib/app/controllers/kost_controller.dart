import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/kost_database_helper.dart';
import '../models/kost_model.dart';
import '../services/firestore_service.dart';
import '../services/location_service.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_auth_widgets.dart';

export '../data/kost_database_helper.dart'
    show KostBookingRecord, KostDatabaseHelper;

class KostController extends GetxController {
  static const double minAllowedPrice = 500000;
  static const double maxAllowedPrice = 3000000;

  final LocationService locationService;
  final KostDatabaseHelper? databaseHelper;
  final FirestoreService? firestoreService;
  final bool autoFetchLocation;
  final bool enableLocalStorage;

  KostController({
    LocationService? locationService,
    KostDatabaseHelper? databaseHelper,
    FirestoreService? firestoreService,
    this.autoFetchLocation = true,
    this.enableLocalStorage = true,
  })  : locationService = locationService ?? LocationService(),
        databaseHelper = databaseHelper ??
            (enableLocalStorage ? KostDatabaseHelper.shared : null),
        firestoreService = firestoreService ??
            (enableLocalStorage ? FirestoreService.shared : null);

  final searchController = TextEditingController();
  final searchQuery = ''.obs;
  final selectedType = KostType.semua.obs;
  final selectedAreas = <String>{}.obs;
  final minPrice = minAllowedPrice.obs;
  final maxPrice = maxAllowedPrice.obs;
  final selectedFacilities = <String>{}.obs;

  final allKosts = <KostModel>[...kSurabayaKostList].obs;
  final favoriteIds = <String>{}.obs;
  final bookings = <KostBookingRecord>[].obs;
  final isDbReady = false.obs;
  final currentTab = 0.obs;
  final selectedMapKostId = kSurabayaKostList.first.id.obs;

  final locationStatus = LocationFetchStatus.idle.obs;
  final currentLat = kSurabayaDefaultLat.obs;
  final currentLng = kSurabayaDefaultLng.obs;
  final locationShortLabel = 'Gubeng & Surabaya'.obs;
  final locationFullAddress = 'Kec. Gubeng, Kota Surabaya, Jawa Timur'.obs;
  final locationMessage = RxnString();
  final isFromGps = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadAllFromDatabase();
    if (autoFetchLocation) {
      detectLocation();
    }
  }

  /// Memuat data kost, favorit, dan booking secara permanen dari SQLite.
  Future<void> loadAllFromDatabase() async {
    final db = databaseHelper;
    if (db == null) {
      isDbReady.value = true;
      return;
    }

    try {
      await db.seedDefaultKostsIfEmpty();
      final loadedKosts = await db.getAllKosts();
      final loadedFavorites = await db.getFavoriteIds();
      final loadedBookings = await db.getBookings();

      if (loadedKosts.isNotEmpty) {
        allKosts.assignAll(loadedKosts);
        if (!loadedKosts.any((k) => k.id == selectedMapKostId.value)) {
          selectedMapKostId.value = loadedKosts.first.id;
        }
      }
      favoriteIds.assignAll(loadedFavorites);
      bookings.assignAll(loadedBookings);
      isDbReady.value = true;
    } catch (_) {
      // Tetap gunakan daftar in-memory bila SQLite gagal dibuka.
      isDbReady.value = true;
    }

    // Sinkronisasi latar belakang dengan Cloud Firestore (non-blocking).
    _syncFromFirestore();
  }

  Future<void> _syncFromFirestore() async {
    final fs = firestoreService;
    if (fs == null || !fs.isAvailable) return;
    try {
      await fs.seedDefaultKostsIfEmpty(allKosts.toList());
      final cloudKosts = await fs.fetchKosts();
      if (cloudKosts != null && cloudKosts.isNotEmpty) {
        allKosts.assignAll(cloudKosts);
        if (!cloudKosts.any((k) => k.id == selectedMapKostId.value)) {
          selectedMapKostId.value = cloudKosts.first.id;
        }
        final db = databaseHelper;
        if (db != null) {
          for (final kost in cloudKosts) {
            await db.insertKost(kost);
          }
        }
      }

      final cloudFavs = await fs.fetchFavoriteIds();
      if (cloudFavs != null && cloudFavs.isNotEmpty) {
        favoriteIds.assignAll(cloudFavs);
      }

      final cloudBookings = await fs.fetchBookings();
      if (cloudBookings != null && cloudBookings.isNotEmpty) {
        bookings.assignAll(cloudBookings);
      }
    } catch (_) {
      // Aman diabaikan jika offline atau Firestore API belum diaktifkan.
    }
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
    final filtered = allKosts.where((kost) {
      if (selectedType.value != KostType.semua &&
          kost.type != selectedType.value) {
        return false;
      }
      if (selectedAreas.isNotEmpty && !selectedAreas.contains(kost.area)) {
        return false;
      }
      if (kost.pricePerMonth < minPrice.value ||
          (maxPrice.value < maxAllowedPrice &&
              kost.pricePerMonth > maxPrice.value)) {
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

  List<KostModel> get favoriteKosts =>
      allKosts.where((kost) => favoriteIds.contains(kost.id)).toList();

  KostModel get selectedMapKost {
    final list = filteredKosts.isNotEmpty ? filteredKosts : allKosts;
    if (list.isEmpty) return kSurabayaKostList.first;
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

  // ---------------------------------------------------------------------------
  // CRUD Kost (SQLite `kost`)
  // ---------------------------------------------------------------------------

  Future<void> createKost(KostModel kost) async {
    allKosts.insert(0, kost);
    await databaseHelper?.insertKost(kost);
    final synced = await firestoreService?.upsertKost(kost) ?? false;
    showKostkuSuccessSnackbar(
      title: 'Kost Disimpan',
      message: synced
          ? '${kost.name} tersimpan di SQLite & Firebase.'
          : '${kost.name} berhasil ditambahkan ke database lokal.',
    );
  }

  Future<void> updateKost(KostModel kost) async {
    final index = allKosts.indexWhere((k) => k.id == kost.id);
    if (index >= 0) {
      allKosts[index] = kost;
      allKosts.refresh();
    }
    await databaseHelper?.updateKost(kost);
    final synced = await firestoreService?.upsertKost(kost) ?? false;
    showKostkuSuccessSnackbar(
      title: 'Kost Diperbarui',
      message: synced
          ? 'Perubahan ${kost.name} tersimpan di SQLite & Firebase.'
          : 'Perubahan ${kost.name} tersimpan di database lokal.',
    );
  }

  Future<void> deleteKost(String kostId) async {
    final target = allKosts.firstWhereOrNull((k) => k.id == kostId);
    allKosts.removeWhere((k) => k.id == kostId);
    favoriteIds.remove(kostId);
    if (selectedMapKostId.value == kostId && allKosts.isNotEmpty) {
      selectedMapKostId.value = allKosts.first.id;
    }
    await databaseHelper?.deleteKost(kostId);
    final synced = await firestoreService?.deleteKost(kostId) ?? false;
    showKostkuSuccessSnackbar(
      title: 'Kost Dihapus',
      message: target != null
          ? synced
              ? '${target.name} dihapus dari SQLite & Firebase.'
              : '${target.name} telah dihapus dari database lokal.'
          : 'Data kost telah dihapus.',
    );
  }

  // ---------------------------------------------------------------------------
  // CRUD Favorit (SQLite `favorites` + Firebase)
  // ---------------------------------------------------------------------------

  Future<void> toggleFavorite(String kostId) async {
    if (favoriteIds.contains(kostId)) {
      favoriteIds.remove(kostId);
      await databaseHelper?.removeFavorite(kostId);
      await firestoreService?.removeFavorite(kostId);
    } else {
      favoriteIds.add(kostId);
      await databaseHelper?.addFavorite(kostId);
      await firestoreService?.addFavorite(kostId);
    }
  }

  bool isFavorite(String kostId) => favoriteIds.contains(kostId);

  void selectMapKost(String kostId) {
    selectedMapKostId.value = kostId;
  }

  // ---------------------------------------------------------------------------
  // CRUD Booking (SQLite `bookings`)
  // ---------------------------------------------------------------------------

  Future<void> bookKost(
    KostModel kost, {
    String checkInDate = 'Segera',
    int durationMonths = 1,
    String notes = '',
  }) async {
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    final draft = KostBookingRecord(
      kostId: kost.id,
      kostName: kost.name,
      area: '${kost.area}, ${kost.cityRegion}',
      pricePerMonth: kost.pricePerMonth,
      imageAsset: kost.imageAsset,
      status: 'Menunggu Konfirmasi Admin',
      createdAt: dateStr,
      checkInDate: checkInDate.trim().isEmpty ? 'Segera' : checkInDate.trim(),
      durationMonths: durationMonths < 1 ? 1 : durationMonths,
      notes: notes.trim(),
    );

    final insertedId = await databaseHelper?.insertBooking(draft);
    final saved = draft.copyWith(id: insertedId);
    bookings.insert(0, saved);
    final synced = await firestoreService?.upsertBooking(saved) ?? false;
    showKostkuSuccessSnackbar(
      title: synced ? 'Booking Disimpan ke Firebase' : 'Booking Disimpan ke SQLite',
      message:
          '${kost.name} ($durationMonths bulan) menunggu konfirmasi pemilik kost.',
    );
  }

  Future<void> updateBooking(KostBookingRecord updated) async {
    final index = bookings.indexWhere(
      (b) => b.id != null && b.id == updated.id,
    );
    if (index >= 0) {
      bookings[index] = updated;
      bookings.refresh();
    } else {
      final fallbackIndex = bookings.indexWhere(
        (b) =>
            b.kostId == updated.kostId && b.createdAt == updated.createdAt,
      );
      if (fallbackIndex >= 0) {
        bookings[fallbackIndex] = updated;
        bookings.refresh();
      }
    }
    await databaseHelper?.updateBooking(updated);
    await firestoreService?.upsertBooking(updated);
    showKostkuSuccessSnackbar(
      title: 'Pesanan Diperbarui',
      message: 'Status pesanan ${updated.kostName}: ${updated.status}.',
    );
  }

  Future<void> deleteBooking(KostBookingRecord record) async {
    bookings.removeWhere(
      (b) => record.id != null ? b.id == record.id : b == record,
    );
    if (record.id != null) {
      await databaseHelper?.deleteBooking(record.id!);
    }
    await firestoreService?.deleteBooking(record);
    showKostkuSuccessSnackbar(
      title: 'Pesanan Dihapus',
      message: 'Riwayat booking ${record.kostName} telah dihapus.',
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
