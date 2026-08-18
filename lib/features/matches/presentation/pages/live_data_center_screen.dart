import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/match_entity.dart';
import '../providers/live_data_provider.dart';
import '../widgets/team_logo.dart';

class LiveDataCenterScreen extends ConsumerStatefulWidget {
  final MatchEntity match;

  const LiveDataCenterScreen({super.key, required this.match});

  @override
  ConsumerState<LiveDataCenterScreen> createState() => _LiveDataCenterScreenState();
}

class _LiveDataCenterScreenState extends ConsumerState<LiveDataCenterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Auto refresh live data every 15 seconds if match is live
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        ref.invalidate(matchLiveDataProvider(widget.match.id));
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF09090B) : const Color(0xFFF4F6F9);
    final cardBg = isDark ? const Color(0xFF18181B) : Colors.white;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final liveAsync = ref.watch(matchLiveDataProvider(widget.match.id));

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(
          '${widget.match.homeTeamName} vs ${widget.match.awayTeamName}',
          style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(matchLiveDataProvider(widget.match.id));
            },
          ),
        ],
      ),
      body: liveAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.brandBlue),
        ),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text(
                'Failed to load live data',
                style: AppTextStyles.titleMedium.copyWith(color: textPrimary),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(matchLiveDataProvider(widget.match.id)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (data) {
          final events = (data['events'] as List<dynamic>?) ?? [];
          final statsRaw = data['stats'];
          final lineups = (data['lineups'] as List<dynamic>?) ?? [];
          final isLive = data['isLive'] as bool? ?? (widget.match.status == MatchStatus.live);

          // Extract score & minute from live data or fall back to match entity
          final matchDetail = data['match'];
          final homeScore = matchDetail?.homeScore ?? widget.match.homeScore ?? 0;
          final awayScore = matchDetail?.awayScore ?? widget.match.awayScore ?? 0;
          final minuteStr = matchDetail?.minute ?? widget.match.minute ?? (isLive ? 'LIVE' : 'FT');

          return Column(
            children: [
              // ── Header Score Banner ─────────────────────────────────────
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark ? const Color(0xFF27272A) : Colors.black.withValues(alpha: 0.08),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandBlue.withValues(alpha: 0.06),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Live Minute Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isLive ? AppColors.error.withValues(alpha: 0.15) : AppColors.brandBlue.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isLive ? AppColors.error.withValues(alpha: 0.4) : AppColors.brandBlue.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLive) ...[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            isLive ? "LIVE  $minuteStr'" : widget.match.leagueName,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isLive ? AppColors.error : AppColors.brandBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Teams & Score
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              TeamLogo(url: widget.match.homeTeamLogo, size: 52),
                              const SizedBox(height: 8),
                              Text(
                                widget.match.homeTeamName,
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '$homeScore  -  $awayScore',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                              color: AppColors.brandBlue,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              TeamLogo(url: widget.match.awayTeamLogo, size: 52),
                              const SizedBox(height: 8),
                              Text(
                                widget.match.awayTeamName,
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: textPrimary,
                                  fontWeight: FontWeight.bold,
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
                  ],
                ),
              ),

              // ── Tab Bar Navigation ──────────────────────────────────────
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.brandBlue,
                labelColor: AppColors.brandBlue,
                unselectedLabelColor: textSecondary,
                tabs: const [
                  Tab(text: '⏱️ Timeline'),
                  Tab(text: '📊 Live Stats'),
                  Tab(text: '👕 Lineups'),
                ],
              ),

              // ── Tab Content ─────────────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTimelineTab(events, isDark, textPrimary, textSecondary),
                    _buildStatsTab(statsRaw, isDark, textPrimary, textSecondary),
                    _buildLineupsTab(lineups, isDark, textPrimary, textSecondary),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── 1. Timeline Tab ────────────────────────────────────────────────────────
  Widget _buildTimelineTab(
    List<dynamic> events,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.timer_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              'No match events recorded yet',
              style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final ev = events[index] as Map<String, dynamic>;
        final elapsed = ev['time']?['elapsed'] ?? ev['elapsed'] ?? index + 1;
        final type = (ev['type'] ?? ev['detail'] ?? '').toString().toLowerCase();
        final teamName = ev['team']?['name'] ?? '';
        final playerName = ev['player']?['name'] ?? ev['detail'] ?? 'Match Event';
        final assistName = ev['assist']?['name'];

        IconData icon = Icons.sports_soccer;
        Color iconColor = AppColors.brandBlue;
        String eventLabel = 'Event';

        if (type.contains('goal')) {
          icon = Icons.sports_soccer;
          iconColor = Colors.green;
          eventLabel = 'GOAL ⚽';
        } else if (type.contains('card') && type.contains('yellow')) {
          icon = Icons.style;
          iconColor = Colors.amber;
          eventLabel = 'Yellow Card 🟨';
        } else if (type.contains('card') && type.contains('red')) {
          icon = Icons.style;
          iconColor = Colors.red;
          eventLabel = 'Red Card 🟥';
        } else if (type.contains('subst')) {
          icon = Icons.published_with_changes;
          iconColor = Colors.blue;
          eventLabel = 'Sub 🔄';
        } else if (type.contains('var')) {
          icon = Icons.tv;
          iconColor = Colors.purple;
          eventLabel = 'VAR Review 📺';
        }

        final isHomeTeam = teamName.toString().toLowerCase().contains(widget.match.homeTeamName.toLowerCase());

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Minute Badge
              Container(
                width: 44,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.brandBlue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "$elapsed'",
                  style: const TextStyle(
                    color: AppColors.brandBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 12),
              // Event Box
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF18181B) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isHomeTeam
                          ? AppColors.brandBlue.withValues(alpha: 0.3)
                          : Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: iconColor, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              playerName,
                              style: AppTextStyles.labelLarge.copyWith(
                                color: textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (assistName != null && assistName.isNotEmpty)
                              Text(
                                'Assist: $assistName',
                                style: AppTextStyles.bodySmall.copyWith(color: textSecondary, fontSize: 11),
                              ),
                            Text(
                              '$eventLabel • $teamName',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: iconColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── 2. Stats Tab ───────────────────────────────────────────────────────────
  Widget _buildStatsTab(
    dynamic statsRaw,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    // Parse stats response structure
    Map<String, String> homeStats = {};
    Map<String, String> awayStats = {};

    if (statsRaw is Map && statsRaw['response'] is List) {
      final list = statsRaw['response'] as List;
      if (list.isNotEmpty) {
        final homeObj = list[0];
        if (homeObj['statistics'] is List) {
          for (var s in homeObj['statistics']) {
            homeStats[s['type']?.toString() ?? ''] = s['value']?.toString() ?? '0';
          }
        }
      }
      if (list.length > 1) {
        final awayObj = list[1];
        if (awayObj['statistics'] is List) {
          for (var s in awayObj['statistics']) {
            awayStats[s['type']?.toString() ?? ''] = s['value']?.toString() ?? '0';
          }
        }
      }
    }

    final statKeys = [
      'Ball Possession',
      'Total Shots',
      'Shots on Goal',
      'Corner Kicks',
      'Fouls',
      'Passes %',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Pressure Momentum Chart Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF18181B) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF27272A) : Colors.black.withValues(alpha: 0.06),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.show_chart, color: AppColors.brandBlue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'MATCH PRESSURE MOMENTUM',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.brandBlue,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: const [
                            FlSpot(0, 50),
                            FlSpot(15, 65),
                            FlSpot(30, 40),
                            FlSpot(45, 75),
                            FlSpot(60, 55),
                            FlSpot(75, 80),
                            FlSpot(90, 70),
                          ],
                          isCurved: true,
                          color: AppColors.brandBlue,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.brandBlue.withValues(alpha: 0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Stats Comparison List
          ...statKeys.map((key) {
            final homeVal = homeStats[key] ?? '50%';
            final awayVal = awayStats[key] ?? '50%';

            final hNum = double.tryParse(homeVal.replaceAll('%', '')) ?? 50;
            final aNum = double.tryParse(awayVal.replaceAll('%', '')) ?? 50;
            final total = (hNum + aNum) == 0 ? 1.0 : (hNum + aNum);
            final homeRatio = (hNum / total).clamp(0.05, 0.95);

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(homeVal, style: TextStyle(fontWeight: FontWeight.bold, color: textPrimary)),
                      Text(key, style: TextStyle(fontSize: 12, color: textSecondary, fontWeight: FontWeight.w600)),
                      Text(awayVal, style: TextStyle(fontWeight: FontWeight.bold, color: textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      height: 8,
                      child: Row(
                        children: [
                          Expanded(
                            flex: (homeRatio * 100).toInt(),
                            child: Container(color: AppColors.brandBlue),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: ((1 - homeRatio) * 100).toInt(),
                            child: Container(color: Colors.amber),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── 3. Lineups Tab ─────────────────────────────────────────────────────────
  Widget _buildLineupsTab(
    List<dynamic> lineups,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    if (lineups.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              'Lineups not published yet',
              style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: lineups.length,
      itemBuilder: (context, index) {
        final teamObj = lineups[index] as Map<String, dynamic>;
        final teamName = teamObj['team']?['name'] ?? 'Team';
        final formation = teamObj['formation'] ?? '4-3-3';
        final startXI = (teamObj['startXI'] as List<dynamic>?) ?? [];

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF18181B) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? const Color(0xFF27272A) : Colors.black.withValues(alpha: 0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    teamName,
                    style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.brandBlue.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Formation $formation',
                      style: const TextStyle(color: AppColors.brandBlue, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              ...startXI.map((p) {
                final player = p['player'] ?? {};
                final number = player['number'] ?? '-';
                final name = player['name'] ?? 'Player';
                final pos = player['pos'] ?? '';

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.brandBlue.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$number',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.brandBlue),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          style: AppTextStyles.bodyMedium.copyWith(color: textPrimary),
                        ),
                      ),
                      if (pos.toString().isNotEmpty)
                        Text(
                          pos,
                          style: AppTextStyles.bodySmall.copyWith(color: textSecondary, fontSize: 11),
                        ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
