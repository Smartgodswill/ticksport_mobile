import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/matches_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/match_card.dart';
import '../widgets/shimmer_list.dart';

class LiveTab extends ConsumerWidget {
  const LiveTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveAsync = ref.watch(liveMatchesProvider);
    final query = ref.watch(matchSearchQueryProvider).toLowerCase().trim();

    return RefreshIndicator(
      color: AppColors.brandGreen,
      onRefresh: () => ref.read(liveMatchesProvider.notifier).refresh(),
      child: liveAsync.when(
        loading: () => const ShimmerList(),
        error: (e, s) => _EmptyState(message: e.toString()),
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
            return _EmptyState(
              icon: query.isEmpty
                  ? Icons.sports_soccer_rounded
                  : Icons.search_off_rounded,
              message: query.isEmpty
                  ? 'No live matches right now'
                  : 'No matches found for "$query"',
            );
          }
          final groups = groupByLeague(matches);
          return ListView.builder(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + MediaQuery.of(context).padding.bottom),
            itemCount: groups.length,
            itemBuilder: (_, i) {
              final league = groups.keys.elementAt(i);
              final leagueMatches = groups[league]!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      league,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  ...leagueMatches.map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: MatchCard(
                          match: m,
                          onTap: () => context.push('/matches/${m.id}'),
                        ),
                      )),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const _EmptyState({
    this.message = 'Something went wrong',
    this.icon = Icons.error_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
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
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
