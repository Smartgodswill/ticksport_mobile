import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
        loading: () => _buildShimmerLoading(isDark, cardBg, textPrimary, textSecondary),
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
          
          final matchDetail = data['match'] is Map ? (data['match'] as Map) : null;
          final goals = matchDetail?['goals'] is Map ? (matchDetail!['goals'] as Map) : null;
          final statusMap = matchDetail?['status'] is Map ? (matchDetail!['status'] as Map) : null;

          int? parseScore(dynamic val) {
            if (val == null) return null;
            if (val is int) return val;
            if (val is num) return val.toInt();
            return int.tryParse(val.toString());
          }

          final homeScore = parseScore(goals?['home'] ?? matchDetail?['home_score'] ?? matchDetail?['homeScore']) ?? widget.match.homeScore ?? 0;
          final awayScore = parseScore(goals?['away'] ?? matchDetail?['away_score'] ?? matchDetail?['awayScore']) ?? widget.match.awayScore ?? 0;

          final elapsed = statusMap?['elapsed']?.toString();
          final shortStatus = statusMap?['short']?.toString();

          bool isLive = data['isLive'] as bool? ?? (widget.match.status == MatchStatus.live);
          if (shortStatus != null && shortStatus.isNotEmpty) {
            final s = shortStatus.toUpperCase();
            if (s == '1H' || s == '2H' || s == 'HT' || s == 'ET' || s == 'BT' || s == 'P' || s == 'LIVE' || s == 'INT') {
              isLive = true;
            } else if (s == 'FT' || s == 'AET' || s == 'PEN' || s == 'CANC' || s == 'PST') {
              isLive = false;
            }
          }

          final minuteStr = (elapsed != null && elapsed.isNotEmpty ? elapsed : shortStatus) ?? widget.match.minute ?? (isLive ? 'LIVE' : 'FT');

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

  // ── 0. Shimmer Loading ─────────────────────────────────────────────────────
  Widget _buildShimmerLoading(
    bool isDark,
    Color cardBg,
    Color textPrimary,
    Color textSecondary,
  ) {
    final baseColor = isDark ? const Color(0xFF1E1E24) : const Color(0xFFE2E8F0);
    final highlightColor = isDark ? const Color(0xFF2E2E38) : const Color(0xFFF1F5F9);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Shimmer Score Banner
          Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Shimmer Tab bar placeholder
          Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Container(width: 80, height: 28, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
                Container(width: 80, height: 28, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
                Container(width: 80, height: 28, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Shimmer List Items
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Shimmer.fromColors(
              baseColor: baseColor,
              highlightColor: highlightColor,
              child: Container(
                height: 64,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          )),
        ],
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
        final evRaw = events[index];
        if (evRaw is! Map) return const SizedBox.shrink();
        final ev = evRaw;
        final timeMap = ev['time'] is Map ? (ev['time'] as Map) : null;
        final elapsed = timeMap?['elapsed'] ?? ev['elapsed'] ?? index + 1;
        final type = (ev['type'] ?? ev['detail'] ?? '').toString().toLowerCase();
        final teamMap = ev['team'] is Map ? (ev['team'] as Map) : null;
        final teamName = teamMap?['name']?.toString() ?? ev['team_name']?.toString() ?? '';
        final playerMap = ev['player'] is Map ? (ev['player'] as Map) : null;
        final playerName = playerMap?['name']?.toString() ?? ev['player_name']?.toString() ?? ev['detail']?.toString() ?? 'Match Event';
        final assistMap = ev['assist'] is Map ? (ev['assist'] as Map) : null;
        final assistName = assistMap?['name']?.toString() ?? ev['assist_name']?.toString();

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

    if (statsRaw is Map && statsRaw["response"] is List) {
      final list = statsRaw["response"] as List;
      if (list.isNotEmpty) {
        final homeObj = list[0];
        if (homeObj is Map && homeObj["statistics"] is List) {
          for (var s in homeObj["statistics"]) {
            if (s is Map && s["value"] != null) {
              homeStats[s["type"]?.toString() ?? ""] = s["value"].toString();
            }
          }
        }
      }
      if (list.length > 1) {
        final awayObj = list[1];
        if (awayObj is Map && awayObj["statistics"] is List) {
          for (var s in awayObj["statistics"]) {
            if (s is Map && s["value"] != null) {
              awayStats[s["type"]?.toString() ?? ""] = s["value"].toString();
            }
          }
        }
      }
    }

    final hasNonZeroStats = homeStats.values.any((v) => v != "0" && v != "0%" && v != "0.0") ||
        awayStats.values.any((v) => v != "0" && v != "0%" && v != "0.0");

    if ((homeStats.isEmpty && awayStats.isEmpty) || !hasNonZeroStats) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bar_chart_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              "Live statistics not available for this match yet",
              style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
            ),
          ],
        ),
      );
    }

    final statAliases = <String, List<String>>{
      "Ball Possession": ["Ball Possession", "Possession", "possessionPct", "possession"],
      "Total Shots": ["Total Shots", "SHOTS", "Shots", "totalShots"],
      "Shots on Goal": ["Shots on Goal", "ON GOAL", "Shots on Target", "shotsOnTarget", "shots on target"],
      "Corner Kicks": ["Corner Kicks", "wonCorners", "Corners", "corner kicks"],
      "Fouls": ["Fouls", "foulsCommitted", "fouls", "Fouls Committed"],
      "Passes %": ["Passes %", "Passing %", "Pass Completion %", "passPct", "passesPct"],
    };

    String getStat(Map<String, String> map, List<String> aliases) {
      for (final a in aliases) {
        final aLower = a.toLowerCase().trim();
        for (final entry in map.entries) {
          final kLower = entry.key.toLowerCase().trim();
          if (kLower == aLower || kLower.contains(aLower)) {
            return entry.value;
          }
        }
      }
      return "0";
    }

    final statKeys = statAliases.keys.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Stats Comparison List
          ...statKeys.map((key) {
            final homeVal = getStat(homeStats, statAliases[key] ?? [key]);
            final awayVal = getStat(awayStats, statAliases[key] ?? [key]);

            final hNum = double.tryParse(homeVal.replaceAll("%", "")) ?? 0;
            final aNum = double.tryParse(awayVal.replaceAll("%", "")) ?? 0;
            final total = (hNum + aNum) == 0 ? 1.0 : (hNum + aNum);
            final homeRatio = (hNum + aNum) == 0 ? 0.5 : (hNum / total).clamp(0.05, 0.95);

            final homeDisplay = homeVal.contains("%") || key.contains("%") || key.contains("Possession")
                ? (homeVal.endsWith("%") ? homeVal : "$homeVal%")
                : homeVal;
            final awayDisplay = awayVal.contains("%") || key.contains("%") || key.contains("Possession")
                ? (awayVal.endsWith("%") ? awayVal : "$awayVal%")
                : awayVal;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(homeDisplay, style: TextStyle(fontWeight: FontWeight.bold, color: textPrimary)),
                      Text(key, style: TextStyle(fontSize: 12, color: textSecondary, fontWeight: FontWeight.w600)),
                      Text(awayDisplay, style: TextStyle(fontWeight: FontWeight.bold, color: textPrimary)),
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
    final hasAnyStarters = lineups.any((t) {
      if (t is Map && t['startXI'] is List) {
        return (t['startXI'] as List).isNotEmpty;
      }
      return false;
    });

    if (lineups.isEmpty || !hasAnyStarters) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.people_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                'Lineups not published yet',
                style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Official starting lineups are typically confirmed 60 minutes before kickoff.',
                style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: lineups.length,
      itemBuilder: (context, index) {
        final teamRaw = lineups[index];
        if (teamRaw is! Map) return const SizedBox.shrink();
        final teamObj = teamRaw;
        final teamSub = teamObj['team'] is Map ? (teamObj['team'] as Map) : null;
        final teamName = teamSub?['name']?.toString() ?? teamObj['name']?.toString() ?? 'Team';
        final formation = teamObj['formation']?.toString() ?? '4-3-3';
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
                if (p is! Map) return const SizedBox.shrink();
                final player = p['player'] is Map ? (p['player'] as Map) : p;
                final number = player['number']?.toString() ?? '-';
                final name = player['name']?.toString() ?? 'Player';
                final pos = player['pos']?.toString() ?? '';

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
                          number,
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
