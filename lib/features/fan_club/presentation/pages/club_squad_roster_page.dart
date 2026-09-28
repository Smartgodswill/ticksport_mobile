import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../data/models/fan_club_model.dart';
import '../providers/fan_club_provider.dart';

class ClubSquadRosterPage extends ConsumerStatefulWidget {
  final int clubId;
  final FanClubTeam? club;

  const ClubSquadRosterPage({
    super.key,
    required this.clubId,
    this.club,
  });

  @override
  ConsumerState<ClubSquadRosterPage> createState() => _ClubSquadRosterPageState();
}

class _ClubSquadRosterPageState extends ConsumerState<ClubSquadRosterPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedPosition = 'ALL';
  ClubSquadPlayer? _selectedPlayer;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clubName = widget.club?.name ?? 'Club Squad';
    final squadAsync = ref.watch(clubSquadPlayersProvider(widget.clubId));
    final voteState = ref.watch(fanClubVoteNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.club?.logoUrl != null && widget.club!.logoUrl!.isNotEmpty) ...[
              Container(
                width: 28,
                height: 28,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1F23),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: CachedNetworkImage(
                  imageUrl: widget.club!.logoUrl!,
                  fit: BoxFit.contain,
                  errorWidget: (_, _, _) => const Icon(Icons.shield, size: 16, color: Colors.white70),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                clubName.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ── Header Progress & Title Banner ──────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF141418),
              border: Border(bottom: BorderSide(color: Color(0xFF222228), width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4E4E7).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE4E4E7).withValues(alpha: 0.3)),
                      ),
                      child: const Text(
                        'STEP 3 OF 3',
                        style: TextStyle(
                          color: Color(0xFFE4E4E7),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Text(
                      'OFFICIAL SQUAD BALLOT',
                      style: TextStyle(
                        color: Color(0xFFA1A1AA),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Select Any Player to Vote',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Pick whoever you think was the best performer this week.',
                  style: TextStyle(
                    color: Color(0xFFA1A1AA),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // ── Search Bar & Filter Chips ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                // Search Input
                Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFF18181D),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF27272F)),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search player name or number...',
                      hintStyle: const TextStyle(color: Color(0xFF71717A), fontSize: 12.5),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF71717A), size: 18),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Color(0xFF71717A), size: 16),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Position Filter Chips (ALL, ATT, MID, DEF, GK)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _positionChip('ALL', 'ALL PLAYERS'),
                      const SizedBox(width: 8),
                      _positionChip('ATT', 'ATTACKERS'),
                      const SizedBox(width: 8),
                      _positionChip('MID', 'MIDFIELDERS'),
                      const SizedBox(width: 8),
                      _positionChip('DEF', 'DEFENDERS'),
                      const SizedBox(width: 8),
                      _positionChip('GK', 'GOALKEEPERS'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Squad Grid ───────────────────────────────────────────────────
          Expanded(
            child: squadAsync.when(
              data: (players) {
                var filtered = players;

                // Position Filter
                if (_selectedPosition != 'ALL') {
                  filtered = filtered.where((p) => p.shortPosition == _selectedPosition).toList();
                }

                // Search Filter
                final query = _searchCtrl.text.trim().toLowerCase();
                if (query.isNotEmpty) {
                  filtered = filtered.where((p) {
                    final matchesName = p.name.toLowerCase().contains(query);
                    final matchesNum = p.number != null && p.number.toString().contains(query);
                    return matchesName || matchesNum;
                  }).toList();
                }

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.person_search, color: Color(0xFF52525B), size: 48),
                        SizedBox(height: 12),
                        Text(
                          'No squad players found matching criteria.',
                          style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.86,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final player = filtered[index];
                    final isSelected = _selectedPlayer?.id == player.id;
                    return _buildPlayerCard(player, isSelected);
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
                      const SizedBox(height: 10),
                      Text(
                        'Failed to load squad: $err',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(clubSquadPlayersProvider(widget.clubId)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF27272A),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Sticky Bottom Voting Action Bar ─────────────────────────────────
      bottomSheet: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        decoration: BoxDecoration(
          color: const Color(0xFF141418),
          border: const Border(top: BorderSide(color: Color(0xFF27272F), width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: _selectedPlayer == null
            ? Row(
                children: const [
                  Icon(Icons.touch_app_rounded, color: Color(0xFFA1A1AA), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tap any player card above to select and cast your vote',
                      style: TextStyle(
                        color: Color(0xFFA1A1AA),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  // Selected Player Avatar Thumbnail
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF27272A),
                      border: Border.all(color: const Color(0xFF00E676), width: 2),
                    ),
                    child: ClipOval(
                      child: _selectedPlayer!.photoUrl != null && _selectedPlayer!.photoUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: _selectedPlayer!.photoUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => const Icon(Icons.person, color: Colors.white70),
                            )
                          : const Icon(Icons.person, color: Colors.white70),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Name & Position
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedPlayer!.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${_selectedPlayer!.shortPosition} • #${_selectedPlayer!.number ?? '-'}',
                          style: const TextStyle(
                            color: Color(0xFF00E676),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Vote Action Button
                  ElevatedButton(
                    onPressed: voteState.isLoading ? null : _handleCastVote,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00E676),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                    ),
                    child: voteState.isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                          )
                        : const Text(
                            'CAST VOTE',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              letterSpacing: 0.6,
                            ),
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _positionChip(String code, String label) {
    final isSelected = _selectedPosition == code;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedPosition = code);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFF1A1A22),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.white : const Color(0xFF272732),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : const Color(0xFFA1A1AA),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  Color _getPositionColor(String pos) {
    switch (pos) {
      case 'ATT':
        return const Color(0xFFFF5252);
      case 'MID':
        return const Color(0xFF00E676);
      case 'DEF':
        return const Color(0xFF448AFF);
      case 'GK':
        return const Color(0xFFFFAB00);
      default:
        return Colors.white70;
    }
  }

  Widget _buildPlayerCard(ClubSquadPlayer player, bool isSelected) {
    final posColor = _getPositionColor(player.shortPosition);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          if (_selectedPlayer?.id == player.id) {
            _selectedPlayer = null;
          } else {
            _selectedPlayer = player;
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E2420) : const Color(0xFF16161C),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF00E676) : const Color(0xFF24242E),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF00E676).withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Row: Jersey Number & Position Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: posColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: posColor.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          player.shortPosition,
                          style: TextStyle(
                            color: posColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Text(
                        player.number != null ? '#${player.number}' : '',
                        style: const TextStyle(
                          color: Color(0xFF71717A),
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),

                  // Middle: Player Photo
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF202028),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF00E676).withValues(alpha: 0.5) : Colors.white10,
                        width: 1.5,
                      ),
                    ),
                    child: ClipOval(
                      child: player.photoUrl != null && player.photoUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: player.photoUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => const Icon(
                                Icons.person,
                                size: 36,
                                color: Color(0xFF71717A),
                              ),
                            )
                          : const Icon(
                              Icons.person,
                              size: 36,
                              color: Color(0xFF71717A),
                            ),
                    ),
                  ),

                  // Bottom: Player Name
                  Column(
                    children: [
                      Text(
                        player.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFFE4E4E7),
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        player.position,
                        style: const TextStyle(
                          color: Color(0xFF71717A),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Selection Checkmark Overlay
            if (isSelected)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Color(0xFF00E676),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 14, color: Colors.black),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCastVote() async {
    if (_selectedPlayer == null) return;
    HapticFeedback.mediumImpact();

    final success = await ref.read(fanClubVoteNotifierProvider.notifier).voteClubPlayer(
          clubId: widget.clubId,
          playerId: _selectedPlayer!.id.toString(),
          playerName: _selectedPlayer!.name,
          playerPosition: _selectedPlayer!.position,
          playerPhotoUrl: _selectedPlayer!.photoUrl,
        );

    if (!mounted) return;

    if (success) {
      final voteReceipt = ref.read(fanClubVoteNotifierProvider).voteReceipt;
      AppToast.show(
        context,
        message: '🎉 Vote certified for ${_selectedPlayer!.name}!',
        type: ToastType.success,
      );

      // Navigate to certified confirmation
      context.push(
        '/fan-club/cycles/${voteReceipt?.nomineeId ?? 'active'}/confirmation',
        extra: {
          'receipt': voteReceipt,
        },
      );
    } else {
      final err = ref.read(fanClubVoteNotifierProvider).error ?? 'Failed to cast vote';
      AppToast.show(context, message: err, type: ToastType.error);
    }
  }
}
