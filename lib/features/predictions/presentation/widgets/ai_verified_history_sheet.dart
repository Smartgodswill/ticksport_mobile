import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../ai_chat/presentation/pages/ai_chat_page.dart';
import '../../../matches/domain/entities/match_entity.dart';
import '../../data/models/ai_performance_model.dart';
import '../providers/ai_performance_provider.dart';

class AiVerifiedHistorySheet extends ConsumerStatefulWidget {
  const AiVerifiedHistorySheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AiVerifiedHistorySheet(),
    );
  }

  @override
  ConsumerState<AiVerifiedHistorySheet> createState() => _AiVerifiedHistorySheetState();
}

class _AiVerifiedHistorySheetState extends ConsumerState<AiVerifiedHistorySheet> {
  int _selectedTab = 0; // 0 = Active Radar, 1 = Verified History

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final summaryAsync = ref.watch(aiPerformanceSummaryProvider);
    final upcomingAsync = ref.watch(aiUpcomingForecastsProvider);
    final historyAsync = ref.watch(aiVerifiedHistoryProvider(null));

    final upcomingList = upcomingAsync.valueOrNull ?? [];
    final historyList = historyAsync.valueOrNull ?? [];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: BoxDecoration(
        color: bgCol.withValues(alpha: 0.98),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(
            color: borderCol,
            width: 1.5,
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Drag Handle ───────────────────────────────────────────────
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkOverlay : AppColors.lightOverlay,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // ── Header: Title & Close ──────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.psychology_rounded, color: AppColors.info, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Sports Intelligence Center',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: textPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                        Text(
                          'Data-backed tactical previews & verified track record',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: textSecondary, size: 20),
                      onPressed: () => Navigator.pop(context),
                      splashRadius: 20,
                    ),
                  ],
                ),
              ),

              // ── Top Summary Metric Strip ──────────────────────────────────
              summaryAsync.when(
                data: (summary) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderCol),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSummaryItem(
                          label: 'FREE SPOTLIGHT',
                          value: upcomingList.isNotEmpty ? '1 ACTIVE' : '0',
                          valueColor: AppColors.info,
                          isDark: isDark,
                        ),
                        _buildDivider(isDark),
                        _buildSummaryItem(
                          label: 'PRO LOCKS',
                          value: upcomingList.length > 1 ? '${upcomingList.length - 1} MATCHES' : '0',
                          valueColor: textPrimary,
                          isDark: isDark,
                        ),
                        _buildDivider(isDark),
                        _buildSummaryItem(
                          label: 'AI ACCURACY',
                          value: summary.hasData ? '${summary.accuracyRate.toStringAsFixed(1)}%' : 'Live Radar',
                          valueColor: AppColors.success,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 8),

              // ── Segmented Tab Selector ────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: borderCol),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedTab = 0);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: _selectedTab == 0
                                  ? (isDark ? AppColors.darkSurface : AppColors.white)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                              border: _selectedTab == 0 ? Border.all(color: borderCol) : null,
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  size: 15,
                                  color: _selectedTab == 0 ? AppColors.info : textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Active Radar (${upcomingList.length})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: _selectedTab == 0 ? FontWeight.w800 : FontWeight.w600,
                                    color: _selectedTab == 0 ? textPrimary : textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedTab = 1);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: _selectedTab == 1
                                  ? (isDark ? AppColors.darkSurface : AppColors.white)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                              border: _selectedTab == 1 ? Border.all(color: borderCol) : null,
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.verified_rounded,
                                  size: 14,
                                  color: _selectedTab == 1 ? AppColors.success : textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Verified History (${historyList.length})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: _selectedTab == 1 ? FontWeight.w800 : FontWeight.w600,
                                    color: _selectedTab == 1 ? textPrimary : textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // ── Tab Content: List of Cards ────────────────────────────────
              Expanded(
                child: _selectedTab == 0
                    ? _buildActiveRadarTab(upcomingAsync, isDark, textPrimary, textSecondary, borderCol)
                    : _buildVerifiedHistoryTab(historyAsync, isDark, textPrimary, textSecondary, borderCol),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tab 1: Active Radar (1 Free Spotlight + Pro Locks with AI Chat Deep Link) ──
  Widget _buildActiveRadarTab(
    AsyncValue<List<AiMatchForecast>> upcomingAsync,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
    Color borderCol,
  ) {
    return upcomingAsync.when(
      data: (forecasts) {
        if (forecasts.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sports_soccer_rounded, size: 44, color: AppColors.info),
                  const SizedBox(height: 12),
                  Text(
                    'No Upcoming Matches Scheduled',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'AI pre-match predictions appear automatically before upcoming top-flight fixtures.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          itemCount: forecasts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final f = forecasts[i];
            final isFreeSpotlight = i == 0;

            if (isFreeSpotlight) {
              return _FreeSpotlightCard(
                forecast: f,
                isDark: isDark,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                borderCol: borderCol,
              );
            }

            return _ProLockedForecastCard(
              forecast: f,
              isDark: isDark,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              borderCol: borderCol,
              onUnlockPressed: () => _navigateToAiChat(context, f),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.info)),
      error: (e, _) => Center(child: Text('Failed to load forecasts: $e', style: TextStyle(color: textSecondary))),
    );
  }

  void _navigateToAiChat(BuildContext context, AiMatchForecast f) {
    HapticFeedback.mediumImpact();
    Navigator.pop(context); // Dismiss sheet first

    final matchEntity = MatchEntity(
      id: f.fixtureId.toString(),
      leagueName: f.leagueName ?? 'Soccer',
      leagueLogo: f.leagueLogo,
      homeTeamName: f.homeTeam,
      homeTeamLogo: f.homeLogo,
      awayTeamName: f.awayTeam,
      awayTeamLogo: f.awayLogo,
      kickoffTime: f.kickoffAt,
      status: MatchStatus.upcoming,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AiChatPage(match: matchEntity),
      ),
    );
  }

  // ── Tab 2: Verified History ────────────────────────────────────────────────
  Widget _buildVerifiedHistoryTab(
    AsyncValue<List<AiVerifiedPick>> historyAsync,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
    Color borderCol,
  ) {
    return historyAsync.when(
      data: (history) {
        if (history.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.radar_rounded, size: 36, color: AppColors.info),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'AI Match Radar Active',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'The model is currently tracking upcoming fixtures. Verified accuracy scorecards are recorded automatically as final whistles blow.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: textSecondary, height: 1.4),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          itemCount: history.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final p = history[i];
            final isWon = p.status == 'WON';
            final isVoid = p.status == 'VOID';

            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        p.leagueName ?? 'Match',
                        style: TextStyle(color: textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isWon
                              ? AppColors.success.withValues(alpha: 0.18)
                              : (isVoid ? Colors.grey.withValues(alpha: 0.2) : AppColors.error.withValues(alpha: 0.18)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isWon ? 'ACCURATE' : (isVoid ? 'VOID' : 'INCORRECT'),
                          style: TextStyle(
                            color: isWon ? AppColors.success : (isVoid ? Colors.grey : AppColors.error),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${p.homeTeam} vs ${p.awayTeam}',
                    style: TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Forecast: ${p.pick} • Final: ${p.scoreline ?? '-'}',
                    style: TextStyle(color: textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.info)),
      error: (e, _) => Center(child: Text('Failed to load history: $e', style: TextStyle(color: textSecondary))),
    );
  }

  Widget _buildSummaryItem({
    required String label,
    required String value,
    required Color valueColor,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
    );
  }
}

// ── 1. Free Spotlight Card (Only for 1 Match) ─────────────────────────────────

class _FreeSpotlightCard extends StatelessWidget {
  final AiMatchForecast forecast;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderCol;

  const _FreeSpotlightCard({
    required this.forecast,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderCol,
  });

  @override
  Widget build(BuildContext context) {
    final prob = forecast.winProbability.clamp(0, 100);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.info.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top Row: Free Badge & League ───────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.info.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Text(
                      '⭐ FREE SPOTLIGHT',
                      style: TextStyle(
                        color: AppColors.info,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    forecast.leagueName ?? 'Match Forecast',
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.schedule_rounded, size: 12, color: textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'Kickoff: ${_formatDate(forecast.kickoffAt)}',
                    style: TextStyle(color: textSecondary, fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── Match Name ────────────────────────────────────────────────────
          Text(
            '${forecast.homeTeam} vs ${forecast.awayTeam}',
            style: TextStyle(
              color: textPrimary,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),

          // ── Forecast Pill & Probability ───────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded, size: 13, color: AppColors.warning),
                    const SizedBox(width: 4),
                    Text(
                      'Forecast: ${forecast.forecast}',
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '${prob.toInt()}% Model Prob',
                style: const TextStyle(
                  color: AppColors.info,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Linear Progress ───────────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: prob / 100.0,
              minHeight: 5,
              backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.info),
            ),
          ),
          const SizedBox(height: 10),

          // ── Tactical Insights ─────────────────────────────────────────────
          if (forecast.tacticalReasons.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: forecast.tacticalReasons.take(2).map((reason) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(color: AppColors.info, fontWeight: FontWeight.bold, fontSize: 11.5)),
                        Expanded(
                          child: Text(
                            reason,
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 11.5,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            'Daily free sample powered by Predict AI. Full match intelligence unlocked in AI Chat.',
            style: TextStyle(
              fontSize: 10,
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = dt.difference(now);
    if (diff.inDays > 0) return 'in ${diff.inDays}d';
    if (diff.inHours > 0) return 'in ${diff.inHours}h';
    return 'Starting soon';
  }
}

// ── 2. Pro Locked Forecast Card (Funnels into AI Chat) ─────────────────────────

class _ProLockedForecastCard extends StatelessWidget {
  final AiMatchForecast forecast;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderCol;
  final VoidCallback onUnlockPressed;

  const _ProLockedForecastCard({
    required this.forecast,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderCol,
    required this.onUnlockPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top Row: League & Kickoff ─────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  forecast.leagueName ?? 'Match Forecast',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.schedule_rounded, size: 12, color: textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'Kickoff: ${_formatDate(forecast.kickoffAt)}',
                    style: TextStyle(color: textSecondary, fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Match Title ───────────────────────────────────────────────────
          Text(
            '${forecast.homeTeam} vs ${forecast.awayTeam}',
            style: TextStyle(
              color: textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),

          // ── Locked Analysis Funnel Box ────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: borderCol,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'AI Tactical Breakdown, projected scoreline & matchup analysis generated.',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onUnlockPressed,
                    icon: const Icon(Icons.bolt_rounded, size: 16),
                    label: const Text('Unlock in AI Chat • 20 Coins'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? AppColors.white : AppColors.black,
                      foregroundColor: isDark ? AppColors.black : AppColors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      elevation: 0,
                      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = dt.difference(now);
    if (diff.inDays > 0) return 'in ${diff.inDays}d';
    if (diff.inHours > 0) return 'in ${diff.inHours}h';
    return 'Starting soon';
  }
}
