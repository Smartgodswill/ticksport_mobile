import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../config/routes/route_names.dart';
import '../../../matches/domain/entities/match_entity.dart';
import '../../../matches/presentation/widgets/team_logo.dart';
import '../providers/ai_predictions_provider.dart';
import '../../data/models/ai_prediction_model.dart';
import 'prediction_bar_chart.dart';

class AiPredictionBottomSheet extends ConsumerStatefulWidget {
  final MatchEntity match;

  const AiPredictionBottomSheet({super.key, required this.match});

  static Future<void> show(BuildContext context, MatchEntity match) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      elevation: 0,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (_) => AiPredictionBottomSheet(match: match),
    );
  }

  @override
  ConsumerState<AiPredictionBottomSheet> createState() =>
      _AiPredictionBottomSheetState();
}

class _AiPredictionBottomSheetState
    extends ConsumerState<AiPredictionBottomSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchPrediction());
  }

  void _fetchPrediction() {
    final m = widget.match;
    final localTime = m.kickoffTime.toLocal();
    ref.read(generateAiPredictionNotifierProvider.notifier).generatePrediction(
          matchId: m.id,
          homeTeam: m.homeTeamName,
          awayTeam: m.awayTeamName,
          date: DateFormat('yyyy-MM-dd').format(localTime),
          time: DateFormat('HH:mm').format(localTime),
        );
  }

  @override
  void dispose() {
    ref.read(generateAiPredictionNotifierProvider.notifier).reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(generateAiPredictionNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Translucent colors for glassmorphic surface
    final surfaceColor = isDark 
        ? const Color(0xE50B101E) 
        : const Color(0xEAF3F7FA);
        
    final borderColor = isDark 
        ? const Color(0xFF00E5FF).withValues(alpha: 0.18) 
        : const Color(0xFF0072FF).withValues(alpha: 0.1);
        
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
        child: Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
            border: Border(
              top: BorderSide(color: borderColor, width: 1.5),
              left: BorderSide(color: borderColor, width: 0.5),
              right: BorderSide(color: borderColor, width: 0.5),
            ),
          ),
          child: DraggableScrollableSheet(
            initialChildSize: 0.92,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder: (_, scrollCtrl) {
              return SingleChildScrollView(
                controller: scrollCtrl,
                padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomPad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4.5,
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.white.withValues(alpha: 0.15) 
                              : Colors.black.withValues(alpha: 0.08),
                          borderRadius: AppRadius.pillAll,
                        ),
                      ),
                    ),

                    // Match header — always visible immediately
                    _MatchHeader(match: widget.match, isDark: isDark),
                    const SizedBox(height: 20),

                    if (state.isLoading) ...[
                      _ShimmerSkeleton(isDark: isDark),
                    ] else if (state.error != null) ...[
                      _ErrorView(
                        error: state.error!,
                        isDark: isDark,
                        onRetry: _fetchPrediction,
                      ),
                    ] else if (state.result != null) ...[
                      _ResultBody(
                        result: state.result!,
                        isDark: isDark,
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Match header ─────────────────────────────────────────────────────────────

class _MatchHeader extends StatelessWidget {
  final MatchEntity match;
  final bool isDark;

  const _MatchHeader({required this.match, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final localTime = match.kickoffTime.toLocal();
    final dateStr =
        DateFormat('d MMM · HH:mm').format(localTime);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  TeamLogo(url: match.homeTeamLogo, size: 52),
                  const SizedBox(height: 8),
                  Text(
                    match.homeTeamName,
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
                Text(
                  'VS',
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateStr,
                  style: AppTextStyles.labelSmall.copyWith(
                      color: textSecondary),
                ),
              ],
            ),
            Expanded(
              child: Column(
                children: [
                  TeamLogo(url: match.awayTeamLogo, size: 52),
                  const SizedBox(height: 8),
                  Text(
                    match.awayTeamName,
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
        const SizedBox(height: 4),
        Text(
          match.leagueName,
          style: AppTextStyles.labelSmall.copyWith(color: textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ── Shimmer loading skeleton ──────────────────────────────────────────────────

class _ShimmerSkeleton extends StatelessWidget {
  final bool isDark;
  const _ShimmerSkeleton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final base =
        isDark ? AppColors.darkElevated : AppColors.lightElevated;
    final highlight =
        isDark ? AppColors.darkOverlay : AppColors.lightOverlay;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Subheader
          Center(
            child: Container(
              height: 14,
              width: 160,
              decoration: BoxDecoration(
                color: base,
                borderRadius: AppRadius.smAll,
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Bar placeholders
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _BarSkeleton(height: 90, base: base),
              const SizedBox(width: 8),
              _BarSkeleton(height: 55, base: base),
              const SizedBox(width: 8),
              _BarSkeleton(height: 70, base: base),
            ],
          ),
          const SizedBox(height: 24),
          // Text line skeletons
          Container(
            height: 12,
            decoration: BoxDecoration(
              color: base,
              borderRadius: AppRadius.smAll,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 12,
            width: double.infinity,
            decoration: BoxDecoration(
              color: base,
              borderRadius: AppRadius.smAll,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 12,
            width: 200,
            decoration: BoxDecoration(
              color: base,
              borderRadius: AppRadius.smAll,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'AI is analyzing ${_shimmerHomeTeam ?? ''}...',
              style: AppTextStyles.labelSmall.copyWith(
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.lightTextTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? get _shimmerHomeTeam => null;
}

class _BarSkeleton extends StatelessWidget {
  final double height;
  final Color base;

  const _BarSkeleton({required this.height, required this.base});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: height,
            decoration: BoxDecoration(
              color: base,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 10,
            decoration: BoxDecoration(
              color: base,
              borderRadius: AppRadius.smAll,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Full result body ──────────────────────────────────────────────────────────

class _ResultBody extends StatelessWidget {
  final GenerateAiPredictionResult result;
  final bool isDark;

  const _ResultBody({required this.result, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final r = result.result;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final dividerColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section title
        Center(
          child: Text(
            'AI WIN PREDICTION',
            style: AppTextStyles.chip.copyWith(
              color: AppColors.brandBlue,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Bar chart
        PredictionBarChart(
          homeWin: r.homeTeam.winProbability,
          draw: r.drawProbability,
          awayWin: r.awayTeam.winProbability,
          prediction: r.prediction,
          homeRecentForm: r.homeTeam.recentForm,
          awayRecentForm: r.awayTeam.recentForm,
        ),
        const SizedBox(height: 20),

        // Confidence badge
        _ConfidenceBadge(confidence: r.confidence, isDark: isDark),
        const SizedBox(height: 16),

        Divider(height: 1, color: dividerColor),
        const SizedBox(height: 16),

        // Analysis
        _Section(
          icon: Icons.description_outlined,
          title: 'Analysis',
          isDark: isDark,
          child: Text(
            r.analysis,
            style: AppTextStyles.bodyMedium
                .copyWith(color: textSecondary, height: 1.6),
          ),
        ),
        const SizedBox(height: 16),

        Divider(height: 1, color: dividerColor),
        const SizedBox(height: 16),

        // Key factors
        if (r.keyFactors.isNotEmpty) ...[
          _Section(
            icon: Icons.bolt_rounded,
            title: 'Key Factors',
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: r.keyFactors
                  .map((f) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: AppColors.brandBlue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                f,
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: dividerColor),
          const SizedBox(height: 16),
        ],

        // Head-to-head
        if (r.headToHeadSummary.isNotEmpty) ...[
          _Section(
            icon: Icons.compare_arrows_rounded,
            title: 'Head-to-Head',
            isDark: isDark,
            child: Text(
              r.headToHeadSummary,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: dividerColor),
          const SizedBox(height: 16),
        ],

        // Coins footer
        _CoinsFooter(
          coinsUsed: result.coinsUsed,
          remainingBalance: result.remainingBalance,
          isDark: isDark,
        ),
      ],
    );
  }
}

// ── Confidence badge ──────────────────────────────────────────────────────────

class _ConfidenceBadge extends StatelessWidget {
  final String confidence;
  final bool isDark;

  const _ConfidenceBadge({required this.confidence, required this.isDark});

  @override
  Widget build(BuildContext context) {
    Color color;
    int dots;
    switch (confidence.toUpperCase()) {
      case 'HIGH':
        color = AppColors.success;
        dots = 3;
      case 'MEDIUM':
        color = AppColors.warning;
        dots = 2;
      default:
        color = AppColors.error;
        dots = 1;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Confidence: $confidence',
            style: AppTextStyles.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: List.generate(
              3,
              (i) => Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i < dots
                        ? color
                        : color.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section wrapper ───────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  final bool isDark;

  const _Section({
    required this.icon,
    required this.title,
    required this.child,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.brandBlue),
            const SizedBox(width: 6),
            Text(
              title,
              style: AppTextStyles.labelLarge.copyWith(
                color: textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

// ── Coins footer ──────────────────────────────────────────────────────────────

class _CoinsFooter extends StatelessWidget {
  final int coinsUsed;
  final int remainingBalance;
  final bool isDark;

  const _CoinsFooter({
    required this.coinsUsed,
    required this.remainingBalance,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkElevated
            : AppColors.lightElevated,
        borderRadius: AppRadius.lgAll,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Used: $coinsUsed 🪙',
            style: AppTextStyles.labelMedium.copyWith(
              color: textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              width: 1,
              height: 14,
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          Text(
            'Balance: $remainingBalance 🪙',
            style: AppTextStyles.labelMedium.copyWith(
              color: textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Error view ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String error;
  final bool isDark;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.error,
    required this.isDark,
    required this.onRetry,
  });

  bool get _isInsufficientCoins =>
      error.toLowerCase().contains('coin') ||
      error.toLowerCase().contains('insufficient') ||
      error.toLowerCase().contains('balance');

  @override
  Widget build(BuildContext context) {
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            _isInsufficientCoins
                ? Icons.toll_rounded
                : Icons.error_outline_rounded,
            size: 48,
            color: AppColors.brandBlue,
          ),
          const SizedBox(height: 16),
          Text(
            _isInsufficientCoins
                ? 'Insufficient coins'
                : 'Prediction failed',
            style: AppTextStyles.headlineSmall.copyWith(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _isInsufficientCoins
                ? 'Top up your balance to get AI predictions.'
                : 'Something went wrong. Please try again.',
            style: AppTextStyles.bodyMedium
                .copyWith(color: textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (_isInsufficientCoins) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push(RouteNames.packages);
                },
                child: const Text('Buy Coins'),
              ),
            ),
          ] else ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onRetry,
                child: const Text('Try Again'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
