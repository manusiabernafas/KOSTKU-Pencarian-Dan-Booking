import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/kost_controller.dart';
import '../models/kost_model.dart';
import '../services/location_service.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kost_card.dart';
import 'kost_filter_sheet.dart';

/// Layar "07 - Peta Lokasi Kost" interaktif khusus area Surabaya dengan GPS
/// dan alamat hasil reverse geocoding.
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
    _controller = Get.find<KostController>();
  }

  Future<void> _onLocatePressed() async {
    await _controller.detectLocation(showFeedback: true);
    if (!mounted) return;
    _moveMap(
      _controller.currentLat.value,
      _controller.currentLng.value,
      zoom: _controller.isFromGps.value ? 14.2 : 12.6,
    );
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
    return Scaffold(
      backgroundColor: KostkuColors.warmCream,
      body: Stack(
        children: [
          Positioned.fill(
            child: Obx(() {
              final kosts = _controller.filteredKosts.isNotEmpty
                  ? _controller.filteredKosts
                  : kSurabayaKostList;
              final selected = _controller.selectedMapKost;
              final userLat = _controller.currentLat.value;
              final userLng = _controller.currentLng.value;
              final showGpsDot = _controller.isFromGps.value;

              return FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng(selected.latitude, selected.longitude),
                  initialZoom: 12.8,
                  minZoom: 10,
                  maxZoom: 18,
                  backgroundColor: const Color(0xFFF3ECE1),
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
                              color: const Color(0xFF2563EB)
                                  .withValues(alpha: 0.18),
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
                          width: isSelected ? 104 : 90,
                          height: 42,
                          child: GestureDetector(
                            onTap: () {
                              _controller.selectMapKost(kost.id);
                              _moveMap(kost.latitude, kost.longitude, zoom: 13.8);
                            },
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
                                        ? KostkuColors.espressoBrown
                                        : KostkuColors.ivoryCard,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSelected
                                          ? KostkuColors.espressoBrown
                                          : KostkuColors.cardBorder,
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.14),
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
                                          ? Colors.white
                                          : KostkuColors.espressoBrown,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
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

          // Top floating overlay bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Material(
                    color: KostkuColors.ivoryCard,
                    elevation: 2,
                    shadowColor: Colors.black12,
                    shape: const CircleBorder(
                      side: BorderSide(color: KostkuColors.cardBorder),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Get.back<void>(),
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: KostkuColors.espressoBrown,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Obx(
                      () => Material(
                        color: KostkuColors.ivoryCard,
                        elevation: 2,
                        shadowColor: Colors.black12,
                        borderRadius: BorderRadius.circular(24),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: _onLocatePressed,
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: KostkuColors.cardBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _controller.isFromGps.value
                                      ? Icons.gps_fixed_rounded
                                      : Icons.search_rounded,
                                  size: 18,
                                  color: _controller.isFromGps.value
                                      ? const Color(0xFF237A4B)
                                      : KostkuColors.secondaryText,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _controller.locationShortLabel.value,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: KostkuColors.espressoBrown,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: KostkuColors.espressoBrown,
                    elevation: 2,
                    shadowColor: Colors.black26,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => showKostFilterSheet(context, _controller),
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.tune_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom section: address chip + GPS button + selected kost preview
          Positioned(
            left: 16,
            right: 16,
            bottom: 18,
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Obx(() {
                          final status = _controller.locationStatus.value;
                          final isIssue =
                              status == LocationFetchStatus.denied ||
                                  status == LocationFetchStatus.deniedForever ||
                                  status == LocationFetchStatus.serviceDisabled;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isIssue
                                  ? KostkuColors.errorBackground
                                  : KostkuColors.ivoryCard,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isIssue
                                    ? KostkuColors.errorBorder
                                    : KostkuColors.cardBorder,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isIssue
                                      ? Icons.location_off_rounded
                                      : Icons.location_on_rounded,
                                  size: 16,
                                  color: isIssue
                                      ? KostkuColors.errorText
                                      : KostkuColors.caramelAccent,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    isIssue
                                        ? (_controller.locationMessage.value ??
                                            'Izin lokasi ditolak')
                                        : _controller.locationFullAddress.value,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isIssue
                                          ? KostkuColors.errorText
                                          : KostkuColors.espressoBrown,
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
                      const SizedBox(width: 10),
                      Obx(() {
                        final isLoading = _controller.locationStatus.value ==
                            LocationFetchStatus.loading;
                        return Material(
                          color: KostkuColors.ivoryCard,
                          elevation: 3,
                          shadowColor: Colors.black26,
                          shape: const CircleBorder(
                            side: BorderSide(color: KostkuColors.cardBorder),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: isLoading ? null : _onLocatePressed,
                            child: SizedBox(
                              width: 46,
                              height: 46,
                              child: isLoading
                                  ? const Padding(
                                      padding: EdgeInsets.all(13),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: KostkuColors.espressoBrown,
                                      ),
                                    )
                                  : const Tooltip(
                                      message: 'Deteksi Lokasi GPS',
                                      child: Icon(
                                        Icons.my_location_rounded,
                                        color: KostkuColors.espressoBrown,
                                        size: 22,
                                      ),
                                    ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Obx(() {
                    final kost = _controller.selectedMapKost;
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: KostkuColors.ivoryCard,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: KostkuColors.cardBorder),
                        boxShadow: [
                          BoxShadow(
                            color: KostkuColors.espressoBrown
                                .withValues(alpha: 0.12),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(
                                  kost.imageAsset,
                                  width: 78,
                                  height: 78,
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
                                            color: KostkuColors.softCreamInput,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            kost.type.label,
                                            style: const TextStyle(
                                              color: KostkuColors.caramelAccent,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 14,
                                          color: KostkuColors.caramelAccent,
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          '${kost.rating.toStringAsFixed(1)} (${kost.reviewCount})',
                                          style: const TextStyle(
                                            color: KostkuColors.espressoBrown,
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
                                      style: const TextStyle(
                                        color: KostkuColors.espressoBrown,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${kost.landmarkNote} • ${_controller.formattedDistanceFor(kost)}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: KostkuColors.secondaryText,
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
                              Text(
                                kost.formattedPrice,
                                style: const TextStyle(
                                  color: KostkuColors.espressoBrown,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Text(
                                '/bln',
                                style: TextStyle(
                                  color: KostkuColors.secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                              const Spacer(),
                              SizedBox(
                                height: 38,
                                child: ElevatedButton(
                                  onPressed: () => showKostDetailSheet(
                                    context,
                                    kost,
                                    _controller,
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                    ),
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
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
