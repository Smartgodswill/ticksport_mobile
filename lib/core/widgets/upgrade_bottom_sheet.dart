import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_radius.dart';
import '../../config/routes/route_names.dart';

class UpgradeBottomSheet extends StatelessWidget {
  final String title;
  final String subtitle;

  const UpgradeBottomSheet({
    super.key,
    this.title = 'STANDARD Plan Required',
    this.subtitle = 'Upgrade to access live scores, match details, and real-time data.',
  });

  static Future<void> show(
    BuildContext context, {
    String? title,
    String? subtitle,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => UpgradeBottomSheet(
        title: title ?? 'STANDARD Plan Required',
        subtitle: subtitle ??
            'Upgrade to access live scores, match details, and real-time data.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              borderRadius: AppRadius.pillAll,
            ),
          ),

          // Lock icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.brandGreenSurface,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.brandGreen.withValues(alpha: 0.3),
              ),
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: AppColors.brandGreen,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),

          Text(
            title,
            style: AppTextStyles.headlineSmall.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.push(RouteNames.packages);
              },
              child: const Text('Upgrade Now'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Maybe Later',
                style: AppTextStyles.buttonMedium.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
