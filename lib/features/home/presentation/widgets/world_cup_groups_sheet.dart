import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/world_cup_group.dart';
import '../pages/world_cup_group_detail_page.dart';
import '../providers/world_cup_provider.dart';
export '../providers/world_cup_provider.dart' show worldCupStandingsProvider;

void showWorldCupGroupsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const WorldCupGroupsSheet(),
  );
}

class WorldCupGroupsSheet extends ConsumerWidget {
  const WorldCupGroupsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final groupsAsync = ref.watch(worldCupStandingsProvider);
    final sheetBg = isDark ? const Color(0xFF0E0E0E) : const Color(0xFFF5F5F5);

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) => Container(
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // ── Drag handle ────────────────────────────────────────────────
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.18)
                    : Colors.black.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // ── Header ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/png/fifa.png',
                    height: 36,
                    errorBuilder: (_, err, stack) => const Icon(
                      Icons.emoji_events_rounded,
                      color: AppColors.brandGreen,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('FIFA World Cup 2026',
                          style: AppTextStyles.titleLarge.copyWith(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                            fontWeight: FontWeight.w800,
                          )),
                      Text('Group Stage Standings',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          )),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 24),

            // ── Groups grid ────────────────────────────────────────────────
            Expanded(
              child: groupsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.brandGreen),
                ),
                error: (e, _) => Center(
                  child: Text(
                    'Failed to load groups',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
                data: (standings) => GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: standings.groups.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WorldCupGroupDetailPage(
                            group: standings.groups[i],
                          ),
                        ),
                      );
                    },
                    child:
                        _GroupCard(group: standings.groups[i], isDark: isDark),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Group card ────────────────────────────────────────────────────────────────

class _GroupCard extends StatelessWidget {
  final WcGroup group;
  final bool isDark;

  const _GroupCard({required this.group, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.07);
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Group header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.brandGreen.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                Text(
                  group.name,
                  style: AppTextStyles.titleSmall.copyWith(
                    color: AppColors.brandGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  'Pts',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Column headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Team',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ),
                _StatLabel('P', textSecondary),
                _StatLabel('W', textSecondary),
                _StatLabel('D', textSecondary),
                _StatLabel('L', textSecondary),
                _StatLabel('Pts', textSecondary, bold: true),
              ],
            ),
          ),

          // Teams
          ...group.teams.asMap().entries.map((entry) {
            final pos = entry.key;
            final team = entry.value;
            final isQualified = pos < 2;

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
              decoration: isQualified
                  ? BoxDecoration(
                      color: AppColors.brandGreen.withValues(alpha: 0.06),
                      borderRadius: AppRadius.smAll,
                    )
                  : null,
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 14,
                    child: team.logo.isNotEmpty
                        ? Image.network(
                            team.logo,
                            fit: BoxFit.cover,
                            errorBuilder: (_, e, stack) => Text(
                              team.flag,
                              style: const TextStyle(fontSize: 12),
                            ),
                          )
                        : Text(
                            team.flag,
                            style: const TextStyle(fontSize: 12),
                          ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      team.name,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: textPrimary,
                        fontWeight: isQualified ? FontWeight.w700 : FontWeight.w400,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _StatCell('${team.played}', textSecondary),
                  _StatCell('${team.won}', textSecondary),
                  _StatCell('${team.drawn}', textSecondary),
                  _StatCell('${team.lost}', textSecondary),
                  _StatCell(
                    '${team.points}',
                    isQualified ? AppColors.brandGreen : textPrimary,
                    bold: true,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatLabel extends StatelessWidget {
  final String text;
  final Color color;
  final bool bold;
  const _StatLabel(this.text, this.color, {this.bold = false});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 20,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.labelSmall.copyWith(
            color: color,
            fontSize: 10,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      );
}

class _StatCell extends StatelessWidget {
  final String text;
  final Color color;
  final bool bold;
  const _StatCell(this.text, this.color, {this.bold = false});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 20,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.labelSmall.copyWith(
            color: color,
            fontSize: 11,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      );
}
