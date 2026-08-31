import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/error_extractor.dart';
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
    final selectedLeague = ref.watch(selectedLeagueFilterProvider);

    return RefreshIndicator(
      color: AppColors.brandBlue,
      onRefresh: () => ref.read(liveMatchesProvider.notifier).refresh(),
      child: liveAsync.when(
        loading: () => const ShimmerList(),
        error: (e, s) => _EmptyState(
          icon: Icons.wifi_off_rounded,
          message: ErrorExtractor.extract(e),
          onRetry: () => ref.read(liveMatchesProvider.notifier).refresh(),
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
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              16 + MediaQuery.of(context).padding.bottom,
            ),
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
  final VoidCallback? onRetry;

  const _EmptyState({
    this.message = 'Something went wrong',
    this.icon = Icons.error_outline_rounded,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height * 0.5,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        alignment: Alignment.center,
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
    );
  }
}
