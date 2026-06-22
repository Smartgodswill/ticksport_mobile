import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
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
            color: AppColors.brandGreen,
            onRefresh: () async =>
                ref.invalidate(fixturesProvider(_selectedDate)),
            child: fixturesAsync.when(
              loading: () => const ShimmerList(),
              error: (e, _) => _centered(
                icon: Icons.error_outline_rounded,
                message: 'Failed to load fixtures',
              ),
              data: (allMatches) {
                final matches = query.isEmpty
                    ? allMatches
                    : allMatches
                        .where((m) =>
                            m.homeTeamName.toLowerCase().contains(query) ||
                            m.awayTeamName.toLowerCase().contains(query) ||
                            m.leagueName.toLowerCase().contains(query))
                        .toList();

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
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + MediaQuery.of(context).padding.bottom),
                  itemCount: groups.length,
                  itemBuilder: (_, i) {
                    final league = groups.keys.elementAt(i);
                    final leagueMatches = groups[league]!;
                    return _LeagueGroup(
                        league: league, matches: leagueMatches);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _centered({required IconData icon, required String message}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon,
                    size: 48,
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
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
