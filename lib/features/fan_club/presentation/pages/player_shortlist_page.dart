import '../widgets/player_ultimate_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../config/routes/route_names.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../providers/fan_club_provider.dart';
import '../widgets/step_progress_bar.dart';
import '../widgets/nominee_voting_card.dart';
import '../widgets/sticky_vote_bar.dart';

class PlayerShortlistPage extends ConsumerStatefulWidget {
  final String cycleId;

  const PlayerShortlistPage({
    super.key,
    required this.cycleId,
  });

  @override
  ConsumerState<PlayerShortlistPage> createState() => _PlayerShortlistPageState();
}

class _PlayerShortlistPageState extends ConsumerState<PlayerShortlistPage> {
  final TextEditingController _quoteController = TextEditingController();

  @override
  void dispose() {
    _quoteController.dispose();
    super.dispose();
  }

  String _formatTimeRemaining(DateTime endAt) {
    final diff = endAt.difference(DateTime.now());
    if (diff.isNegative) return 'Ballot closed';
    final hours = diff.inHours;
    final mins = diff.inMinutes % 60;
    return '${hours}h:${mins.toString().padLeft(2, '0')}m';
  }

  @override
  Widget build(BuildContext context) {
    final cycleAsync = ref.watch(fanClubCycleDetailsProvider(widget.cycleId));
    final selectedNomineeId = ref.watch(selectedNomineeIdProvider);
    final voteState = ref.watch(fanClubVoteNotifierProvider);
    final userStatus = ref.watch(userStatusProvider).valueOrNull;
    final isPro = userStatus?.isPro ?? false;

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
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart, color: Colors.white),
            tooltip: 'View Standings',
            onPressed: () {
              context.push('/fan-club/cycles/${widget.cycleId}/results');
            },
          ),
        ],
      ),
      body: cycleAsync.when(
        data: (cycle) {
          final nominees = cycle.nominees;
          final selectedNominee = nominees.where((n) => n.id == selectedNomineeId).firstOrNull;
          final alreadyVoted = cycle.hasVoted;

          return Column(
            children: [
              // ── Step 3 Progress Bar (100%) ───────────────────────────────
              const StepProgressBar(step: 3, title: 'Vote'),

              // ── Main Content ─────────────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card with Title & Countdown
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.darkBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        cycle.clubName.toUpperCase(),
                                        style: const TextStyle(
                                          color: Color(0xFFA1A1AA),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 4,
                                        height: 4,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF71717A),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'GW ${cycle.cycleNumber ?? 28}',
                                        style: const TextStyle(
                                          color: Color(0xFFA1A1AA),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    cycle.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Community ballot closes in ${_formatTimeRemaining(cycle.endAt)}',
                                    style: const TextStyle(
                                      color: Color(0xFFA1A1AA),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF27272A),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '${nominees.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const Text(
                                    'NOMINEES',
                                    style: TextStyle(
                                      color: Color(0xFFA1A1AA),
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Already Voted Banner
                      if (alreadyVoted) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE4E4E7).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE4E4E7)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, color: Color(0xFFE4E4E7), size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'BALLOT CAST & RECORDED',
                                      style: TextStyle(
                                        color: Color(0xFFE4E4E7),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      cycle.userVote != null
                                          ? 'Your vote was cast for ${cycle.userVote!.playerName}.'
                                          : 'You have voted in this cycle.',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  context.push('/fan-club/cycles/${widget.cycleId}/results');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE4E4E7),
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text(
                                  'RESULTS',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Error message if submission failed
                      if (voteState.error != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.redAccent),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  voteState.error!,
                                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Selected Nominee FUT Card Spotlight (Animates in on selection)
                      if (selectedNominee != null) ...[
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF27272A),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFF3F3F46)),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.auto_awesome, color: Color(0xFFE4E4E7), size: 12),
                                      SizedBox(width: 6),
                                      Text(
                                        'LIVE NOMINEE CARD',
                                        style: TextStyle(
                                          color: Color(0xFFE4E4E7),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                PlayerUltimateCard(
                                  key: ValueKey(selectedNominee.id),
                                  nominee: selectedNominee,
                                  clubLogo: cycle.clubLogo,
                                  clubName: cycle.clubName,
                                  width: 230,
                                  animate: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      // Nominees List
                      ...nominees.map((nominee) {
                        final isSel = selectedNomineeId == nominee.id || nominee.isUserPick;
                        return NomineeVotingCard(
                          nominee: nominee,
                          isSelected: isSel,
                          isPro: isPro,
                          onSelect: () {
                            if (!alreadyVoted) {
                              ref.read(selectedNomineeIdProvider.notifier).state = nominee.id;
                            }
                          },
                          onUpgradePro: () {
                            context.push(RouteNames.packages);
                          },
                        );
                      }),

                      // VIP Endorsement Input (for PRO members)
                      if (isPro && !alreadyVoted && selectedNominee != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1810),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.4)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: const [
                                  Icon(Icons.stars, color: Color(0xFFFFD700), size: 16),
                                  SizedBox(width: 6),
                                  Text(
                                    'VIP ENDORSEMENT QUOTE',
                                    style: TextStyle(
                                      color: Color(0xFFFFD700),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Featured in the certified official results and Hall of Fame',
                                style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 11),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _quoteController,
                                maxLength: 120,
                                maxLines: 2,
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: const Color(0xFF141417),
                                  hintText: 'e.g., Clinical finishing under pressure won us the match!',
                                  hintStyle: const TextStyle(color: Color(0xFF52525B), fontSize: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: const Color(0xFFFFD700).withValues(alpha: 0.3)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: Color(0xFFFFD700)),
                                  ),
                                  contentPadding: const EdgeInsets.all(10),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // ── Sticky Bottom Vote Bar ────────────────────────────────────
              if (!alreadyVoted)
                StickyVoteBar(
                  selectedNominee: selectedNominee,
                  isLoading: voteState.isLoading,
                  isPro: isPro,
                  onConfirm: () async {
                    if (selectedNomineeId == null) return;
                    final ok = await ref.read(fanClubVoteNotifierProvider.notifier).castVote(
                          cycleId: widget.cycleId,
                          nomineeId: selectedNomineeId,
                          endorsementQuote: _quoteController.text,
                        );
                    if (ok && context.mounted) {
                      context.push(
                        '/fan-club/cycles/${widget.cycleId}/confirmation',
                        extra: {
                          'cycle': cycle,
                          'nominee': selectedNominee,
                          'receipt': ref.read(fanClubVoteNotifierProvider).voteReceipt,
                        },
                      );
                    }
                  },
                ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
        error: (err, _) => Center(
          child: Text(
            'Failed to load shortlist: $err',
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ),
    ),
  );
}
}
