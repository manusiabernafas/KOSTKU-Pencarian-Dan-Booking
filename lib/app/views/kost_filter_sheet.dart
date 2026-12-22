import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/kost_controller.dart';
import '../models/kost_model.dart';
import '../theme/kostku_theme.dart';

/// Modal bottom sheet "06 - Filter Pencarian" khusus area Surabaya.
Future<void> showKostFilterSheet(
  BuildContext context,
  KostController controller,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _KostFilterSheetContent(controller: controller),
  );
}

class _KostFilterSheetContent extends StatelessWidget {
  final KostController controller;

  const _KostFilterSheetContent({required this.controller});

  IconData _facilityIcon(String facility) {
    switch (facility) {
      case 'WiFi Cepat':
        return Icons.wifi_rounded;
      case 'AC':
        return Icons.ac_unit_rounded;
      case 'K. Mandi Dalam':
        return Icons.bathtub_outlined;
      case 'Parkir Mobil':
        return Icons.local_parking_rounded;
      case 'Kasur Queen':
        return Icons.bed_outlined;
      case 'Lemari Pakaian':
        return Icons.door_sliding_outlined;
      default:
        return Icons.check_circle_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: KostkuColors.warmCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Material(
                  color: KostkuColors.ivoryCard,
                  shape: const CircleBorder(
                    side: BorderSide(color: KostkuColors.cardBorder),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(
                      width: 38,
                      height: 38,
                      child: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: KostkuColors.espressoBrown,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Filter Pencarian',
                    style: TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: controller.resetFilters,
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      color: KostkuColors.caramelAccent,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: KostkuColors.cardBorder),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tipe Kost',
                    style: TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: KostType.values.map((type) {
                        final selected = controller.selectedType.value == type;
                        return _FilterPill(
                          label: type.label,
                          selected: selected,
                          onTap: () => controller.setType(type),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Area Surabaya Populer',
                    style: TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kSurabayaPopularAreas.map((area) {
                        final selected = controller.selectedAreas.contains(area);
                        return _FilterPill(
                          label: area,
                          selected: selected,
                          onTap: () => controller.toggleArea(area),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Harga per Bulan',
                              style: TextStyle(
                                color: KostkuColors.espressoBrown,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${KostController.formatShortPrice(controller.minPrice.value)} – ${KostController.formatShortPrice(controller.maxPrice.value)}',
                              style: const TextStyle(
                                color: KostkuColors.caramelAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _PriceBox(
                                label: 'Minimum',
                                value: KostController.formatRupiah(
                                  controller.minPrice.value,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _PriceBox(
                                label: 'Maksimum',
                                value: KostController.formatRupiah(
                                  controller.maxPrice.value,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: KostkuColors.espressoBrown,
                            inactiveTrackColor: KostkuColors.cardBorder,
                            thumbColor: KostkuColors.espressoBrown,
                            overlayColor:
                                KostkuColors.caramelAccent.withValues(alpha: 0.12),
                          ),
                          child: RangeSlider(
                            min: KostController.minAllowedPrice,
                            max: KostController.maxAllowedPrice,
                            divisions: 25,
                            values: RangeValues(
                              controller.minPrice.value,
                              controller.maxPrice.value,
                            ),
                            onChanged: (values) {
                              controller.setPriceRange(
                                values.start,
                                values.end,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Fasilitas Kamar',
                    style: TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(() {
                    final selectedFacilities =
                        controller.selectedFacilities.toSet();
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: kAvailableFacilities.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 3.1,
                      ),
                      itemBuilder: (_, index) {
                        final facility = kAvailableFacilities[index];
                        final selected = selectedFacilities.contains(facility);
                        return Material(
                          color: selected
                              ? KostkuColors.softCreamInput
                              : KostkuColors.ivoryCard,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => controller.toggleFacility(facility),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? KostkuColors.espressoBrown
                                      : KostkuColors.cardBorder,
                                  width: selected ? 1.4 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _facilityIcon(facility),
                                    size: 16,
                                    color: selected
                                        ? KostkuColors.espressoBrown
                                        : KostkuColors.secondaryText,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      facility,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: selected
                                            ? KostkuColors.espressoBrown
                                            : KostkuColors.secondaryText,
                                        fontSize: 12,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: const BoxDecoration(
              color: KostkuColors.ivoryCard,
              border: Border(top: BorderSide(color: KostkuColors.cardBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Tampilkan ${controller.filteredKosts.length} Kost',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? KostkuColors.espressoBrown : KostkuColors.ivoryCard,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? KostkuColors.espressoBrown
                  : KostkuColors.cardBorder,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : KostkuColors.espressoBrown,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  final String label;
  final String value;

  const _PriceBox({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: KostkuColors.softCreamInput.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KostkuColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: KostkuColors.secondaryText,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: KostkuColors.espressoBrown,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
