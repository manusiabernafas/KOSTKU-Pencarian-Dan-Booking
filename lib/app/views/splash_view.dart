import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/splash_controller.dart';
import '../theme/kostku_theme.dart';
import '../widgets/kostku_logo.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    // Pastikan controller diinisialisasi saat view dirender.
    controller;

    return Scaffold(
      backgroundColor: KostkuColors.warmCream,
      body: Stack(
        children: [
          Positioned(
            top: -40,
            left: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: KostkuColors.cardBorder.withValues(alpha: 0.7),
                  width: 1.2,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: KostkuColors.cardBorder.withValues(alpha: 0.7),
                  width: 1.2,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.topRight,
                    child: Icon(
                      Icons.auto_awesome_outlined,
                      color: KostkuColors.caramelAccent,
                      size: 24,
                    ),
                  ),
                  const Spacer(),
                  const _AnimatedSplashLogo(),
                  const SizedBox(height: 28),
                  const Text(
                    'Temukan Kost Impianmu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Cari, temukan, dan booking kost\ndengan mudah.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.secondaryText,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _SplashLoadingDots(),
                  const SizedBox(height: 12),
                  const Text(
                    'Menyiapkan pengalaman terbaik untukmu...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.secondaryText,
                      fontSize: 12.5,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'Tempat Tinggal, Rasa Seperti Rumah',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: KostkuColors.secondaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedSplashLogo extends StatefulWidget {
  const _AnimatedSplashLogo();

  @override
  State<_AnimatedSplashLogo> createState() => _AnimatedSplashLogoState();
}

class _AnimatedSplashLogoState extends State<_AnimatedSplashLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(curved);
    _floatAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(curved);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          ),
        );
      },
      child: const KostkuLogo(size: 168),
    );
  }
}

class _SplashLoadingDots extends StatefulWidget {
  const _SplashLoadingDots();

  @override
  State<_SplashLoadingDots> createState() => _SplashLoadingDotsState();
}

class _SplashLoadingDotsState extends State<_SplashLoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final activeIndex = (_controller.value * 3).floor() % 3;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final isActive = index == activeIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? KostkuColors.caramelAccent
                    : KostkuColors.dotInactive,
              ),
            );
          }),
        );
      },
    );
  }
}
