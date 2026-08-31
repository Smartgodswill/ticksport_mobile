import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/error_extractor.dart';
import '../providers/matches_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/date_strip.dart';
import '../widgets/match_card.dart';
import '../widgets/shimmer_list.dart';

class ScheduleTab extends ConsumerStatefulWidget {
  const ScheduleTab({super.key});

  @override
  ConsumerState<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends ConsumerState<ScheduleTab> {
  late String _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = todayKey;
  }

  @override
  Widget build(BuildContext context) {
    final fixturesAsync = ref.watch(fixturesProvider(_selectedDate));
    final query = ref.watch(matchSearchQueryProvider).toLowerCase().trim();
    final selectedLeague = ref.watch(selectedLeagueFilterProvider);

    return Column(
      children: [
        // Date strip
        DateStrip(
          initialDate: _selectedDate,
          onDateSelected: (d) => setState(() => _selectedDate = d),
        ),

        // Fixtures list
        Expanded(
          child: RefreshIndicator(
            color: AppColors.brandBlue,
            onRefresh: () async =>
                ref.invalidate(fixturesProvider(_selectedDate)),
            child: fixturesAsync.when(
              loading: () => const ShimmerList(),
              error: (e, _) => _centered(
                icon: Icons.wifi_off_rounded,
                message: ErrorExtractor.extract(e),
                onRetry: () => ref.invalidate(fixturesProvider(_selectedDate)),
              ),
              data: (allMatches) {
                var matches = allMatches;
                if (selectedLeague != 'All Matches' && selectedLeague != 'All') {
                  matches = matches.where((m) => m.leagueName.toLowerCase().contains(selectedLeague.toLowerCase())).toList();
                }
                if (query.isNotEmpty) {
                  matches = matches.where((m) =>
                      m.homeTeamName.toLowerCase().contains(query) ||
                      m.awayTeamName.toLowerCase().contains(query) ||
                      m.leagueName.toLowerCase().contains(query)).toList();
                }

                if (matches.isEmpty) {
                  return _centered(
                    icon: query.isEmpty
                        ? Icons.sports_soccer_rounded
                        : Icons.search_off_rounded,
                    message: query.isEmpty
                        ? 'No matches scheduled'
                        : 'No matches found for "$query"',
                  );
                }
                final groups = groupByLeague(matches);
                return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    4,
                    16,
                    16 + MediaQuery.of(context).padding.bottom,
                  ),
                  itemCount: groups.length,
                  itemBuilder: (_, i) {
                    final league = groups.keys.elementAt(i);
                    final leagueMatches = groups[league]!;
                    return _LeagueGroup(
                      league: league,
                      matches: leagueMatches,
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _centered({
    required IconData icon,
    required String message,
    VoidCallback? onRetry,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.04),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        size: 32,
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.lightTextTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Try Again'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brandBlue,
                        side: BorderSide(
                          color: AppColors.brandBlue.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LeagueGroup extends StatelessWidget {
  final String league;
  final List matches;

  const _LeagueGroup({required this.league, required this.matches});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            league,
            style: AppTextStyles.labelLarge.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ),
        ...matches.map((m) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MatchCard(
                match: m,
                onTap: () => context.push('/matches/${m.id}'),
              ),
            )),
        const SizedBox(height: 4),
      ],
    );
  }
}

String get todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());
