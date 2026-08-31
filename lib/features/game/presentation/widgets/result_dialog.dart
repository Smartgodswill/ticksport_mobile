import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/sound_settings_provider.dart';

class ResultDialog extends ConsumerStatefulWidget {
  final String segment;
  final int coinsWon;
  final String message;

  const ResultDialog({
    super.key,
    required this.segment,
    required this.coinsWon,
    required this.message,
  });

  @override
  ConsumerState<ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends ConsumerState<ResultDialog> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );

    _animController.forward();

    final isWin = widget.coinsWon > 0 || widget.segment.contains('coins');
    if (isWin) {
      _playWinnerSound();
    } else {
      _playMatchOverSound();
    }
  }

  void _playWinnerSound() async {
    final soundEnabled = ref.read(soundSettingsProvider);
    if (!soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource('audio/trivia_winner.wav'));
    } catch (_) {}
  }

  void _playMatchOverSound() async {
    final soundEnabled = ref.read(soundSettingsProvider);
    if (!soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource('audio/match_over.wav'));
    } catch (_) {}
  }

  @override
  void dispose() {
    _animController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF141417) : AppColors.lightSurface;

    Color themeColor;
    IconData icon;
    String title;
    final isWin = widget.coinsWon > 0 || widget.segment.contains('coins');

    if (widget.segment.contains("100coins") || widget.segment == r"$1+100coins") {
      themeColor = const Color(0xFFF59E0B);
      icon = Icons.workspace_premium_rounded;
      title = 'VIP LUCKY DROP!';
    } else if (isWin) {
      themeColor = const Color(0xFF00D264);
      icon = Icons.emoji_events_rounded;
      title = 'JACKPOT WINNER!';
    } else if (widget.segment == 'free_spin') {
      themeColor = AppColors.info;
      icon = Icons.autorenew_rounded;
      title = 'FREE SPIN!';
    } else if (widget.segment == 'lost_all') {
      themeColor = AppColors.error;
      icon = Icons.cancel_outlined;
      title = 'GAME OVER';
    } else {
      themeColor = Colors.white70;
      icon = Icons.sentiment_neutral;
      title = 'MATCH OVER';
    }

    // Clean any emoji from message
    final cleanMessage = widget.message.replaceAll(RegExp(r'[\u{1F300}-\u{1F9FF}]|[\u{2600}-\u{26FF}]', unicode: true), '').trim();

    return Stack(
      alignment: Alignment.center,
      children: [
        // ── Animated celebration bursting bubbles ──
        if (isWin)
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: List.generate(16, (i) {
                  final angle = (i * 2 * math.pi) / 16;
                  final distance = 140.0 * _animController.value;
                  final dx = math.cos(angle) * distance;
                  final dy = math.sin(angle) * distance;
                  final opacity = (1.0 - _animController.value).clamp(0.0, 1.0);
                  final bubbleColors = [
                    const Color(0xFF00D264),
                    const Color(0xFFFFB800),
                    const Color(0xFF38BDF8),
                    const Color(0xFFFF6B00),
                  ];
                  final color = bubbleColors[i % bubbleColors.length];

                  return Transform.translate(
                    offset: Offset(dx, dy),
                    child: Opacity(
                      opacity: opacity,
                      child: Container(
                        width: 14.0 + (i % 3) * 6,
                        height: 14.0 + (i % 3) * 6,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),

        // ── Main Dialog with Scale Transition ──
        ScaleTransition(
          scale: _scaleAnimation,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
              side: BorderSide(
                color: isWin ? const Color(0xFF00D264).withValues(alpha: 0.4) : const Color(0xFF2E2E32),
                width: 1.5,
              ),
            ),
            backgroundColor: cardBg,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top icon with glowing ring
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: themeColor.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: themeColor.withValues(alpha: 0.2),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: themeColor,
                      size: 44,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Title
                  Text(
                    title,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Message / Details
                  Text(
                    cleanMessage,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white70,
                      height: 1.35,
                    ),
                  ),

                  if (widget.coinsWon > 0) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00D264).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF00D264).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/images/svg/coinicon.svg',
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+${widget.coinsWon} Coins Credited!',
                            style: const TextStyle(
                              color: Color(0xFF00D264),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 26),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        isWin ? 'Awesome' : 'Continue',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
