import 'package:shimmer/shimmer.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../config/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../../../core/widgets/app_toast.dart';
import '../providers/match_predictor_provider.dart';
import '../../data/datasources/match_predictor_datasource.dart';

class MatchPredictorPage extends ConsumerStatefulWidget {
  const MatchPredictorPage({super.key});

  @override
  ConsumerState<MatchPredictorPage> createState() => _MatchPredictorPageState();
}

class _MatchPredictorPageState extends ConsumerState<MatchPredictorPage> {
  Timer? _timer;
  final DateTime _pageInitTime = DateTime.now();

  int _getLiveRemainingSeconds(int initialLockCountdownSeconds) {
    final elapsed = DateTime.now().difference(_pageInitTime).inSeconds;
    return (initialLockCountdownSeconds - elapsed).clamp(0, 99999999);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(matchPredictorProvider.notifier).loadRooms();
    });

    // Start 1-second countdown timer for real-time header countdown
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatCountdown(int seconds) {
    if (seconds <= 0) return 'Kickoff Started';
    final days = seconds ~/ 86400;
    final hours = (seconds % 86400) ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (days > 0) {
      return '${days}d ${hours.toString().padLeft(2, '0')}h ${minutes.toString().padLeft(2, '0')}m ${secs.toString().padLeft(2, '0')}s';
    }
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _onPickSelected(String matchId, String pick) {
    HapticFeedback.selectionClick();
    ref.read(matchPredictorProvider.notifier).selectPick(matchId, pick);
  }

  void _onReact(String roomId, String emoji) {
    HapticFeedback.lightImpact();
    ref.read(matchPredictorProvider.notifier).reactToRoom(roomId, emoji);
  }

  void _handleLockIn(PredictorRoomModel room) async {
    HapticFeedback.heavyImpact();
    final isUpdate = room.userSubmitted;
    final success = await ref
        .read(matchPredictorProvider.notifier)
        .submitPredictions(room.id);
    if (!mounted) return;

    if (success) {
      _showPredictionsLockedDialog(context, room, isUpdate);
    }
  }

  void _showPredictionsLockedDialog(BuildContext context, PredictorRoomModel room, bool isUpdate) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF18181B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFF27272A), width: 1.2),
        ),
        contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Glowing Circular Icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00D264).withValues(alpha: 0.15),
                border: Border.all(
                  color: const Color(0xFF00D264).withValues(alpha: 0.4),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D264).withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF00D264),
                size: 38,
              ),
            ),
            const SizedBox(height: 18),

            // Title
            Text(
              isUpdate ? 'Predictions Updated!' : 'Predictions Locked In!',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),

            // Description
            Text(
              isUpdate
                  ? 'Your predictions for ${room.title} have been updated successfully!'
                  : 'You have joined ${room.title}! Looking forward to seeing if you score a perfect 5/5 to take home the 1,000 Coins Jackpot!',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Info Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF27272A)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule_rounded, color: Color(0xFFFFB800), size: 14),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Results settle after final match (${room.finalPayoutTime})',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action Button
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00D264),
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(ctx).pop();
                },
                child: const Text(
                  'Let’s Go!',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  void _showOtherArenaActiveDialog(BuildContext context, PredictorRoomModel targetRoom, String activeRoomId) {
    final activeRoom = ref.read(matchPredictorProvider).rooms.firstWhere(
          (r) => r.id == activeRoomId,
          orElse: () => targetRoom,
        );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF18181B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.stars_rounded, color: Color(0xFFFFB800), size: 24),
            SizedBox(width: 8),
            Text(
              '1 Arena Limit',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Each account can only enter 1 Arena per weekend round for fair competition.',
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF00D264).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF00D264).withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF00D264), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your Active Entry: ${activeRoom.title}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00D264),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(matchPredictorProvider.notifier).selectRoom(activeRoom);
            },
            child: const Text('Go to My Arena', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showClosedRoomDialog(BuildContext context, PredictorRoomModel room) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF18181B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF27272A)),
        ),
        title: const Row(
          children: [
            Icon(Icons.lock_clock_rounded, color: Color(0xFFFBBF24), size: 24),
            SizedBox(width: 8),
            Text(
              'Entries Closed',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ],
        ),
        content: Text(
          'Matches in ${room.title} have already started. You cannot enter a room once matches have kicked off.\n\nPlease join an upcoming open room or check back next weekend!',
          style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Got It',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(matchPredictorProvider);
    final userStatus = ref.watch(userStatusProvider).valueOrNull;
    final coinBalance = userStatus?.coinBalance ?? state.coinBalance;

    ref.listen(matchPredictorProvider, (_, next) {
      if (next.error != null) {
        AppToast.showError(context, next.error!);
        ref.read(matchPredictorProvider.notifier).clearError();
      }
    });

    final selectedRoom = state.selectedRoom;

    return PopScope(
      canPop: selectedRoom == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && selectedRoom != null) {
          ref.read(matchPredictorProvider.notifier).clearSelectedRoom();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.darkBg,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF09090B), Color(0xFF141417)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: selectedRoom == null
                ? _buildRoomsLobbyView(state, coinBalance)
                : _buildRoomPredictionView(state, selectedRoom, coinBalance),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // VIEW 1: ROOMS / ARENAS LOBBY
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildRoomsLobbyView(MatchPredictorState state, int coinBalance) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // ── Top Header ──────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              IconButton(
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: const EdgeInsets.all(6),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(RouteNames.game);
                  }
                },
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Perfect 5',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Choose an arena & hit 5/5 for 1,000 coins!',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Coin Balance Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF27272A)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/images/svg/coinicon.svg',
                      width: 14,
                      height: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$coinBalance',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Rule & Stat Chips (Silver Border with Accent Content) ───────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              _buildStatChip(
                svgPath: 'assets/images/svg/coinicon.svg',
                title: '1,000 Coins',
                subtitle: '5/5 Jackpot',
                color: const Color(0xFFFFB800),
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                icon: Icons.calendar_today_rounded,
                title: '4-Day Arena',
                subtitle: 'Thu – Sun Games',
                color: const Color(0xFF38BDF8),
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                svgPath: 'assets/images/svg/coinicon.svg',
                title: '20 Coins',
                subtitle: 'Per Room Entry',
                color: const Color(0xFF00D264),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // ── Rooms List ──────────────────────────────────────────────────
        Expanded(
          child: (state.isLoading && state.rooms.isEmpty)
              ? _buildRoomsShimmerLoader(isDark)
              : state.rooms.isEmpty
                  ? const Center(
                      child: Text(
                        'No active weekend arenas found.\nCheck back soon!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white60),
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: state.rooms.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final room = state.rooms[index];
                        return _buildRoomLobbyCard(room);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildRoomLobbyCard(PredictorRoomModel room) {
    final isOpen = room.isOpen;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141417),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: room.userSubmitted
              ? const Color(0xFF00D264).withValues(alpha: 0.5)
              : const Color(0xFF27272A),
          width: room.userSubmitted ? 1.4 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.selectionClick();
            if (room.isUserActiveInOtherRoom) {
              final activeRoomId = ref.read(matchPredictorProvider).userActiveRoomId;
              if (activeRoomId != null) {
                _showOtherArenaActiveDialog(context, room, activeRoomId);
              }
            } else if (!isOpen && !room.userSubmitted) {
              _showClosedRoomDialog(context, room);
            } else {
              ref.read(matchPredictorProvider.notifier).selectRoom(room);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row with Title on Left, Countdown & Status on Right
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            room.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Kickoff: ${room.firstKickoffTime} • Payout: ${room.finalPayoutTime}',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Timer Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? const Color(0xFFFBBF24).withValues(alpha: 0.15)
                                : const Color(0xFFEF4444).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isOpen
                                  ? const Color(0xFFFBBF24).withValues(alpha: 0.35)
                                  : const Color(0xFFEF4444).withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isOpen ? Icons.timer_outlined : Icons.lock_clock_rounded,
                                color: isOpen ? const Color(0xFFFBBF24) : const Color(0xFFEF4444),
                                size: 11,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isOpen
                                    ? _formatCountdown(_getLiveRemainingSeconds(room.lockCountdownSeconds))
                                    : 'Closed',
                                style: TextStyle(
                                  color: isOpen ? const Color(0xFFFBBF24) : const Color(0xFFEF4444),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? const Color(0xFF00D264).withValues(alpha: 0.18)
                                : const Color(0xFFEF4444).withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isOpen
                                  ? const Color(0xFF00D264).withValues(alpha: 0.4)
                                  : const Color(0xFFEF4444).withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            isOpen ? 'OPEN' : 'CLOSED',
                            style: TextStyle(
                              color: isOpen ? const Color(0xFF00D264) : const Color(0xFFEF4444),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Overlapping Stacked Club Crest Badges + Social Likes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Stacked Overlapping Club Badges
                    _buildStackedClubBadges(room.clubLogos),

                    // Live Emoji Reactions Bar
                    _buildQuickReactionRow(room),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(color: Color(0xFF27272A), height: 1),
                const SizedBox(height: 12),

                // Card Footer (Prize + Action)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF27272A),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/images/svg/coinicon.svg',
                            width: 13,
                            height: 13,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${room.jackpotPrize} Coins 5/5 Jackpot',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        if (room.userSubmitted)
                          const Row(
                            children: [
                              Icon(Icons.check_circle_rounded, color: Color(0xFF00D264), size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Locked In',
                                style: TextStyle(
                                  color: Color(0xFF00D264),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              SizedBox(width: 4),
                            ],
                          ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: isOpen ? Colors.white : Colors.white38,
                          size: 13,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // VIEW 2: ROOM 5-MATCH PREDICTION BOARD
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildRoomPredictionView(
    MatchPredictorState state,
    PredictorRoomModel room,
    int coinBalance,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedCount = state.selectedPicks.length;
    final hasSubmitted = room.userSubmitted;
    // canEdit check
    final isOpen = room.isOpen;

    return Column(
      children: [
        // ── Top Header with Live Countdown ──────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              IconButton(
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: const EdgeInsets.all(6),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  ref.read(matchPredictorProvider.notifier).clearSelectedRoom();
                },
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      room.title,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '5/5 Jackpot: ${room.jackpotPrize} coins',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // ── Header Countdown Pill (Where coin balance was) ─────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isOpen
                      ? const Color(0xFFFBBF24).withValues(alpha: 0.15)
                      : const Color(0xFFEF4444).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isOpen
                        ? const Color(0xFFFBBF24).withValues(alpha: 0.4)
                        : const Color(0xFFEF4444).withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isOpen ? Icons.timer_outlined : Icons.lock_clock_rounded,
                      color: isOpen ? const Color(0xFFFBBF24) : const Color(0xFFEF4444),
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isOpen
                          ? _formatCountdown(_getLiveRemainingSeconds(room.lockCountdownSeconds))
                          : 'Picks Locked',
                      style: TextStyle(
                        color: isOpen ? const Color(0xFFFBBF24) : const Color(0xFFEF4444),
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Payout Timeline & Interactive Reaction Bar (Non-overflowing) ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF141417),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF27272A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded, color: Color(0xFF00D264), size: 13),
                        const SizedBox(width: 5),
                        Text(
                          'ESTIMATED PAYOUT: ${room.finalPayoutTime}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${room.totalReactions} Reactions',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: _buildInteractiveReactions(room),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        // ── 5 Match Fixtures List ───────────────────────────────────────
        Expanded(
          child: (room.fixtures.isEmpty && state.isLoading)
              ? _buildFixturesShimmerLoader(isDark)
              : ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: room.fixtures.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final fixture = room.fixtures[index];
                    final selectedPick = state.selectedPicks[fixture.id] ??
                        state.selectedPicks[fixture.fixtureId.toString()] ??
                        room.userPicks[fixture.id] ??
                        room.userPicks[fixture.fixtureId.toString()] ??
                        (index < room.userPicks.values.length ? room.userPicks.values.elementAt(index) : null);

                    return _buildFixtureCard(
                      index: index + 1,
                      fixture: fixture,
                      selectedPick: selectedPick,
                      isEditable: isOpen,
                    );
                  },
                ),
        ),

        // ── Bottom Action Bar ───────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          decoration: const BoxDecoration(
            color: Color(0xFF141417),
            border: Border(
              top: BorderSide(color: Color(0xFF27272A), width: 1),
            ),
          ),
          child: SafeArea(
            top: false,
            child: !isOpen && hasSubmitted
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00D264).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF00D264).withValues(alpha: 0.4)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_rounded, color: Color(0xFF00D264), size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Predictions Locked In • Good Luck!',
                          style: TextStyle(
                            color: Color(0xFF00D264),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : !isOpen && !hasSubmitted
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.4)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.lock_rounded, color: Color(0xFFEF4444), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Entries Closed for this Arena',
                              style: TextStyle(
                                color: Color(0xFFEF4444),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/images/svg/coinicon.svg',
                                    width: 16,
                                    height: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    hasSubmitted
                                        ? 'Update Fee: Free (0 Coins)'
                                        : 'Entry Fee: ${room.entryFee} coins',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                selectedCount == 5 ? '5/5 Selected' : 'Pick all 5 matches',
                                style: TextStyle(
                                  color: selectedCount == 5 ? const Color(0xFF00D264) : Colors.white54,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selectedCount == 5 ? Colors.white : const Color(0xFF27272A),
                                foregroundColor: selectedCount == 5 ? Colors.black : Colors.white38,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              onPressed: selectedCount == 5 && !state.isSubmitting
                                  ? () => _handleLockIn(room)
                                  : null,
                              child: state.isSubmitting
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2.5),
                                    )
                                  : Text(
                                      hasSubmitted
                                          ? 'Update My Predictions (Free)'
                                          : selectedCount == 5
                                              ? 'Lock In 5 Predictions'
                                              : 'Pick $selectedCount / 5 Matches',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                        color: selectedCount == 5 ? Colors.black : Colors.white38,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // WIDGET HELPERS: Stacked Badges, Reactions, Fixtures
  // ══════════════════════════════════════════════════════════════════════════

  // Overlapping Horizontal Stack of Circular Club Badges (as in user reference image)
  Widget _buildStackedClubBadges(List<String> logos) {
    final displayLogos = logos.take(5).toList();
    final remaining = logos.length - displayLogos.length;
    const double size = 30.0;
    const double overlap = 18.0;

    return SizedBox(
      height: size,
      width: displayLogos.isEmpty ? 60 : (displayLogos.length * overlap) + size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (int i = 0; i < displayLogos.length; i++)
            Positioned(
              left: i * overlap,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1F1F23),
                  border: Border.all(color: const Color(0xFF141417), width: 2),
                ),
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: displayLogos[i],
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => const Icon(Icons.sports_soccer, size: 16, color: Colors.white54),
                  ),
                ),
              ),
            ),
          if (remaining > 0)
            Positioned(
              left: displayLogos.length * overlap,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF27272A),
                  border: Border.all(color: const Color(0xFF141417), width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$remaining',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickReactionRow(PredictorRoomModel room) {
    final emojis = ['🔥', '⚽', '🏆', '🐐', '🥶'];
    final isOpen = room.isOpen;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: emojis.map((e) {
        final count = room.reactions[e] ?? 0;
        final isSelected = room.userReaction == e;
        return GestureDetector(
          onTap: () {
            if (!isOpen) {
              AppToast.showInfo(context, 'Matches in this Arena have already started. Reactions are closed.');
            } else {
              _onReact(room.id, e);
            }
          },
          child: Container(
            margin: const EdgeInsets.only(left: 4),
            padding: EdgeInsets.symmetric(horizontal: count > 0 ? 5 : 4, vertical: 3),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white.withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: isOpen ? 0.04 : 0.02),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.4)
                    : const Color(0xFF27272A).withValues(alpha: isOpen ? 1.0 : 0.5),
              ),
            ),
            child: Opacity(
              opacity: isOpen ? 1.0 : 0.6,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(e, style: const TextStyle(fontSize: 11)),
                  if (count > 0) ...[
                    const SizedBox(width: 3),
                    Text(
                      '$count',
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white60,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInteractiveReactions(PredictorRoomModel room) {
    final emojis = ['🔥', '⚽', '🏆', '🐐', '🥶'];
    final isOpen = room.isOpen;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: emojis.map((e) {
        final count = room.reactions[e] ?? 0;
        final isSelected = room.userReaction == e;
        return GestureDetector(
          onTap: () {
            if (!isOpen) {
              AppToast.showInfo(context, 'Reactions are closed for this Arena.');
            } else {
              _onReact(room.id, e);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white
                  : const Color(0xFF1F1F23).withValues(alpha: isOpen ? 1.0 : 0.4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? Colors.white : const Color(0xFF2E2E32),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Opacity(
              opacity: isOpen ? 1.0 : 0.6,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(e, style: const TextStyle(fontSize: 13)),
                  if (count > 0) ...[
                    const SizedBox(width: 4),
                    Text(
                      '$count',
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatChip({
    IconData? icon,
    String? svgPath,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF141417),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF27272A),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: svgPath != null
                  ? SvgPicture.asset(
                      svgPath,
                      width: 16,
                      height: 16,
                    )
                  : Icon(icon ?? Icons.star_rounded, size: 16, color: color),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFixtureCard({
    required int index,
    required PredictorFixtureModel fixture,
    required String? selectedPick,
    required bool isEditable,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141417),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selectedPick != null ? Colors.white.withValues(alpha: 0.3) : const Color(0xFF27272A),
          width: selectedPick != null ? 1.2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Match Top Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'MATCH $index • ${fixture.league}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Text(
                fixture.matchTime,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Teams
          Row(
            children: [
              // Home team
              Expanded(
                child: Row(
                  children: [
                    if (fixture.homeLogo != null)
                      CachedNetworkImage(
                        imageUrl: fixture.homeLogo!,
                        width: 24,
                        height: 24,
                        errorWidget: (_, _, _) => const Icon(Icons.sports_soccer, size: 24, color: Colors.white60),
                      )
                    else
                      const Icon(Icons.sports_soccer, size: 24, color: Colors.white60),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fixture.homeTeam,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'VS',
                  style: TextStyle(
                    color: Colors.white38,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
              ),

              // Away team
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        fixture.awayTeam,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (fixture.awayLogo != null)
                      CachedNetworkImage(
                        imageUrl: fixture.awayLogo!,
                        width: 24,
                        height: 24,
                        errorWidget: (_, _, _) => const Icon(Icons.sports_soccer, size: 24, color: Colors.white60),
                      )
                    else
                      const Icon(Icons.sports_soccer, size: 24, color: Colors.white60),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 3-Way Pick Segmented Buttons (HOME | DRAW | AWAY)
          Row(
            children: [
              _buildPickOption(
                label: '1',
                sublabel: 'Home Win',
                isSelected: selectedPick == 'HOME',
                onTap: !isEditable ? null : () => _onPickSelected(fixture.id, 'HOME'),
              ),
              const SizedBox(width: 8),
              _buildPickOption(
                label: 'X',
                sublabel: 'Draw',
                isSelected: selectedPick == 'DRAW',
                onTap: !isEditable ? null : () => _onPickSelected(fixture.id, 'DRAW'),
              ),
              const SizedBox(width: 8),
              _buildPickOption(
                label: '2',
                sublabel: 'Away Win',
                isSelected: selectedPick == 'AWAY',
                onTap: !isEditable ? null : () => _onPickSelected(fixture.id, 'AWAY'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPickOption({
    required String label,
    required String sublabel,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [Color(0xFF00D264), Color(0xFF10B981)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isSelected ? null : const Color(0xFF1F1F23),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? const Color(0xFF00D264) : const Color(0xFF2E2E32),
                width: isSelected ? 1.6 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      const BoxShadow(
                        color: Color(0x5500D264),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sublabel,
                  style: TextStyle(
                    color: isSelected ? Colors.black.withValues(alpha: 0.85) : Colors.white54,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoomsShimmerLoader(bool isDark) {
    final baseColor = isDark ? const Color(0xFF18181B) : const Color(0xFFE4E4E7);
    final highlightColor = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
    final skeletonBoxColor = isDark ? const Color(0xFF27272A) : const Color(0xFFD4D4D8);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF141417),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF27272A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row (Title + Badge)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 170,
                      height: 16,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    Container(
                      width: 58,
                      height: 20,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Subtitle
                Container(
                  width: 210,
                  height: 11,
                  decoration: BoxDecoration(
                    color: skeletonBoxColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                // Team logos row + Reactions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(
                        5,
                        (i) => Container(
                          margin: const EdgeInsets.only(right: 6),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: skeletonBoxColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(
                        4,
                        (i) => Container(
                          margin: const EdgeInsets.only(left: 4),
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: skeletonBoxColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 140,
                      height: 24,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFixturesShimmerLoader(bool isDark) {
    final baseColor = isDark ? const Color(0xFF18181B) : const Color(0xFFE4E4E7);
    final highlightColor = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
    final skeletonBoxColor = isDark ? const Color(0xFF27272A) : const Color(0xFFD4D4D8);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF141417),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF27272A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Match Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 140,
                      height: 14,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      width: 70,
                      height: 12,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Teams Row
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 80,
                      height: 14,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 80,
                      height: 14,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: skeletonBoxColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // 1 | X | 2 Pick Buttons
                Row(
                  children: List.generate(
                    3,
                    (i) => Expanded(
                      child: Container(
                        margin: EdgeInsets.only(left: i > 0 ? 8 : 0),
                        height: 52,
                        decoration: BoxDecoration(
                          color: skeletonBoxColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
