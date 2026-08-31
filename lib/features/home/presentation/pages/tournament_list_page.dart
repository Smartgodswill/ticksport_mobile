import 'dart:async';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/env/app_env.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../matches/domain/entities/tournament_entity.dart';
import '../../../matches/presentation/providers/tournament_provider.dart';
import 'tournament_detail_page.dart';

class TournamentListPage extends ConsumerWidget {
  const TournamentListPage({super.key});

  /// Resolve localhost URLs to the correct API host for device access
  static String _resolveUrl(String url) {
    if (url.contains('localhost') || url.contains('127.0.0.1')) {
      try {
        final baseUri = Uri.parse(AppEnv.apiBaseUrl);
        final imageUri = Uri.parse(url);
        return imageUri
            .replace(host: baseUri.host, port: baseUri.port)
            .toString();
      } catch (_) {
        return url;
      }
    }
    return url;
  }

  /// Parse hex string like '#3D195B' or '0xFF3D195B' into a Color
  static Color _parseColor(String hex) {
    try {
      final cleaned = hex.replaceAll('#', '').replaceAll('0x', '').replaceAll('0X', '');
      final padded = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
      return Color(int.parse(padded, radix: 16));
    } catch (_) {
      return const Color(0xFF3D195B);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentsAsync = ref.watch(tournamentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournaments'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(tournamentProvider.notifier).refresh(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF09090B), Color(0xFF141417)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: tournamentsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandBlue),
              strokeWidth: 2.5,
            ),
          ),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.sports_soccer_rounded,
                    color: Colors.white24,
                    size: 64,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Could not load tournaments',
                    style: AppTextStyles.titleLarge.copyWith(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    err.toString(),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white38,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 28),
                  OutlinedButton.icon(
                    onPressed: () =>
                        ref.read(tournamentProvider.notifier).refresh(),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Retry'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brandBlue,
                      side: const BorderSide(color: AppColors.brandBlue),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          data: (tournaments) {
            if (tournaments.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.emoji_events_outlined,
                        color: Colors.white24,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No tournaments yet',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return RefreshIndicator(
              color: AppColors.brandBlue,
              backgroundColor: const Color(0xFF1F1F23),
              onRefresh: () =>
                  ref.read(tournamentProvider.notifier).silentRefresh(),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                itemCount: tournaments.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return _TournamentCard(
                    index: index,
                    tournament: tournaments[index],
                    resolveUrl: _resolveUrl,
                    parseColor: _parseColor,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TournamentCard extends StatefulWidget {
  final int index;
  final TournamentEntity tournament;
  final String Function(String) resolveUrl;
  final Color Function(String) parseColor;

  const _TournamentCard({
    required this.index,
    required this.tournament,
    required this.resolveUrl,
    required this.parseColor,
  });

  @override
  State<_TournamentCard> createState() => _TournamentCardState();
}

class _TournamentCardState extends State<_TournamentCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;
  late final Animation<double> _shimmerAnimation;
  Timer? _shimmerTimer;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _shimmerAnimation = CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOutCubic,
    );

    // Initial stagger sweep after load
    Future.delayed(
      Duration(milliseconds: 450 + (widget.index * 180)),
      () {
        if (mounted) {
          _shimmerController.forward(from: 0.0);
        }
      },
    );

    // Periodic crystal shimmer sweep every 2 minutes
    _shimmerTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (mounted) {
        Future.delayed(
          Duration(milliseconds: widget.index * 200),
          () {
            if (mounted) {
              _shimmerController.forward(from: 0.0);
            }
          },
        );
      }
    });
  }

  @override
  void dispose() {
    _shimmerTimer?.cancel();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glowColor = widget.parseColor(widget.tournament.color);

    return AnimatedBuilder(
      animation: _shimmerAnimation,
      builder: (context, child) {
        final animVal = _shimmerAnimation.value;
        final isShimmering = animVal > 0.0 && animVal < 1.0;
        final pulse = isShimmering ? sin(animVal * pi) : 0.0;

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    TournamentDetailPage(tournament: widget.tournament),
              ),
            );
          },
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isShimmering
                    ? Color.lerp(
                        glowColor.withValues(alpha: 0.4),
                        Colors.white,
                        pulse * 0.5,
                      )!
                    : glowColor.withValues(alpha: 0.4),
                width: 1.5 + (pulse * 0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: isShimmering
                      ? Color.lerp(
                          glowColor.withValues(alpha: 0.18),
                          Colors.white.withValues(alpha: 0.4),
                          pulse * 0.4,
                        )!
                      : glowColor.withValues(alpha: 0.18),
                  blurRadius: 20 + (pulse * 10),
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Banner image
                  CachedNetworkImage(
                    imageUrl: widget.resolveUrl(widget.tournament.imageUrl),
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: glowColor.withValues(alpha: 0.15),
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white24),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.black26,
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: Colors.white24,
                        size: 48,
                      ),
                    ),
                  ),

                  // 2. Dark gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.88),
                          Colors.black.withValues(alpha: 0.3),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),

                  // 3. Glow accent on the left edge
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            glowColor,
                            glowColor.withValues(alpha: 0.3),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),

                  // 4. Content
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Country badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: glowColor.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: glowColor.withValues(alpha: 0.55),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            widget.tournament.country.toUpperCase(),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.9,
                              fontSize: 10,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Name
                        Text(
                          widget.tournament.name,
                          style: AppTextStyles.titleLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 10),

                        // Tap hint
                        Row(
                          children: [
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: glowColor.withValues(alpha: 0.85),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'View standings & bracket',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: glowColor.withValues(alpha: 0.85),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 5. Chevron on right
                  Positioned(
                    right: 16,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white.withValues(alpha: 0.3),
                        size: 28,
                      ),
                    ),
                  ),

                  // 6. Crystal Animated Shimmer Beam (Flies across every 2 minutes)
                  if (isShimmering)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            // Slide from -1.3 to 2.3 across width
                            final slide = -1.3 + (animVal * 3.6);

                            return Stack(
                              children: [
                                // Ambient crystal wide shimmer
                                Positioned.fill(
                                  child: FractionalTranslation(
                                    translation: Offset(slide, 0),
                                    child: Transform.rotate(
                                      angle: 0.32,
                                      child: Container(
                                        width: 140,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              Colors.white.withValues(alpha: 0.02),
                                              glowColor.withValues(alpha: 0.18),
                                              Colors.white.withValues(alpha: 0.45),
                                              Colors.white.withValues(alpha: 0.8),
                                              Colors.white.withValues(alpha: 0.45),
                                              glowColor.withValues(alpha: 0.18),
                                              Colors.white.withValues(alpha: 0.02),
                                              Colors.transparent,
                                            ],
                                            stops: const [
                                              0.0,
                                              0.15,
                                              0.34,
                                              0.46,
                                              0.5,
                                              0.54,
                                              0.66,
                                              0.85,
                                              1.0,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                // Brilliant specular core crystal flare
                                Positioned.fill(
                                  child: FractionalTranslation(
                                    translation: Offset(slide, 0),
                                    child: Transform.rotate(
                                      angle: 0.32,
                                      child: Center(
                                        child: Container(
                                          width: 12,
                                          decoration: BoxDecoration(
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.white
                                                    .withValues(alpha: 0.9),
                                                blurRadius: 18,
                                                spreadRadius: 6,
                                              ),
                                              BoxShadow(
                                                color: glowColor
                                                    .withValues(alpha: 0.7),
                                                blurRadius: 28,
                                                spreadRadius: 10,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
