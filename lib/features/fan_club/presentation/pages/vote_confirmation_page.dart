import '../widgets/player_ultimate_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../config/routes/route_names.dart';
import '../../data/models/fan_club_model.dart';

class VoteConfirmationPage extends StatelessWidget {
  final String cycleId;
  final VotingCycleDetailModel? cycle;
  final CycleNomineeModel? nominee;
  final UserVoteReceipt? receipt;

  const VoteConfirmationPage({
    super.key,
    required this.cycleId,
    this.cycle,
    this.nominee,
    this.receipt,
  });

  @override
  Widget build(BuildContext context) {
    final playerName = nominee?.playerName ?? receipt?.playerName ?? 'Selected Nominee';
    final title = cycle?.title ?? 'Club Player of the Week';
    final clubName = cycle?.clubName ?? 'Club MVP Ballot';
    final txId = receipt?.id != null
        ? '#PRD-${receipt!.id.substring(receipt!.id.length > 6 ? receipt!.id.length - 6 : 0).toUpperCase()}'
        : '#PRD-FAN-BALLOT';

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        elevation: 0,
        automaticallyImplyLeading: false,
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
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () {
              context.go(RouteNames.fanClubHome);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            const SizedBox(height: 16),

            // ── Verified Shield Badge ──────────────────────────────────────
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [Color(0x33E4E4E7), Color(0x00E4E4E7)],
                ),
                border: Border.all(color: const Color(0xFFE4E4E7), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE4E4E7).withValues(alpha: 0.25),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.verified_user,
                  color: Color(0xFFE4E4E7),
                  size: 44,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Title & Subtitle ───────────────────────────────────────────
            const Text(
              'VOTE LOCKED IN!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Your ballot for $playerName is certified. 1 fan vote counted with transparent integrity.',
                style: const TextStyle(
                  color: Color(0xFFA1A1AA),
                  fontSize: 13,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 16),

            // Official Countdown Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1F1F23),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF27272A)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.timer_outlined, size: 14, color: Color(0xFFE4E4E7)),
                  SizedBox(width: 6),
                  Text(
                    'OFFICIAL RESULTS IN 4 DAYS',
                    style: TextStyle(
                      color: Color(0xFFE4E4E7),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Celebrated Player Ultimate FUT Card ────────────────────────
            if (nominee != null) ...[
              PlayerUltimateCard(
                nominee: nominee!,
                clubLogo: cycle?.clubLogo,
                clubName: clubName,
                width: 250,
                animate: true,
                isVotedCelebration: true,
              ),
              const SizedBox(height: 20),
            ],

            // ── Contest Card ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        clubName.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFFE4E4E7),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4E4E7).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'BALLOT RECORDED',
                          style: TextStyle(
                            color: Color(0xFFE4E4E7),
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Consensus Pulse Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.bolt, color: Color(0xFFE4E4E7), size: 14),
                          SizedBox(width: 4),
                          Text(
                            'COMMUNITY CONSENSUS PULSE',
                            style: TextStyle(
                              color: Color(0xFFA1A1AA),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Frontrunner Pick',
                        style: TextStyle(
                          color: Color(0xFFE4E4E7),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 0.65,
                      backgroundColor: Color(0xFF27272A),
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE4E4E7)),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Action Buttons ─────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  context.push('/fan-club/cycles/$cycleId/results');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bar_chart, size: 18, color: Colors.black),
                    SizedBox(width: 8),
                    Text(
                      'VIEW LIVE STANDINGS',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  context.push(RouteNames.fanClubSelectLeague);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF3F3F46)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text(
                  'VOTE IN ANOTHER LEAGUE',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Share Pick & Reference ID ──────────────────────────────────
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: 'I voted for $playerName on Predict Fan Club!'));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Copied share link to clipboard!'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.share, color: Colors.white, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'SHARE PICK & CHALLENGE FRIENDS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'BALLOT CERTIFICATE: $txId',
              style: const TextStyle(
                color: Color(0xFF71717A),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
