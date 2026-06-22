import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:ticksport/features/predictions/data/models/transaction_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';

class SwapDetailBottomSheet extends StatelessWidget {
  final TransactionModel transaction;

  const SwapDetailBottomSheet({super.key, required this.transaction});

  static Future<void> show(BuildContext context, TransactionModel transaction) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SwapDetailBottomSheet(transaction: transaction),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    final dateStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(transaction.createdAt.toLocal());
    final swappedAmount = transaction.coins.abs();
    final spinCoinsReceived = transaction.metadata?['spinCoinsReceived'] ?? swappedAmount;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.58,
        minChildSize: 0.35,
        maxChildSize: 0.8,
        expand: false,
        builder: (_, scrollCtrl) {
          return SingleChildScrollView(
            controller: scrollCtrl,
            padding: EdgeInsets.fromLTRB(20, 0, 20, 40 + bottomPad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHandle(isDark),
                
                // Swap Header
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.brandGreen.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.brandGreen.withValues(alpha: 0.2)),
                        ),
                        child: const Icon(Icons.swap_horiz_rounded, color: AppColors.brandGreen, size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Coin Swap Successful',
                        style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Conversion Transaction',
                        style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Card details showing debit and credit
                _buildSwapSummaryCard(isDark, swappedAmount, spinCoinsReceived),
                const SizedBox(height: 20),

                // Row Details list
                _buildDetailRow('Transaction Type', 'Wallet to Spin Conversion', textPrimary, textSecondary, borderColor),
                _buildDetailRow('Coins Deducted', '$swappedAmount in-app coins', textPrimary, textSecondary, borderColor),
                _buildDetailRow('Coins Credited', '$spinCoinsReceived spin coins', textPrimary, textSecondary, borderColor),
                _buildDetailRow('Transaction ID', transaction.id, textPrimary, textSecondary, borderColor),
                _buildDetailRow('Reference Reference', transaction.metadata?['reference'] ?? 'N/A', textPrimary, textSecondary, borderColor),
                _buildDetailRow('Date & Time', dateStr, textPrimary, textSecondary, borderColor),
                _buildDetailRow(
                  'Status',
                  transaction.status.toUpperCase(),
                  AppColors.brandGreen,
                  textSecondary,
                  borderColor,
                  isBoldValue: true,
                ),
                const SizedBox(height: 24),

                // Footnote description
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF161A22) : AppColors.lightElevated,
                    borderRadius: AppRadius.mdAll,
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.brandGreen, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'You swapped your standard in-app coins for spin game coins. The in-app coins were debited from your standard wallet, and the equivalent amount was added to your spin balance.',
                          style: AppTextStyles.bodySmall.copyWith(color: textSecondary, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHandle(bool isDark) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          borderRadius: AppRadius.pillAll,
        ),
      ),
    );
  }

  Widget _buildSwapSummaryCard(bool isDark, int swapped, dynamic received) {
    final surfaceColor = isDark ? const Color(0xFF161A22) : AppColors.lightElevated;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Swapped Out',
                  style: AppTextStyles.bodySmall.copyWith(color: textSecondary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/images/svg/coinicon.svg',
                      width: 16,
                      height: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '-$swapped',
                      style: AppTextStyles.titleMedium.copyWith(color: AppColors.error, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Standard Coins',
                  style: AppTextStyles.labelSmall.copyWith(color: textSecondary, fontSize: 10),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_rounded, color: AppColors.brandGreen, size: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Swapped In',
                  style: AppTextStyles.bodySmall.copyWith(color: textSecondary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/png/spinicons.png',
                      width: 16,
                      height: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+$received',
                      style: AppTextStyles.titleMedium.copyWith(color: const Color(0xFFC0C0C0), fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Spin Coins',
                  style: AppTextStyles.labelSmall.copyWith(color: textSecondary, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    Color valueColor,
    Color labelColor,
    Color borderCol, {
    bool isBoldValue = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderCol, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium.copyWith(color: labelColor, fontWeight: FontWeight.w500)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.bodyMedium.copyWith(
                color: valueColor,
                fontWeight: isBoldValue ? FontWeight.bold : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
