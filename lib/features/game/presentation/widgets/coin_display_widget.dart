import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class CoinDisplayWidget extends StatelessWidget {
  final int coins;
  final int freeSpins;
  final bool canSpinFree;
  final int bubbleCoins;
  final VoidCallback? onBubbleTap;

  const CoinDisplayWidget({
    super.key,
    required this.coins,
    required this.freeSpins,
    required this.canSpinFree,
    required this.bubbleCoins,
    this.onBubbleTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── 1. Spin Coins ──────────────────────────────────────────
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC0C0C0).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(5),
                  child: Image.asset(
                    'assets/images/png/spinicons.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Spin Coins',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: textSecondary,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '$coins',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Divider 1
          Container(
            height: 32,
            width: 1,
            color: borderColor,
            margin: const EdgeInsets.symmetric(horizontal: 4),
          ),

          // ── 2. Free Spin ───────────────────────────────────────────
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: canSpinFree
                        ? AppColors.brandBlue.withValues(alpha: 0.15)
                        : const Color(0xFF27272A),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.autorenew_rounded,
                    color: canSpinFree ? AppColors.brandBlue : textSecondary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Free Spin',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: textSecondary,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        canSpinFree
                            ? 'Available'
                            : (freeSpins > 0 ? '$freeSpins Left' : 'Used'),
                        style: AppTextStyles.titleSmall.copyWith(
                          color: canSpinFree ? AppColors.brandBlue : textSecondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Divider 2
          Container(
            height: 32,
            width: 1,
            color: borderColor,
            margin: const EdgeInsets.symmetric(horizontal: 4),
          ),

          // ── 3. Bubble Coin ─────────────────────────────────────────
          Expanded(
            child: InkWell(
              onTap: onBubbleTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.lightBlueAccent.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.lightBlueAccent.withValues(alpha: 0.4),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '🫧',
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Bubble Coin',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: textSecondary,
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '$bubbleCoins',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: Colors.lightBlueAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
