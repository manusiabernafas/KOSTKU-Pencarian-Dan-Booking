import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/kost_controller.dart';
import '../models/kost_model.dart';
import '../theme/kostku_theme.dart';
import 'kost_crud_sheets.dart';

class KostCard extends StatelessWidget {
  final KostModel kost;
  final String distanceText;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const KostCard({
    super.key,
    required this.kost,
    required this.distanceText,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: KostkuColors.ivoryCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KostkuColors.cardBorder, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: KostkuColors.espressoBrown.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        height: 145,
                        width: double.infinity,
                        child: Image.asset(
                          kost.imageAsset,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: KostkuColors.softCreamInput,
                            child: const Center(
                              child: Icon(
                                Icons.home_rounded,
                                size: 36,
                                color: KostkuColors.caramelAccent,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: KostkuColors.espressoBrown.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          kost.type.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.94),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onFavoriteTap,
                          child: SizedBox(
                            width: 34,
                            height: 34,
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                              color: isFavorite
                                  ? KostkuColors.errorText
                                  : KostkuColors.espressoBrown,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              kost.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: KostkuColors.espressoBrown,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: KostkuColors.softCreamInput,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: KostkuColors.caramelAccent,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  kost.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: KostkuColors.espressoBrown,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: KostkuColors.secondaryText,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '${kost.area}, ${kost.cityRegion} • $distanceText',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: KostkuColors.secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: kost.facilities
                            .take(3)
                            .map(
                              (f) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: KostkuColors.warmCream,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: KostkuColors.cardBorder,
                                  ),
                                ),
                                child: Text(
                                  f,
                                  style: const TextStyle(
                                    color: KostkuColors.secondaryText,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 11),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            kost.formattedPrice,
                            style: const TextStyle(
                              color: KostkuColors.espressoBrown,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 1),
                            child: Text(
                              '/bulan',
                              style: TextStyle(
                                color: KostkuColors.secondaryText,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Sisa ${kost.remainingRooms} kamar',
                            style: const TextStyle(
                              color: KostkuColors.caramelAccent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet detail kost lengkap dengan jarak GPS & tombol booking.
Future<void> showKostDetailSheet(
  BuildContext context,
  KostModel kost,
  KostController controller,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        builder: (_, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: KostkuColors.warmCream,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: KostkuColors.dotInactive,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: AspectRatio(
                          aspectRatio: 16 / 9.5,
                          child: Image.asset(
                            kost.imageAsset,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: KostkuColors.softCreamInput,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              kost.type.label,
                              style: const TextStyle(
                                color: KostkuColors.caramelAccent,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: KostkuColors.caramelAccent,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${kost.rating.toStringAsFixed(1)} (${kost.reviewCount} ulasan)',
                            style: const TextStyle(
                              color: KostkuColors.espressoBrown,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Edit Kost',
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              showKostFormSheet(
                                context,
                                controller,
                                existing: kost,
                              );
                            },
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: KostkuColors.espressoBrown,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus Kost',
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              controller.deleteKost(kost.id);
                            },
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: KostkuColors.errorText,
                            ),
                          ),
                          Obx(() {
                            final fav = controller.isFavorite(kost.id);
                            return IconButton(
                              onPressed: () => controller.toggleFavorite(kost.id),
                              icon: Icon(
                                fav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: fav
                                    ? KostkuColors.errorText
                                    : KostkuColors.espressoBrown,
                              ),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        kost.name,
                        style: const TextStyle(
                          color: KostkuColors.espressoBrown,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: KostkuColors.caramelAccent,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Obx(
                              () => Text(
                                '${kost.address} • ${controller.formattedDistanceFor(kost)} dari posisimu',
                                style: const TextStyle(
                                  color: KostkuColors.secondaryText,
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: KostkuColors.ivoryCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: KostkuColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.directions_walk_rounded,
                              size: 18,
                              color: KostkuColors.caramelAccent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                kost.landmarkNote,
                                style: const TextStyle(
                                  color: KostkuColors.espressoBrown,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Deskripsi',
                        style: TextStyle(
                          color: KostkuColors.espressoBrown,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        kost.description,
                        style: const TextStyle(
                          color: KostkuColors.secondaryText,
                          fontSize: 13.5,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Fasilitas Kamar',
                        style: TextStyle(
                          color: KostkuColors.espressoBrown,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: kost.facilities
                            .map(
                              (f) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: KostkuColors.ivoryCard,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: KostkuColors.cardBorder,
                                  ),
                                ),
                                child: Text(
                                  f,
                                  style: const TextStyle(
                                    color: KostkuColors.espressoBrown,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  decoration: const BoxDecoration(
                    color: KostkuColors.ivoryCard,
                    border: Border(
                      top: BorderSide(color: KostkuColors.cardBorder),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              kost.formattedPrice,
                              style: const TextStyle(
                                color: KostkuColors.espressoBrown,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '/bulan • Sisa ${kost.remainingRooms} kamar',
                              style: const TextStyle(
                                color: KostkuColors.secondaryText,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                showBookingFormSheet(
                                  context,
                                  controller,
                                  kost: kost,
                                );
                              },
                              child: const Text('Ajukan Booking'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
