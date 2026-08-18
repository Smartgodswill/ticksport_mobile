import 'package:flutter/material.dart';
import '../../../../core/theme/theme_barrel.dart';
import '../../../../core/widgets/background_video_player.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _bounceController;

  // Scale: grows from a tiny dot outward to full size
  late Animation<double> _scaleAnim;

  // Opacity: fades in alongside the scale
  late Animation<double> _opacityAnim;

  // Subtle glow pulse after landing
  late Animation<double> _glowAnim;

  // Continuous bouncing animation
  late Animation<double> _bounceAnim;

  // Rolling throw animations
  late Animation<double> _slideXAnim;
  late Animation<double> _rollAnim;
  late Animation<double> _entryYAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    // Scale goes from 0.3 → 1.0 with easeOutBack for a satisfying "pop"
    _scaleAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );

    // Fade in quickly at the start
    _opacityAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.25, curve: Curves.easeIn),
      ),
    );

    // After landing, pulse the glow slightly
    _glowAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.06), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.06, end: 1.0), weight: 1),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.75, 1.0, curve: Curves.easeInOut),
      ),
    );

    // X translation ratio (1.0 = left edge, 0.0 = center)
    _slideXAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    // Roll rotation: rotates -4 full circles counter-clockwise to 0.0
    _rollAnim = Tween<double>(begin: -4 * 3.14159265, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    // Y throw arc and landing impact bounce sequence
    _entryYAnim = TweenSequence<double>([
      // 1. Initial throw fall from -150.0 to 0.0
      TweenSequenceItem(
        tween: Tween<double>(begin: -150.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInQuad)),
        weight: 60,
      ),
      // 2. First bounce up to -40.0
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: -40.0)
            .chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 15,
      ),
      // 3. Fall back down to 0.0
      TweenSequenceItem(
        tween: Tween<double>(begin: -40.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInQuad)),
        weight: 15,
      ),
      // 4. Settle at center
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 0.0),
        weight: 10,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.90, curve: Curves.linear),
      ),
    );

    // Idle bounce (0.0 to -45.0)
    _bounceAnim = Tween<double>(begin: 0.0, end: -45.0).animate(
      CurvedAnimation(
        parent: _bounceController,
        curve: Curves.easeOut,
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _bounceController.repeat(reverse: true);
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final startX = -screenWidth / 2 - 50; // Off-screen left

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: BackgroundVideoPlayer(
        child: Stack(
          children: [
            Center(
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.brandBlue.withValues(alpha: 0.15),
                      AppColors.brandBlue.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([_controller, _bounceController]),
                    builder: (context, child) {
                      final xTranslation = _slideXAnim.value * startX;
                      final yTranslation = _entryYAnim.value + _bounceAnim.value;

                      return Opacity(
                        opacity: _opacityAnim.value,
                        child: Transform.translate(
                          offset: Offset(xTranslation, yTranslation),
                          child: Transform.rotate(
                            angle: _rollAnim.value,
                            child: Transform.scale(
                              scale: _scaleAnim.value * _glowAnim.value,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.brandBlue.withValues(
                                        alpha: 0.28 * _opacityAnim.value,
                                      ),
                                      blurRadius: 32,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/png/applogo.png',
                        width: 72,
                        height: 72,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 600),
                    opacity: _controller.isCompleted ? 1.0 : 0.0,
                    child: Column(
                      children: [
                        Text(
                          'PREDICT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'AI SPORTS PREDICTIONS',
                          style: TextStyle(
                            color: AppColors.darkTextSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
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
    );
  }
}
