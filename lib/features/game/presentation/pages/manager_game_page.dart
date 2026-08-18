import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../providers/manager_game_provider.dart';
import '../../data/datasources/manager_game_datasource.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/result_dialog.dart';

class ManagerGamePage extends ConsumerStatefulWidget {
  const ManagerGamePage({super.key});

  @override
  ConsumerState<ManagerGamePage> createState() => _ManagerGamePageState();
}

class _ManagerGamePageState extends ConsumerState<ManagerGamePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(managerGameProvider.notifier).refresh();
    });
  }

  void _startMatchSimulation(StartMatchResult startResult) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.95),
      pageBuilder: (context, anim1, anim2) {
        return _PenaltyShootoutOverlay(
          startResult: startResult,
          onFinished: () {
            ref.read(managerGameProvider.notifier).refresh();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(managerGameProvider);
    final userStatus = ref.watch(userStatusProvider).valueOrNull;
    final coinBalance = userStatus?.coinBalance ?? state.status?.coinBalance ?? 0;

    ref.listen(managerGameProvider, (_, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.error!),
          backgroundColor: AppColors.error,
        ));
        ref.read(managerGameProvider.notifier).clearError();
      }
    });

    return Scaffold(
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
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Column(
                      children: [
                        Text(
                          'Penalty Shootout',
                          style: AppTextStyles.titleLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Beat the AI Team to win \$5!',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    // Coin balance
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.brandBlue.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.brandBlue.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/images/svg/coinicon.svg',
                            width: 16,
                            height: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$coinBalance',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.brandBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Main Lobby pitch illustration & play ────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Soccer Stadium illustration container
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppColors.brandBlue.withValues(alpha: 0.2),
                              width: 1.5,
                            ),
                            image: const DecorationImage(
                              image: AssetImage('assets/images/png/tournament.png'),
                              fit: BoxFit.cover,
                              opacity: 0.15,
                            ),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1F1F23), Color(0xFF141417)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppColors.brandBlue.withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.sports_soccer_rounded,
                                      size: 52,
                                      color: AppColors.brandBlue,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    '⚽ DUAL-ROUND SHOOTOUT',
                                    style: AppTextStyles.titleMedium.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Strap in for an interactive Penalty challenge! Test your striker and goalkeeper reflex in a best of two rounds.',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: Colors.white70,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildBulletInfo(
                                    icon: Icons.shield_outlined,
                                    title: 'Round 1: Defend as Goalkeeper',
                                    subtitle: 'Choose which side to dive and block the AI striker.',
                                  ),
                                  const SizedBox(height: 10),
                                  _buildBulletInfo(
                                    icon: Icons.ads_click,
                                    title: 'Round 2: Shoot as Striker',
                                    subtitle: 'Aim for the net corners to score past the AI keeper.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Match Cost & Play Actions
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF18181B),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  'assets/images/svg/coinicon.svg',
                                  width: 18,
                                  height: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Match Cost: ${state.status?.matchCost ?? 20} coins',
                                  style: AppTextStyles.titleSmall.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandBlue,
                                  foregroundColor: Colors.black,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: state.isLoading
                                    ? null
                                    : () async {
                                        final res = await ref
                                            .read(managerGameProvider.notifier)
                                            .startMatch('4-4-2', 'BALANCED');
                                        if (res != null) {
                                          _startMatchSimulation(res);
                                        }
                                      },
                                child: state.isLoading
                                    ? const CircularProgressIndicator(color: Colors.black)
                                    : Text(
                                        'Start Penalty Shootout',
                                        style: AppTextStyles.bodyLarge.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBulletInfo({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.brandBlue, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white60,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Interactive Penalty Shootout Overlay ───────────────────────────────────────

class _PenaltyShootoutOverlay extends ConsumerStatefulWidget {
  final StartMatchResult startResult;
  final VoidCallback onFinished;

  const _PenaltyShootoutOverlay({
    required this.startResult,
    required this.onFinished,
  });

  @override
  ConsumerState<_PenaltyShootoutOverlay> createState() => _PenaltyShootoutOverlayState();
}

class _PenaltyShootoutOverlayState extends ConsumerState<_PenaltyShootoutOverlay> {
  int _currentRound = 0; // 0 = DEFEND, 1 = ATTACK
  bool _isSubmitted = false;
  bool _isLoading = false;
  bool? _isGoal;

  // ── Pixel-Perfect Goal Post Alignment Constants ─────────────────────────
  // Measured from goal_post_stadium.png (1024×1024):
  //   Left Post X: 0.16, Right Post X: 0.84, Crossbar Y: 0.38
  // Flutter Alignment maps: -1.0 = left/top, +1.0 = right/bottom
  // Conversion: alignment.x = (pixelFraction - 0.5) * 2
  //   Left post:  (0.16 - 0.5)*2 = -0.68
  //   Right post: (0.84 - 0.5)*2 = +0.68
  //   Crossbar:   (0.38 - 0.5)*2 = -0.24
  //   Goal line:  (0.55 - 0.5)*2 = +0.10
  //   GK stand:   (0.48 - 0.5)*2 = -0.04

  // Goalkeeper alignments (CLAMPED inside goal posts)
  // GK feet on goal line: Y=0.55 in image → Alignment Y = (0.55-0.5)*2 = +0.10
  Alignment _goalieAlignment = const Alignment(0.0, 0.10); // Centered ON the goal line
  // Ball alignment
  Alignment _ballAlignment = const Alignment(0.0, 0.60); // Penalty spot
  // Striker alignment
  Alignment _strikerAlignment = const Alignment(0.0, 0.76);

  // Sprite state for goalkeeper/striker pose swap (DLS style)
  String _gkSpritePath = 'assets/images/png/gk_standing.png';
  String _strikerSpritePath = 'assets/images/png/striker_standing.png';

  // Rotation & scale transformations
  double _goalieRotation = 0.0;
  double _strikerScale = 1.0;
  double _strikerRotation = 0.0;
  double _ballScale = 1.0;
  double _ballOpacity = 1.0;

  // Text alert overlays
  double _msgScale = 0.0;
  double _msgOpacity = 0.0;
  bool _showSiuuOverlay = false;

  bool _isFinishing = false;

  void _onDirectionSelected(String dir) async {
    setState(() {
      _isSubmitted = true;
      _isLoading = true;
      _ballOpacity = 1.0;
    });

    final res = await ref.read(managerGameProvider.notifier).submitAction(_currentRound, dir);
    if (res == null) {
      setState(() {
        _isSubmitted = false;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = false;
      _isGoal = res.isGoal;

      // ── Goalkeeper dive + sprite swap (DLS style) ────────────────────
      // GK stands on goal line at Y=+0.10
      // Dive positions: slightly above goal line for athletic leap
      final goalieDir = _currentRound == 0 ? dir : res.aiDirection;
      if (goalieDir == 'LEFT') {
        _goalieAlignment = const Alignment(-0.48, 0.04); // Dive left, slightly up from goal line
        _goalieRotation = 0.0;
        _gkSpritePath = 'assets/images/png/gk_dive_left.png';
      } else if (goalieDir == 'RIGHT') {
        _goalieAlignment = const Alignment(0.48, 0.04); // Dive right, slightly up
        _goalieRotation = 0.0;
        _gkSpritePath = 'assets/images/png/gk_dive_right.png';
      } else {
        _goalieAlignment = const Alignment(0.0, -0.02); // Jump up for center save
        _goalieRotation = 0.0;
        _gkSpritePath = 'assets/images/png/gk_standing.png';
      }

      // ── Striker run-up & kick + sprite swap ──────────────────────────
      if (_currentRound == 1) {
        _strikerAlignment = const Alignment(0.0, 0.50);
        _strikerScale = 1.08;
        _strikerRotation = -0.02;
        _strikerSpritePath = 'assets/images/png/striker_kick.png';
      }

      // ── Ball trajectory INSIDE the net frame ────────────────────────
      // Ball targets clamped inside posts:
      //   Left target:  x=-0.48 (inside left post)
      //   Right target: x=+0.48 (inside right post)
      //   Center:       x=0.0
      //   All targets:  y=-0.16 to -0.20 (below crossbar at -0.24)
      final ballDir = _currentRound == 0 ? res.aiDirection : dir;
      if (ballDir == 'LEFT') {
        _ballAlignment = const Alignment(-0.48, -0.16);
        _ballScale = 0.35;
      } else if (ballDir == 'RIGHT') {
        _ballAlignment = const Alignment(0.48, -0.16);
        _ballScale = 0.35;
      } else {
        _ballAlignment = const Alignment(0.0, -0.20);
        _ballScale = 0.35;
      }
    });

    // ── Ball enters net & vanishes if Goal ─────────────────────────
    Future.delayed(const Duration(milliseconds: 280), () {
      if (mounted && res.isGoal) {
        setState(() {
          _ballOpacity = 0.0; // Completely vanishes deep inside net
        });
      }
    });

    // Reset striker after kick follow-through
    await Future.delayed(const Duration(milliseconds: 350));
    if (mounted && _currentRound == 1) {
      setState(() {
        _strikerAlignment = const Alignment(0.0, 0.76);
        _strikerScale = 1.0;
        _strikerRotation = 0.0;
      });
    }

    await Future.delayed(const Duration(milliseconds: 450));
    if (mounted) {
      setState(() {
        _msgScale = 1.0;
        _msgOpacity = 1.0;
        // Trigger SIUUU popup if user scored!
        if (_currentRound == 1 && _isGoal == true) {
          _showSiuuOverlay = true;
        }
      });
    }

    // Wait and advance state
    await Future.delayed(const Duration(milliseconds: 2500));
    if (mounted) {
      if (_currentRound == 0) {
        // Reset shootout alignments for next round (STRIKE)
        setState(() {
          _currentRound = 1;
          _isSubmitted = false;
          _isGoal = null;
          _goalieAlignment = const Alignment(0.0, 0.10); // GK on goal line
          _ballAlignment = const Alignment(0.0, 0.60);
          _ballScale = 1.0;
          _ballOpacity = 1.0;
          _goalieRotation = 0.0;
          _msgScale = 0.0;
          _msgOpacity = 0.0;
          // Reset sprites to standing poses for next round
          _gkSpritePath = 'assets/images/png/gk_standing.png';
          _strikerSpritePath = 'assets/images/png/striker_standing.png';
        });
      } else {
        // Complete the match
        _finishMatch();
      }
    }
  }

  void _finishMatch() async {
    setState(() {
      _showSiuuOverlay = false;
      _isFinishing = true;
    });

    final result = await ref.read(managerGameProvider.notifier).finishMatch();
    if (!mounted) return;

    setState(() {
      _isFinishing = false;
    });

    if (result != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => ResultDialog(
          segment: result.isWin
              ? r'$5+500coins'
              : (result.scoreUser == result.scoreAi ? 'no_win' : 'lost_all'),
          coinsWon: result.coinsWon,
          message: result.message,
        ),
      ).then((_) {
        widget.onFinished();
        if (mounted) {
          Navigator.pop(context); // Pop the overlay
        }
      });
    } else {
      widget.onFinished();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(managerGameProvider);
    final authState = ref.watch(authNotifierProvider);
    final email = authState.user?.email ?? '';
    final userName = email.isNotEmpty && email.contains('@')
        ? email.split('@').first.toUpperCase()
        : 'USER';

    final title = _currentRound == 0 ? '🧤 DIVE TO SAVE!' : '⚽ SHOOT TO SCORE!';
    final subtitle = _currentRound == 0
        ? 'AI Striker is shooting. Dive to protect your goal!'
        : 'Aim for the net corners to score past the AI goalkeeper.';

    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Scoreboard Banner
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _currentRound == 0 ? 'ROUND 1/2: DEFEND' : 'ROUND 2/2: STRIKE',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.brandBlue,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.timer_outlined, size: 16, color: Colors.redAccent),
                            SizedBox(width: 4),
                            Text(
                              'SHOOTOUT',
                              style: TextStyle(
                                color: Colors.redAccent,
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

                // Team Scores Row
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F1F23),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          userName,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        '${gameState.currentScoreUser}',
                        style: AppTextStyles.headlineLarge.copyWith(
                          color: AppColors.brandBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          ':',
                          style: TextStyle(color: Colors.white70, fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        '${gameState.currentScoreAi}',
                        style: AppTextStyles.headlineLarge.copyWith(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'PREDICT KING',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white60,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Penalty Shootout Arena ───────────────────────────────────
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141417),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.brandBlue.withValues(alpha: 0.35),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.brandBlue.withValues(alpha: 0.15),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        children: [
                          // ── Real Goal Post Stadium Background Image ──
                          Positioned.fill(
                            child: Image.asset(
                              'assets/images/png/goal_post_stadium.png',
                              fit: BoxFit.cover,
                            ),
                          ),

                          // ── Dark spotlight overlay for dramatic atmospheric depth ──
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withValues(alpha: 0.15),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.35),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ),

                          // ── Goalkeeper (DLS sprite swap: standing → dive) ──
                          Positioned.fill(
                            child: AnimatedAlign(
                              alignment: _goalieAlignment,
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutBack,
                              child: AnimatedRotation(
                                turns: _goalieRotation,
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOutBack,
                                child: Image.asset(
                                  _gkSpritePath,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),

                          // ── Striker Cutout ──
                          // ── Striker (DLS sprite swap: standing → kick) ──
                          if (_currentRound == 1)
                            Positioned.fill(
                              child: AnimatedAlign(
                                alignment: _strikerAlignment,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                                child: AnimatedScale(
                                  scale: _strikerScale,
                                  duration: const Duration(milliseconds: 300),
                                  child: AnimatedRotation(
                                    turns: _strikerRotation,
                                    duration: const Duration(milliseconds: 300),
                                    child: Image.asset(
                                      _strikerSpritePath,
                                      width: 130,
                                      height: 130,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          // ── Soccer Ball (independent object — real PNG) ──
                          Positioned.fill(
                            child: AnimatedAlign(
                              alignment: _ballAlignment,
                              duration: const Duration(milliseconds: 450),
                              curve: Curves.easeOutCubic,
                              child: AnimatedOpacity(
                                opacity: _ballOpacity,
                                duration: const Duration(milliseconds: 250),
                                child: AnimatedScale(
                                  scale: _ballScale,
                                  duration: const Duration(milliseconds: 450),
                                  curve: Curves.easeOutCubic,
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black45,
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ClipOval(
                                      child: Image.asset(
                                        'assets/images/png/soccer_ball.png',
                                        width: 34,
                                        height: 34,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // ── Result text (Top floating chat pill badge above goal post) ──
                          if (_isSubmitted && !_isLoading && !_showSiuuOverlay)
                            Positioned(
                              top: 14,
                              left: 0,
                              right: 0,
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: AnimatedScale(
                                  scale: _msgScale,
                                  duration: const Duration(milliseconds: 350),
                                  child: AnimatedOpacity(
                                    opacity: _msgOpacity,
                                    duration: const Duration(milliseconds: 350),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: _isGoal == true
                                            ? const Color(0xFF00E676)
                                            : const Color(0xFFFF1744),
                                        borderRadius: BorderRadius.circular(24),
                                        boxShadow: [
                                          BoxShadow(
                                            color: (_isGoal == true
                                                    ? const Color(0xFF00E676)
                                                    : const Color(0xFFFF1744))
                                                .withValues(alpha: 0.5),
                                            blurRadius: 16,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _isGoal == true ? '⚽ GOAL!' : '🧤 SAVED!',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Controls area
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF18181B),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white60,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (!_isSubmitted)
                          Row(
                            children: [
                              _buildDirectionButton('LEFT', Icons.keyboard_arrow_left_rounded),
                              const SizedBox(width: 8),
                              _buildDirectionButton('CENTER', Icons.keyboard_arrow_up_rounded),
                              const SizedBox(width: 8),
                              _buildDirectionButton('RIGHT', Icons.keyboard_arrow_right_rounded),
                            ],
                          )
                        else
                          SizedBox(
                            height: 60,
                            child: Center(
                              child: _isLoading
                                  ? const CircularProgressIndicator(color: AppColors.brandBlue)
                                  : Text(
                                      _isGoal == true
                                          ? (_currentRound == 0 ? 'AI scored past your goalkeeper!' : 'You scored! 🎉')
                                          : (_currentRound == 0 ? 'Splendid save! 🧤' : 'Keeper blocked your shot!'),
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ── SIUUU celebration popup overlay ──
            if (_showSiuuOverlay)
              Positioned.fill(
                child: Container(
                  color: Colors.black87,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Striker sticker SIUUU pose
                        Transform.scale(
                          scale: 1.4,
                          child: Image.asset(
                            'assets/images/png/striker_kick.png',
                            height: 220,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Golden SIUUU text
                        Text(
                          'SIUUU!!!',
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: const Color(0xFFFFD700), // Gold glow
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              const Shadow(color: Colors.orange, blurRadius: 16),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'PREDICTED A GOAL',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: Colors.white,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // ── Finishing Match overlay indicator ──
            if (_isFinishing)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.9),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: AppColors.brandBlue),
                        const SizedBox(height: 16),
                        Text(
                          'Crunching match stats...',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectionButton(String dir, IconData icon) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.05),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.white10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 0,
        ),
        onPressed: () => _onDirectionSelected(dir),
        child: Column(
          children: [
            Icon(icon, size: 24, color: AppColors.brandBlue),
            const SizedBox(height: 4),
            Text(
              dir,
              style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
