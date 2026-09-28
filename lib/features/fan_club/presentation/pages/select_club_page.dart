import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../config/routes/route_names.dart';
import '../providers/fan_club_provider.dart';
import '../widgets/step_progress_bar.dart';
import '../../data/models/fan_club_model.dart';

class SelectClubPage extends ConsumerStatefulWidget {
  final int leagueId;
  final FanClubLeague? league;

  const SelectClubPage({
    super.key,
    required this.leagueId,
    this.league,
  });

  @override
  ConsumerState<SelectClubPage> createState() => _SelectClubPageState();
}

class _SelectClubPageState extends ConsumerState<SelectClubPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clubsAsync = ref.watch(fanClubLeagueClubsProvider(widget.leagueId));
    final searchQuery = ref.watch(clubSearchQueryProvider);

    final canPop = Navigator.of(context).canPop() || context.canPop();

    void handleBack() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else if (context.canPop()) {
        context.pop();
      } else {
        context.go(RouteNames.fanClubSelectLeague);
      }
    }

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go(RouteNames.fanClubSelectLeague);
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
        title: Text(
          widget.league?.name ?? 'SELECT CLUB',
          style: const TextStyle(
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
          // ── Step 2 Progress Bar (66%) ────────────────────────────────────
          const StepProgressBar(step: 2, title: 'Select Club'),

          // ── Search Bar ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                ref.read(clubSearchQueryProvider.notifier).state = val;
              },
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.darkSurface,
                hintText: 'Filter clubs (e.g. Liverpool, City, Arsenal)...',
                hintStyle: const TextStyle(color: Color(0xFF71717A), fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Color(0xFFA1A1AA), size: 20),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Color(0xFF71717A), size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(clubSearchQueryProvider.notifier).state = '';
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

          // ── Followed Clubs Quick Bar ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'FEATURED CLUBS',
                  style: TextStyle(
                    color: Color(0xFFA1A1AA),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  'QUICK VOTE',
                  style: TextStyle(
                    color: Color(0xFFE4E4E7),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ── Clubs Grid ───────────────────────────────────────────────────
          Expanded(
            child: clubsAsync.when(
              data: (clubs) {
                var filtered = clubs;
                if (searchQuery.isNotEmpty) {
                  final q = searchQuery.toLowerCase();
                  filtered = filtered.where((c) => c.name.toLowerCase().contains(q)).toList();
                }

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text(
                      'No clubs found matching your search.',
                      style: TextStyle(color: Color(0xFFA1A1AA)),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final club = filtered[index];
                    return _buildClubCard(context, club);
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (err, _) => Center(
                child: Text(
                  'Error loading clubs: $err',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildClubCard(BuildContext context, FanClubTeam club) {
    final hasActive = club.hasActiveCycle && club.activeCycle != null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasActive ? const Color(0xFFE4E4E7).withValues(alpha: 0.4) : AppColors.darkBorder,
          width: hasActive ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            context.push('/fan-club/clubs/${club.clubId}/players', extra: club);
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top row: Logo + Status Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F1F23),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: club.logoUrl != null && club.logoUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: club.logoUrl!,
                              fit: BoxFit.contain,
                              errorWidget: (context, url, error) => const Icon(
                                Icons.shield,
                                color: Colors.white54,
                              ),
                            )
                          : const Icon(Icons.shield, color: Colors.white54),
                    ),
                    if (hasActive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4E4E7).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE4E4E7), width: 0.8),
                        ),
                        child: const Text(
                          'ACTIVE',
                          style: TextStyle(
                            color: Color(0xFFE4E4E7),
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF27272A),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'IDLE',
                          style: TextStyle(
                            color: Color(0xFF71717A),
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),

                // Middle: Club Name
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      club.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasActive ? club.activeCycle!.title : 'Gameweek Ballot',
                      style: const TextStyle(
                        color: Color(0xFFA1A1AA),
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),

                // Bottom: Nominees Count or Ballot Prompt
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4E4E7).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'SELECT PLAYER',
                    style: TextStyle(
                      color: Color(0xFFE4E4E7),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
