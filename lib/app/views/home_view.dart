import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/kost_controller.dart';
import '../controllers/settings_controller.dart';
import '../models/kost_model.dart';
import '../models/kostku_role.dart';
import '../routes/app_routes.dart';
import '../services/location_service.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kost_card.dart';
import '../widgets/kost_crud_sheets.dart';
import '../widgets/kost_image_view.dart';
import 'kost_filter_sheet.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    final authController = Get.find<AuthController>();
    final kostController = Get.isRegistered<KostController>()
        ? Get.find<KostController>()
        : Get.put(KostController(), permanent: true);

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Obx(() {
              switch (kostController.currentTab.value) {
                case 1:
                  return _FavoriteTab(controller: kostController);
                case 2:
                  return _BookingTab(controller: kostController);
                case 3:
                  return _ProfileTab(
                    authController: authController,
                    kostController: kostController,
                  );
                default:
                  return _ExploreTab(
                    authController: authController,
                    kostController: kostController,
                  );
              }
            }),
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(
              top: BorderSide(color: c.border),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: kostController.currentTab.value,
            onTap: (index) => kostController.currentTab.value = index,
            type: BottomNavigationBarType.fixed,
            backgroundColor: c.surface,
            elevation: 0,
            selectedItemColor: c.primaryText,
            unselectedItemColor: c.secondaryText.withValues(alpha: 0.72),
            selectedLabelStyle: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'Beranda',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_border_rounded),
                activeIcon: Icon(Icons.favorite_rounded),
                label: 'Favorit',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                activeIcon: Icon(Icons.receipt_long_rounded),
                label: 'Pesanan',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExploreTab extends StatelessWidget {
  final AuthController authController;
  final KostController kostController;

  const _ExploreTab({
    required this.authController,
    required this.kostController,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    return RefreshIndicator(
      color: c.accent,
      backgroundColor: c.surface,
      onRefresh: () => kostController.detectLocation(showFeedback: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        children: [
          // Top greeting header
          Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: c.inputFill,
                backgroundImage: const AssetImage('assets/images/logo.jpeg'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() {
                  final displayUser = authController.userName.value ??
                      authController.userEmail.value ??
                      'Penghuni Kostku';
                  final role = authController.userRole.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat Datang',
                        style: TextStyle(
                          color: c.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              displayUser,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.primaryText,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: role.badgeBackground,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              role.label,
                              style: TextStyle(
                                color: role.badgeForeground,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }),
              ),
              Material(
                color: c.surface,
                shape: CircleBorder(
                  side: BorderSide(color: c.border),
                ),
                child: IconButton(
                  tooltip: 'Popup & Notifikasi',
                  onPressed: () => Get.toNamed(AppRoutes.notifications),
                  icon: Icon(
                    Icons.notifications_none_rounded,
                    color: c.primaryText,
                    size: 21,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Temukan Kost Impianmu',
            style: TextStyle(
              color: c.primaryText,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),

          // Search + Filter button
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: c.border),
                  ),
                  child: TextField(
                    controller: kostController.searchController,
                    onChanged: kostController.updateSearchQuery,
                    style: TextStyle(
                      color: c.primaryText,
                      fontSize: 13,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari nama kost atau lokasi...',
                      hintStyle: TextStyle(
                        color: c.secondaryText,
                        fontSize: 12.5,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: c.secondaryText,
                        size: 18,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Obx(() {
                final count = kostController.activeFilterCount;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Material(
                      color: c.buttonBackground,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => showKostFilterSheet(context, kostController),
                        child: SizedBox(
                          width: 42,
                          height: 42,
                          child: Icon(
                            Icons.tune_rounded,
                            color: c.buttonForeground,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                    if (count > 0)
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          width: 18,
                          height: 18,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.accent,
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              color: context.isDarkMode
                                  ? KostkuColors.espressoBrown
                                  : Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
          const SizedBox(height: 10),

          // Category chips
          SizedBox(
            height: 32,
            child: Obx(() {
              final selectedType = kostController.selectedType.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: KostType.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final type = KostType.values[index];
                  final selected = selectedType == type;
                  return Material(
                    color: selected
                        ? (context.isDarkMode
                            ? c.accent
                            : KostkuColors.espressoBrown.withValues(alpha: 0.78))
                        : c.surface,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => kostController.setType(type),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? Colors.transparent : c.border,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            type.label,
                            style: TextStyle(
                              color: selected
                                  ? (context.isDarkMode
                                      ? KostkuColors.espressoBrown
                                      : Colors.white)
                                  : c.secondaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 12),

          // Dark espresso GPS Location Banner Card (opens Map View)
          Obx(() {
            final status = kostController.locationStatus.value;
            final isLoading = status == LocationFetchStatus.loading;
            final isIssue = status == LocationFetchStatus.denied ||
                status == LocationFetchStatus.deniedForever ||
                status == LocationFetchStatus.serviceDisabled;

            return Material(
              color: c.bannerBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: context.isDarkMode
                    ? BorderSide(color: c.border)
                    : BorderSide.none,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Get.toNamed(AppRoutes.map),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                        child: isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                isIssue
                                    ? Icons.location_off_rounded
                                    : Icons.location_on_rounded,
                                color: context.isDarkMode
                                    ? c.accent
                                    : KostkuColors.softCreamInput,
                                size: 22,
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              kostController.locationShortLabel.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.bannerForeground,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              kostController.locationSubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.bannerForeground.withValues(alpha: 0.78),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Perbarui GPS',
                        onPressed: isLoading
                            ? null
                            : () => kostController.detectLocation(
                                  showFeedback: true,
                                ),
                        icon: Icon(
                          Icons.my_location_rounded,
                          color: c.bannerForeground.withValues(alpha: 0.78),
                          size: 19,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: c.bannerForeground,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          // Permission-denied notice banner (never crashes, gives clear action)
          Obx(() {
            final status = kostController.locationStatus.value;
            final isIssue = status == LocationFetchStatus.denied ||
                status == LocationFetchStatus.deniedForever ||
                status == LocationFetchStatus.serviceDisabled;
            if (!isIssue) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: c.errorBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.errorBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: c.errorText,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      kostController.locationMessage.value ??
                          'Izin lokasi ditolak. Menampilkan kost Surabaya.',
                      style: TextStyle(
                        color: c.errorText,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () {
                      if (status == LocationFetchStatus.deniedForever) {
                        kostController.locationService.openAppSettings();
                      } else if (status ==
                          LocationFetchStatus.serviceDisabled) {
                        kostController.locationService.openLocationSettings();
                      } else {
                        kostController.detectLocation(showFeedback: true);
                      }
                    },
                    child: Text(
                      status == LocationFetchStatus.denied
                          ? 'Izinkan'
                          : 'Atur',
                      style: TextStyle(
                        color: c.errorText,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 14),

          // Section header
          Row(
            children: [
              Text(
                'Kost Rekomendasi',
                style: TextStyle(
                  color: c.primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => showKostFormSheet(context, kostController),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: Icon(
                  Icons.add_circle_outline_rounded,
                  size: 16,
                  color: c.accent,
                ),
                label: Text(
                  'Tambah',
                  style: TextStyle(
                    color: c.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              TextButton(
                onPressed: () {
                  if (kostController.activeFilterCount > 0 ||
                      kostController.searchQuery.value.isNotEmpty) {
                    kostController.resetFilters();
                  } else {
                    Get.toNamed(AppRoutes.map);
                  }
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Obx(
                  () => Text(
                    kostController.activeFilterCount > 0
                        ? 'Reset filter'
                        : 'Lihat peta',
                    style: TextStyle(
                      color: c.secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Kost recommendation list sorted by GPS distance
          Obx(() {
            final kosts = kostController.filteredKosts;
            if (kosts.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 40,
                      color: c.secondaryText,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tidak ada kost yang cocok',
                      style: TextStyle(
                        color: c.primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Coba ubah filter area Surabaya atau rentang harga.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: c.secondaryText,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: kostController.resetFilters,
                      child: const Text('Reset Filter'),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: kosts
                  .map(
                    (kost) => KostCard(
                      kost: kost,
                      distanceText: kostController.formattedDistanceFor(kost),
                      isFavorite: kostController.isFavorite(kost.id),
                      onTap: () =>
                          showKostDetailSheet(context, kost, kostController),
                      onFavoriteTap: () => kostController.toggleFavorite(kost.id),
                    ),
                  )
                  .toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _FavoriteTab extends StatelessWidget {
  final KostController controller;

  const _FavoriteTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Text(
          'Kost Favorit',
          style: TextStyle(
            color: c.primaryText,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Kost pilihanmu di area Surabaya yang disimpan.',
          style: TextStyle(
            color: c.secondaryText,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 18),
        Obx(() {
          final favs = controller.favoriteKosts;
          if (favs.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 42,
                    color: c.accent,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Belum ada kost favorit',
                    style: TextStyle(
                      color: c.primaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ketuk ikon hati pada kartu kost di Beranda untuk menyimpannya.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: c.secondaryText,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => controller.currentTab.value = 0,
                    child: const Text('Cari Kost'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: favs
                .map(
                  (kost) => KostCard(
                    kost: kost,
                    distanceText: controller.formattedDistanceFor(kost),
                    isFavorite: true,
                    onTap: () => showKostDetailSheet(context, kost, controller),
                    onFavoriteTap: () => controller.toggleFavorite(kost.id),
                  ),
                )
                .toList(),
          );
        }),
      ],
    );
  }
}

class _BookingTab extends StatelessWidget {
  final KostController controller;

  const _BookingTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Text(
          'Pesanan Saya',
          style: TextStyle(
            color: c.primaryText,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Riwayat pengajuan sewa kost yang kamu kirim.',
          style: TextStyle(
            color: c.secondaryText,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 18),
        Obx(() {
          final items = controller.bookings;
          if (items.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 42,
                    color: c.accent,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Belum ada pesanan',
                    style: TextStyle(
                      color: c.primaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pilih kost di Beranda atau Peta lalu ketuk Ajukan Booking.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: c.secondaryText,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: items
                .map(
                  (record) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: KostImageView(
                                source: record.imageAsset,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.kostName,
                                    style: TextStyle(
                                      color: c.primaryText,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${record.area} • Masuk: ${record.checkInDate} (${record.durationMonths} bln)',
                                    style: TextStyle(
                                      color: c.secondaryText,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Total: ${KostController.formatRupiah(record.totalPrice)}',
                                    style: TextStyle(
                                      color: c.primaryText,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (record.notes.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      'Catatan: ${record.notes}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: c.secondaryText,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.inputFill,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    record.status,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: c.accent,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Edit Pesanan',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => showBookingFormSheet(
                                context,
                                controller,
                                existing: record,
                              ),
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: c.primaryText,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus Pesanan',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => controller.deleteBooking(record),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: c.errorText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          );
        }),
      ],
    );
  }
}

class _ProfileTab extends StatelessWidget {
  final AuthController authController;
  final KostController kostController;

  const _ProfileTab({
    required this.authController,
    required this.kostController,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    final settingsController = Get.isRegistered<SettingsController>()
        ? Get.find<SettingsController>()
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Text(
          'Profil Akun',
          style: TextStyle(
            color: c.primaryText,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.border),
          ),
          child: Obx(() {
            final name = authController.userName.value ??
                authController.userEmail.value ??
                'Penghuni Kostku';
            final email = authController.userEmail.value ?? '-';
            final role = authController.userRole.value;
            return Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: c.inputFill,
                  backgroundImage: const AssetImage('assets/images/logo.jpeg'),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          color: c.primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: TextStyle(
                          color: c.secondaryText,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: role.badgeBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          role.label,
                          style: TextStyle(
                            color: role.badgeForeground,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
        const SizedBox(height: 14),
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Obx(
                () => ListTile(
                  leading: Icon(
                    kostController.isFromGps.value
                        ? Icons.gps_fixed_rounded
                        : Icons.location_on_outlined,
                    color: c.accent,
                  ),
                  title: Text(
                    'Lokasi GPS Saat Ini',
                    style: TextStyle(
                      color: c.primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    kostController.locationFullAddress.value,
                    style: TextStyle(
                      color: c.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Icon(
                    Icons.refresh_rounded,
                    size: 20,
                    color: c.primaryText,
                  ),
                  onTap: () => kostController.detectLocation(showFeedback: true),
                ),
              ),
              Divider(height: 1, color: c.border),
              ListTile(
                leading: Icon(
                  Icons.map_outlined,
                  color: c.primaryText,
                ),
                title: Text(
                  'Peta Lokasi Kost Surabaya',
                  style: TextStyle(
                    color: c.primaryText,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: c.secondaryText,
                ),
                onTap: () => Get.toNamed(AppRoutes.map),
              ),
              Obx(() {
                if (authController.userRole.value != KostkuRole.admin) {
                  return const SizedBox.shrink();
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Divider(height: 1, color: c.border),
                    ListTile(
                      leading: Icon(
                        Icons.storage_rounded,
                        color: c.accent,
                      ),
                      title: Text(
                        'Lihat Database SQLite',
                        style: TextStyle(
                          color: c.primaryText,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        'kostku_local.db • tabel kost, users, favorites, bookings',
                        style: TextStyle(
                          color: c.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: c.secondaryText,
                      ),
                      onTap: () => Get.toNamed(AppRoutes.databaseInspector),
                    ),
                  ],
                );
              }),
              if (settingsController != null) ...[
                Divider(height: 1, color: c.border),
                Obx(
                  () => SwitchListTile(
                    title: Text(
                      'Mode Gelap',
                      style: TextStyle(
                        color: c.primaryText,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    value: settingsController.isDark.value,
                    onChanged: settingsController.toggleTheme,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: authController.logout,
          style: OutlinedButton.styleFrom(
            foregroundColor: c.accent,
            side: BorderSide(color: c.accent),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: const Text(
            'Logout',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
