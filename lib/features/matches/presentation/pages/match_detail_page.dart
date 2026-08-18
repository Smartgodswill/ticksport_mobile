import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ticksport/config/routes/route_names.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';
import '../providers/matches_provider.dart';
import '../widgets/team_logo.dart';
import '../widgets/watch_live_unavailable_bottom_sheet.dart';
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
    final statusAsync = ref.watch(userStatusProvider);
    // Gate: Users without at least 20 coins cannot see detail - show lock UI
    final status = statusAsync.valueOrNull;
    if (status != null && status.coinBalance < 20) {
      return _LockedDetailPage(currentBalance: status.coinBalance);
    }
    // Listen for 403 and alert about coin requirement
    ref.listen(matchDetailProvider(matchId), (prev, next) {
      next.whenOrNull(
        error: (e, s) {
          if (e is DioException && e.response?.statusCode == 403) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Insufficient coins to view match details. Please top up your credits.',
                    ),
                    backgroundColor: AppColors.error,
                  ),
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

// ── Lock page for BASIC plan ──────────────────────────────────────────────────

class _LockedDetailPage extends StatelessWidget {
  final int currentBalance;
  const _LockedDetailPage({required this.currentBalance});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Match Detail')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.brandBlueSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.brandBlue.withValues(alpha: 0.3),
                  ),
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: AppColors.brandBlue,
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Match Details Locked',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'You need credits to see match stats, commentary & odds. Unlocking requires a minimum balance of 20 coins (Your balance: $currentBalance).',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.push(RouteNames.packages),
                  child: const Text('Top Up Credits'),
                ),
              ),
            ],
          ),
        ),
      ),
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

    // Auto-update details periodically if the match is live
    if (widget.match.status == MatchStatus.live) {
      _startRefreshTimer();
    }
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
                  'This match has ended. Odds, predictions, and active live streams are no longer available. You can still view the finalized stats and lineups below.',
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

            // ── Odds ─────────────────────────────────────────────────────────
            if (isEnrichedLoading && match.odds == null) ...[
              _ShimmerSection(isDark: isDark, height: 72),
              const SizedBox(height: 12),
            ] else if (match.odds == null || match.odds!.isEmpty) ...[
              _SectionCard(
                isDark: isDark,
                label: 'Predictions',
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: textSecondary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Predictions are not available for this match.',
                          style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ] else ...[
              (() {
                final isUpcoming = match.status == MatchStatus.upcoming;
                final isLiveGame = match.status == MatchStatus.live;
                final displayLabel = isUpcoming
                    ? 'Odds (Tap to place stake prediction)'
                    : (isLiveGame 
                        ? 'Odds (Locked — Match is live)' 
                        : 'Odds (Locked — Match has ended)');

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
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isLiveGame 
                                ? 'You cannot place stakes on matches that have already started.' 
                                : 'You cannot place stakes on matches that have ended.'),
                            backgroundColor: AppColors.error,
                          ),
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
            ] else if (match.broadcast != null || match.tvChannel != null) ...[
              _SectionCard(
                isDark: isDark,
                label: 'Where to Watch',
                child: _BroadcastSection(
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
  final String? tvChannel;
  final Map<String, dynamic>? broadcast;
  final Color textPrimary;
  final Color textSecondary;

  const _BroadcastSection({
    this.tvChannel,
    this.broadcast,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final channels = <String>[];
    if (tvChannel != null) channels.add(tvChannel!);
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

    if (channels.isEmpty) {
      return Text(
        'No broadcast info available',
        style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
      );
    }

    return Wrap(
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
    );
  }
}

class _LiveStatsLineupsSection extends StatelessWidget {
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

  List<_MatchStatRow> _buildStats() {
    final rawStats = match.stats;
    if (rawStats == null) return [];

    if (rawStats['response'] is List) {
      final response = rawStats['response'] as List;
      if (response.length >= 2) {
        // API-Football style: response has stats for home and away separately.
        final firstTeamMap = response[0] as Map<String, dynamic>;
        final secondTeamMap = response[1] as Map<String, dynamic>;

        final firstTeamName = firstTeamMap['team']?['name']?.toString().toLowerCase() ?? '';
        final secondTeamName = secondTeamMap['team']?['name']?.toString().toLowerCase() ?? '';
        final homeName = match.homeTeamName.toLowerCase();

        List<dynamic> homeStatsList;
        List<dynamic> awayStatsList;

        if (firstTeamName.contains(homeName) ||
            homeName.contains(firstTeamName) ||
            firstTeamName == homeName) {
          homeStatsList = firstTeamMap['statistics'] as List? ?? [];
          awayStatsList = secondTeamMap['statistics'] as List? ?? [];
        } else if (secondTeamName.contains(homeName) ||
            homeName.contains(secondTeamName) ||
            secondTeamName == homeName) {
          homeStatsList = secondTeamMap['statistics'] as List? ?? [];
          awayStatsList = firstTeamMap['statistics'] as List? ?? [];
        } else {
          homeStatsList = firstTeamMap['statistics'] as List? ?? [];
          awayStatsList = secondTeamMap['statistics'] as List? ?? [];
        }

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
      } else if (response.isNotEmpty && response[0] is Map) {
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
                  
                  homeValue ??= '';
                  awayValue ??= '';
                  
                  return _MatchStatRow(
                    label: type,
                    homeValue: homeValue.toString(),
                    awayValue: awayValue.toString(),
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

  List<_LineupTeam> _buildLineups() {
    final rawLineups = match.lineups;
    if (rawLineups == null) return [];

    final teams = <_LineupTeam>[];

    for (final entry in rawLineups) {
      if (entry is Map<String, dynamic>) {
        final teamInfo = entry['team'] as Map<String, dynamic>?;
        final name =
            teamInfo?['name']?.toString() ??
            entry['team_name']?.toString() ??
            'Team';
        final formation = entry['formation']?.toString() ?? 'Unknown';
        final coachName = (entry['coach'] is Map<String, dynamic>)
            ? entry['coach']!['name']?.toString()
            : entry['coach']?.toString();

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
                starters.add(_LineupPlayer(
                  name: playerName,
                  id: id,
                  number: number,
                  grid: grid,
                  pos: pos,
                ));
              }
            }
          }
        }

        teams.add(
          _LineupTeam(
            name: name,
            formation: formation,
            coach: coachName,
            starters: starters,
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

  @override
  Widget build(BuildContext context) {
    final stats = _buildStats();
    final lineups = _buildLineups();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (match.status != MatchStatus.upcoming) ...[
          if (match.events != null && match.events!.isNotEmpty)
            _SectionCard(
              isDark: isDark,
              label: 'Match Events',
              child: Column(
                children: match.events!
                    .map((e) => _buildEventTile(
                          Map<String, dynamic>.from(e as Map),
                          textPrimary,
                          textSecondary,
                        ))
                    .toList(),
              ),
            )
          else
            _SectionCard(
              isDark: isDark,
              label: 'Match Events',
              child: Text(
                'Live match events for this match not available.',
                style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
              ),
            ),
          const SizedBox(height: 12),
        ],
        if (stats.isNotEmpty)
          _SectionCard(
            isDark: isDark,
            label: 'Match Stats',
            child: Column(
              children: stats
                  .take(8)
                  .map(
                    (stat) => _MatchStatTile(
                      stat: stat,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      borderColor: borderColor,
                    ),
                  )
                  .toList(),
            ),
          ),
        if (stats.isNotEmpty && lineups.isNotEmpty) const SizedBox(height: 12),
        if (lineups.isNotEmpty)
          _SectionCard(
            isDark: isDark,
            label: 'Lineups',
            child: Column(
              children: lineups
                  .map(
                    (team) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _LineupCard(
                        team: team,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        borderColor: borderColor,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        if (stats.isEmpty && lineups.isEmpty)
          _SectionCard(
            isDark: isDark,
            label: 'Live Match Data',
            child: Text(
              'Real-time stats and lineups are not available for this match yet.',
              style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
            ),
          ),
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
                      left: Radius.circular(4),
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

  _LineupPlayer({
    required this.name,
    this.id,
    this.number,
    this.grid,
    this.pos,
  });
}

class _LineupTeam {
  final String name;
  final String formation;
  final String? coach;
  final List<_LineupPlayer> starters;

  _LineupTeam({
    required this.name,
    required this.formation,
    this.coach,
    required this.starters,
  });
}

class _LineupCard extends StatelessWidget {
  final _LineupTeam team;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;

  const _LineupCard({
    required this.team,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
  });

  int? _getRow(String? grid) {
    if (grid == null) return null;
    final parts = grid.split(':');
    if (parts.isNotEmpty) {
      return int.tryParse(parts[0]);
    }
    return null;
  }

  int? _getCol(String? grid) {
    if (grid == null) return null;
    final parts = grid.split(':');
    if (parts.length > 1) {
      return int.tryParse(parts[1]);
    }
    return null;
  }

  String _shortenPlayerName(String name) {
    final parts = name.trim().split(' ');
    if (parts.length <= 1) return name;
    final first = parts.first;
    final last = parts.last;
    if (first.isNotEmpty) {
      return '${first[0]}. $last';
    }
    return last;
  }

  Widget _avatarPlaceholder(int? number, {double size = 28}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.brandBlue.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.4), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        number?.toString() ?? '',
        style: AppTextStyles.labelSmall.copyWith(
          color: Colors.white,
          fontSize: size * 0.35,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTacticalPitch(BuildContext context, List<_LineupPlayer> starters) {
    final Map<int, List<_LineupPlayer>> rowGroups = {};
    for (final player in starters) {
      final row = _getRow(player.grid);
      if (row != null) {
        rowGroups.putIfAbsent(row, () => []).add(player);
      }
    }

    final sortedRows = rowGroups.keys.toList()..sort();
    final maxRow = sortedRows.isNotEmpty ? sortedRows.last : 5;

    const pitchHeight = 360.0;
    const playerWidth = 72.0;
    const playerHeight = 58.0;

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
            yFraction = 0.88 - (row - 1) * (0.88 - 0.12) / (maxRow - 1);
          }

          for (int i = 0; i < count; i++) {
            final player = rowPlayers[i];
            double xFraction;
            if (count == 1) {
              xFraction = 0.5;
            } else {
              final double margin = count == 2 ? 0.28 : (count == 3 ? 0.22 : 0.14);
              xFraction = margin + i * (1.0 - 2 * margin) / (count - 1);
            }

            final left = xFraction * pitchWidth - playerWidth / 2;
            final top = yFraction * pitchHeight - playerHeight / 2;

            playerWidgets.add(
              Positioned(
                left: left,
                top: top,
                width: playerWidth,
                height: playerHeight,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (player.id != null)
                      ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: 'https://media.api-sports.io/football/players/${player.id}.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => _avatarPlaceholder(player.number),
                          errorWidget: (context, url, error) => _avatarPlaceholder(player.number),
                        ),
                      )
                    else
                      _avatarPlaceholder(player.number),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.2), width: 0.5),
                      ),
                      child: Text(
                        _shortenPlayerName(player.name),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        }

        return Container(
          height: pitchHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF03162C),
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.2)),
          ),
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
        );
      },
    );
  }

  Widget _buildWrapList(BuildContext context, List<_LineupPlayer> starters, bool isDark) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: starters
          .map(
            (player) => Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF001208) : const Color(0xFF003016),
                borderRadius: AppRadius.mdAll,
                border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (player.id != null) ...[
                    ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: 'https://media.api-sports.io/football/players/${player.id}.png',
                        width: 20,
                        height: 20,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => _avatarPlaceholder(player.number, size: 20),
                        errorWidget: (context, url, error) => _avatarPlaceholder(player.number, size: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ] else if (player.number != null) ...[
                    _avatarPlaceholder(player.number, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    player.name,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final startersWithGrid = team.starters.where((p) => _getRow(p.grid) != null).toList();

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
          Row(
            children: [
              Expanded(
                child: Text(
                  team.name,
                  style: AppTextStyles.titleMedium.copyWith(color: textPrimary),
                ),
              ),
              Text(
                team.formation,
                style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
              ),
            ],
          ),
          if (team.coach != null) ...[
            const SizedBox(height: 8),
            Text(
              'Coach: ${team.coach}',
              style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
            ),
          ],
          const SizedBox(height: 12),
          startersWithGrid.length >= 7
              ? _buildTacticalPitch(context, team.starters)
              : _buildWrapList(context, team.starters, isDark),
        ],
      ),
    );
  }
}

// ── Shimmer placeholder for sections still loading ────────────────────────────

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
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Outer boundary
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Center line
    canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), paint);

    // Center circle
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 40, paint);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 2, paint..style = PaintingStyle.fill);
    paint.style = PaintingStyle.stroke; // reset

    // Penalty area (bottom - Goalkeeper side)
    canvas.drawRect(Rect.fromLTRB(size.width * 0.2, size.height * 0.8, size.width * 0.8, size.height), paint);
    // Goal area (bottom)
    canvas.drawRect(Rect.fromLTRB(size.width * 0.35, size.height * 0.92, size.width * 0.65, size.height), paint);

    // Penalty area (top)
    canvas.drawRect(Rect.fromLTRB(size.width * 0.2, 0, size.width * 0.8, size.height * 0.2), paint);
    // Goal area (top)
    canvas.drawRect(Rect.fromLTRB(size.width * 0.35, 0, size.width * 0.65, size.height * 0.08), paint);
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

