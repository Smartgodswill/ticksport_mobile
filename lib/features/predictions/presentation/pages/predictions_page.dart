import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../data/models/transaction_model.dart';
import '../providers/predictions_provider.dart';
import '../widgets/prediction_detail_bottom_sheet.dart';
import '../widgets/purchase_detail_bottom_sheet.dart';
import '../widgets/swap_detail_bottom_sheet.dart';

class PredictionsPage extends ConsumerStatefulWidget {
  const PredictionsPage({super.key});

  @override
  ConsumerState<PredictionsPage> createState() => _PredictionsPageState();
}

class _PredictionsPageState extends ConsumerState<PredictionsPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(predictionsProvider.notifier).loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(predictionsProvider);
    final statusAsync = ref.watch(userStatusProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        automaticallyImplyLeading: false,
        actions: [
          statusAsync.when(
            data: (status) => Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.brandBlueSurface,
                    borderRadius: AppRadius.pillAll,
                    border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                       SvgPicture.asset(
                        'assets/images/svg/coinicon.svg',
                        width: 16,
                        height: 16,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${status.coinBalance}',
                        style: AppTextStyles.labelMedium.copyWith(color: AppColors.brandBlue, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            error: (error, stack) => const SizedBox(),
            loading: () => const SizedBox(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(predictionsProvider.notifier).refresh();
          ref.read(userStatusProvider.notifier).refresh();
        },
        color: AppColors.brandBlue,
        child: _buildBody(
          s: s,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
        ),
      ),
    );
  }

  Widget _buildBody({
    required TransactionsPageState s,
    required Color textPrimary,
    required Color textSecondary,
    required Color surfaceColor,
    required Color borderColor,
  }) {
    if (s.isLoading) {
      return _buildShimmerLoader(context, Theme.of(context).brightness == Brightness.dark);
    }

    if (s.error != null && s.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 40),
              const SizedBox(height: 12),
              Text('Failed to load transaction history', style: AppTextStyles.titleMedium.copyWith(color: textPrimary)),
              const SizedBox(height: 4),
              Text(s.error!, style: AppTextStyles.bodySmall.copyWith(color: textSecondary), textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    if (s.items.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height - 200,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.brandBlueSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.2)),
                ),
                child: const Icon(Icons.history_toggle_off_rounded, color: AppColors.brandBlue, size: 32),
              ),
              const SizedBox(height: 20),
              Text(
                'No Transactions Yet',
                style: AppTextStyles.titleLarge.copyWith(color: textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'All of your coin purchases, swaps to spin coins, and prediction stakes will appear here.',
                style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 116),
      itemCount: s.items.length + (s.hasMore ? 1 : 0),
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == s.items.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: s.isLoadingMore
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: AppColors.brandBlue, strokeWidth: 2.5),
                    )
                  : TextButton(
                      onPressed: () => ref.read(predictionsProvider.notifier).loadNextPage(),
                      child: const Text('Load More', style: TextStyle(color: AppColors.brandBlue)),
                    ),
            ),
          );
        }

        final tx = s.items[index];
        final dateStr = DateFormat('MMM d, y • HH:mm').format(tx.createdAt.toLocal());
        
        return GestureDetector(
          onTap: () => _handleOnTap(context, tx),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _buildTransactionIcon(tx),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tx.title,
                              style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildCoinBadge(tx),
                  ],
                ),
                const SizedBox(height: 8),
                _buildSubtitleRow(tx, textSecondary),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dateStr,
                      style: AppTextStyles.bodySmall.copyWith(color: textSecondary, fontSize: 11),
                    ),
                    _buildStatusBadge(tx),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleOnTap(BuildContext context, TransactionModel tx) {
    if (tx.type == 'STAKE_PREDICTION') {
      PredictionDetailBottomSheet.show(context, tx.id);
    } else if (tx.type == 'COIN_PURCHASE') {
      PurchaseDetailBottomSheet.show(context, tx);
    } else if (tx.type == 'COIN_SWAP') {
      SwapDetailBottomSheet.show(context, tx);
    }
  }

  Widget _buildTransactionIcon(TransactionModel tx) {
    IconData icon;
    Color color;

    if (tx.type == 'STAKE_PREDICTION') {
      icon = Icons.insights_outlined;
      color = AppColors.brandBlue;
    } else if (tx.type == 'COIN_PURCHASE') {
      icon = Icons.shopping_bag_rounded;
      color = AppColors.success;
    } else {
      icon = Icons.swap_horiz_rounded;
      color = AppColors.brandBlue;
    }

    return Icon(icon, color: color, size: 20);
  }

  Widget _buildCoinBadge(TransactionModel tx) {
    final isCredit = tx.coins > 0;
    final coinLabel = isCredit ? '+${tx.coins}' : '${tx.coins}';
    final isSwap = tx.type == 'COIN_SWAP';
    final labelColor = isSwap
        ? const Color(0xFFC0C0C0)
        : (isCredit
            ? AppColors.success
            : (tx.type == 'STAKE_PREDICTION' ? AppColors.brandBlue : AppColors.error));
    final badgeBg = isSwap
        ? const Color(0xFFC0C0C0).withValues(alpha: 0.1)
        : (isCredit ? AppColors.brandBlueSurface : AppColors.darkElevated.withValues(alpha: 0.1));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: labelColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          isSwap
              ? Image.asset(
                  'assets/images/png/spinicons.png',
                  width: 14,
                  height: 14,
                )
              : SvgPicture.asset(
                  'assets/images/svg/coinicon.svg',
                  width: 14,
                  height: 14,
                  fit: BoxFit.contain,
                ),
          const SizedBox(width: 4),
          Text(
            coinLabel,
            style: AppTextStyles.labelSmall.copyWith(color: labelColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitleRow(TransactionModel tx, Color textSecondary) {
    if (tx.type == 'STAKE_PREDICTION') {
      final predChoice = tx.metadata?['prediction'] as String? ?? '';
      final homeScore = tx.metadata?['homeScore'];
      final awayScore = tx.metadata?['awayScore'];
      final matchStatus = tx.metadata?['matchStatus'] as String?;
      final matchDateStr = tx.metadata?['matchDate'] as String?;

      String scoreStr = '';
      if (homeScore != null && awayScore != null) {
        scoreStr = ' • Score: $homeScore - $awayScore';
      }
      if (matchStatus != null && matchStatus.isNotEmpty) {
        scoreStr += ' ($matchStatus)';
      }

      String dateStr = '';
      if (matchDateStr != null) {
        try {
          final date = DateTime.parse(matchDateStr).toLocal();
          dateStr = 'Match: ${DateFormat('MMM d, y • HH:mm').format(date)}';
        } catch (_) {}
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Prediction: ', style: AppTextStyles.bodySmall.copyWith(color: textSecondary)),
              Flexible(
                child: Text(
                  _formatPredictionLabel(predChoice),
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.brandBlue, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              if (scoreStr.isNotEmpty)
                Text(
                  scoreStr,
                  style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
            ],
          ),
          if (dateStr.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              dateStr,
              style: AppTextStyles.bodySmall.copyWith(color: textSecondary, fontSize: 11),
            ),
          ],
        ],
      );
    } else if (tx.type == 'COIN_PURCHASE') {
      final amountPaid = tx.amount != null ? '\$${tx.amount!.toStringAsFixed(2)}' : '';
      return Text(
        'Store Purchase • $amountPaid USD',
        style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
      );
    } else {
      final spinCoins = tx.metadata?['spinCoinsReceived'] ?? tx.coins.abs();
      return Text(
        'Exchanged for $spinCoins Spin Coins',
        style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
      );
    }
  }

  Widget _buildStatusBadge(TransactionModel tx) {
    Color color;
    String status = tx.status;

    if (tx.type == 'STAKE_PREDICTION') {
      switch (status.toUpperCase()) {
        case 'WON':
          color = AppColors.success;
          break;
        case 'LOST':
          color = AppColors.error;
          break;
        case 'VOID':
          color = AppColors.warning;
          break;
        case 'PENDING':
        default:
          color = AppColors.warning;
          break;
      }
    } else {
      color = AppColors.success;
      status = 'COMPLETED';
    }

    return Text(
      status.toUpperCase(),
      style: AppTextStyles.labelSmall.copyWith(
        color: color,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.1,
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
        if (pred.length > 25) {
          return '${pred.substring(0, 25)}...';
        }
        return pred;
    }
  }

  Widget _buildShimmerLoader(BuildContext context, bool isDark) {
    final baseColor = isDark ? const Color(0xFF0F1722) : const Color(0xFFE8ECF2);
    final highlightColor = isDark ? const Color(0xFF1E2836) : const Color(0xFFF4F6F9);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 116),
        itemCount: 5,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 130,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 58,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: 220,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 100,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      width: 64,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
