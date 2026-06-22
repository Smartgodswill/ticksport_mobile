import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_text_styles.dart';


class SpinWheelWidget extends StatelessWidget {
  final Stream<int> selectedStream;
  final bool isSpinning;
  final VoidCallback onAnimationEnd;

  const SpinWheelWidget({
    super.key,
    required this.selectedStream,
    required this.isSpinning,
    required this.onAnimationEnd,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Define wheel segments visually
    final List<FortuneItem> items = [
      // Index 0: $5 + 500 Coins
      FortuneItem(
        style: const FortuneItemStyle(
          color: Color(0xFF00B894), // Emerald green
          borderColor: Colors.amber,
          borderWidth: 2,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '500 ',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SvgPicture.asset(
                'assets/images/svg/coinicon.svg',
                width: 16,
                height: 16,
              ),
              Text(
                r' ($5)',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),

      // Index 1: $100 + 10,000 Coins
      FortuneItem(
        style: const FortuneItemStyle(
          color: Color(0xFF6C5CE7), // Deep purple
          borderColor: Colors.amberAccent,
          borderWidth: 2,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '10k ',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SvgPicture.asset(
                'assets/images/svg/coinicon.svg',
                width: 16,
                height: 16,
              ),
              Text(
                r' ($100)',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),

      // Index 2: Free Spin
      FortuneItem(
        style: const FortuneItemStyle(
          color: Color(0xFF0984E3), // Electric blue
          borderColor: Colors.white,
          borderWidth: 1,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'Free Spin',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),

      // Index 3: 0 (No Win)
      FortuneItem(
        style: FortuneItemStyle(
          color: isDark ? const Color(0xFF2D3436) : Colors.grey.shade400,
          borderColor: Colors.white24,
          borderWidth: 1,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '0',
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark ? Colors.white70 : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),

      // Index 4: -10 Spin Coins
      FortuneItem(
        style: const FortuneItemStyle(
          color: Color(0xFFD63031), // Red
          borderColor: Colors.black,
          borderWidth: 2,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '-10 ',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Image.asset(
                'assets/images/png/spinicons.png',
                width: 16,
                height: 16,
              ),
            ],
          ),
        ),
      ),

      // Index 5: Win Bubble
      FortuneItem(
        style: FortuneItemStyle(
          color: isDark ? const Color(0xFF2D3436) : Colors.grey.shade400,
          borderColor: Colors.white24,
          borderWidth: 1,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bubble_chart_rounded,
                color: Colors.lightBlueAccent,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                'Win Bubble',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark ? Colors.white70 : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    ];

    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: FortuneWheel(
          selected: selectedStream,
          items: items,
          onAnimationEnd: onAnimationEnd,
          animateFirst: false,
          physics: CircularPanPhysics(
            duration: const Duration(seconds: 4),
            curve: Curves.easeOutCubic,
          ),

          indicators: const <FortuneIndicator>[
            FortuneIndicator(
              alignment: Alignment.topCenter,
              child: TriangleIndicator(
                color: Colors.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
