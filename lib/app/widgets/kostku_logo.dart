import 'package:flutter/material.dart';
import '../theme/kostku_theme.dart';

/// Widget logo lingkaran Kostku dengan fallback vector rapi bila asset belum tersedia.
class KostkuLogo extends StatelessWidget {
  final double size;
  final bool showBorder;

  const KostkuLogo({
    super.key,
    this.size = 140,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: KostkuColors.ivoryCard,
        border: showBorder
            ? Border.all(color: KostkuColors.cardBorder, width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: KostkuColors.espressoBrown.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/logo.jpeg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _KostkuLogoFallback(size: size),
        ),
      ),
    );
  }
}

class _KostkuLogoFallback extends StatelessWidget {
  final double size;

  const _KostkuLogoFallback({required this.size});

  @override
  Widget build(BuildContext context) {
    final compact = size < 72;
    return Container(
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: KostkuColors.warmCream,
        border: Border.all(
          color: KostkuColors.espressoBrown,
          width: compact ? 1.5 : 2.5,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.home_rounded,
              color: KostkuColors.espressoBrown,
              size: compact ? 22 : 42,
            ),
            Text(
              'Kostku',
              style: TextStyle(
                color: KostkuColors.espressoBrown,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 10 : 20,
                height: 1.0,
              ),
            ),
            if (!compact) ...[
              const SizedBox(height: 2),
              const Text(
                'Tempat Tinggal, Rasa Seperti Rumah',
                style: TextStyle(
                  color: KostkuColors.secondaryText,
                  fontSize: 7,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
