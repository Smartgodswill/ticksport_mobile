import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/fan_club_model.dart';

/// Authentic FUT / Ultimate Team inspired Football Collectible Card
/// Tailored with a modern luxury dark titanium & champagne gold palette.
class PlayerUltimateCard extends StatefulWidget {
  final CycleNomineeModel nominee;
  final String? clubLogo;
  final String? clubName;
  final double width;
  final bool animate;
  final bool isVotedCelebration;

  const PlayerUltimateCard({
    super.key,
    required this.nominee,
    this.clubLogo,
    this.clubName,
    this.width = 240,
    this.animate = true,
    this.isVotedCelebration = false,
  });

  @override
  State<PlayerUltimateCard> createState() => _PlayerUltimateCardState();
}

class _PlayerUltimateCardState extends State<PlayerUltimateCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _scaleAnim = Tween<double>(begin: widget.animate ? 0.82 : 1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _fadeAnim = Tween<double>(begin: widget.animate ? 0.0 : 1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );

    _shimmerAnim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.4, 1.0, curve: Curves.easeInOut)),
    );

    if (widget.animate) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant PlayerUltimateCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nominee.id != widget.nominee.id && widget.animate) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _calculateFutRating() {
    final r = widget.nominee.coreStats.rating;
    final g = widget.nominee.coreStats.goals;
    final a = widget.nominee.coreStats.assists;
    // Map rating 7.0 - 9.0 to 78 - 94 FIFA scale
    final base = (r * 10).round();
    final boost = (g * 2) + a;
    return (base + boost).clamp(76, 95);
  }

  String _getSurname(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.length > 1) {
      return parts.last.toUpperCase();
    }
    return fullName.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final nom = widget.nominee;
    final core = nom.coreStats;
    final adv = nom.advancedStats;
    final futRating = _calculateFutRating();
    final surname = _getSurname(nom.playerName);
    final isGk = nom.position.toUpperCase().contains('GK');

    // Stats calculations
    final s1Val = isGk ? (core.rating * 10.2).round().clamp(75, 92) : (75 + (core.goals * 4)).clamp(72, 94);
    final s1Label = isGk ? 'DIV' : 'PAC';

    final s2Val = isGk ? (76 + (core.rating * 1.5)).round().clamp(72, 90) : (70 + (core.goals * 6)).clamp(65, 95);
    final s2Label = isGk ? 'HAN' : 'SHO';

    final s3Val = isGk ? 74 : (72 + (core.assists * 5)).clamp(68, 92);
    final s3Label = isGk ? 'KIC' : 'PAS';

    final s4Val = isGk ? (core.rating * 10.5).round().clamp(78, 95) : (74 + (adv?.duelsWon ?? 4) * 2).clamp(70, 93);
    final s4Label = isGk ? 'REF' : 'DRI';

    final s5Val = isGk ? 45 : (adv?.cleanSheet == true ? 88 : 78);
    final s5Label = isGk ? 'SPD' : 'DEF';

    final s6Val = isGk ? 78 : (core.minutes > 80 ? 86 : 80);
    final s6Label = isGk ? 'POS' : 'PHY';

    final cardWidth = widget.width;
    final cardHeight = cardWidth * 1.52;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: Opacity(
            opacity: _fadeAnim.value,
            child: SizedBox(
              width: cardWidth,
              height: cardHeight,
              child: Stack(
                children: [
                  // Outer Card Background & Silhouette
                  CustomPaint(
                    size: Size(cardWidth, cardHeight),
                    painter: _FutCardPainter(
                      isCelebration: widget.isVotedCelebration,
                      shimmerProgress: _shimmerAnim.value,
                    ),
                  ),

                  // Card Content
                  ClipPath(
                    clipper: _FutCardClipper(),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        cardWidth * 0.08,
                        cardHeight * 0.07,
                        cardWidth * 0.08,
                        cardHeight * 0.06,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // ── Top Row: Rating/Pos + Club Crest ──────────────
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Rating & Position Block
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$futRating',
                                    style: TextStyle(
                                      color: const Color(0xFFF4F4F5),
                                      fontSize: cardWidth * 0.16,
                                      fontWeight: FontWeight.w900,
                                      height: 0.9,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    nom.position.toUpperCase(),
                                    style: TextStyle(
                                      color: const Color(0xFFD4D4D8),
                                      fontSize: cardWidth * 0.065,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Subtle flag badge
                                  Container(
                                    width: cardWidth * 0.09,
                                    height: cardWidth * 0.055,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(2),
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFF3F3F46), Color(0xFF27272A)],
                                      ),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.shield, size: 9, color: Color(0xFFD4D4D8)),
                                    ),
                                  ),
                                ],
                              ),

                              // Club Crest Logo
                              if (widget.clubLogo != null && widget.clubLogo!.isNotEmpty)
                                Container(
                                  width: cardWidth * 0.15,
                                  height: cardWidth * 0.15,
                                  decoration: const BoxDecoration(shape: BoxShape.circle),
                                  child: CachedNetworkImage(
                                    imageUrl: widget.clubLogo!,
                                    fit: BoxFit.contain,
                                    errorWidget: (_, _, _) => const Icon(
                                      Icons.sports_soccer,
                                      color: Color(0xFFD4D4D8),
                                      size: 18,
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          // ── Center Player Image ───────────────────────────
                          Expanded(
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                // Subtle glow circle behind headshot
                                Container(
                                  width: cardWidth * 0.55,
                                  height: cardWidth * 0.55,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: widget.isVotedCelebration
                                            ? const Color(0xFFE4E4E7).withValues(alpha: 0.2)
                                            : Colors.white.withValues(alpha: 0.08),
                                        blurRadius: 28,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                                if (nom.playerPhoto != null && nom.playerPhoto!.isNotEmpty)
                                  CachedNetworkImage(
                                    imageUrl: nom.playerPhoto!,
                                    fit: BoxFit.contain,
                                    alignment: Alignment.bottomCenter,
                                    placeholder: (_, _) => const Center(
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFFE4E4E7),
                                        ),
                                      ),
                                    ),
                                    errorWidget: (_, _, _) => const Icon(
                                      Icons.person,
                                      size: 70,
                                      color: Colors.white38,
                                    ),
                                  )
                                else
                                  const Icon(
                                    Icons.person,
                                    size: 70,
                                    color: Colors.white38,
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 6),

                          // ── Player Name Banner ────────────────────────────
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  surname,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: cardWidth * 0.082,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: cardWidth * 0.75,
                                  height: 1.2,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Color(0xFFE4E4E7),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          // ── 6-Stat Attribute Grid ─────────────────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Left Column (PAC, SHO, PAS)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildStatItem('$s1Val', s1Label, cardWidth),
                                  SizedBox(height: cardHeight * 0.008),
                                  _buildStatItem('$s2Val', s2Label, cardWidth),
                                  SizedBox(height: cardHeight * 0.008),
                                  _buildStatItem('$s3Val', s3Label, cardWidth),
                                ],
                              ),

                              // Vertical Fine Separator
                              Container(
                                width: 1,
                                height: cardHeight * 0.13,
                                color: const Color(0xFF3F3F46),
                              ),

                              // Right Column (DRI, DEF, PHY)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildStatItem('$s4Val', s4Label, cardWidth),
                                  SizedBox(height: cardHeight * 0.008),
                                  _buildStatItem('$s5Val', s5Label, cardWidth),
                                  SizedBox(height: cardHeight * 0.008),
                                  _buildStatItem('$s6Val', s6Label, cardWidth),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: cardHeight * 0.01),
                        ],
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

  Widget _buildStatItem(String val, String label, double cardWidth) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: cardWidth * 0.12,
          child: Text(
            val,
            style: TextStyle(
              color: const Color(0xFFF4F4F5),
              fontSize: cardWidth * 0.062,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 2),
        Text(
          label,
          style: TextStyle(
            color: const Color(0xFFA1A1AA),
            fontSize: cardWidth * 0.052,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

/// FUT Card Silhouette Clipper
class _FutCardClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    // Top arch crown
    path.moveTo(w * 0.12, 0);
    path.quadraticBezierTo(w * 0.5, h * 0.035, w * 0.88, 0);
    path.quadraticBezierTo(w, h * 0.015, w, h * 0.08);

    // Straight right side
    path.lineTo(w, h * 0.82);

    // Angled bottom shield point
    path.lineTo(w * 0.5, h);
    path.lineTo(0, h * 0.82);

    // Straight left side
    path.lineTo(0, h * 0.08);
    path.quadraticBezierTo(0, h * 0.015, w * 0.12, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Painter for Futuristic Titanium / Metallic Gold borders and texture
class _FutCardPainter extends CustomPainter {
  final bool isCelebration;
  final double shimmerProgress;

  _FutCardPainter({
    required this.isCelebration,
    required this.shimmerProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(w * 0.12, 0);
    path.quadraticBezierTo(w * 0.5, h * 0.035, w * 0.88, 0);
    path.quadraticBezierTo(w, h * 0.015, w, h * 0.08);
    path.lineTo(w, h * 0.82);
    path.lineTo(w * 0.5, h);
    path.lineTo(0, h * 0.82);
    path.lineTo(0, h * 0.08);
    path.quadraticBezierTo(0, h * 0.015, w * 0.12, 0);
    path.close();

    // 1. Base Dark Titanium Gradient Fill
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isCelebration
            ? const [Color(0xFF242218), Color(0xFF161510), Color(0xFF0F0E0B)]
            : const [Color(0xFF222228), Color(0xFF16161A), Color(0xFF0F0F12)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(path, bgPaint);

    // 2. Subtle Angled Geometric Sheen Lines
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1.5;

    for (double i = -w; i < w * 2; i += 24) {
      canvas.drawLine(Offset(i, 0), Offset(i + h * 0.5, h), linePaint);
    }

    // 3. Metallic Outer Border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isCelebration ? 2.5 : 1.8
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isCelebration
            ? const [
                Color(0xFFFFDF00),
                Color(0xFFE4E4E7),
                Color(0xFFD4AF37),
                Color(0xFF52525B),
                Color(0xFFFFDF00),
              ]
            : const [
                Color(0xFFF4F4F5),
                Color(0xFFA1A1AA),
                Color(0xFF3F3F46),
                Color(0xFFE4E4E7),
                Color(0xFF71717A),
              ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(path, borderPaint);

    // 4. Subtle Shimmer Sweep Flash on Reveal
    if (shimmerProgress >= 0.0 && shimmerProgress <= 1.0) {
      final shimmerPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..shader = LinearGradient(
          begin: Alignment(-1.5 + shimmerProgress * 3, -1.0),
          end: Alignment(-0.5 + shimmerProgress * 3, 1.0),
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.6),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h));

      canvas.drawPath(path, shimmerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FutCardPainter oldDelegate) =>
      oldDelegate.shimmerProgress != shimmerProgress ||
      oldDelegate.isCelebration != isCelebration;
}
