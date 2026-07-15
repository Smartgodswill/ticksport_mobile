import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../providers/manager_game_provider.dart';
import '../../data/datasources/manager_game_datasource.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ManagerGamePage extends ConsumerStatefulWidget {
  const ManagerGamePage({super.key});

  @override
  ConsumerState<ManagerGamePage> createState() => _ManagerGamePageState();
}

class _ManagerGamePageState extends ConsumerState<ManagerGamePage> {
  String _selectedFormation = '4-4-2';
  String _selectedTactic = 'BALANCED';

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
        return _MatchSimulationOverlay(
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
            colors: [Color(0xFF020406), Color(0xFF080C14)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────────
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
                        'Football Manager',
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

            const SizedBox(height: 10),

            // ── Main Layout ───────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Formation Selector
                    Text(
                      'Choose Formation',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: ['4-4-2', '4-3-3', '3-5-2'].map((f) {
                        final isSelected = _selectedFormation == f;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedFormation = f),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.brandBlue.withValues(alpha: 0.15)
                                    : Colors.white.withValues(alpha: 0.03),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.brandBlue
                                      : Colors.white.withValues(alpha: 0.08),
                                  width: 2,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.brandBlue.withValues(alpha: 0.12),
                                          blurRadius: 16,
                                          spreadRadius: -2,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.grid_on_rounded,
                                    color: isSelected ? AppColors.brandBlue : Colors.white54,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    f,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: isSelected ? AppColors.brandBlue : Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 28),

                    // Tactic Selector
                    Text(
                      'Choose Match Tactics',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...['ATTACK', 'BALANCED', 'DEFEND'].map((t) {
                      final isSelected = _selectedTactic == t;
                      String title = '';
                      String desc = '';
                      IconData icon = Icons.shield;

                      if (t == 'ATTACK') {
                        title = 'All Out Attack';
                        desc = 'High risk, high rewards. Heavy offensive focus.';
                        icon = Icons.bolt;
                      } else if (t == 'DEFEND') {
                        title = 'Defensive Park-The-Bus';
                        desc = 'Focus on solid structure, low block blocks.';
                        icon = Icons.shield_rounded;
                      } else {
                        title = 'Balanced Control';
                        desc = 'Standard play keeping safe possession.';
                        icon = Icons.compare_arrows_rounded;
                      }

                      return GestureDetector(
                        onTap: () => setState(() => _selectedTactic = t),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.brandBlue.withValues(alpha: 0.15)
                                : Colors.white.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.brandBlue
                                  : Colors.white.withValues(alpha: 0.08),
                              width: 2,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.brandBlue.withValues(alpha: 0.12),
                                      blurRadius: 16,
                                      spreadRadius: -2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.brandBlue.withValues(alpha: 0.2)
                                      : Colors.white.withValues(alpha: 0.05),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  icon,
                                  color: isSelected ? AppColors.brandBlue : Colors.white70,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: AppTextStyles.bodyLarge.copyWith(
                                        color: isSelected ? AppColors.brandBlue : Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      desc,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // ── Bottom Play Control ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0F17).withValues(alpha: 0.90),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(
                  color: AppColors.brandBlue.withValues(alpha: 0.15),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 24,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/images/svg/coinicon.svg',
                        width: 16,
                        height: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Match Cost: 20 coins',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 0,
                      ),
                      onPressed: state.isLoading
                          ? null
                          : () async {
                              final result = await ref
                                  .read(managerGameProvider.notifier)
                                  .startMatch(_selectedFormation, _selectedTactic);
                              if (result != null) {
                                _startMatchSimulation(result);
                              }
                            },
                      child: state.isLoading
                          ? const CircularProgressIndicator(color: AppColors.black)
                          : Text(
                              'Start Match Simulation',
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.black,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
     ),
    );
  }
}

// ── Match Simulation Overlay ───────────────────────────────────────────────────

class _MatchSimulationOverlay extends ConsumerStatefulWidget {
  final StartMatchResult startResult;
  final VoidCallback onFinished;

  const _MatchSimulationOverlay({
    required this.startResult,
    required this.onFinished,
  });

  @override
  ConsumerState<_MatchSimulationOverlay> createState() => _MatchSimulationOverlayState();
}

class _MatchSimulationOverlayState extends ConsumerState<_MatchSimulationOverlay>
    with TickerProviderStateMixin {
  Timer? _timer;
  int _currentMin = 0;
  final List<SimEvent> _commentaryToShow = [];
  final ScrollController _scrollController = ScrollController();

  // Pitch dynamic dot coordinates
  final List<Offset> _userDots = [];
  final List<Offset> _aiDots = [];
  Offset _ballOffset = Offset.zero;
  final Random _random = Random();

  // Tactics shouts
  String? _shoutMessage;
  Timer? _shoutTimer;

  // Track interactive action moments
  bool _moment0Played = false;
  bool _moment1Played = false;
  bool _showActionPanel = false;
  int _activeActionIndex = 0;
  String _activeActionType = 'DEFEND';

  bool _isFinishing = false;

  @override
  void initState() {
    super.initState();
    _initDots();
    // Pre-populate with events up to minute 15
    for (var ev in widget.startResult.events) {
      if (ev.min <= 15) {
        _commentaryToShow.add(ev);
      }
    }
    _startMatchSim();
  }

  void _initDots() {
    for (int i = 0; i < 5; i++) {
      _userDots.add(Offset(20 + _random.nextDouble() * 30, 10 + _random.nextDouble() * 80));
      _aiDots.add(Offset(50 + _random.nextDouble() * 30, 10 + _random.nextDouble() * 80));
    }
    _ballOffset = const Offset(50, 50);
  }

  void _updateDots() {
    setState(() {
      for (int i = 0; i < _userDots.length; i++) {
        _userDots[i] = Offset(
          (_userDots[i].dx + (_random.nextDouble() - 0.5) * 8).clamp(5.0, 45.0),
          (_userDots[i].dy + (_random.nextDouble() - 0.5) * 8).clamp(5.0, 95.0),
        );
      }
      for (int i = 0; i < _aiDots.length; i++) {
        _aiDots[i] = Offset(
          (_aiDots[i].dx + (_random.nextDouble() - 0.5) * 8).clamp(50.0, 95.0),
          (_aiDots[i].dy + (_random.nextDouble() - 0.5) * 8).clamp(5.0, 95.0),
        );
      }
      final allPlayers = [..._userDots, ..._aiDots];
      final target = allPlayers[_random.nextInt(allPlayers.length)];
      _ballOffset = target;
    });
  }

  void _startMatchSim() {
    _timer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      // Pause at Min 30 for DEFEND action
      if (_currentMin == 30 && !_moment0Played) {
        _timer?.cancel();
        _playMoment(0, 'DEFEND');
        return;
      }

      // Pause at Min 75 for ATTACK action
      if (_currentMin == 75 && !_moment1Played) {
        _timer?.cancel();
        _playMoment(1, 'ATTACK');
        return;
      }

      if (_currentMin >= 90) {
        _timer?.cancel();
        _finishMatch();
      } else {
        setState(() {
          _currentMin += 1;
        });
        _addCommentaryForCurrentMin();
        _updateDots();
      }
    });
  }

  void _addCommentaryForCurrentMin() {
    final state = ref.read(managerGameProvider);
    final evs = state.activeEvents.where((e) => e.min == _currentMin);
    for (var ev in evs) {
      if (!_commentaryToShow.any((element) => element.min == ev.min && element.text == ev.text)) {
        setState(() {
          _commentaryToShow.add(ev);
        });
        _scrollToBottom();
      }
    }
  }

  void _playMoment(int index, String type) {
    setState(() {
      _showActionPanel = true;
      _activeActionIndex = index;
      _activeActionType = type;
    });
  }

  void _onActionFinished() {
    setState(() {
      _showActionPanel = false;
      if (_activeActionIndex == 0) {
        _moment0Played = true;
      } else {
        _moment1Played = true;
      }
    });
    _addCommentaryForCurrentMin();
    _startMatchSim();
  }

  void _finishMatch() async {
    setState(() {
      _isFinishing = true;
    });

    final result = await ref.read(managerGameProvider.notifier).finishMatch();
    if (!mounted) return;
    if (result != null) {
      setState(() {
        _isFinishing = false;
      });
      _showResultDialog(result);
    } else {
      setState(() {
        _isFinishing = false;
      });
      Navigator.of(context).pop();
    }
  }

  void _showResultDialog(MatchResult result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final isWin = result.isWin;
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFF0F223D),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isWin
                    ? AppColors.brandBlue.withValues(alpha: 0.5)
                    : AppColors.error.withValues(alpha: 0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isWin ? AppColors.brandBlue : AppColors.error).withValues(alpha: 0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isWin ? '🏆 VICTORY!' : '❌ DEFEAT!',
                  style: AppTextStyles.titleLarge.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: isWin ? AppColors.brandBlue : AppColors.error,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Final Score',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white54),
                ),
                const SizedBox(height: 6),
                Text(
                  '${result.scoreUser} - ${result.scoreAi}',
                  style: AppTextStyles.displayMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  result.message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                if (isWin) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/images/svg/coinicon.svg',
                        width: 20,
                        height: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '+${result.coinsWon} Coins Payout!',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.brandBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isWin ? AppColors.brandBlue : AppColors.error,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      ref.read(managerGameProvider.notifier).endMatchSession();
                      Navigator.of(context).pop(); // Dismiss result dialog
                      Navigator.of(context).pop(); // Dismiss full overlay
                      widget.onFinished();
                    },
                    child: Text(
                      isWin ? 'Claim Cash & Coins 🎉' : 'Return to Hub',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isWin ? AppColors.black : Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _triggerShout(String message) {
    _shoutTimer?.cancel();
    setState(() {
      _shoutMessage = message;
    });
    _shoutTimer = Timer(const Duration(milliseconds: 1500), () {
      setState(() {
        _shoutMessage = null;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shoutTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(managerGameProvider);
    final authState = ref.watch(authNotifierProvider);
    final email = authState.user?.email ?? '';
    final userName = email.isNotEmpty && email.contains('@')
        ? email.split('@').first.toUpperCase()
        : 'USER';

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF020406), Color(0xFF080C14)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
              children: [
                // ── Live Match Header ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'LIVE SIMULATION',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: Colors.white60,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.red.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          '${_currentMin.toString().padLeft(2, '0')}:00',
                          style: AppTextStyles.titleLarge.copyWith(
                            color: Colors.redAccent,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scoreboard Banner
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C131D).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.22), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brandBlue.withValues(alpha: 0.06),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: Text(
                          userName,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        '${gameState.currentScoreUser}',
                        style: AppTextStyles.displayMedium.copyWith(
                          color: AppColors.brandBlue,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        ':',
                        style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${gameState.currentScoreAi}',
                        style: AppTextStyles.displayMedium.copyWith(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'TICKSPORT KING',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Animated 2D Field ──────────────────────────────────────────
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF040A12),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.25), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.brandBlue.withValues(alpha: 0.08),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(21),
                      child: CustomPaint(
                        painter: _TacticalFieldPainter(
                          userDots: _userDots,
                          aiDots: _aiDots,
                          ballOffset: _ballOffset,
                        ),
                        child: Container(),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Live Commentary panel ──────────────────────────────────────
                Expanded(
                  flex: 2,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A1424),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '⚽ MATCH FEED COMMENTARY',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: Colors.white60,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(color: Colors.white12, height: 16),
                        Expanded(
                          child: _commentaryToShow.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Waiting for kickoff commentary...',
                                    style: TextStyle(color: Colors.white30, fontStyle: FontStyle.italic),
                                  ),
                                )
                              : ListView.builder(
                                  controller: _scrollController,
                                  itemCount: _commentaryToShow.length,
                                  itemBuilder: (context, index) {
                                    final ev = _commentaryToShow[index];
                                    final isGoal = ev.text.contains('GOOOAL') || ev.text.contains('GOAL');
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: isGoal ? AppColors.brandBlue : Colors.white10,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${ev.min}\'',
                                              style: AppTextStyles.bodySmall.copyWith(
                                                color: isGoal ? Colors.black : Colors.white70,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              ev.text,
                                              style: AppTextStyles.bodyMedium.copyWith(
                                                color: isGoal ? AppColors.brandBlue : Colors.white,
                                                fontWeight: isGoal ? FontWeight.bold : FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Coach shouts ────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      _buildShoutButton('ATTACK!', Icons.keyboard_double_arrow_up_rounded, const Color(0xFF00D264)),
                      const SizedBox(width: 8),
                      _buildShoutButton('FOCUS!', Icons.center_focus_strong_rounded, const Color(0xFFFFB800)),
                      const SizedBox(width: 8),
                      _buildShoutButton('DEFEND!', Icons.keyboard_double_arrow_down_rounded, const Color(0xFF6C5CE7)),
                    ],
                  ),
                ),
              ],
            ),

            // Coach Shout Overlay Alert
            if (_shoutMessage != null)
              Positioned(
                bottom: 120,
                left: 30,
                right: 30,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.6), width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.campaign, color: AppColors.brandBlue),
                        const SizedBox(width: 10),
                        Text(
                          'Coach shout: $_shoutMessage',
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

            // Goalpost Action Panel Overlay
            if (_showActionPanel)
              Positioned.fill(
                child: _GoalActionMomentsPanel(
                  type: _activeActionType,
                  onSubmit: (dir) => ref.read(managerGameProvider.notifier).submitAction(_activeActionIndex, dir),
                  onFinished: _onActionFinished,
                ),
              ),

            // Finishing Match Loading Spinner Overlay
            if (_isFinishing)
              Positioned.fill(
                child: Container(
                  color: Colors.black87,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: AppColors.brandBlue),
                        const SizedBox(height: 16),
                        Text(
                          'Final Whistle! Crunching match statistics...',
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
     ),
    );
  }

  Widget _buildShoutButton(String label, IconData icon, Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _triggerShout(label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Painter for the 2D Tactical Football Pitch ─────────────────────────────────

class _TacticalFieldPainter extends CustomPainter {
  final List<Offset> userDots;
  final List<Offset> aiDots;
  final Offset ballOffset;

  _TacticalFieldPainter({
    required this.userDots,
    required this.aiDots,
    required this.ballOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Digital field background stripes
    final stripePaint = Paint();
    for (int i = 0; i < 10; i++) {
      stripePaint.color = i.isEven
          ? const Color(0xFF040A12).withValues(alpha: 0.95)
          : const Color(0xFF081220).withValues(alpha: 0.95);
      canvas.drawRect(
        Rect.fromLTWH(0, h / 10 * i, w, h / 10 + 1),
        stripePaint,
      );
    }

    // Grid lines for high-tech cyber style
    final gridPaint = Paint()
      ..color = AppColors.brandBlue.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    
    // Draw vertical tech lines
    for (int i = 1; i < 5; i++) {
      canvas.drawLine(Offset(w / 5 * i, 0), Offset(w / 5 * i, h), gridPaint);
    }

    final linePaint = Paint()
      ..color = AppColors.brandBlue.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    // Center circle & line
    canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), linePaint);
    canvas.drawCircle(Offset(w / 2, h / 2), w * 0.15, linePaint);

    // Goal areas
    canvas.drawRect(Rect.fromLTWH(0, h * 0.25, w * 0.1, h * 0.5), linePaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.9, h * 0.25, w * 0.1, h * 0.5), linePaint);

    // User players (neon cyan dots)
    final cyanPaint = Paint()
      ..color = AppColors.brandBlue
      ..style = PaintingStyle.fill;
    final dotStrokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    final cyanGlow = Paint()
      ..color = AppColors.brandBlue.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

    for (var dot in userDots) {
      final pos = Offset(dot.dx / 100 * w, dot.dy / 100 * h);
      canvas.drawCircle(pos, 11.0, cyanGlow);
      canvas.drawCircle(pos, 8.0, cyanPaint);
      canvas.drawCircle(pos, 8.0, dotStrokePaint);
    }

    // AI players (neon red dots)
    final redPaint = Paint()
      ..color = Colors.redAccent
      ..style = PaintingStyle.fill;
    final redGlow = Paint()
      ..color = Colors.redAccent.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

    for (var dot in aiDots) {
      final pos = Offset(dot.dx / 100 * w, dot.dy / 100 * h);
      canvas.drawCircle(pos, 11.0, redGlow);
      canvas.drawCircle(pos, 8.0, redPaint);
      canvas.drawCircle(pos, 8.0, dotStrokePaint);
    }

    // The Ball (glowing energy source)
    final ballPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final ballGlow = Paint()
      ..color = AppColors.brandBlue.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

    final ballPos = Offset(ballOffset.dx / 100 * w, ballOffset.dy / 100 * h);
    canvas.drawCircle(ballPos, 8.0, ballGlow);
    canvas.drawCircle(ballPos, 5.0, ballPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ── Goal Action Moments Panel (Interactive Close-up) ───────────────────────────

class _GoalActionMomentsPanel extends StatefulWidget {
  final String type; // "DEFEND" | "ATTACK"
  final Future<ActionResult?> Function(String direction) onSubmit;
  final VoidCallback onFinished;

  const _GoalActionMomentsPanel({
    required this.type,
    required this.onSubmit,
    required this.onFinished,
  });

  @override
  State<_GoalActionMomentsPanel> createState() => _GoalActionMomentsPanelState();
}

class _GoalActionMomentsPanelState extends State<_GoalActionMomentsPanel> {
  bool _isSubmitted = false;
  bool _isLoading = false;
  bool? _isGoal;

  Alignment _goalieAlignment = Alignment.bottomCenter;
  Alignment _ballAlignment = Alignment.bottomCenter;
  double _msgScale = 0.0;
  double _msgOpacity = 0.0;

  void _onDirectionSelected(String dir) async {
    setState(() {
      _isSubmitted = true;
      _isLoading = true;
    });

    final res = await widget.onSubmit(dir);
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

      // Animate goalie dive
      final goalieDir = widget.type == 'DEFEND' ? dir : res.aiDirection;
      if (goalieDir == 'LEFT') {
        _goalieAlignment = const Alignment(-0.65, 0.2);
      } else if (goalieDir == 'RIGHT') {
        _goalieAlignment = const Alignment(0.65, 0.2);
      } else {
        _goalieAlignment = const Alignment(0.0, -0.3);
      }

      // Animate ball shoot
      final ballDir = widget.type == 'DEFEND' ? res.aiDirection : dir;
      if (ballDir == 'LEFT') {
        _ballAlignment = const Alignment(-0.6, -0.6);
      } else if (ballDir == 'RIGHT') {
        _ballAlignment = const Alignment(0.6, -0.6);
      } else {
        _ballAlignment = const Alignment(0.0, -0.7);
      }
    });

    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) {
      setState(() {
        _msgScale = 1.0;
        _msgOpacity = 1.0;
      });
    }

    await Future.delayed(const Duration(milliseconds: 2200));
    if (mounted) {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.type == 'DEFEND' ? '🧤 DIVE TO SAVE!' : '⚽ SHOOT TO SCORE!';
    final instruction = widget.type == 'DEFEND'
        ? 'AI striker is taking a shot! Choose which way your keeper should dive.'
        : 'You are clean through! Choose which side of the net to place your shot.';

    return Material(
      color: Colors.black.withValues(alpha: 0.85),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0C192E),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 20,
                spreadRadius: 2,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Text(
                title,
                style: AppTextStyles.titleLarge.copyWith(
                  color: widget.type == 'DEFEND' ? Colors.orangeAccent : AppColors.brandBlue,
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                instruction,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 24),

              // Goalpost
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF14301A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white24, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    children: [
                      // Net Pattern (vertical)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(12, (_) => Container(width: 1, color: Colors.white12)),
                      ),
                      // Net Pattern (horizontal)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(8, (_) => Container(height: 1, color: Colors.white12)),
                      ),
                      // Goal Frame lines
                      Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          height: 4,
                          color: Colors.white70,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(left: 20),
                          width: 4,
                          color: Colors.white70,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.only(right: 20),
                          width: 4,
                          color: Colors.white70,
                        ),
                      ),

                      // Animated Goalkeeper
                      AnimatedAlign(
                        alignment: _goalieAlignment,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutBack,
                        child: Container(
                          width: 45,
                          height: 55,
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                          ),
                          child: const Icon(
                            Icons.sports_handball_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),

                      // Animated Soccer Ball
                      AnimatedAlign(
                        alignment: _ballAlignment,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.decelerate,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 3)],
                          ),
                          child: const Center(
                            child: Text(
                              '⚽',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      ),

                      // Result text
                      if (_isSubmitted && !_isLoading)
                        Center(
                          child: AnimatedScale(
                            scale: _msgScale,
                            duration: const Duration(milliseconds: 300),
                            child: AnimatedOpacity(
                              opacity: _msgOpacity,
                              duration: const Duration(milliseconds: 300),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.black87,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _isGoal == true ? Colors.redAccent : AppColors.brandBlue,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  _isGoal == true ? '⚽ GOAL!' : '🧤 SAVED!',
                                  style: TextStyle(
                                    color: _isGoal == true ? Colors.redAccent : AppColors.brandBlue,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2,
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

              const SizedBox(height: 24),

              // Controls
              if (!_isSubmitted)
                Column(
                  children: [
                    Text(
                      widget.type == 'DEFEND' ? 'Dive Direction:' : 'Shot Placement:',
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white60, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildDirButton('LEFT', Icons.keyboard_arrow_left_rounded),
                        const SizedBox(width: 8),
                        _buildDirButton('CENTER', Icons.keyboard_arrow_up_rounded),
                        const SizedBox(width: 8),
                        _buildDirButton('RIGHT', Icons.keyboard_arrow_right_rounded),
                      ],
                    ),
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
                                ? (widget.type == 'DEFEND' ? 'AI Striker scored!' : 'You scored! 🎉')
                                : (widget.type == 'DEFEND' ? 'Fantastic save! 🧤' : 'Saved by AI Keeper!'),
                            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDirButton(String dir, IconData icon) {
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
