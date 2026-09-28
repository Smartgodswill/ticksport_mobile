import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../config/routes/route_names.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../providers/fan_club_provider.dart';
import '../../data/models/fan_club_model.dart';

class FanClubHomePage extends ConsumerWidget {
  const FanClubHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaguesAsync = ref.watch(fanClubLeaguesProvider);
    final userStatus = ref.watch(userStatusProvider).valueOrNull;
    final isPro = userStatus?.isPro ?? false;

    final canPop = Navigator.of(context).canPop() || context.canPop();

    void handleBack() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else if (context.canPop()) {
        context.pop();
      } else {
        context.go(RouteNames.game);
      }
    }

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go(RouteNames.game);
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
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'PREDICT',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'FAN CLUB MVP',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        actions: [
          if (isPro)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFD700), width: 1),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.stars, color: Color(0xFFFFD700), size: 14),
                  SizedBox(width: 4),
                  Text(
                    'VIP STATUS',
                    style: TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: Colors.white,
        backgroundColor: AppColors.darkSurface,
        onRefresh: () async {
          ref.invalidate(fanClubLeaguesProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── 1. Live Voting Pulse Hero Card ──────────────────────────────
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1F1F23), Color(0xFF141417)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.darkBorder, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE4E4E7),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFFE4E4E7),
                                    blurRadius: 6,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'FAN CLUB AWARDS • LIVE VOTING PULSE',
                              style: TextStyle(
                                color: Color(0xFFA1A1AA),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE4E4E7).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE4E4E7), width: 0.8),
                          ),
                          child: const Text(
                            'OPEN',
                            style: TextStyle(
                              color: Color(0xFFE4E4E7),
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Vote for Official Player of the Week',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Every certified supporter ballot tallies 1 vote. Standout performances across Europe\'s top leagues.',
                      style: TextStyle(
                        color: Color(0xFFA1A1AA),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Protocol Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF191920),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF27272A)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.bolt, color: Color(0xFFE4E4E7), size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '3-TAP QUICK VOTE PROTOCOL',
                                  style: TextStyle(
                                    color: Color(0xFFE4E4E7),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Select League → Pick Club → Lock in MVP ballot',
                                  style: TextStyle(
                                    color: Color(0xFFA1A1AA),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── 2. Call To Action Button: Start Ballot Stream ───────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    context.push(RouteNames.fanClubSelectLeague);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.how_to_vote, size: 20, color: Colors.black),
                      SizedBox(width: 10),
                      Text(
                        'EXPLORE LEAGUES & CLUBS',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── 3. Active Leagues & Cycles ──────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.sports_soccer, color: Color(0xFFE4E4E7), size: 18),
                      SizedBox(width: 8),
                      Text(
                        'FEATURED COMPETITIONS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => context.push(RouteNames.fanClubSelectLeague),
                    child: const Text(
                      'View All →',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              leaguesAsync.when(
                data: (leagues) {
                  if (leagues.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'No active competitions right now.',
                          style: TextStyle(color: Color(0xFFA1A1AA)),
                        ),
                      ),
                    );
                  }

                  // Display the first 4 known leagues, and allow browsing all via the dropdown
                  final top4 = leagues.take(4).toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Compact Dropdown Pill (Like Homepage) ───────────────
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: GestureDetector(
                          onTap: () => _openFanClubLeagueSelector(context, leagues),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF18181D),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFF27272A),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.emoji_events_outlined,
                                  size: 14,
                                  color: Color(0xFFA1A1AA),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'All Leagues',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF27272A),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${leagues.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 16,
                                  color: Color(0xFFA1A1AA),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // First 4 known competitions
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: top4.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final league = top4[index];
                          return _buildFeaturedLeagueCard(context, league);
                        },
                      ),
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
                error: (err, _) => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Failed to load competitions: $err',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildFeaturedLeagueCard(BuildContext context, FanClubLeague league) {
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
                // League Logo Container
                Container(
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F1F23),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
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
                const SizedBox(width: 14),

                // Name + Country
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        league.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${league.country} • ${league.clubsCount} Clubs',
                        style: const TextStyle(
                          color: Color(0xFFA1A1AA),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // Active Cycles Count / Live Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: league.hasActiveBallot
                        ? const Color(0xFFE4E4E7).withValues(alpha: 0.18)
                        : (league.isActive
                            ? const Color(0xFF27272A)
                            : const Color(0xFF1E1E22)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: league.hasActiveBallot
                          ? const Color(0xFFE4E4E7)
                          : const Color(0xFF3F3F46),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        league.hasActiveBallot
                            ? Icons.how_to_vote
                            : (league.isActive ? Icons.check_circle_outline : Icons.pause_circle_outline),
                        size: 12,
                        color: league.hasActiveBallot ? const Color(0xFFE4E4E7) : const Color(0xFFA1A1AA),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        league.hasActiveBallot
                            ? '${league.activeCyclesCount} Active'
                            : (league.isActive ? 'Active' : 'Off-Season'),
                        style: TextStyle(
                          color: league.hasActiveBallot ? const Color(0xFFE4E4E7) : const Color(0xFFA1A1AA),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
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

  void _openFanClubLeagueSelector(BuildContext context, List<FanClubLeague> leagues) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = leagues.where((l) {
              if (searchQuery.isEmpty) return true;
              final q = searchQuery.toLowerCase();
              return l.name.toLowerCase().contains(q) || l.country.toLowerCase().contains(q);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: const BoxDecoration(
                color: Color(0xFF141418),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(top: BorderSide(color: Color(0xFF27272A), width: 1)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  // Drag Handle
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3F3F46),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header Title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'ALL COMPETITIONS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF27272A),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${leagues.length} Leagues',
                            style: const TextStyle(
                              color: Color(0xFFA1A1AA),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      onChanged: (val) {
                        setModalState(() {
                          searchQuery = val;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search league, country...',
                        hintStyle: const TextStyle(color: Color(0xFF71717A), fontSize: 13),
                        prefixIcon: const Icon(Icons.search, color: Color(0xFFA1A1AA), size: 18),
                        filled: true,
                        fillColor: const Color(0xFF1C1C22),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF27272A)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF27272A)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE4E4E7)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Leagues List
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching competitions found',
                              style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 13),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, idx) {
                              final l = filtered[idx];
                              return Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF18181D),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFF27272A)),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                  leading: Container(
                                    width: 40,
                                    height: 40,
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF222228),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: l.imageUrl != null && l.imageUrl!.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: l.imageUrl!,
                                            fit: BoxFit.contain,
                                            errorWidget: (_, _, _) => const Icon(
                                              Icons.emoji_events_outlined,
                                              color: Colors.white54,
                                              size: 18,
                                            ),
                                          )
                                        : const Icon(Icons.emoji_events_outlined, color: Colors.white54, size: 18),
                                  ),
                                  title: Text(
                                    l.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${l.country} • ${l.clubsCount} Clubs',
                                    style: const TextStyle(
                                      color: Color(0xFFA1A1AA),
                                      fontSize: 11,
                                    ),
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: l.hasActiveBallot
                                          ? const Color(0xFFE4E4E7).withValues(alpha: 0.18)
                                          : (l.isActive ? const Color(0xFF27272A) : Colors.transparent),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: l.hasActiveBallot ? const Color(0xFFE4E4E7) : const Color(0xFF3F3F46),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      l.hasActiveBallot
                                          ? '${l.activeCyclesCount} Active'
                                          : (l.isActive ? 'Active' : 'Inactive'),
                                      style: TextStyle(
                                        color: l.hasActiveBallot ? const Color(0xFFE4E4E7) : const Color(0xFFA1A1AA),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(context);
                                    context.push('/fan-club/leagues/${l.leagueId}/clubs', extra: l);
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
