import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:ticksport/features/predictions/data/models/transaction_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';

class PurchaseDetailBottomSheet extends StatelessWidget {
  final TransactionModel transaction;

  const PurchaseDetailBottomSheet({super.key, required this.transaction});

  static Future<void> show(BuildContext context, TransactionModel transaction) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PurchaseDetailBottomSheet(transaction: transaction),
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
    final purchaseAmount = transaction.amount != null ? '\$${transaction.amount!.toStringAsFixed(2)}' : 'N/A';
    final storeName = 'Google Play Store'; // standard store channel

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.55,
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
                
                // Purchase Header
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
                        ),
                        child: const Icon(Icons.shopping_bag_rounded, color: AppColors.success, size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Coin Purchase Successful',
                        style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Credit Transaction',
                        style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Card details
                _buildCoinsReceivedCard(isDark),
                const SizedBox(height: 16),

                // Row Details list
                _buildDetailRow('Transaction Type', 'Store Purchase', textPrimary, textSecondary, borderColor),
                _buildDetailRow('Paid via Store', storeName, textPrimary, textSecondary, borderColor),
                _buildDetailRow('Store Price', '$purchaseAmount USD', textPrimary, textSecondary, borderColor),
                _buildDetailRow('Transaction ID', transaction.id, textPrimary, textSecondary, borderColor),
                _buildDetailRow('Reference ID', transaction.metadata?['reference'] ?? 'N/A', textPrimary, textSecondary, borderColor),
                _buildDetailRow('Date & Time', dateStr, textPrimary, textSecondary, borderColor),
                _buildDetailRow(
                  'Status',
                  transaction.status.toUpperCase(),
                  AppColors.success,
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
                      const Icon(Icons.info_outline_rounded, color: AppColors.success, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your store purchase has been verified and processed by the system. The coins have been credited to your standard wallet balance.',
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

  Widget _buildCoinsReceivedCard(bool isDark) {
    final surfaceColor = isDark ? const Color(0xFF0D251C) : AppColors.brandGreenSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.brandGreen.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'COINS ADDED',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.brandGreen,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/svg/coinicon.svg',
                width: 20,
                height: 20,
              ),
              const SizedBox(width: 6),
              Text(
                '+${transaction.coins}',
                style: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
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
