import 'package:url_launcher/url_launcher.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/app_toast.dart';
import '../providers/matches_provider.dart';
import '../widgets/team_logo.dart';

import 'premium_live_match_screen.dart';
import 'live_data_center_screen.dart';
import '../../data/datasources/matches_datasource.dart';
import '../../domain/entities/match_entity.dart';
import 'package:ticksport/features/predictions/presentation/pages/place_stake_page.dart';

class MatchDetailPage extends ConsumerWidget {
  final String matchId;
  const MatchDetailPage({super.key, required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen for 403 and alert about coin requirement
    ref.listen(matchDetailProvider(matchId), (prev, next) {
      next.whenOrNull(
        error: (e, s) {
          if (e is DioException && e.response?.statusCode == 403) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                AppToast.showError(
                  context,
                  'Insufficient coins to view match details. Please top up your credits.',
                );
              }
            });
          }
        },
      );
    });

    // Try to find seed match from already-loaded live matches (instant, no network)
    final liveMatches = ref.watch(liveMatchesProvider).valueOrNull;
    MatchEntity? seedMatch;
    if (liveMatches != null) {
      for (final m in liveMatches) {
        if (m.id == matchId) {
          seedMatch = m;
          break;
        }
      }
    }

    final matchAsync = ref.watch(matchDetailProvider(matchId));
    final enrichedMatch = matchAsync.valueOrNull;
    
    // Merge latest seed match live scores and minute with enriched details
    MatchEntity? displayMatch;
    if (enrichedMatch != null) {
      if (seedMatch != null) {
        displayMatch = enrichedMatch.copyWith(
          homeScore: seedMatch.homeScore,
          awayScore: seedMatch.awayScore,
          minute: seedMatch.minute,
          status: seedMatch.status,
          events: seedMatch.events,
        );
      } else {
        displayMatch = enrichedMatch;
      }
    } else {
      displayMatch = seedMatch;
    }

    // If we have seed data, render immediately and show shimmers for enriched sections
    if (displayMatch != null) {
      return _MatchDetailView(
        match: displayMatch,
        isEnrichedLoading: matchAsync.isLoading,
      );
    }

    // No seed — full loading state until API responds
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return matchAsync.when(
      loading: () => _MatchDetailFullShimmer(isDark: isDark),
      error: (e, s) {
        final is403 = e is DioException && e.response?.statusCode == 403;
        return Scaffold(
          appBar: AppBar(title: const Text('Match Detail')),
          body: Center(
            child: Text(
              is403 ? 'Upgrade required' : 'Failed to load match',
              style: AppTextStyles.bodyMedium,
            ),
          ),
        );
      },
      data: (match) => _MatchDetailView(match: match, isEnrichedLoading: false),
    );
  }
}



// ── Full detail view (STANDARD+) ─────────────────────────────────────────────

class _MatchDetailView extends ConsumerStatefulWidget {
  final MatchEntity match;
  final bool isEnrichedLoading;
  const _MatchDetailView({required this.match, this.isEnrichedLoading = false});

  @override
  ConsumerState<_MatchDetailView> createState() => _MatchDetailViewState();
}

class _MatchDetailViewState extends ConsumerState<_MatchDetailView> {
  bool _dialogShown = false;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _checkAndShowFinishedDialog();

    // Fetch latest details in the background immediately on enter
    Future.microtask(() {
      ref.invalidate(matchDetailProvider(widget.match.id));
    });

