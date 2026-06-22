import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class DailyRewardDialog extends StatefulWidget {
  final bool isNewUser;
  final int coinsAwarded;

  const DailyRewardDialog({
    super.key,
    required this.isNewUser,
    required this.coinsAwarded,
  });

  static Future<void> show(
    BuildContext context, {
    required bool isNewUser,
    required int coinsAwarded,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => DailyRewardDialog(
        isNewUser: isNewUser,
        coinsAwarded: coinsAwarded,
      ),
    );
  }

  @override
  State<DailyRewardDialog> createState() => _DailyRewardDialogState();
}

class _DailyRewardDialogState extends State<DailyRewardDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = widget.isNewUser ? 'Welcome to TickSport!' : 'Daily Login Reward';
    final subtitle = widget.isNewUser
        ? "You've earned ${widget.coinsAwarded} welcome coins to get started!"
        : '+${widget.coinsAwarded} coins added to your balance!';

    return FadeTransition(
      opacity: _fade,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x6),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF121212)
                  : Colors.white,
              borderRadius: AppRadius.xlAll,
              border: Border.all(
                color: AppColors.brandGreen.withValues(alpha: 0.35),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brandGreen.withValues(alpha: 0.18),
                  blurRadius: 32,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Coin icon with glow
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.brandGreenSurface,
                    border: Border.all(
                      color: AppColors.brandGreen.withValues(alpha: 0.5),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brandGreen.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.toll_rounded,
                    color: AppColors.brandGreen,
                    size: 42,
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),

                // Coin count badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x4, vertical: AppSpacing.x2),
                  decoration: BoxDecoration(
                    color: AppColors.brandGreen,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    '+${widget.coinsAwarded} Coins',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.black,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),

                Text(
                  title,
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.x2),

                Text(
                  subtitle,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.x5),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Awesome!'),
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
