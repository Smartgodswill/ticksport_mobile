import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../config/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../providers/spin_provider.dart';
import '../widgets/coin_display_widget.dart';
import '../widgets/spin_wheel_widget.dart';
import '../widgets/result_dialog.dart';
import '../widgets/ad_watch_sheet.dart';

class GamePage extends ConsumerStatefulWidget {
  const GamePage({super.key});

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  final StreamController<int> _selectedController = StreamController<int>.broadcast();
  bool _isAnimating = false;
  bool _showBubbleOverlay = false;
  bool _showFreeSpinOverlay = false;

  @override
  void dispose() {
    _selectedController.close();
    super.dispose();
  }

  int _getSegmentIndex(String segment) {
    switch (segment) {
      case r'$5+500coins':
        return 0;
      case r'$100+10000coins':
        return 1;
      case 'free_spin':
        return 2;
      case 'lost_all':
        return 4;
      case 'win_bubble':
        return 5;
      case '0':
      default:
        return 3; // maps to the visual '0' segment
    }
  }

  Future<void> _handleSpin() async {
    final spinState = ref.read(spinProvider);
    final isFree = spinState.balance?.canSpinFree ?? false;
    final coinBalance = spinState.balance?.coinBalance ?? 0;

    // Check pre-conditions
    if (!isFree && coinBalance < 10) {
      _showGetCoinsSheet();
      return;
    }

    setState(() {
      _isAnimating = true;
    });

    final result = await ref.read(spinProvider.notifier).spin();

    if (result != null) {
      final targetIndex = _getSegmentIndex(result.segment);
      _selectedController.add(targetIndex);
    } else {
      // Error handling is managed by the provider error state
      setState(() {
        _isAnimating = false;
      });
    }
  }

  void _onAnimationEnd() {
    setState(() {
      _isAnimating = false;
    });

    final spinState = ref.read(spinProvider);
    final result = spinState.lastSpinResult;

    if (result != null) {
      if (result.segment == 'win_bubble') {
        setState(() {
          _showBubbleOverlay = true;
        });
      } else if (result.segment == 'free_spin') {
        setState(() {
          _showFreeSpinOverlay = true;
        });
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => ResultDialog(
          segment: result.segment,
          coinsWon: result.coinsWon,
          message: result.message ?? '',
        ),
      );

      // Refresh data
      ref.read(spinProvider.notifier).refreshBalance();
      ref.read(spinProvider.notifier).refreshHistory();
      ref.read(userStatusProvider.notifier).refresh();
    }
  }

