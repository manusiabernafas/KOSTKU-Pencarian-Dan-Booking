import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/kost_controller.dart';
import '../models/kost_model.dart';
import '../routes/app_routes.dart';
import '../services/location_service.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kost_card.dart';
import '../widgets/kost_image_view.dart';
import 'kost_filter_sheet.dart';

/// Layar "07 - Peta Lokasi Kost" responsif untuk mobile dan desktop/web,
/// bebas tumpang tindih antara top bar, peta, dan kartu pratinjau kost.
class KostMapView extends StatefulWidget {
  const KostMapView({super.key});

  @override
  State<KostMapView> createState() => _KostMapViewState();
}

class _KostMapViewState extends State<KostMapView> {
  final MapController _mapController = MapController();
  late final KostController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<KostController>()
        ? Get.find<KostController>()
        : Get.put(KostController(), permanent: true);
  }

  void _navigateBack() {
    if (Navigator.of(context).canPop()) {
      Get.back<void>();
    } else {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  Future<void> _onLocatePressed() async {
    await _controller.detectLocation(showFeedback: true);
    if (!mounted) return;
    _moveMap(
      _controller.currentLat.value,
      _controller.currentLng.value,
      zoom: _controller.isFromGps.value ? 14.0 : 12.6,
    );
  }

  void _centerOnSurabayaKosts() {
    final selected = _controller.selectedMapKost;
    _moveMap(selected.latitude, selected.longitude, zoom: 12.8);
  }

  void _zoomBy(double delta) {
    try {
      final camera = _mapController.camera;
      final nextZoom = (camera.zoom + delta).clamp(10.0, 18.0);
      _mapController.move(camera.center, nextZoom);
    } catch (_) {
      // Aman diabaikan bila map controller belum siap.
    }
  }

  void _moveMap(double lat, double lng, {double zoom = 13.4}) {
    try {
      _mapController.move(LatLng(lat, lng), zoom);
    } catch (_) {
      // Aman diabaikan bila map controller belum terpasang di frame awal.
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Column(
          children: [
            _MapTopHeader(
              controller: _controller,
              onBack: _navigateBack,
              onLocate: _onLocatePressed,
              onCenterSurabaya: _centerOnSurabayaKosts,
              onOpenFilter: () => showKostFilterSheet(context, _controller),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktopSplit = constraints.maxWidth >= 780 &&
                      constraints.maxHeight >= 360;

                  if (isDesktopSplit) {
                    return Row(
                      children: [
                        SizedBox(
                          width: 350,
                          child: _DesktopKostSidebar(
                            controller: _controller,
                            onSelectKost: (kost) {
                              _controller.selectMapKost(kost.id);
                              _moveMap(
                                kost.latitude,
                                kost.longitude,
                                zoom: 14.0,
                              );
                            },
                            onOpenDetail: (kost) => showKostDetailSheet(
                              context,
                              kost,
                              _controller,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _InteractiveMapCanvas(
                            controller: _controller,
                            mapController: _mapController,
                            onSelectKost: (kost) {
                              _controller.selectMapKost(kost.id);
                              _moveMap(
                                kost.latitude,
                                kost.longitude,
                                zoom: 13.8,
                              );
                            },
                            onLocatePressed: _onLocatePressed,
                            onCenterSurabaya: _centerOnSurabayaKosts,
                            onZoomIn: () => _zoomBy(1.0),
                            onZoomOut: () => _zoomBy(-1.0),
                          ),
                        ),
                      ],
                    );
                  }

                  final isCompactViewport = constraints.maxHeight < 460;
                  return Column(
                    children: [
                      Expanded(
                        child: _InteractiveMapCanvas(
                          controller: _controller,
                          mapController: _mapController,
                          onSelectKost: (kost) {
                            _controller.selectMapKost(kost.id);
                            _moveMap(
                              kost.latitude,
                              kost.longitude,
                              zoom: 13.8,
                            );
                          },
                          onLocatePressed: _onLocatePressed,
                          onCenterSurabaya: _centerOnSurabayaKosts,
                          onZoomIn: () => _zoomBy(1.0),
                          onZoomOut: () => _zoomBy(-1.0),
                        ),
                      ),
                      _BottomKostPreviewPanel(
                        controller: _controller,
                        compact: isCompactViewport,
                        onOpenDetail: (kost) => showKostDetailSheet(
                          context,
                          kost,
                          _controller,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapTopHeader extends StatelessWidget {
  final KostController controller;
  final VoidCallback onBack;
  final VoidCallback onLocate;
  final VoidCallback onCenterSurabaya;
  final VoidCallback onOpenFilter;

  const _MapTopHeader({
    required this.controller,
    required this.onBack,
    required this.onLocate,
    required this.onCenterSurabaya,
    required this.onOpenFilter,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: c.background,
        border: Border(
          bottom: BorderSide(color: c.border),
        ),
      ),
      child: Row(
        children: [
          Material(
            color: c.surface,
            shape: CircleBorder(
              side: BorderSide(color: c.border),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: c.primaryText,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Obx(
              () => Material(
                color: c.surface,
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: onLocate,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          controller.isFromGps.value
                              ? Icons.gps_fixed_rounded
                              : Icons.location_on_rounded,
                          size: 17,
                          color: controller.isFromGps.value
                              ? const Color(0xFF39A96B)
                              : c.accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            controller.locationShortLabel.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.primaryText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${controller.filteredKosts.length} kost',
                          style: TextStyle(
                            color: c.secondaryText,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Fokus Area Kost Surabaya',
            child: Material(
              color: c.surface,
              shape: CircleBorder(
                side: BorderSide(color: c.border),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onCenterSurabaya,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.map_outlined,
                    color: c.primaryText,
                    size: 19,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Obx(() {
            final count = controller.activeFilterCount;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Material(
                  color: c.buttonBackground,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onOpenFilter,
                    child: SizedBox(
                      width: 40,
                      height: 40,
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
                      width: 17,
                      height: 17,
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
                          fontSize: 9.5,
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
    );
  }
}

class _InteractiveMapCanvas extends StatelessWidget {
  final KostController controller;
  final MapController mapController;
  final ValueChanged<KostModel> onSelectKost;
  final VoidCallback onLocatePressed;
  final VoidCallback onCenterSurabaya;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const _InteractiveMapCanvas({
    required this.controller,
    required this.mapController,
    required this.onSelectKost,
    required this.onLocatePressed,
    required this.onCenterSurabaya,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    return Stack(
      children: [
        Positioned.fill(
          child: Obx(() {
            final kosts = controller.filteredKosts.isNotEmpty
                ? controller.filteredKosts
                : kSurabayaKostList;
            final selected = controller.selectedMapKost;
            final userLat = controller.currentLat.value;
            final userLng = controller.currentLng.value;
            final showGpsDot = controller.isFromGps.value;

            return FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: LatLng(selected.latitude, selected.longitude),
                initialZoom: 12.8,
                minZoom: 10,
                maxZoom: 18,
                backgroundColor: context.isDarkMode
                    ? KostkuColors.darkBackground
                    : const Color(0xFFF3ECE1),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.get_nav_app',
                  errorTileCallback: (_, _, _) {},
                ),
                MarkerLayer(
                  markers: [
                    if (showGpsDot)
                      Marker(
                        point: LatLng(userLat, userLng),
                        width: 44,
                        height: 44,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                const Color(0xFF2563EB).withValues(alpha: 0.18),
                          ),
                          child: Center(
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF2563EB),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ...kosts.map((kost) {
                      final isSelected = kost.id == selected.id;
                      return Marker(
                        point: LatLng(kost.latitude, kost.longitude),
                        width: isSelected ? 108 : 94,
                        height: 48,
                        child: GestureDetector(
                          onTap: () => onSelectKost(kost),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? c.buttonBackground
                                      : c.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? c.buttonBackground
                                        : c.border,
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.16),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  kost.shortPrice,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: isSelected
                                        ? c.buttonForeground
                                        : c.primaryText,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected ? c.accent : c.primaryText,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            );
          }),
        ),

        // Address banner (bottom-left)
        Positioned(
          left: 12,
          right: 72,
          bottom: 12,
          child: Align(
            alignment: Alignment.bottomLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Obx(() {
                final status = controller.locationStatus.value;
                final isIssue = status == LocationFetchStatus.denied ||
                    status == LocationFetchStatus.deniedForever ||
                    status == LocationFetchStatus.serviceDisabled;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isIssue
                        ? c.errorBackground
                        : c.surface.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isIssue ? c.errorBorder : c.border,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isIssue
                            ? Icons.location_off_rounded
                            : Icons.location_on_rounded,
                        size: 15,
                        color: isIssue ? c.errorText : c.accent,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          isIssue
                              ? (controller.locationMessage.value ??
                                  'Izin lokasi ditolak')
                              : controller.locationFullAddress.value,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isIssue ? c.errorText : c.primaryText,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),

        // Floating zoom & GPS controls (bottom-right)
        Positioned(
          right: 12,
          bottom: 12,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      onTap: onZoomIn,
                      child: SizedBox(
                        width: 40,
                        height: 36,
                        child: Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: c.primaryText,
                        ),
                      ),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: c.border,
                    ),
                    InkWell(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(14),
                      ),
                      onTap: onZoomOut,
                      child: SizedBox(
                        width: 40,
                        height: 36,
                        child: Icon(
                          Icons.remove_rounded,
                          size: 20,
                          color: c.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                final isLoading = controller.locationStatus.value ==
                    LocationFetchStatus.loading;
                return Material(
                  color: c.surface,
                  elevation: 3,
                  shadowColor: Colors.black26,
                  shape: CircleBorder(
                    side: BorderSide(color: c.border),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: isLoading ? null : onLocatePressed,
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: isLoading
                          ? Padding(
                              padding: const EdgeInsets.all(11),
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: c.accent,
                              ),
                            )
                          : Tooltip(
                              message: 'Deteksi Lokasi GPS',
                              child: Icon(
                                Icons.my_location_rounded,
                                color: c.primaryText,
                                size: 20,
                              ),
                            ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _BottomKostPreviewPanel extends StatelessWidget {
  final KostController controller;
  final bool compact;
  final ValueChanged<KostModel> onOpenDetail;

  const _BottomKostPreviewPanel({
    required this.controller,
    required this.compact,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, compact ? 10 : 14, 16, compact ? 10 : 14),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          top: BorderSide(color: c.border),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.28 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Obx(() {
        final kost = controller.selectedMapKost;
        if (compact) {
          return Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: KostImageView(
                  source: kost.imageAsset,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      kost.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.primaryText,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${kost.formattedPrice}/bln • ${controller.formattedDistanceFor(kost)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 36,
                child: ElevatedButton(
                  onPressed: () => onOpenDetail(kost),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: const Text(
                    'Lihat Detail',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ),
            ],
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: KostImageView(
                    source: kost.imageAsset,
                    width: 74,
                    height: 74,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.inputFill,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              kost.type.label,
                              style: TextStyle(
                                color: c.accent,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: c.accent,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${kost.rating.toStringAsFixed(1)} (${kost.reviewCount})',
                            style: TextStyle(
                              color: c.primaryText,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        kost.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.primaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${kost.landmarkNote} • ${controller.formattedDistanceFor(kost)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.secondaryText,
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: kost.formattedPrice,
                          style: TextStyle(
                            color: c.primaryText,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: '/bln',
                          style: TextStyle(
                            color: c.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 38,
                  child: ElevatedButton(
                    onPressed: () => onOpenDetail(kost),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Text(
                      'Lihat Detail',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

class _DesktopKostSidebar extends StatelessWidget {
  final KostController controller;
  final ValueChanged<KostModel> onSelectKost;
  final ValueChanged<KostModel> onOpenDetail;

  const _DesktopKostSidebar({
    required this.controller,
    required this.onSelectKost,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kostkuColors;
    return Container(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(
          right: BorderSide(color: c.border),
        ),
      ),
      child: Obx(() {
        final kosts = controller.filteredKosts.isNotEmpty
            ? controller.filteredKosts
            : kSurabayaKostList;
        final selected = controller.selectedMapKost;

        return ListView.separated(
          padding: const EdgeInsets.all(14),
          itemCount: kosts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final kost = kosts[index];
            final isSelected = kost.id == selected.id;

            return Material(
              color: c.surface,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onSelectKost(kost),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected ? c.accent : c.border,
                      width: isSelected ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: KostImageView(
                              source: kost.imageAsset,
                              width: 68,
                              height: 68,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.inputFill,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        kost.type.label,
                                        style: TextStyle(
                                          color: c.accent,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      Icons.star_rounded,
                                      size: 13,
                                      color: c.accent,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      kost.rating.toStringAsFixed(1),
                                      style: TextStyle(
                                        color: c.primaryText,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  kost.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.primaryText,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${kost.area} • ${controller.formattedDistanceFor(kost)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.secondaryText,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${kost.formattedPrice}/bln',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.primaryText,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 32,
                            child: ElevatedButton(
                              onPressed: () => onOpenDetail(kost),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              child: const Text(
                                'Lihat Detail',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
