import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../matches/presentation/widgets/team_logo.dart';
import '../../data/models/prediction_model.dart';
import '../../data/models/transaction_model.dart';
import '../providers/predictions_provider.dart';

class PredictionDetailBottomSheet extends ConsumerStatefulWidget {
  final String predictionId;

  const PredictionDetailBottomSheet({super.key, required this.predictionId});

  static Future<void> show(BuildContext context, String predictionId) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PredictionDetailBottomSheet(predictionId: predictionId),
    );
  }

  static Future<void> showFromTransaction(BuildContext context, TransactionModel tx) {
    final predId = tx.metadata?['predictionId']?.toString() ??
        tx.metadata?['prediction_id']?.toString() ??
        tx.id;
    return show(context, predId);
  }

  @override
  ConsumerState<PredictionDetailBottomSheet> createState() => _PredictionDetailBottomSheetState();
}

class _PredictionDetailBottomSheetState extends ConsumerState<PredictionDetailBottomSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.invalidate(predictionDetailProvider(widget.predictionId));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(predictionDetailProvider(widget.predictionId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollCtrl) {
          return detailAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.brandBlue),
            ),
            error: (err, stack) => SingleChildScrollView(
              controller: scrollCtrl,
              padding: EdgeInsets.fromLTRB(20, 0, 20, 40 + bottomPad),
              child: Column(
                children: [
                  _buildHandle(isDark),
                  const SizedBox(height: 40),
                  const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
                  const SizedBox(height: 16),
                  Text('Failed to load transaction details', style: AppTextStyles.titleMedium.copyWith(color: textPrimary)),
                  const SizedBox(height: 8),
                  Text(err.toString(), style: AppTextStyles.bodySmall.copyWith(color: textSecondary), textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(predictionDetailProvider(widget.predictionId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (detail) {
              return SingleChildScrollView(
                controller: scrollCtrl,
                padding: EdgeInsets.fromLTRB(20, 0, 20, 40 + bottomPad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHandle(isDark),
                    
                    // Match header
                    _MatchHeader(detail: detail, isDark: isDark),
                    const SizedBox(height: 24),

                    // Staked odds and pick card
                    _buildPickInfo(detail, isDark),
                    const SizedBox(height: 16),

                    // Staking stake details & outcome
                    _buildFinancialSummary(detail, isDark),
                    const SizedBox(height: 20),

                    // Details list
                    _buildDetailsList(detail, isDark),
                    const SizedBox(height: 24),

                    // Settle description/info card
                    _buildInfoCard(detail, isDark),
                  ],
                ),
              );
            },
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

  Widget _buildPickInfo(PredictionModel detail, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                colors: [Color(0xFF0A1C30), Color(0xFF050E18)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [AppColors.brandBlue.withValues(alpha: 0.08), Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.brandBlue.withValues(alpha: isDark ? 0.3 : 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR PICK',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.brandBlue,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatPredictionLabel(detail.prediction),
                  style: AppTextStyles.titleLarge.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (detail.odds != null) ...[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'MATCH RATIO',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.brandBlue,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${detail.odds}',
                  style: AppTextStyles.titleLarge.copyWith(
                    color: AppColors.brandBlue,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFinancialSummary(PredictionModel detail, bool isDark) {
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final surfaceColor = isDark ? const Color(0xFF161A22) : AppColors.lightElevated;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final isCompleted = detail.status != 'PENDING';
    final coinsWon = detail.coinsWon ?? 0;
    final potential = detail.potentialReturn ?? (detail.coinsStaked + 20);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: borderCol),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Committed Coins',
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
                      '${detail.coinsStaked}',
                      style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(height: 32, width: 1, color: borderCol),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  isCompleted ? 'Returned Coins' : 'Potential Return',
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
                      isCompleted ? '$coinsWon' : '$potential',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: _getOutcomeColor(detail),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsList(PredictionModel detail, bool isDark) {
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final stakedTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(detail.createdAt.toLocal());
    final statusColor = _getStatusColor(detail.status);

    return Column(
      children: [
        _buildDetailRow('Transaction ID', detail.id, textPrimary, textSecondary, borderCol),
        _buildDetailRow(
          'Staking Status',
          detail.status,
          statusColor,
          textSecondary,
          borderCol,
          isBoldValue: true,
        ),
        _buildDetailRow('Submitted On', stakedTime, textPrimary, textSecondary, borderCol),
        if (detail.matchDate != null)
          _buildDetailRow(
            'Match Date',
            DateFormat('yyyy-MM-dd HH:mm').format(detail.matchDate!.toLocal()),
            textPrimary,
            textSecondary,
            borderCol,
          ),
        if (detail.matchStatus != null)
          _buildDetailRow('Match Status', detail.matchStatus!, textPrimary, textSecondary, borderCol),
      ],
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

  Widget _buildInfoCard(PredictionModel detail, bool isDark) {
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final surfaceColor = isDark ? const Color(0xFF161A22) : AppColors.lightElevated;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    String infoText = '';
    switch (detail.status.toUpperCase()) {
      case 'PENDING':
        infoText = 'This prediction is pending. If your pick is correct when the match finishes, you will receive your committed coins plus an additional 20 coin bonus.';
        break;
      case 'WON':
        infoText = 'Congratulations! Your prediction was correct. Your committed coins along with a 20 coin bonus have been credited to your balance.';
        break;
      case 'LOST':
        infoText = 'This prediction was settled as lost. Better luck next time!';
        break;
      case 'VOID':
        infoText = 'This match was cancelled, postponed, or voided. Your committed coins have been fully refunded back to your balance.';
        break;
      default:
        infoText = 'Status update details will appear here.';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: borderCol),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: _getStatusColor(detail.status), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              infoText,
              style: AppTextStyles.bodySmall.copyWith(color: textSecondary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPredictionLabel(String pred) {
    switch (pred.toUpperCase()) {
      case 'HOME_WIN':
      case 'HOME':
        return 'Home Win';
      case 'AWAY_WIN':
      case 'AWAY':
        return 'Away Win';
      case 'DRAW':
        return 'Draw';
      default:
        return pred;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'WON':
        return AppColors.success;
      case 'LOST':
        return AppColors.error;
      case 'VOID':
        return AppColors.warning;
      case 'PENDING':
      default:
        return AppColors.warning;
    }
  }

  Color _getOutcomeColor(PredictionModel detail) {
    if (detail.status == 'PENDING') {
      return AppColors.warning;
    }
    if (detail.status == 'WON') {
      return AppColors.success;
    }
    if (detail.status == 'VOID') {
      return AppColors.warning;
    }
    return AppColors.error;
  }
}

class _MatchHeader extends StatelessWidget {
  final PredictionModel detail;
  final bool isDark;

  const _MatchHeader({required this.detail, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final homeName = detail.homeTeamName ?? 'Home Team';
    final awayName = detail.awayTeamName ?? 'Away Team';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  TeamLogo(url: detail.homeTeamLogo, size: 52),
                  const SizedBox(height: 8),
                  Text(
                    homeName,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              children: [
                if (detail.homeScore != null && detail.awayScore != null)
                  Text(
                    '${detail.homeScore} - ${detail.awayScore}',
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: AppColors.brandBlue,
                      fontWeight: FontWeight.w900,
                    ),
                  )
                else
                  Text(
                    'VS',
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: AppColors.brandBlue,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                if (detail.matchStatus != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.brandBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      detail.matchStatus!.toUpperCase(),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.brandBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Expanded(
              child: Column(
                children: [
                  TeamLogo(url: detail.awayTeamLogo, size: 52),
                  const SizedBox(height: 8),
                  Text(
                    awayName,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          detail.match,
          style: AppTextStyles.labelSmall.copyWith(color: textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
