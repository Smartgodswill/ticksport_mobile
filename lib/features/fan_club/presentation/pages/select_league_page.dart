import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../config/routes/route_names.dart';
import '../providers/fan_club_provider.dart';
import '../widgets/step_progress_bar.dart';
import '../../data/models/fan_club_model.dart';

class SelectLeaguePage extends ConsumerStatefulWidget {
  const SelectLeaguePage({super.key});

  @override
  ConsumerState<SelectLeaguePage> createState() => _SelectLeaguePageState();
}

class _SelectLeaguePageState extends ConsumerState<SelectLeaguePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaguesAsync = ref.watch(fanClubLeaguesProvider);
    final activeFilter = ref.watch(leagueFilterCategoryProvider);
    final searchQuery = ref.watch(leagueSearchQueryProvider);

    final canPop = Navigator.of(context).canPop() || context.canPop();

    void handleBack() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else if (context.canPop()) {
        context.pop();
      } else {
        context.go(RouteNames.fanClubHome);
      }
    }

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go(RouteNames.fanClubHome);
      },
      child: Scaffold(
        backgroundColor: AppColors.darkBg,
        appBar: AppBar(
          backgroundColor: AppColors.darkBg,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.white),
            onPressed: handleBack,
          ),
        title: const Text(
          'PREDICT FAN CLUB',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ── Step 1 Progress Bar (33%) ────────────────────────────────────
          const StepProgressBar(step: 1, title: 'Select League'),

          // ── Search & Filters ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                ref.read(leagueSearchQueryProvider.notifier).state = val;
              },
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.darkSurface,
                hintText: 'Filter by competition or country...',
                hintStyle: const TextStyle(color: Color(0xFF71717A), fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Color(0xFFA1A1AA), size: 20),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Color(0xFF71717A), size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(leagueSearchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.darkBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.darkBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white),
                ),
              ),
            ),
          ),

          // ── Filter Chips: ALL, TOP 5 EUROPEAN, INTERNATIONAL, DOMESTIC ───
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _filterChip('ALL', activeFilter == 'ALL', () {
                  ref.read(leagueFilterCategoryProvider.notifier).state = 'ALL';
                }),
                const SizedBox(width: 8),
                _filterChip('TOP 5 EUROPEAN', activeFilter == 'TOP 5 EUROPEAN', () {
                  ref.read(leagueFilterCategoryProvider.notifier).state = 'TOP 5 EUROPEAN';
                }),
                const SizedBox(width: 8),
                _filterChip('INTERNATIONAL', activeFilter == 'INTERNATIONAL', () {
                  ref.read(leagueFilterCategoryProvider.notifier).state = 'INTERNATIONAL';
                }),
                const SizedBox(width: 8),
                _filterChip('DOMESTIC', activeFilter == 'DOMESTIC', () {
                  ref.read(leagueFilterCategoryProvider.notifier).state = 'DOMESTIC';
                }),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ── Fast Ticker Bar ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _tickerTag('LIVE POLL MATRIX', const Color(0xFFE4E4E7)),
                _tickerTag('MATCHWEEK MVP', const Color(0xFFE4E4E7)),
                _tickerTag('LOCK-IN FAST TAP', const Color(0xFFE4E4E7)),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ── Leagues List ─────────────────────────────────────────────────
          Expanded(
            child: leaguesAsync.when(
              data: (leagues) {
                var filtered = leagues;

                if (searchQuery.isNotEmpty) {
                  final q = searchQuery.toLowerCase();
                  filtered = filtered.where((l) {
                    return l.name.toLowerCase().contains(q) ||
                        l.country.toLowerCase().contains(q);
                  }).toList();
                }

                if (activeFilter == 'TOP 5 EUROPEAN') {
                  const top5 = [39, 140, 135, 78, 61]; // PL, La Liga, Serie A, Bundesliga, Ligue 1
                  filtered = filtered.where((l) => top5.contains(l.leagueId)).toList();
                } else if (activeFilter == 'INTERNATIONAL') {
                  filtered = filtered.where((l) => l.country == 'Europe' || l.country == 'World').toList();
                }

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text(
                      'No competitions match your search.',
                      style: TextStyle(color: Color(0xFFA1A1AA)),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final league = filtered[index];
                    return _buildLeagueItem(context, league);
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (err, _) => Center(
                child: Text(
                  'Error loading leagues: $err',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ),
          ),

          // ── Bottom Quick Hint ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFF141417),
            child: Row(
              children: const [
                Icon(Icons.touch_app, size: 16, color: Color(0xFFE4E4E7)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'QUICK TAP SELECTION: Select any league to view clubs with open voting.',
                    style: TextStyle(
                      color: Color(0xFFA1A1AA),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _filterChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : AppColors.darkSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.white : AppColors.darkBorder,
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : const Color(0xFFA1A1AA),
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _tickerTag(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildLeagueItem(BuildContext context, FanClubLeague league) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            context.push('/fan-club/leagues/${league.leagueId}/clubs', extra: league);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // League Logo
                Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F1F23),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: league.imageUrl != null && league.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: league.imageUrl!,
                          fit: BoxFit.contain,
                          errorWidget: (context, url, error) => const Icon(
                            Icons.emoji_events,
                            color: Colors.white54,
                          ),
                        )
                      : const Icon(Icons.emoji_events, color: Colors.white54),
                ),
                const SizedBox(width: 12),

                // Name & Country
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              league.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF27272A),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              league.country.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFFA1A1AA),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${league.clubsCount} Clubs • Gameweek Ballot Open',
                        style: const TextStyle(
                          color: Color(0xFFA1A1AA),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // Active Badge
                if (league.activeCyclesCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4E4E7).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE4E4E7), width: 0.8),
                    ),
                    child: Text(
                      '${league.activeCyclesCount} VOTES',
                      style: const TextStyle(
                        color: Color(0xFFE4E4E7),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),

                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios, color: Color(0xFF71717A), size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