  void _showGetCoinsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AdWatchSheet(),
    );
  }

  Widget _buildBubbleWallet() {
    final spinState = ref.watch(spinProvider);
    final balance = spinState.balance;
    final bubbleCount = balance?.bubbleBalance ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: _showBubbleDashboard,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.lightBlueAccent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.lightBlueAccent.withValues(alpha: 0.6),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.lightBlueAccent.withValues(alpha: 0.25),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🫧',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(width: 6),
            Text(
              '$bubbleCount',
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFreeSpinsWallet() {
    final spinState = ref.watch(spinProvider);
    final balance = spinState.balance;
    final freeSpins = balance?.freeSpinsAvailable ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0984E3).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF0984E3).withValues(alpha: 0.6),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0984E3).withValues(alpha: 0.25),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.autorenew,
            color: Color(0xFF0984E3),
            size: 18,
          ),
          const SizedBox(width: 6),
          Text(
            '$freeSpins',
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showBubbleDashboard() {
    final spinState = ref.read(spinProvider);
    final bubbleCount = spinState.balance?.bubbleBalance ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Text('🫧 ', style: TextStyle(fontSize: 24)),
            Expanded(
              child: Text(
                'Bubble Wallet',
                style: AppTextStyles.titleLarge.copyWith(
                  color: textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You have $bubbleCount Bubble Coins.',
              style: AppTextStyles.bodyLarge.copyWith(
                color: textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Spend 5 Bubble Coins to scan, optimize, and clean your device system memory and cache.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 12),
            if (bubbleCount < 5)
              Text(
                '⚠️ You need at least 5 Bubble Coins to run the optimizer. Spin the wheel to win more!',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bubbleCount >= 5 ? Colors.lightBlueAccent : Colors.grey.shade400,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            onPressed: bubbleCount >= 5
                ? () {
                    Navigator.pop(context);
                    _runOptimization();
                  }
                : null,
            child: Text(
              'Optimize (Cost: 5)',
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _runOptimization() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        pageBuilder: (context, animation, secondaryAnimation) => SystemOptimizerOverlay(
          onComplete: () {
            Navigator.of(context).pop();
          },
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spinState = ref.watch(spinProvider);
    final balance = spinState.balance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    // Handle error notifications
    ref.listen(spinProvider, (_, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.error,
          ),
        );
        ref.read(spinProvider.notifier).clearError();
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
          onRefresh: () => ref.read(spinProvider.notifier).init(),
          color: AppColors.brandGreen,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Games lobby icon
                    IconButton(
                      tooltip: 'All Games',
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkElevated
                              : AppColors.lightElevated,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.grid_view_rounded,
                          color: textPrimary,
                          size: 20,
                        ),
                      ),
                      onPressed: () => context.go(RouteNames.game),
                    ),
                    Column(
                      children: [
                        Text(
                          'Spin & Win',
                          style: AppTextStyles.titleLarge.copyWith(
                            color: textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Try your luck to win big!',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: textSecondary),
                        ),
                      ],
                    ),
                    // Info button
                    IconButton(
                      icon: const Icon(Icons.info_outline),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Game Rules'),
                            content: const Text(
                              '• Every user gets 1 daily free spin (resets UTC).\n'
                              '• Paid spins cost 10 coins (\$0.10) each.\n'
                              '• Watch ads to earn 5 coins if you run out.\n'
                              '• High rewards include a \$5 prize.\n'
                              '• Beware of "Lost All" - it applies a 10 coin penalty!\n'
                              '• Have fun and spin responsibly!',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Got it'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Top Balance Displays
                CoinDisplayWidget(
                  coins: balance?.coinBalance ?? 0,
                  freeSpins: balance?.freeSpinsAvailable ?? 0,
                  canSpinFree: balance?.canSpinFree ?? false,
                ),
                const SizedBox(height: 30),

                // Spin Wheel
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      SpinWheelWidget(
                        selectedStream: _selectedController.stream,
                        isSpinning: _isAnimating,
                        onAnimationEnd: _onAnimationEnd,
                      ),
                      Positioned(
                        right: -10,
                        bottom: -10,
                        child: _buildBubbleWallet(),
                      ),
                      Positioned(
                        right: -10,
                        top: -10,
                        child: _buildFreeSpinsWallet(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Spin Cost Label
                Center(
                  child: Text(
                    balance?.canSpinFree == true
                        ? 'Your next spin is FREE!'
                        : 'Spin cost: 10 Coins (\$0.10)',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: balance?.canSpinFree == true
                          ? AppColors.brandGreen
                          : textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Spin Buttons
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          onPressed: (_isAnimating || spinState.isSpinning) ? null : _handleSpin,
                          child: Text(
                            balance?.canSpinFree == true ? 'SPIN FREE' : 'SPIN WHEEL',
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: textPrimary,
                            side: BorderSide(
                              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _showGetCoinsSheet,
                          child: const Icon(Icons.add_circle_outline),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // History Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Spins',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (spinState.history.isNotEmpty)
                      TextButton(
                        onPressed: () => context.push(RouteNames.spinHistory),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'See All',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.brandGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12,
                              color: AppColors.brandGreen,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // History List (first 7 only)
                if (spinState.history.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.history, size: 40, color: textSecondary.withValues(alpha: 0.5)),
                          const SizedBox(height: 8),
                          Text(
                            'No spins yet. Spin to start winning!',
                            style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: spinState.history.take(7).length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = spinState.history.take(7).toList()[index];
                      final isPenalty = item.segment == 'lost_all';

                      Color outcomeColor = Colors.grey;
                      String outcomeText = 'No Win';
                      IconData outcomeIcon = Icons.remove;

                      if (item.segment == r'$5+500coins') {
                        outcomeColor = AppColors.brandGreen;
                        outcomeText = r'Won 500 ($5)';
                        outcomeIcon = Icons.star;
                      } else if (item.segment == r'$100+10000coins') {
                        outcomeColor = AppColors.brandGreen;
                        outcomeText = r'Won 10k ($100)';
                        outcomeIcon = Icons.star;
                      } else if (item.segment == 'free_spin') {
                        outcomeColor = AppColors.info;
                        outcomeText = 'Won Free Spin';
                        outcomeIcon = Icons.autorenew;
                      } else if (item.segment == 'win_bubble') {
                        outcomeColor = Colors.lightBlueAccent;
                        outcomeText = 'Won Bubble';
                        outcomeIcon = Icons.bubble_chart_rounded;
                      } else if (isPenalty) {
                        outcomeColor = AppColors.error;
                        outcomeText = 'Deducted 10 coins';
                        outcomeIcon = Icons.sentiment_very_dissatisfied;
                      }

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: outcomeColor.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    outcomeIcon,
                                    color: outcomeColor,
                                    size: 20,
                                  ),
                                ),

                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      outcomeText,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: textPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      item.createdAt != null
                                          ? DateFormat('MMM d, h:mm a').format(item.createdAt!.toLocal())
                                          : '',
                                      style: AppTextStyles.labelSmall.copyWith(color: textSecondary),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Text(
                              item.wasFreeSpin ? 'Free Spin' : 'Paid Spin',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
          if (_showBubbleOverlay)
            BubbleOverlay(
              onComplete: () {
                setState(() {
                  _showBubbleOverlay = false;
                });
              },
            ),
          if (_showFreeSpinOverlay)
            FreeSpinOverlay(
              onComplete: () {
                setState(() {
                  _showFreeSpinOverlay = false;
                });
              },
            ),
        ],
      ),
    );
  }
}

// ── Bubble Overlay & Particles ────────────────────────────────────────────────

class BubbleOverlay extends StatefulWidget {
  final VoidCallback onComplete;
  const BubbleOverlay({super.key, required this.onComplete});

  @override
  State<BubbleOverlay> createState() => _BubbleOverlayState();
}

class _BubbleOverlayState extends State<BubbleOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Bubble> _bubbles = [];
  final Random _random = Random();

  // ── Audio ────────────────────────────────────────────────────────────────
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> _playBubbleSound() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('audio/bubble_pop.mp3'));
    } catch (_) {
      // Audio failure must never crash the UI
    }
  }

  Future<void> _stopBubbleSound() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
  }
  // ─────────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..addListener(() {
        setState(() {
          for (var bubble in _bubbles) {
            bubble.y -= bubble.speed;
            bubble.x += sin(_controller.value * 6 * pi + bubble.driftOffset) * 0.5;
          }
        });
      })..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _stopBubbleSound();
          widget.onComplete();
        }
      });

    _controller.forward();
    _playBubbleSound(); // 🔊 Start playing as soon as overlay appears
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bubbles.isEmpty) {
      final size = MediaQuery.of(context).size;
      for (int i = 0; i < 40; i++) {
        _bubbles.add(_Bubble(
          x: _random.nextDouble() * size.width,
          y: size.height + _random.nextDouble() * 200,
          radius: 5 + _random.nextDouble() * 15,
          speed: 1.5 + _random.nextDouble() * 3,
          driftOffset: _random.nextDouble() * 2 * pi,
          color: Colors.lightBlueAccent.withValues(alpha: 0.15 + _random.nextDouble() * 0.25),
        ));
      }
    }
  }

  @override
  void dispose() {
    _stopBubbleSound();  // Safety net — stop if overlay is removed early
    _audioPlayer.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IgnorePointer(
          child: CustomPaint(
            painter: _BubblePainter(_bubbles),
            child: const SizedBox.expand(),
          ),
        ),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: -150.0),
                  duration: const Duration(milliseconds: 2500),
                  builder: (context, yOffset, child) {
                    return Transform.translate(
                      offset: Offset(0, yOffset),
                      child: Opacity(
                        opacity: (1.0 + yOffset / 150.0).clamp(0.0, 1.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.lightBlueAccent,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.lightBlueAccent.withValues(alpha: 0.5),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Text(
                            '+1 🫧',
                            style: AppTextStyles.titleLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 32,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Bubble {
  double x;
  double y;
  final double radius;
  final double speed;
  final double driftOffset;
  final Color color;

  _Bubble({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.driftOffset,
    required this.color,
  });
}

class _BubblePainter extends CustomPainter {
  final List<_Bubble> bubbles;
  _BubblePainter(this.bubbles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill;

    for (var bubble in bubbles) {
      paint.color = bubble.color;
      canvas.drawCircle(Offset(bubble.x, bubble.y), bubble.radius, paint);

      fillPaint.color = Colors.white.withValues(alpha: 0.2);
      canvas.drawCircle(
        Offset(bubble.x - bubble.radius * 0.3, bubble.y - bubble.radius * 0.3),
        bubble.radius * 0.2,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ── System Optimizer Overlay ──────────────────────────────────────────────────

class SystemOptimizerOverlay extends ConsumerStatefulWidget {
  final VoidCallback onComplete;
  const SystemOptimizerOverlay({super.key, required this.onComplete});

  @override
  ConsumerState<SystemOptimizerOverlay> createState() => _SystemOptimizerOverlayState();
}

class _SystemOptimizerOverlayState extends ConsumerState<SystemOptimizerOverlay> with TickerProviderStateMixin {
  late AnimationController _radarController;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  String _statusText = 'Initializing secure system link...';
  bool _isDeducting = true;
  bool _deductionFailed = false;
  String _errorMessage = '';

  final List<_CleaningParticle> _particles = [];
  final Random _random = Random();

  // Diagnostics variables
  late int _batteryLevel;
  late int _cacheSize;
  late int _ramFree;

  @override
  void initState() {
    super.initState();

    final random = Random();
    _batteryLevel = random.nextInt(31) + 50; // 50% to 80%
    _cacheSize = random.nextInt(350) + 150; // 150MB to 500MB
    _ramFree = random.nextInt(350) + 250; // 250MB to 600MB

    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOutCubic),
    )..addListener(() {
        setState(() {
          final val = _progressAnimation.value;
          if (val < 0.2) {
            _statusText = 'Analyzing battery status ($_batteryLevel%) & system parameters...';
          } else if (val < 0.4) {
            _statusText = 'Clearing cache directories: freeing $_cacheSize MB... 🫧';
          } else if (val < 0.6) {
            _statusText = 'Optimizing RAM handles: releasing $_ramFree MB...';
          } else if (val < 0.8) {
            _statusText = 'Cooling CPU cores & terminating log dumps...';
          } else if (val < 0.95) {
            _statusText = 'Calibrating battery modules for efficiency...';
          } else {
            _statusText = 'Optimization Complete!';
          }

          if (_random.nextDouble() < 0.15) {
            _spawnBubbleExplosion();
          }
        });
      });

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        HapticFeedback.heavyImpact();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _deductBubbles();
      }
    });
  }

  void _spawnBubbleExplosion() {
    HapticFeedback.lightImpact();

    final size = MediaQuery.of(context).size;
    final centerX = size.width * 0.3 + _random.nextDouble() * size.width * 0.4;
    final centerY = size.height * 0.3 + _random.nextDouble() * size.height * 0.4;

    for (int i = 0; i < 4; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final speed = 2.0 + _random.nextDouble() * 4.0;
      _particles.add(_CleaningParticle(
        x: centerX,
        y: centerY,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        radius: 4.0 + _random.nextDouble() * 6.0,
        life: 1.0,
        decay: 0.03 + _random.nextDouble() * 0.05,
      ));
    }
  }

  Future<void> _deductBubbles() async {
    final success = await ref.read(spinProvider.notifier).spendBubbles();
    if (!mounted) return;

    if (success) {
      setState(() {
        _isDeducting = false;
      });
      _progressController.forward();
    } else {
      final spinState = ref.read(spinProvider);
      setState(() {
        _isDeducting = false;
        _deductionFailed = true;
        _errorMessage = spinState.error != null
            ? '${spinState.error}\n\nNote: If using an emulator/device, verify that the IP in app_env.dart matches your Mac\'s LAN IP.'
            : 'Could not connect to the server. Make sure the backend server is running and the IP address in app_env.dart matches your Mac\'s LAN IP.';
      });
    }
  }

  @override
  void dispose() {
    _radarController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  Widget _buildReportRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final percent = (_progressAnimation.value * 100).toInt();

    for (var p in _particles) {
      p.x += p.vx;
      p.y += p.vy;
      p.life -= p.decay;
    }
    _particles.removeWhere((p) => p.life <= 0);

    return Scaffold(
      backgroundColor: const Color(0xFF080D1A),
      body: SafeArea(
        child: Stack(
          children: [
            IgnorePointer(
              child: CustomPaint(
                painter: _ParticlePainter(_particles),
                child: const SizedBox.expand(),
              ),
            ),

            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isDeducting) ...[
                      const CircularProgressIndicator(color: Colors.lightBlueAccent),
                      const SizedBox(height: 24),
                      Text(
                        'Connecting to server...',
                        style: AppTextStyles.bodyLarge.copyWith(color: Colors.white70),
                      ),
                    ] else if (_deductionFailed) ...[
                      const Icon(Icons.error_outline, color: AppColors.error, size: 64),
                      const SizedBox(height: 24),
                      Text(
                        'Optimization Failed',
                        style: AppTextStyles.titleLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: widget.onComplete,
                        child: const Text('Go Back'),
                      ),
                    ] else ...[
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          if (percent < 100)
                            RotationTransition(
                              turns: _radarController,
                              child: Container(
                                width: 220,
                                height: 220,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: SweepGradient(
                                    colors: [
                                      Colors.lightBlueAccent.withValues(alpha: 0.0),
                                      Colors.lightBlueAccent.withValues(alpha: 0.4),
                                      Colors.lightBlueAccent.withValues(alpha: 0.0),
                                    ],
                                    stops: const [0.0, 0.5, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          Container(
                            width: 220,
                            height: 220,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.lightBlueAccent.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                          ),
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.lightBlueAccent.withValues(alpha: 0.15),
                                width: 1.5,
                              ),
                            ),
                          ),
                          percent < 100
                              ? Text(
                                  '$percent%',
                                  style: AppTextStyles.displayLarge.copyWith(
                                    color: Colors.lightBlueAccent,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: Colors.lightBlueAccent.withValues(alpha: 0.5),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                )
                              : TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0.0, end: 1.0),
                                  duration: const Duration(milliseconds: 600),
                                  curve: Curves.elasticOut,
                                  builder: (context, value, child) {
                                    return Transform.scale(
                                      scale: value,
                                      child: Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: const BoxDecoration(
                                          color: Colors.lightBlueAccent,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 60,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      if (percent < 100) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            height: 8,
                            width: double.infinity,
                            color: Colors.white12,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: _progressAnimation.value,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Colors.lightBlueAccent,
                                        Colors.blue,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          _statusText,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Optimizing memory usage...',
                          style: AppTextStyles.bodySmall.copyWith(color: Colors.white54),
                        ),
                      ],
                      if (percent == 100) ...[
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 24),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.lightBlueAccent.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: Text(
                                  '🫧 System Health Report 🫧',
                                  style: AppTextStyles.titleMedium.copyWith(
                                    color: Colors.lightBlueAccent,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const Divider(color: Colors.white24, height: 24),
                              _buildReportRow(
                                icon: Icons.battery_charging_full,
                                label: 'Battery Extended:',
                                value: '+5 mins estimate',
                                color: Colors.greenAccent,
                              ),
                              const SizedBox(height: 12),
                              _buildReportRow(
                                icon: Icons.cleaning_services,
                                label: 'Cache Cleared:',
                                value: '$_cacheSize MB freed',
                                color: Colors.lightBlueAccent,
                              ),
                              const SizedBox(height: 12),
                              _buildReportRow(
                                icon: Icons.memory,
                                label: 'RAM Released:',
                                value: '$_ramFree MB optimized',
                                color: Colors.purpleAccent,
                              ),
                              const SizedBox(height: 12),
                              _buildReportRow(
                                icon: Icons.thermostat,
                                label: 'CPU Temperature:',
                                value: 'Cooled by 2.4°C',
                                color: Colors.orangeAccent,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 200,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.lightBlueAccent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: widget.onComplete,
                            child: Text(
                              'Done',
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CleaningParticle {
  double x;
  double y;
  final double vx;
  final double vy;
  final double radius;
  double life;
  final double decay;

  _CleaningParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.life,
    required this.decay,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_CleaningParticle> particles;
  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var p in particles) {
      paint.color = Colors.lightBlueAccent.withValues(alpha: p.life * 0.7);
      canvas.drawCircle(Offset(p.x, p.y), p.radius, paint);

      paint.color = Colors.white.withValues(alpha: p.life * 0.9);
      canvas.drawCircle(Offset(p.x - p.radius * 0.25, p.y - p.radius * 0.25), p.radius * 0.3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ── Free Spin Overlay & Particles ─────────────────────────────────────────────

class FreeSpinOverlay extends StatefulWidget {
  final VoidCallback onComplete;
  const FreeSpinOverlay({super.key, required this.onComplete});

  @override
  State<FreeSpinOverlay> createState() => _FreeSpinOverlayState();
}

class _FreeSpinOverlayState extends State<FreeSpinOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_FreeSpinParticle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..addListener(() {
        setState(() {
          for (var p in _particles) {
            p.y -= p.speed;
            p.x += sin(_controller.value * 6 * pi + p.driftOffset) * 0.5;
            p.rotation += 0.05;
          }
        });
      })..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete();
        }
      });

    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_particles.isEmpty) {
      final size = MediaQuery.of(context).size;
      for (int i = 0; i < 40; i++) {
        _particles.add(_FreeSpinParticle(
          x: _random.nextDouble() * size.width,
          y: size.height + _random.nextDouble() * 200,
          radius: 6 + _random.nextDouble() * 12,
          speed: 1.5 + _random.nextDouble() * 3,
          driftOffset: _random.nextDouble() * 2 * pi,
          rotation: _random.nextDouble() * 2 * pi,
          color: (i % 2 == 0 ? const Color(0xFFFFD700) : const Color(0xFFFFA500))
              .withValues(alpha: 0.3 + _random.nextDouble() * 0.4),
        ));
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IgnorePointer(
          child: CustomPaint(
            painter: _FreeSpinPainter(_particles),
            child: const SizedBox.expand(),
          ),
        ),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: -150.0),
                  duration: const Duration(milliseconds: 2500),
                  builder: (context, yOffset, child) {
                    return Transform.translate(
                      offset: Offset(0, yOffset),
                      child: Opacity(
                        opacity: (1.0 + yOffset / 150.0).clamp(0.0, 1.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0984E3),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0984E3).withValues(alpha: 0.5),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Text(
                            '+1 Free Spin! 🔄',
                            style: AppTextStyles.titleLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FreeSpinParticle {
  double x;
  double y;
  final double radius;
  final double speed;
  final double driftOffset;
  double rotation;
  final Color color;

  _FreeSpinParticle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.driftOffset,
    required this.rotation,
    required this.color,
  });
}

class _FreeSpinPainter extends CustomPainter {
  final List<_FreeSpinParticle> particles;
  _FreeSpinPainter(this.particles);

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    final double innerRadius = radius * 0.4;
    const double angle = pi / 5;
    for (int i = 0; i < 10; i++) {
      final double r = (i % 2 == 0) ? radius : innerRadius;
      final double currAngle = -pi / 2 + i * angle;
      final double x = center.dx + r * cos(currAngle);
      final double y = center.dy + r * sin(currAngle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var p in particles) {
      paint.color = p.color;
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);
      _drawStar(canvas, Offset.zero, p.radius, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
