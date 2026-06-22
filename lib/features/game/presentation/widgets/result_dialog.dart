import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ResultDialog extends StatelessWidget {
  final String segment;
  final int coinsWon;
  final String message;

  const ResultDialog({
    super.key,
    required this.segment,
    required this.coinsWon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    Color themeColor;
    IconData icon;
    String title;

    if (segment == r'$5+500coins' || segment == r'$100+10000coins') {
      themeColor = AppColors.brandGreen;
      icon = Icons.emoji_events;
      title = 'JACKPOT!';
    } else if (segment == 'free_spin') {
      themeColor = AppColors.info;
      icon = Icons.autorenew;
      title = 'FREE SPIN!';
    } else if (segment == 'lost_all') {
      themeColor = AppColors.error;
      icon = Icons.remove_circle_outline;
      title = 'PENALTY!';
    } else if (segment == 'win_bubble') {
      themeColor = Colors.lightBlueAccent;
      icon = Icons.bubble_chart_rounded;
      title = 'BUBBLE WIN! 🫧';
    } else {
      themeColor = Colors.grey;
      icon = Icons.sentiment_neutral;
      title = 'NO WIN';
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: cardBg,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: themeColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: themeColor,
                size: 48,
              ),
            ),

            const SizedBox(height: 20),

            // Title
            Text(
              title,
              style: AppTextStyles.titleLarge.copyWith(
                color: themeColor,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),

            // Message / Details
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(
                color: textPrimary,
              ),
            ),
            if (coinsWon > 0) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/images/svg/coinicon.svg',
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '+$coinsWon Coins credited!',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.brandGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ] else if (segment == 'win_bubble') ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🫧', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 6),
                  Text(
                    '1 Bubble Coin credited!',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.lightBlueAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),

            // OK Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Awesome',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