    // Auto-update details periodically every 15 seconds
    _startRefreshTimer();
  }

  void _startRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        ref.invalidate(matchDetailProvider(widget.match.id));
      }
    });
  }

  @override
  void didUpdateWidget(covariant _MatchDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkAndShowFinishedDialog();

    // Toggle live refresh timer based on status changes
    if (widget.match.status == MatchStatus.live && oldWidget.match.status != MatchStatus.live) {
      _startRefreshTimer();
    } else if (widget.match.status != MatchStatus.live && oldWidget.match.status == MatchStatus.live) {
      _refreshTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _checkAndShowFinishedDialog() {
    if (widget.match.status == MatchStatus.finished && !_dialogShown) {
      _dialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showFinishedMatchDialog();
        }
      });
    }
  }

  void _showFinishedMatchDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Dialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.brandBlue.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.sports_soccer_rounded,
                    color: AppColors.brandBlue,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Match Finished',
                  style: AppTextStyles.titleLarge.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'This match has ended. Pre-match analysis and active live streams are no longer available. You can still view the finalized stats, player ratings, and lineups below.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandBlue,
                      foregroundColor: AppColors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Got it',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleWatchLive(BuildContext context) async {
    try {
      final matchesDatasource = ref.read(matchesDatasourceProvider);
      final result = await matchesDatasource.watchMatch(widget.match.id.toString());

      if (result.status == 'available' && result.streamUrl != null && result.streamUrl!.isNotEmpty) {
        if (context.mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PremiumLiveMatchScreen(
                matchStreamUrl: result.streamUrl,
                matchTitle: '${widget.match.homeTeamName} vs ${widget.match.awayTeamName}',
                matchId: widget.match.id.toString(),
              ),
            ),
          );
        }
      } else {
        if (context.mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LiveDataCenterScreen(match: widget.match),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LiveDataCenterScreen(match: widget.match),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final isEnrichedLoading = widget.isEnrichedLoading;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final isLive = match.status == MatchStatus.live;

    final liveCenterAsync = ref.watch(matchLiveCenterProvider(match.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          match.leagueName,
          style: AppTextStyles.titleMedium.copyWith(color: textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Watch Live Card ──────────────────────────────────────────────
            if (isLive) ...[
              liveCenterAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: CircularProgressIndicator(
                      color: AppColors.brandBlue,
                    ),
                  ),
                ),
                error: (e, s) => const SizedBox(),
                data: (liveCenterResult) {
                  return _SectionCard(
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.play_circle_fill_rounded,
                              color: AppColors.brandBlue,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Premium Watch Center',
                              style: AppTextStyles.titleMedium.copyWith(
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Access the live 2D center tracker & regional deep-stream links.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 18,
                            ),
                            label: const Text('Watch Live Center'),
                            onPressed: () {
                              _handleWatchLive(context);
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],

            // ── Score card ───────────────────────────────────────────────────
            _SectionCard(
              isDark: isDark,
              child: Column(
                children: [
                  if (isLive)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.12),
                        borderRadius: AppRadius.pillAll,
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _PulsingDot(),
                          const SizedBox(width: 6),
                          Text(
                            match.minute != null
                                ? "LIVE · ${match.minute}'"
                                : 'LIVE',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: _TeamColumn(
                          name: match.homeTeamName,
                          logoUrl: match.homeTeamLogo,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: isLive
                            ? Text(
                                '${match.homeScore ?? 0}  –  ${match.awayScore ?? 0}',
                                style: AppTextStyles.scoreDisplay.copyWith(
                                  color: textPrimary,
                                ),
                              )
                            : Text(
                                DateFormat(
                                  'HH:mm',
                                ).format(match.kickoffTime.toLocal()),
                                style: AppTextStyles.headlineMedium.copyWith(
                                  color: AppColors.brandBlue,
                                ),
                              ),
                      ),
                      Expanded(
                        child: _TeamColumn(
                          name: match.awayTeamName,
                          logoUrl: match.awayTeamLogo,
                        ),
                      ),
                    ],
                  ),
                  if (!isLive) ...[
                    const SizedBox(height: 8),
                    Text(
                      DateFormat(
                        'EEEE, d MMM y',
                      ).format(match.kickoffTime.toLocal()),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Odds / Predictions ───────────────────────────────────────────
            if (match.odds != null && match.odds!.isNotEmpty) ...[
              (() {
                final isUpcoming = match.status == MatchStatus.upcoming;
                final isLiveGame = match.status == MatchStatus.live;
                final displayLabel = isUpcoming
                    ? 'Match Predictions (Tap to pick outcome)'
                    : (isLiveGame 
                        ? 'Predictions (Closed — Match in progress)' 
                        : 'Predictions (Closed — Match concluded)');

                return _SectionCard(
                  isDark: isDark,
                  label: displayLabel,
                  child: _OddsRow(
                    odds: match.odds!,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    borderColor: borderColor,
                    isLocked: !isUpcoming,
                    onTap: (option, oddsValue) {
                      if (!isUpcoming) {
                        AppToast.showWarning(
                          context,
                          isLiveGame
                              ? 'Predictions are closed for matches that have already started.'
                              : 'Predictions are closed for matches that have ended.',
                        );
                        return;
                      }
                      
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PlaceStakePage(
                            matchTitle:
                                '${match.homeTeamName} vs ${match.awayTeamName}',
                            homeTeamName: match.homeTeamName,
                            awayTeamName: match.awayTeamName,
                            homeTeamLogo: match.homeTeamLogo,
                            awayTeamLogo: match.awayTeamLogo,
                            fixtureId: int.tryParse(match.id) ?? 0,
                            selectedPrediction: option,
                            oddsValue: oddsValue,
                          ),
                        ),
                      );
                    },
                  ),
                );
              })(),
              const SizedBox(height: 12),
            ],

            // ── Broadcast / Where to Watch ────────────────────────────────────
            if (isEnrichedLoading && match.broadcast == null && match.tvChannel == null) ...[
              _ShimmerSection(isDark: isDark, height: 56),
              const SizedBox(height: 12),
            ] else ...[
              _SectionCard(
                isDark: isDark,
                label: 'Where to Watch & Streams',
                child: _BroadcastSection(
                  match: match,
                  tvChannel: match.tvChannel,
                  broadcast: match.broadcast,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
              ),
              const SizedBox(height: 12),
            ],

            // ── Live Match Stats + Lineups ───────────────────────────────────
            const SizedBox(height: 8),
            if (isEnrichedLoading && match.stats == null && match.lineups == null)
              Column(
                children: [
                  _ShimmerSection(isDark: isDark, height: 200),
                  const SizedBox(height: 12),
                  _ShimmerSection(isDark: isDark, height: 160),
                ],
              )
            else
              _LiveStatsLineupsSection(
                match: match,
                isDark: isDark,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                borderColor: borderColor,
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Section card wrapper ──────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final bool isDark;
  final String? label;
  final Widget child;

  const _SectionCard({required this.isDark, this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(
              label!,
              style: AppTextStyles.labelLarge.copyWith(color: textSecondary),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

// ── Team column (logo + name) ─────────────────────────────────────────────────

class _TeamColumn extends StatelessWidget {
  final String name;
  final String? logoUrl;
  const _TeamColumn({required this.name, this.logoUrl});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        TeamLogo(url: logoUrl, size: 52),
        const SizedBox(height: 8),
        Text(
          name,
          style: AppTextStyles.labelLarge.copyWith(
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ── Odds row ──────────────────────────────────────────────────────────────────

class _OddsRow extends StatelessWidget {
  final Map<String, dynamic> odds;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;
  final bool isLocked;
  final void Function(String option, double oddsValue)? onTap;

  const _OddsRow({
    required this.odds,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
    this.isLocked = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final entries = odds.entries.toList();
    return Row(
      children: List.generate(entries.length, (i) {
        final entry = entries[i];
        final isLast = i == entries.length - 1;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              final double? val = double.tryParse(entry.value.toString());
              if (val != null) {
                onTap?.call(entry.key, val);
              }
            },
            child: Opacity(
              opacity: isLocked ? 0.5 : 1.0,
              child: Container(
                margin: EdgeInsets.only(right: isLast ? 0 : 8),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isLocked 
                      ? (Theme.of(context).brightness == Brightness.dark ? Colors.grey[900] : Colors.grey[200]) 
                      : AppColors.brandBlueSurface,
                  borderRadius: AppRadius.mdAll,
                  border: Border.all(
                    color: isLocked 
                        ? (Theme.of(context).brightness == Brightness.dark ? Colors.grey[800]! : Colors.grey[300]!) 
                        : AppColors.brandBlue.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      entry.key,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entry.value}', 
                      style: AppTextStyles.oddsValue.copyWith(
                        color: isLocked ? textSecondary : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ── Broadcast section ─────────────────────────────────────────────────────────

class _BroadcastSection extends StatelessWidget {
  final MatchEntity match;
  final String? tvChannel;
  final Map<String, dynamic>? broadcast;
  final Color textPrimary;
  final Color textSecondary;

  const _BroadcastSection({
    required this.match,
    this.tvChannel,
    this.broadcast,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final channels = <String>[];
    if (tvChannel != null && tvChannel!.isNotEmpty) channels.add(tvChannel!);
    if (broadcast != null) {
      for (final v in broadcast!.values) {
        if (v is String && !channels.contains(v)) channels.add(v);
        if (v is List) {
          for (final c in v) {
            if (c is String && !channels.contains(c)) channels.add(c);
          }
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (channels.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: channels
                .map(
                  (channel) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.brandBlueSurface,
                      borderRadius: AppRadius.mdAll,
                    ),
                    child: Text(
                      channel,
                      style: AppTextStyles.bodySmall.copyWith(color: textPrimary),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              final query = Uri.encodeComponent('${match.homeTeamName} vs ${match.awayTeamName} live stream watch online');
              final url = Uri.parse('https://www.google.com/search?q=$query');
              try {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              } catch (_) {}
            },
            icon: const Icon(Icons.travel_explore_rounded, color: Colors.blueAccent, size: 18),
            label: const Text(
              'Search Web for Live Streams 🌐',
              style: TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 11),
              side: BorderSide(
                color: Colors.blueAccent.withValues(alpha: 0.6),
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}


// ── Live Match Stats, Lineups & Events Tabs ───────────────────────────────────

class _LiveStatsLineupsSection extends StatefulWidget {
  final MatchEntity match;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;

  const _LiveStatsLineupsSection({
    required this.match,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
  });

  @override
  State<_LiveStatsLineupsSection> createState() => _LiveStatsLineupsSectionState();
}

class _LiveStatsLineupsSectionState extends State<_LiveStatsLineupsSection> {
  int _selectedMainTabIndex = 1; // 0: TIMELINE, 1: LINEUPS, 2: STATS
  int _selectedLineupSubTabIndex = 0; // 0: Performance, 1: Age, 2: Club
  int _selectedTeamIndex = 0; // 0: Home, 1: Away

  List<_MatchStatRow> _buildStats() {
    final rawStats = widget.match.stats;
    if (rawStats == null) return [];

    if (rawStats.containsKey('response')) {
      final response = rawStats['response'];
      if (response is List && response.length >= 2) {
        final homeStatsList = (response[0] as Map<String, dynamic>)['statistics'] as List? ?? [];
        final awayStatsList = (response[1] as Map<String, dynamic>)['statistics'] as List? ?? [];

        final homeStatsMap = {
          for (var s in homeStatsList)
            if (s is Map && s['type'] != null) s['type'].toString(): s['value']
        };
        final awayStatsMap = {
          for (var s in awayStatsList)
            if (s is Map && s['type'] != null) s['type'].toString(): s['value']
        };

        final allTypes = [
          ...homeStatsMap.keys,
          ...awayStatsMap.keys.where((k) => !homeStatsMap.containsKey(k))
        ];

        return allTypes.map((type) {
          final homeValue = homeStatsMap[type] ?? '';
          final awayValue = awayStatsMap[type] ?? '';
          return _MatchStatRow(
            label: type,
            homeValue: homeValue.toString(),
            awayValue: awayValue.toString(),
          );
        }).toList();
      } else if (response is List && response.isNotEmpty && response[0] is Map) {
        final statistics = (response[0] as Map<String, dynamic>)['statistics'];
        if (statistics is List) {
          return statistics
              .map((stat) {
                if (stat is Map<String, dynamic>) {
                  final type = stat['type']?.toString() ?? 'Stat';
                  dynamic homeValue;
                  dynamic awayValue;

                  if (stat.containsKey('home')) {
                    homeValue = stat['home'];
                  } else if (stat['value'] is Map) {
                    homeValue = stat['value']['home'];
                  }

                  if (stat.containsKey('away')) {
                    awayValue = stat['away'];
                  } else if (stat['value'] is Map) {
                    awayValue = stat['value']['away'];
                  }

                  return _MatchStatRow(
                    label: type,
                    homeValue: (homeValue ?? '').toString(),
                    awayValue: (awayValue ?? '').toString(),
                  );
                }
                return null;
              })
              .whereType<_MatchStatRow>()
              .toList();
        }
      }
    }

    return [];
  }

  List<_LineupPlayer> _ensureGrids(List<_LineupPlayer> starters, String formation) {
    if (starters.isEmpty) return starters;
    final needsGrid = starters.any((p) => p.grid == null || p.grid!.isEmpty);
    if (!needsGrid) return starters;

    int gkIdx = starters.indexWhere((p) {
      final pos = (p.pos ?? '').toUpperCase();
      return pos == 'G' || pos == 'GK';
    });
    if (gkIdx == -1) gkIdx = 0;

    final gk = starters[gkIdx];
    final outfield = starters.where((p) => p != gk).toList();

    int getPosCat(_LineupPlayer p) {
      final pos = (p.pos ?? '').toUpperCase();
      if (pos.startsWith('G')) return 0;
      if (pos.contains('D') || pos.contains('B')) return 1;
      if (pos.contains('M')) return 2;
      if (pos.contains('F') || pos.contains('W') || pos.contains('S')) return 3;
      return 2;
    }

    outfield.sort((a, b) => getPosCat(a).compareTo(getPosCat(b)));

    List<int> lines = [];
    if (formation.contains('-')) {
      lines = formation
          .split('-')
          .map((s) => int.tryParse(s.trim()) ?? 0)
          .where((n) => n > 0)
          .toList();
    }
    final total = lines.fold<int>(0, (a, b) => a + b);
    if (total != outfield.length) {
      lines = outfield.length == 10 ? [4, 4, 2] : [4, 3, 3];
    }

    final result = <_LineupPlayer>[
      _LineupPlayer(
        name: gk.name,
        id: gk.id,
        number: gk.number,
        grid: '1:1',
        pos: gk.pos,
        photo: gk.photo,
        rating: gk.rating,
        age: gk.age,
        clubLogo: gk.clubLogo,
        subbedOut: gk.subbedOut,
        subbedIn: gk.subbedIn,
        yellowCard: gk.yellowCard,
        redCard: gk.redCard,
        goals: gk.goals,
        assists: gk.assists,
      )
    ];

    int pIdx = 0;
    for (int r = 0; r < lines.length; r++) {
      final count = lines[r];
      final row = r + 2;
      for (int col = 1; col <= count && pIdx < outfield.length; col++) {
        final p = outfield[pIdx];
        result.add(_LineupPlayer(
          name: p.name,
          id: p.id,
          number: p.number,
          grid: '$row:$col',
          pos: p.pos,
          photo: p.photo,
          rating: p.rating,
          age: p.age,
          clubLogo: p.clubLogo,
          subbedOut: p.subbedOut,
          subbedIn: p.subbedIn,
          yellowCard: p.yellowCard,
          redCard: p.redCard,
          goals: p.goals,
          assists: p.assists,
        ));
        pIdx++;
      }
    }

    while (pIdx < outfield.length) {
      final p = outfield[pIdx];
      result.add(_LineupPlayer(
        name: p.name,
        id: p.id,
        number: p.number,
        grid: '${lines.length + 2}:${pIdx + 1}',
        pos: p.pos,
        photo: p.photo,
        rating: p.rating,
        age: p.age,
        clubLogo: p.clubLogo,
        subbedOut: p.subbedOut,
        subbedIn: p.subbedIn,
        yellowCard: p.yellowCard,
        redCard: p.redCard,
        goals: p.goals,
        assists: p.assists,
      ));
      pIdx++;
    }

    return result;
  }

  List<_LineupTeam> _buildLineups() {
    final rawLineups = widget.match.lineups;
    if (rawLineups == null) return [];

    final teams = <_LineupTeam>[];

    for (final entry in rawLineups) {
      if (entry is Map<String, dynamic>) {
        final teamInfo = entry['team'] as Map<String, dynamic>?;
        final name =
            teamInfo?['name']?.toString() ??
            entry['team_name']?.toString() ??
            'Team';
        final logo = teamInfo?['logo']?.toString() ?? '';
        final formation = entry['formation']?.toString() ?? '4-3-3';
        final coachData = entry['coach'];
        final coachName = coachData is Map ? coachData['name']?.toString() : coachData?.toString();

        final starters = <_LineupPlayer>[];
        if (entry['startXI'] is List) {
          for (final player in entry['startXI'] as List) {
            if (player is Map<String, dynamic>) {
              final pInfo = player['player'] as Map<String, dynamic>?;
              final playerName =
                  pInfo?['name']?.toString() ??
                  player['name']?.toString();
              if (playerName != null) {
                final id = pInfo?['id'] != null ? int.tryParse(pInfo!['id'].toString()) : null;
                final number = pInfo?['number'] != null ? int.tryParse(pInfo!['number'].toString()) : null;
                final grid = pInfo?['grid']?.toString() ?? player['grid']?.toString();
                final pos = pInfo?['pos']?.toString() ?? player['pos']?.toString();
                final photo = pInfo?['photo']?.toString() ?? player['photo']?.toString();
                final rating = pInfo?['rating']?.toString() ?? player['rating']?.toString();
                final age = pInfo?['age'] != null ? int.tryParse(pInfo!['age'].toString()) : null;
                final clubLogo = pInfo?['clubLogo']?.toString() ?? player['clubLogo']?.toString() ?? logo;
                final subbedOut = pInfo?['subbedOut'] == true || player['subbedOut'] == true;
                final subbedIn = pInfo?['subbedIn'] == true || player['subbedIn'] == true;
                final yellowCard = pInfo?['yellowCard'] == true || player['yellowCard'] == true;
                final redCard = pInfo?['redCard'] == true || player['redCard'] == true;
                final goals = int.tryParse(pInfo?['goals']?.toString() ?? player['goals']?.toString() ?? '0') ?? 0;
                final assists = int.tryParse(pInfo?['assists']?.toString() ?? player['assists']?.toString() ?? '0') ?? 0;

                starters.add(_LineupPlayer(
                  name: playerName,
                  id: id,
                  number: number,
                  grid: grid,
                  pos: pos,
                  photo: photo,
                  rating: rating,
                  age: age,
                  clubLogo: clubLogo,
                  subbedOut: subbedOut,
                  subbedIn: subbedIn,
                  yellowCard: yellowCard,
                  redCard: redCard,
                  goals: goals,
                  assists: assists,
                ));
              }
            }
          }
        }

        final substitutes = <_LineupPlayer>[];
        if (entry['substitutes'] is List) {
          for (final player in entry['substitutes'] as List) {
            if (player is Map<String, dynamic>) {
              final pInfo = player['player'] as Map<String, dynamic>?;
              final playerName =
                  pInfo?['name']?.toString() ??
                  player['name']?.toString();
              if (playerName != null) {
                final id = pInfo?['id'] != null ? int.tryParse(pInfo!['id'].toString()) : null;
                final number = pInfo?['number'] != null ? int.tryParse(pInfo!['number'].toString()) : null;
                final pos = pInfo?['pos']?.toString() ?? player['pos']?.toString() ?? 'SUB';
                final photo = pInfo?['photo']?.toString() ?? player['photo']?.toString();
                final rating = pInfo?['rating']?.toString() ?? player['rating']?.toString();
                final age = pInfo?['age'] != null ? int.tryParse(pInfo!['age'].toString()) : null;
                final clubLogo = pInfo?['clubLogo']?.toString() ?? player['clubLogo']?.toString() ?? logo;
                final subbedOut = pInfo?['subbedOut'] == true || player['subbedOut'] == true;
                final subbedIn = pInfo?['subbedIn'] == true || player['subbedIn'] == true;
                final yellowCard = pInfo?['yellowCard'] == true || player['yellowCard'] == true;
                final redCard = pInfo?['redCard'] == true || player['redCard'] == true;
                final goals = int.tryParse(pInfo?['goals']?.toString() ?? player['goals']?.toString() ?? '0') ?? 0;
                final assists = int.tryParse(pInfo?['assists']?.toString() ?? player['assists']?.toString() ?? '0') ?? 0;

                substitutes.add(_LineupPlayer(
                  name: playerName,
                  id: id,
                  number: number,
                  pos: pos,
                  photo: photo,
                  rating: rating,
                  age: age,
                  clubLogo: clubLogo,
                  subbedOut: subbedOut,
                  subbedIn: subbedIn,
                  yellowCard: yellowCard,
                  redCard: redCard,
                  goals: goals,
                  assists: assists,
                ));
              }
            }
          }
        }

        final assignedStarters = _ensureGrids(starters, formation);

        teams.add(
          _LineupTeam(
            name: name,
            formation: formation,
            coach: coachName,
            logo: logo,
            starters: assignedStarters,
            substitutes: substitutes,
          ),
        );
      }
    }

    return teams;
  }

  Widget _buildEventTile(
      Map<String, dynamic> event, Color textPrimary, Color textSecondary) {
    final elapsed = event['time']?['elapsed'] ?? 0;
    final extra = event['time']?['extra'];
    final timeStr = extra != null ? "$elapsed+$extra'" : "$elapsed'";

    final type = event['type']?.toString().toLowerCase() ?? '';
    final detail = event['detail']?.toString().toLowerCase() ?? '';
    final playerName = event['player']?['name']?.toString() ?? '';
    final assistName = event['assist']?['name']?.toString();

    IconData iconData = Icons.info_outline;
    Color iconColor = Colors.grey;
    String titleText = '';
    String subtitleText = '';

    if (type == 'goal') {
      iconData = Icons.sports_soccer;
      iconColor = AppColors.brandBlue;
      titleText = 'GOAL!';
      subtitleText = playerName;
      if (assistName != null && assistName.isNotEmpty) {
        subtitleText += ' (Assist: $assistName)';
      }
    } else if (type == 'card') {
      iconData = Icons.crop_portrait_rounded;
      if (detail.contains('red')) {
        iconColor = AppColors.error;
        titleText = 'Red Card';
      } else {
        iconColor = Colors.amber;
        titleText = 'Yellow Card';
      }
      subtitleText = playerName;
    } else if (type == 'subst') {
      iconData = Icons.swap_horiz_rounded;
      iconColor = Colors.blue;
      titleText = 'Substitution';
      final assistPlayer = event['assist']?['name']?.toString();
      if (assistPlayer != null && assistPlayer.isNotEmpty) {
        subtitleText = 'In: $playerName | Out: $assistPlayer';
      } else {
        subtitleText = playerName;
      }
    } else if (type == 'var') {
      iconData = Icons.youtube_searched_for_rounded;
      iconColor = Colors.orange;
      titleText = 'VAR Decision';
      subtitleText = event['detail']?.toString() ?? '';
    } else {
      titleText = event['type']?.toString() ?? 'Event';
      subtitleText = playerName;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 45,
            child: Text(
              timeStr,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.brandBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Icon(iconData, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleText,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitleText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitleText,
                    style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
                  ),
                ],
              ],
            ),
          ),
          Text(
            event['team']?['name']?.toString() ?? '',
            style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildMainTabBar() {
    final tabs = ['TIMELINE', 'LINEUPS', 'STATS'];
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF161922) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: widget.borderColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = _selectedMainTabIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedMainTabIndex = index),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: isSelected
                      ? Border(
                          bottom: BorderSide(
                            color: widget.isDark ? Colors.white : AppColors.brandBlue,
                            width: 3.0,
                          ),
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    color: isSelected
                        ? (widget.isDark ? Colors.white : AppColors.brandBlue)
                        : widget.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    fontSize: 13,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLineupSubTabBar() {
    final subTabs = ['Performance', 'Age', 'Club'];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: List.generate(subTabs.length, (index) {
          final isSelected = _selectedLineupSubTabIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedLineupSubTabIndex = index),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: isSelected
                      ? const Border(
                          bottom: BorderSide(
                            color: Color(0xFF4C82F7),
                            width: 2.5,
                          ),
                        )
                      : null,
                ),
                child: Text(
                  subTabs[index],
                  style: TextStyle(
                    color: isSelected ? const Color(0xFF4C82F7) : widget.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTeamSelector(List<_LineupTeam> teams) {
    if (teams.length < 2) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          for (int i = 0; i < teams.length; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == 0 ? 6 : 0, left: i == 1 ? 6 : 0),
                child: InkWell(
                  onTap: () => setState(() => _selectedTeamIndex = i),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
                    decoration: BoxDecoration(
                      color: _selectedTeamIndex == i
                          ? (widget.isDark ? const Color(0xFF1E2838) : const Color(0xFFE2E8F0))
                          : (widget.isDark ? const Color(0xFF131720) : const Color(0xFFF8FAFC)),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _selectedTeamIndex == i
                            ? const Color(0xFF4C82F7)
                            : widget.borderColor.withValues(alpha: 0.3),
                        width: _selectedTeamIndex == i ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (teams[i].logo.isNotEmpty) ...[
                          ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: teams[i].logo,
                              width: 18,
                              height: 18,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => const Icon(Icons.shield, size: 14),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            teams[i].name,
                            style: TextStyle(
                              color: _selectedTeamIndex == i ? widget.textPrimary : widget.textSecondary,
                              fontWeight: _selectedTeamIndex == i ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = _buildStats();
    final lineups = _buildLineups();
    final events = widget.match.events ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Top Main Tab Bar: [ TIMELINE ] | [ LINEUPS ] | [ STATS ]
        _buildMainTabBar(),

        // 2. TIMELINE TAB CONTENT
        if (_selectedMainTabIndex == 0) ...[
          if (events.isNotEmpty)
            _SectionCard(
              isDark: widget.isDark,
              label: 'Match Events',
              child: Column(
                children: events
                    .map((e) => _buildEventTile(
                          Map<String, dynamic>.from(e as Map),
                          widget.textPrimary,
                          widget.textSecondary,
                        ))
                    .toList(),
              ),
            )
          else
            _SectionCard(
              isDark: widget.isDark,
              label: 'Match Events',
              child: Text(
                'Live match events for this match are not available yet.',
                style: AppTextStyles.bodyMedium.copyWith(color: widget.textSecondary),
              ),
            ),
        ],

        // 3. LINEUPS TAB CONTENT
        if (_selectedMainTabIndex == 1) ...[
          if (lineups.isNotEmpty && lineups.any((t) => t.starters.isNotEmpty)) ...[
            // Sub-tabs: Performance | Age | Club
            _buildLineupSubTabBar(),

            // Team switcher if both teams available
            _buildTeamSelector(lineups),

            // Active team pitch card
            _LineupCard(
              team: lineups[_selectedTeamIndex.clamp(0, lineups.length - 1)],
              subTab: ['Performance', 'Age', 'Club'][_selectedLineupSubTabIndex.clamp(0, 2)],
              textPrimary: widget.textPrimary,
              textSecondary: widget.textSecondary,
              borderColor: widget.borderColor,
            ),
          ] else
            _SectionCard(
              isDark: widget.isDark,
              label: 'Lineups',
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E2838),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF4C82F7).withValues(alpha: 0.3)),
                      ),
                      child: const Icon(Icons.sports_soccer, color: Color(0xFF4C82F7), size: 32),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Lineups Not Announced Yet',
                      style: AppTextStyles.titleMedium.copyWith(color: widget.textPrimary, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Official starting lineups are typically confirmed 60 minutes before kickoff. Check back closer to match time.',
                      style: AppTextStyles.bodyMedium.copyWith(color: widget.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],

        // 4. STATS TAB CONTENT
        if (_selectedMainTabIndex == 2) ...[
          if (stats.isNotEmpty && stats.any((s) => s.homeValue != '0' && s.homeValue != '0%' && s.awayValue != '0' && s.awayValue != '0%'))
            _SectionCard(
              isDark: widget.isDark,
              label: 'Match Stats',
              child: Column(
                children: stats
                    .map(
                      (stat) => _MatchStatTile(
                        stat: stat,
                        textPrimary: widget.textPrimary,
                        textSecondary: widget.textSecondary,
                        borderColor: widget.borderColor,
                      ),
                    )
                    .toList(),
              ),
            )
          else
            _SectionCard(
              isDark: widget.isDark,
              label: 'Match Stats',
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    Icon(Icons.query_stats_rounded, size: 48, color: widget.textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    Text(
                      'No stats available yet',
                      style: AppTextStyles.titleMedium.copyWith(color: widget.textPrimary, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Match statistics will be available once the match begins.',
                      style: AppTextStyles.bodyMedium.copyWith(color: widget.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _MatchStatRow {
  final String label;
  final String homeValue;
  final String awayValue;

  _MatchStatRow({
    required this.label,
    required this.homeValue,
    required this.awayValue,
  });
}

class _MatchStatTile extends StatelessWidget {
  final _MatchStatRow stat;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;

  const _MatchStatTile({
    required this.stat,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final homeDouble = double.tryParse(stat.homeValue.replaceAll('%', '')) ?? 0;
    final awayDouble = double.tryParse(stat.awayValue.replaceAll('%', '')) ?? 0;
    final total = (homeDouble + awayDouble).clamp(1, double.infinity);
    final homeFraction = homeDouble / total;
    final awayFraction = awayDouble / total;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                stat.homeValue,
                style: AppTextStyles.bodyMedium.copyWith(color: textPrimary),
              ),
              Text(
                stat.label,
                style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
              ),
              Text(
                stat.awayValue,
                style: AppTextStyles.bodyMedium.copyWith(color: textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: (homeFraction * 100).round(),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.brandBlue,
                    borderRadius: BorderRadius.horizontal(
                      left: const Radius.circular(4),
                      right: Radius.circular(homeFraction == 1 ? 4 : 0),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: (awayFraction * 100).round(),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.info,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(awayFraction == 1 ? 4 : 0),
                      right: const Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineupPlayer {
  final String name;
  final int? id;
  final int? number;
  final String? grid;
  final String? pos;
  final String? photo;
  final String? rating;
  final int? age;
  final String? clubLogo;
  final bool subbedOut;
  final bool subbedIn;
  final bool yellowCard;
  final bool redCard;
  final int goals;
  final int assists;

  _LineupPlayer({
    required this.name,
    this.id,
    this.number,
    this.grid,
    this.pos,
    this.photo,
    this.rating,
    this.age,
    this.clubLogo,
    this.subbedOut = false,
    this.subbedIn = false,
    this.yellowCard = false,
    this.redCard = false,
    this.goals = 0,
    this.assists = 0,
  });
}

class _LineupTeam {
  final String name;
  final String formation;
  final String? coach;
  final String logo;
  final List<_LineupPlayer> starters;
  final List<_LineupPlayer> substitutes;

  _LineupTeam({
    required this.name,
    required this.formation,
    this.coach,
    this.logo = '',
    required this.starters,
    this.substitutes = const [],
  });
}

class _LineupCard extends StatelessWidget {
  final _LineupTeam team;
  final String subTab; // 'Performance' | 'Age' | 'Club'
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;

  const _LineupCard({
    required this.team,
    required this.subTab,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
  });

  int? _getRow(String? grid) {
    if (grid == null) return null;
    final parts = grid.split(':');
    if (parts.isNotEmpty) return int.tryParse(parts[0]);
    return null;
  }

  int? _getCol(String? grid) {
    if (grid == null) return null;
    final parts = grid.split(':');
    if (parts.length > 1) return int.tryParse(parts[1]);
    return null;
  }

  String _shortenPlayerName(String name) {
    final parts = name.trim().split(' ');
    if (parts.length <= 1) return name;
    final first = parts.first;
    final last = parts.last;
    if (first.isNotEmpty) return '${first[0]}. $last';
    return last;
  }

  Widget _avatarPlaceholder(int? number, {double size = 36}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF2C3E50),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        number?.toString() ?? '',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPlayerNode(_LineupPlayer player) {
    Widget? subTabBadge;
    if (subTab == 'Performance') {
      final ratingDouble = double.tryParse(player.rating ?? '') ?? 6.0;
      Color badgeColor = const Color(0xFFC62828); // Red
      if (ratingDouble >= 7.0) {
        badgeColor = const Color(0xFF2E7D32); // Green
      } else if (ratingDouble >= 5.0) {
        badgeColor = const Color(0xFFF9A825); // Amber
      }

      subTabBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
        decoration: BoxDecoration(
          color: badgeColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(color: Colors.black45, blurRadius: 2, offset: Offset(0, 1)),
          ],
        ),
        child: Text(
          player.rating ?? '6.2',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else if (subTab == 'Age') {
      subTabBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
        decoration: BoxDecoration(
          color: const Color(0xFF1E3A8A),
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(color: Colors.black45, blurRadius: 2, offset: Offset(0, 1)),
          ],
        ),
        child: Text(
          '${player.age ?? 25}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else if (subTab == 'Club') {
      if (player.clubLogo != null && player.clubLogo!.isNotEmpty) {
        subTabBadge = Container(
          width: 17,
          height: 17,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black45, blurRadius: 2, offset: Offset(0, 1)),
            ],
          ),
          padding: const EdgeInsets.all(1.5),
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: player.clubLogo!,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => const Icon(Icons.shield, size: 10, color: Colors.blueGrey),
            ),
          ),
        );
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Photo Avatar
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.5),
                  boxShadow: const [
                    BoxShadow(color: Colors.black45, blurRadius: 3, offset: Offset(0, 1)),
                  ],
                ),
                child: ClipOval(
                  child: (player.photo != null && player.photo!.isNotEmpty)
                      ? CachedNetworkImage(
                          imageUrl: player.photo!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => _avatarPlaceholder(player.number, size: 36),
                          errorWidget: (context, url, error) => _avatarPlaceholder(player.number, size: 36),
                        )
                      : _avatarPlaceholder(player.number, size: 36),
                ),
              ),

              // Subbed out red arrow
              if (player.subbedOut)
                Positioned(
                  top: -2,
                  left: -2,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Color(0xFFC62828),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 2)],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.arrow_downward, color: Colors.white, size: 10),
                  ),
                ),

              // Cards
              if (player.redCard || player.yellowCard)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 9,
                    height: 12,
                    decoration: BoxDecoration(
                      color: player.redCard ? const Color(0xFFC62828) : const Color(0xFFFFB300),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 2)],
                    ),
                  ),
                ),

              // Goals
              if (player.goals > 0)
                const Positioned(
                  bottom: -2,
                  left: -4,
                  child: Text('⚽', style: TextStyle(fontSize: 10)),
                ),

              // Assists
              if (player.assists > 0)
                const Positioned(
                  bottom: -2,
                  right: -4,
                  child: Text('👟', style: TextStyle(fontSize: 10)),
                ),

              // Sub-Tab badge (Performance / Age / Club)
              if (subTabBadge != null)
                Positioned(
                  bottom: -6,
                  child: subTabBadge,
                ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        Container(
          constraints: const BoxConstraints(maxWidth: 72),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            '${player.number != null ? "${player.number} " : ""}${_shortenPlayerName(player.name)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(color: Colors.black, blurRadius: 3, offset: Offset(0, 1)),
              ],
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildTacticalPitch(BuildContext context, List<_LineupPlayer> starters) {
    final Map<int, List<_LineupPlayer>> rowGroups = {};
    for (final player in starters) {
      final row = _getRow(player.grid) ?? 1;
      rowGroups.putIfAbsent(row, () => []).add(player);
    }

    final sortedRows = rowGroups.keys.toList()..sort();
    final maxRow = sortedRows.isNotEmpty ? sortedRows.last : 5;

    const pitchHeight = 440.0;
    const playerWidth = 72.0;
    const playerHeight = 72.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final pitchWidth = constraints.maxWidth;
        final List<Widget> playerWidgets = [];

        for (final row in sortedRows) {
          final rowPlayers = rowGroups[row]!;
          rowPlayers.sort((a, b) => (_getCol(a.grid) ?? 0).compareTo(_getCol(b.grid) ?? 0));

          final count = rowPlayers.length;
          double yFraction;
          if (maxRow <= 1) {
            yFraction = 0.5;
          } else {
            // Row 1 (GK) at top, Row max (Striker) at bottom
            yFraction = 0.13 + (row - 1) * (0.87 - 0.13) / (maxRow - 1);
          }

          for (int i = 0; i < count; i++) {
            final player = rowPlayers[i];
            double xFraction;
            if (count == 1) {
              xFraction = 0.5;
            } else if (count == 2) {
              xFraction = 0.30 + i * 0.40;
            } else if (count == 3) {
              xFraction = 0.20 + i * 0.30;
            } else if (count == 4) {
              xFraction = 0.13 + i * (0.74 / 3);
            } else {
              xFraction = 0.08 + i * (0.84 / (count - 1));
            }

            final left = xFraction * pitchWidth - playerWidth / 2;
            final top = yFraction * pitchHeight - playerHeight / 2;

            playerWidgets.add(
              Positioned(
                left: left,
                top: top,
                width: playerWidth,
                height: playerHeight,
                child: _buildPlayerNode(player),
              ),
            );
          }
        }

        return Container(
          height: pitchHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF356E42), Color(0xFF285934)],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: FootballPitchPainter(),
                  ),
                ),
                ...playerWidgets,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubstitutes(List<_LineupPlayer> substitutes) {
    if (substitutes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Substitutes',
          style: TextStyle(
            color: textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: substitutes.map((p) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF161922),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (p.number != null) ...[
                    Text(
                      '${p.number}',
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    p.name,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (p.subbedIn) ...[
                    const SizedBox(width: 5),
                    const Icon(Icons.arrow_upward, color: Colors.greenAccent, size: 12),
                  ],
                  if (p.yellowCard) ...[
                    const SizedBox(width: 5),
                    Container(
                      width: 7,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brandBlueSurface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar on pitch: Team logo, team name, formation pill
          Row(
            children: [
              if (team.logo.isNotEmpty) ...[
                ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: team.logo,
                    width: 24,
                    height: 24,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => const Icon(Icons.shield, size: 20),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  team.name,
                  style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E6B38),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  team.formation,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          if (team.coach != null) ...[
            const SizedBox(height: 6),
            Text(
              'Coach: ${team.coach}',
              style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
            ),
          ],
          const SizedBox(height: 14),

          // Tactical Soccer Pitch or Lineup Not Announced Placeholder
          if (team.starters.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2838).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor.withValues(alpha: 0.3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2838),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF4C82F7).withValues(alpha: 0.3)),
                    ),
                    child: const Icon(Icons.shield_outlined, color: Color(0xFF4C82F7), size: 26),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Lineup Not Yet Announced',
                    style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Official starting lineup for ${team.name} has not been published yet. Lineups are typically released 60 minutes before kickoff.',
                    style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            _buildTacticalPitch(context, team.starters),

          // Bench / Substitutes
          _buildSubstitutes(team.substitutes),
        ],
      ),
    );
  }
}

class _ShimmerSection extends StatelessWidget {
  final bool isDark;
  final double height;
  const _ShimmerSection({required this.isDark, this.height = 80});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
      highlightColor: isDark ? AppColors.darkOverlay : AppColors.lightOverlay,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: AppRadius.lgAll,
        ),
      ),
    );
  }
}

// ── Pulsing dot ───────────────────────────────────────────────────────────────

class _PulsingDot extends StatefulWidget {
  const _PulsingDot();
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scale = Tween<double>(
      begin: 0.7,
      end: 1.3,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: AppColors.error,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}



class FootballPitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final fillPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    final rect = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);

    // Outer boundary
    canvas.drawRect(rect, paint);

    // Penalty area (top)
    final penaltyBox = Rect.fromLTRB(
      rect.left + rect.width * 0.18,
      rect.top,
      rect.left + rect.width * 0.82,
      rect.top + rect.height * 0.20,
    );
    canvas.drawRect(penaltyBox, paint);

    // Goal area (top)
    final goalBox = Rect.fromLTRB(
      rect.left + rect.width * 0.35,
      rect.top,
      rect.left + rect.width * 0.65,
      rect.top + rect.height * 0.08,
    );
    canvas.drawRect(goalBox, paint);

    // Penalty spot (top)
    final penaltySpot = Offset(rect.left + rect.width / 2, rect.top + rect.height * 0.14);
    canvas.drawCircle(penaltySpot, 2.5, fillPaint);

    // Penalty arc (top)
    canvas.drawArc(
      Rect.fromCircle(center: penaltySpot, radius: rect.width * 0.14),
      0.65,
      math.pi - 1.3,
      false,
      paint,
    );

    // Halfway line (bottom)
    final halfY = rect.bottom;
    canvas.drawLine(Offset(rect.left, halfY), Offset(rect.right, halfY), paint);

    // Center circle arc at bottom
    canvas.drawArc(
      Rect.fromCircle(center: Offset(rect.left + rect.width / 2, halfY), radius: rect.width * 0.20),
      math.pi,
      math.pi,
      false,
      paint,
    );
    canvas.drawCircle(Offset(rect.left + rect.width / 2, halfY), 2.5, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MatchDetailFullShimmer extends StatelessWidget {
  final bool isDark;
  const _MatchDetailFullShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final baseColor = isDark ? const Color(0xFF18181B) : const Color(0xFFE8ECF2);
    final highlightColor = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F6F9);
    return Scaffold(
      appBar: AppBar(
        title: Shimmer.fromColors(
          baseColor: baseColor,
          highlightColor: highlightColor,
          child: Container(
            width: 120,
            height: 18,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
      body: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Score header card shimmer
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 16),
              // Odds row shimmer
              Container(
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(height: 16),
              // Broadcast shimmer
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(height: 16),
              // Stats shimmer
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

