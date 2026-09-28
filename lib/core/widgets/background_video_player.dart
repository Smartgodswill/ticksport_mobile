import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_colors.dart';

class BackgroundVideoPlayer extends StatefulWidget {
  final String assetPath;
  final Widget child;
  final double spotlightHeight;

  const BackgroundVideoPlayer({
    super.key,
    this.assetPath = 'assets/videos/background_football.mp4',
    required this.child,
    this.spotlightHeight = 0.48,
  });

  @override
  State<BackgroundVideoPlayer> createState() => _BackgroundVideoPlayerState();
}

class _BackgroundVideoPlayerState extends State<BackgroundVideoPlayer> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      final controller = VideoPlayerController.asset(widget.assetPath);
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0.0);
      if (mounted) {
        setState(() {
          _controller = controller;
          _initialized = true;
        });
        await controller.play();
      }
    } catch (_) {
      // Fallback handled gracefully
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final controller = _controller;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Silent Football Background Video Player or fallback image
        if (_initialized && controller != null && controller.value.isInitialized)
          Positioned.fill(
            child: FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: controller.value.size.width > 0 ? controller.value.size.width : screenSize.width,
                height: controller.value.size.height > 0 ? controller.value.size.height : screenSize.height,
                child: VideoPlayer(controller),
              ),
            ),
          )
        else
          Positioned.fill(
            child: Image.asset(
              'assets/images/png/introimage.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.darkBg,
              ),
            ),
          ),

        // 2. Full-screen dark gray backdrop overlay (app gray #09090B)
        Positioned.fill(
          child: Container(
            color: AppColors.darkBg.withValues(alpha: 0.82),
          ),
        ),

        // 3. Brightened spotlight area specifically on the hero container height & width
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: screenSize.height * widget.spotlightHeight,
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [
                  Colors.transparent,
                  AppColors.darkBg.withValues(alpha: 0.55),
                  AppColors.darkBg,
                ],
                stops: const [0.0, 0.65, 1.0],
              ),
            ),
          ),
        ),

        // 4. Foreground Child Content
        widget.child,
      ],
    );
  }
}
