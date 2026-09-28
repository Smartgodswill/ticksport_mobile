import 'dart:io';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/weekly_reward_provider.dart';
import '../../data/models/weekly_reward_model.dart';
import '../../../../core/widgets/app_toast.dart';

class WeeklyProDropDialog extends ConsumerStatefulWidget {
  final WeeklyRewardDropModel drop;

  const WeeklyProDropDialog({
    super.key,
    required this.drop,
  });

  static Future<void> show(BuildContext context, WeeklyRewardDropModel drop) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.82),
      builder: (ctx) => WeeklyProDropDialog(drop: drop),
    );
  }

  @override
  ConsumerState<WeeklyProDropDialog> createState() => _WeeklyProDropDialogState();
}

class _WeeklyProDropDialogState extends ConsumerState<WeeklyProDropDialog>
    with SingleTickerProviderStateMixin {
  final GlobalKey _cardRepaintKey = GlobalKey();
  late AnimationController _controller;
  late Animation<double> _shimmerAnim;
  late List<_BirthdayParticle> _confettiParticles;
  bool _isClaimed = false;
  bool _isClaiming = false;
  bool _hasPlayedSettleHaptic = false;
  bool _isExporting = false;

  Future<Uint8List?> _captureCardPng() async {
    try {
      final boundary = _cardRepaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error capturing card png: $e');
      return null;
    }
  }

  Future<void> _shareCard() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      HapticFeedback.lightImpact();
      final bytes = await _captureCardPng();
      if (bytes == null) {
        if (mounted) AppToast.show(context, message: 'Failed to capture card', type: ToastType.error);
        return;
      }
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/ticksport_fut_card_${widget.drop.id}.png');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Check out my Weekly Pro FUT Card on Predict! Rating: ${widget.drop.card.ovrRating} OVR ★',
      );
    } catch (e) {
      if (mounted) AppToast.show(context, message: 'Share failed: $e', type: ToastType.error);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _saveImage() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      HapticFeedback.mediumImpact();
      final bytes = await _captureCardPng();
      if (bytes == null) {
        if (mounted) AppToast.show(context, message: 'Failed to capture card', type: ToastType.error);
        return;
      }
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/ticksport_fut_card_${widget.drop.id}.png');
      await file.writeAsBytes(bytes);
      if (mounted) {
        AppToast.show(context, message: 'FUT card image saved!', type: ToastType.success);
      }
      await Share.shareXFiles([XFile(file.path)], text: 'My Predict Weekly Pro FUT Card');
    } catch (e) {
      if (mounted) AppToast.show(context, message: 'Save image failed: $e', type: ToastType.error);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _savePdf() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      HapticFeedback.mediumImpact();
      final bytes = await _captureCardPng();
      if (bytes == null) {
        if (mounted) AppToast.show(context, message: 'Failed to capture card for PDF', type: ToastType.error);
        return;
      }
      final pdf = pw.Document();
      final image = pw.MemoryImage(bytes);
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context pdfCtx) {
            return pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text('PREDICT PRO FUT CARD', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 8),
                  pw.Text('Week ${widget.drop.weekNumber} · ${widget.drop.year} · ${widget.drop.chestTier} Tier · ${widget.drop.card.ovrRating} OVR', style: const pw.TextStyle(fontSize: 13)),
                  pw.SizedBox(height: 24),
                  pw.Image(image, width: 280, height: 400),
                  pw.SizedBox(height: 20),
                  if (widget.drop.claimedAt != null)
                    pw.Text('Awarded: ${DateFormat("EEEE, MMM d, yyyy · h:mm a").format(widget.drop.claimedAt!.toLocal())}', style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
            );
          },
        ),
      );
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/ticksport_fut_card_${widget.drop.id}.pdf');
      await file.writeAsBytes(await pdf.save());
      if (mounted) {
        AppToast.show(context, message: 'FUT card PDF saved!', type: ToastType.success);
      }
      await Share.shareXFiles([XFile(file.path)], text: 'My Predict Weekly Pro FUT Card PDF');
    } catch (e) {
      if (mounted) AppToast.show(context, message: 'PDF export failed: $e', type: ToastType.error);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _isClaimed = widget.drop.status == 'CLAIMED';

    // ── Generate 85 Celebration Confetti, Star & Ribbon Particles ──
    final random = math.Random(55);
    const colors = [
      Color(0xFFFFD700), // Gold
      Color(0xFFFF1744), // Party Red
      Color(0xFF00E5FF), // Electric Cyan
      Color(0xFF00E676), // Emerald Green
      Color(0xFFFF4081), // Pink Pop
      Color(0xFFFF9100), // Vivid Orange
      Color(0xFF7C4DFF), // Purple
      Color(0xFFFFFF00), // Sunshine Yellow
      Colors.white,
    ];

    _confettiParticles = List.generate(85, (i) {
      final angle = random.nextDouble() * 2 * math.pi;
      final speed = 0.35 + random.nextDouble() * 0.95;
      return _BirthdayParticle(
        dx: math.cos(angle) * speed,
        dy: math.sin(angle) * speed - 0.25, // Upward bias for celebration blast
        size: 7.0 + random.nextDouble() * 7.5,
        color: colors[random.nextInt(colors.length)],
        rotationSpeed: (random.nextDouble() - 0.5) * 6.5,
        shapeType: random.nextInt(4), // 0=confetti rectangle, 1=star, 2=dot, 3=ribbon
      );
    });

    // ── 2200ms Multi-phase Animation: Spin & Swoop -> Settle -> Full-screen Birthday Pop ──
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _shimmerAnim = Tween<double>(begin: -1.2, end: 2.2).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.48, 1.0, curve: Curves.easeInOut)),
    );

    // Haptic pop trigger on settle
    _controller.addListener(() {
      if (_controller.value >= 0.52 && !_hasPlayedSettleHaptic) {
        _hasPlayedSettleHaptic = true;
        HapticFeedback.heavyImpact();
        Future.delayed(const Duration(milliseconds: 140), () {
          HapticFeedback.mediumImpact();
        });
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleClaim() async {
    if (_isClaiming || _isClaimed) return;
    setState(() => _isClaiming = true);

    try {
      final res = await ref.read(weeklyRewardActionProvider.notifier).claimReward(widget.drop.id);
      if (mounted) {
        setState(() {
          _isClaimed = true;
          _isClaiming = false;
        });

        if (res.coinsAwarded > 0) {
          AppToast.show(
            context,
            message: '🎉 Claimed ${res.coinsAwarded} Free Coins & Weekly FUT Card!',
            type: ToastType.success,
          );
        } else {
          AppToast.show(
            context,
            message: '🎴 Weekly Pro FUT Card Revealed!',
            type: ToastType.success,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isClaiming = false);
        AppToast.showError(context, 'Failed to claim reward: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.drop.card;
    final isGold = widget.drop.isGoldTier;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // ── 1. Full-Screen Birthday Celebration Confetti & Sparkles Overlay ──
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final celebProgress = ((_controller.value - 0.48) / 0.52).clamp(0.0, 1.0);
                return CustomPaint(
                  size: Size.infinite,
                  painter: _FullScreenBirthdayPartyPainter(
                    progress: Curves.easeOutQuad.transform(celebProgress),
                    particles: _confettiParticles,
                  ),
                );
              },
            ),
          ),
        ),

        // ── 2. Centered Card Modal with 3D Top-Right Transform Spin & Settle ──
        Center(
          child: Material(
            color: Colors.transparent,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Top Festive Birthday Pop-Up Banner ──
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final celebProgress = ((_controller.value - 0.50) / 0.50).clamp(0.0, 1.0);
                      if (celebProgress <= 0.0) return const SizedBox.shrink();

                      return Transform.scale(
                        scale: Curves.elasticOut.transform(celebProgress),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7.5),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFD700), Color(0xFFFF9100), Color(0xFFFF3D00)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF9100).withValues(alpha: 0.6),
                                blurRadius: 20,
                                spreadRadius: 2,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Text('🎉', style: TextStyle(fontSize: 18)),
                              SizedBox(width: 8),
                              Text(
                                'WEEKLY PRO DROP UNLOCKED!',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12.5,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text('🎈', style: TextStyle(fontSize: 18)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // ── Dialog Card Container ──
                  Container(
                    width: 330,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D0D11).withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: (isGold ? const Color(0xFFF59E0B) : const Color(0xFFE4E4E7)).withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isGold ? const Color(0xFFD4AF37) : const Color(0xFFE4E4E7)).withValues(alpha: 0.22),
                          blurRadius: 36,
                          spreadRadius: 2,
                        ),
                        const BoxShadow(
                          color: Colors.black87,
                          blurRadius: 30,
                          offset: Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Top Bar: Tier Badge + Week/Year + Close Button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: isGold
                                    ? const Color(0xFFF59E0B).withValues(alpha: 0.2)
                                    : Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isGold
                                      ? const Color(0xFFF59E0B).withValues(alpha: 0.6)
                                      : Colors.white.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                widget.drop.chestTier,
                                style: TextStyle(
                                  color: isGold ? const Color(0xFFFACC15) : const Color(0xFFE4E4E7),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10.5,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            Text(
                              'WEEK ${widget.drop.weekNumber} · ${widget.drop.year}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.12),
                                ),
                                child: const Icon(Icons.close, size: 16, color: Colors.white70),
                              ),
                            ),
                          ],
                        ),

                        if (_isClaimed || widget.drop.claimedAt != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.verified, size: 13, color: Color(0xFF10B981)),
                                const SizedBox(width: 5),
                                Text(
                                  'Won on ${DateFormat("MMM d, yyyy · h:mm a").format((widget.drop.claimedAt ?? DateTime.now()).toLocal())}',
                                  style: const TextStyle(
                                    color: Color(0xFF10B981),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),

                        // ── Card with Expanding Shockwave Aura & 3D Top-Right Spin ──
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // Golden Shockwave Aura Expanding on Settle
                            AnimatedBuilder(
                              animation: _controller,
                              builder: (context, _) {
                                final shockProgress = ((_controller.value - 0.48) / 0.52).clamp(0.0, 1.0);
                                if (shockProgress <= 0.0) return const SizedBox.shrink();

                                final scale = 0.8 + 0.45 * Curves.easeOut.transform(shockProgress);
                                final opacity = (1.0 - shockProgress).clamp(0.0, 0.7);

                                return Transform.scale(
                                  scale: scale,
                                  child: Container(
                                    width: 285,
                                    height: 405,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(40),
                                      gradient: RadialGradient(
                                        colors: [
                                          (isGold ? const Color(0xFFFFD700) : Colors.white).withValues(alpha: opacity),
                                          Colors.transparent,
                                        ],
                                        radius: 0.85,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            // 3D Top-Right Transform Card Spin
                            AnimatedBuilder(
                              animation: _controller,
                              builder: (context, _) {
                                // Spin & Swoop Phase (0.0 to 0.52)
                                final spinPhase = (_controller.value / 0.52).clamp(0.0, 1.0);
                                final spinDecel = Curves.easeOutCubic.transform(spinPhase);

                                // Spin from 3 full 360-deg rotations (6 * pi) down to 0
                                final spinAngle = (1.0 - spinDecel) * (6 * math.pi);
                                final tiltAngle = (1.0 - spinDecel) * 0.32 * math.sin(spinDecel * math.pi * 3);
                                final cardScale = (0.28 + 0.72 * Curves.easeOutBack.transform(spinPhase)).clamp(0.0, 1.0);

                                // Check if currently showing back of card
                                final normalized = (spinAngle % (2 * math.pi)).abs();
                                final isBack = normalized > (math.pi / 2) && normalized < (3 * math.pi / 2);

                                return Transform(
                                  alignment: Alignment.topRight,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, 0.0018) // 3D perspective depth!
                                    ..rotateY(spinAngle)
                                    ..rotateZ(tiltAngle)
                                    ..scaleByDouble(cardScale, cardScale, 1.0, 1.0),
                                  child: isBack
                                      ? _buildCardBack(isGold, widget.drop.chestTier)
                                      : _buildCardFront(context, card, isGold),
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // ── Bonus Reward & Action Button (Settle In Animation) ──
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            final settleProgress = ((_controller.value - 0.50) / 0.50).clamp(0.0, 1.0);
                            final slideY = (1.0 - Curves.easeOutBack.transform(settleProgress)) * 20.0;
                            return Opacity(
                              opacity: Curves.easeIn.transform(settleProgress),
                              child: Transform.translate(
                                offset: Offset(0, slideY),
                                child: child,
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              // Bonus Reward Callout
                              if (isGold) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 8.5, horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00E676).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFF00E676).withValues(alpha: 0.5)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Text(
                                        '🪙  +200 FREE COINS BONUS',
                                        style: TextStyle(
                                          color: Color(0xFF00E676),
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ] else ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 8.5, horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      '🎴 WEEKLY PRO MYSTERY FUT CARD',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 12),

                              // Download & Share Actions Row (when claimed)
                              if (_isClaimed) ...[
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _isExporting ? null : _saveImage,
                                        icon: const Icon(Icons.image_outlined, size: 15),
                                        label: const Text('IMAGE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white30),
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _isExporting ? null : _savePdf,
                                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 15),
                                        label: const Text('PDF', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white30),
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _isExporting ? null : _shareCard,
                                        icon: const Icon(Icons.share_outlined, size: 15),
                                        label: const Text('SHARE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(0xFF00E676),
                                          side: const BorderSide(color: Color(0xFF00E676)),
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],

                              // Action / Claim Button
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton(
                                  onPressed: _isClaimed || _isClaiming
                                      ? (_isClaimed ? () => Navigator.of(context).pop() : null)
                                      : _handleClaim,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _isClaimed
                                        ? Colors.white.withValues(alpha: 0.15)
                                        : (isGold ? const Color(0xFF00E676) : const Color(0xFFF59E0B)),
                                    foregroundColor: _isClaimed ? Colors.white : Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: _isClaimed ? 0 : 8,
                                  ),
                                  child: _isClaiming
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                        )
                                      : Text(
                                          _isClaimed
                                              ? 'DONE'
                                              : (isGold ? 'CLAIM 200 COINS & CARD' : 'REVEAL MYSTERY CARD'),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13,
                                            letterSpacing: 0.8,
                                            color: _isClaimed ? Colors.white : Colors.black,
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
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _futStatRow(String val, String label, bool isGold) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 38,
          child: Text(
            val,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: isGold ? const Color(0xFF201602) : const Color(0xFF09090B),
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
              fontFamily: 'monospace',
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: isGold ? const Color(0xFF4C3707) : const Color(0xFF3F3F46),
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _avatarFallback(String name, bool isGold) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';
    return Container(
      color: isGold ? const Color(0xFFD4AC0D) : const Color(0xFF71717A),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 48,
        ),
      ),
    );
  }

  Widget _buildCardFront(BuildContext context, FUTCardModel card, bool isGold) {
    return RepaintBoundary(
      key: _cardRepaintKey,
      child: CustomPaint(
        painter: _FutShieldCardPainter(
        isGold: isGold,
        tier: widget.drop.chestTier,
        shimmerProgress: _shimmerAnim.value,
      ),
      child: ClipPath(
        clipper: _FutShieldCardClipper(),
        child: SizedBox(
          width: 275,
          height: 395,
          child: Stack(
            children: [
              // Background Crystal Facet Shader & Watermarks
              Positioned.fill(
                child: CustomPaint(
                  painter: _FutWatermarkPainter(isGold: isGold),
                ),
              ),

              // Card Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    const SizedBox(height: 28),

                    // Top Row: OVR Rating & Position on Left | Large Cutout Avatar Center-Right
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column: OVR, Position, VIP Flag, Predict Shield Crest
                        Padding(
                          padding: const EdgeInsets.only(left: 6, top: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                '${card.ovrRating}',
                                style: TextStyle(
                                  fontSize: 44,
                                  height: 0.88,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'monospace',
                                  color: isGold
                                      ? const Color(0xFF281E03)
                                      : const Color(0xFF18181B),
                                  letterSpacing: -1.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'PRO',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: isGold
                                      ? const Color(0xFF3B2A04)
                                      : const Color(0xFF27272A),
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 5),

                              // Gold VIP Flag Badge
                              Container(
                                width: 26,
                                height: 16,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2.5),
                                  gradient: LinearGradient(
                                    colors: isGold
                                        ? const [Color(0xFFF59E0B), Color(0xFFB45309)]
                                        : const [Color(0xFF71717A), Color(0xFF3F3F46)],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                  border: Border.all(
                                    color: isGold ? const Color(0xFFFDE68A) : Colors.white,
                                    width: 0.8,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 3,
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text(
                                    '★ VIP ★',
                                    style: TextStyle(
                                      fontSize: 6,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 5),

                              // Predict Crest Badge
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isGold
                                      ? const Color(0xFF281E03)
                                      : const Color(0xFF18181B),
                                  border: Border.all(
                                    color: isGold
                                        ? const Color(0xFFD4AF37)
                                        : const Color(0xFFA1A1AA),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text(
                                    '👑',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // Center-Right: Large Cutout Avatar
                        Padding(
                          padding: const EdgeInsets.only(right: 6, top: 2),
                          child: Container(
                            width: 135,
                            height: 135,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: card.avatarUrl != null && card.avatarUrl!.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: card.avatarUrl!,
                                      fit: BoxFit.cover,
                                      errorWidget: (_, _, _) => _avatarFallback(card.displayName, isGold),
                                    )
                                  : _avatarFallback(card.displayName, isGold),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Player Name Banner (Centered Bold Condensed Upper)
                    Text(
                      card.displayName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isGold
                            ? const Color(0xFF261A02)
                            : const Color(0xFF09090B),
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                      ),
                    ),

                    const SizedBox(height: 2),

                    // Sub-rank badge / title
                    Text(
                      card.rankTitle.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isGold
                            ? const Color(0xFF4E3706)
                            : const Color(0xFF3F3F46),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Horizontal Thin Gold Divider
                    Container(
                      width: 225,
                      height: 1.2,
                      color: (isGold ? const Color(0xFF4E3706) : const Color(0xFF52525B)).withValues(alpha: 0.45),
                    ),

                    const SizedBox(height: 8),

                    // 6 Face Stats in 2 Columns with Center Vertical Divider
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Left Column (ACC, WIN, STR)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _futStatRow('${card.stats.acc}', 'ACC', isGold),
                              const SizedBox(height: 5),
                              _futStatRow('${card.stats.win}', 'WIN', isGold),
                              const SizedBox(height: 5),
                              _futStatRow('${card.stats.str}', 'STR', isGold),
                            ],
                          ),

                          // Center Vertical Thin Gold Divider
                          Container(
                            width: 1.2,
                            height: 64,
                            color: (isGold ? const Color(0xFF4E3706) : const Color(0xFF52525B)).withValues(alpha: 0.45),
                          ),

                          // Right Column (FIQ, PTS, MVP)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _futStatRow('${card.stats.fiq}', 'FIQ', isGold),
                              const SizedBox(height: 5),
                              _futStatRow('${card.stats.pts}', 'PTS', isGold),
                              const SizedBox(height: 5),
                              _futStatRow('${card.stats.mvp}', 'MVP', isGold),
                            ],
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
      ),
      ),
    );
  }

  Widget _buildCardBack(bool isGold, String chestTier) {
    return CustomPaint(
      painter: _FutShieldCardPainter(
        isGold: isGold,
        tier: chestTier,
        shimmerProgress: 0.0,
      ),
      child: ClipPath(
        clipper: _FutShieldCardClipper(),
        child: Container(
          width: 275,
          height: 395,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isGold
                  ? const [
                      Color(0xFF281E03),
                      Color(0xFF140F01),
                      Color(0xFF241A02),
                    ]
                  : const [
                      Color(0xFF27272A),
                      Color(0xFF09090B),
                      Color(0xFF18181B),
                    ],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Radial Gold Glow
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      (isGold ? const Color(0xFFFFD700) : const Color(0xFFE4E4E7))
                          .withValues(alpha: 0.25),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),

              // Shield Watermark / Border Motif
              CustomPaint(
                size: const Size(220, 320),
                painter: _FutShieldBackPatternPainter(isGold: isGold),
              ),

              // Center Branding
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: isGold
                            ? const [Color(0xFFFFD700), Color(0xFFB45309)]
                            : const [Color(0xFFE4E4E7), Color(0xFF71717A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isGold ? const Color(0xFFFFD700) : Colors.white)
                              .withValues(alpha: 0.4),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('👑', style: TextStyle(fontSize: 34)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'PREDICT',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4.0,
                      color: isGold ? const Color(0xFFFFD700) : Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.8),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: (isGold ? const Color(0xFFFFD700) : Colors.white)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (isGold ? const Color(0xFFFFD700) : Colors.white)
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      'PRO WEEKLY DROP',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.8,
                        color: isGold ? const Color(0xFFFFE082) : const Color(0xFFE4E4E7),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Authentic FUT Shield Silhouette Clipper (Directly Matched from Van Dijk FUT Card)
class _FutShieldCardClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    // Top left shoulder and stepped notch
    path.moveTo(0, h * 0.12);
    path.lineTo(w * 0.05, h * 0.11);
    path.lineTo(w * 0.09, h * 0.08);

    // Arched crown rising to center peak
    path.quadraticBezierTo(w * 0.28, h * 0.015, w * 0.50, 0);

    // Arched crown descending to right stepped notch
    path.quadraticBezierTo(w * 0.72, h * 0.015, w * 0.91, h * 0.08);
    path.lineTo(w * 0.95, h * 0.11);
    path.lineTo(w, h * 0.12);

    // Straight right vertical edge down to shield taper
    path.lineTo(w, h * 0.80);

    // Curved bottom chevron shield point
    path.quadraticBezierTo(w * 0.76, h * 0.88, w * 0.50, h);
    path.quadraticBezierTo(w * 0.24, h * 0.88, 0, h * 0.80);

    // Close back to top left shoulder
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Painter for Crystal Metallic Gold & Silver Card Shader
class _FutShieldCardPainter extends CustomPainter {
  final bool isGold;
  final String tier;
  final double shimmerProgress;

  _FutShieldCardPainter({
    required this.isGold,
    required this.tier,
    required this.shimmerProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(0, h * 0.12);
    path.lineTo(w * 0.05, h * 0.11);
    path.lineTo(w * 0.09, h * 0.08);
    path.quadraticBezierTo(w * 0.28, h * 0.015, w * 0.50, 0);
    path.quadraticBezierTo(w * 0.72, h * 0.015, w * 0.91, h * 0.08);
    path.lineTo(w * 0.95, h * 0.11);
    path.lineTo(w, h * 0.12);
    path.lineTo(w, h * 0.80);
    path.quadraticBezierTo(w * 0.76, h * 0.88, w * 0.50, h);
    path.quadraticBezierTo(w * 0.24, h * 0.88, 0, h * 0.80);
    path.close();

    // 1. Base Multi-stop Champagne Metallic Gold Gradient Fill
    final bgColors = isGold
        ? const [
            Color(0xFFFFF7D6), // High-radiance champagne top
            Color(0xFFF9E497), // Warm golden sheen
            Color(0xFFF0CA75), // Mid-depth crystal gold
            Color(0xFFDEAA48), // Burnished warm gold
            Color(0xFFC7912E), // Deep shadow gold at base
          ]
        : const [
            Color(0xFFFFFFFF),
            Color(0xFFF4F4F5),
            Color(0xFFE4E4E7),
            Color(0xFFD4D4D8),
            Color(0xFFA1A1AA),
          ];

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: bgColors,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(path, bgPaint);

    // 2. High-precision Beveled Metallic Border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isGold
            ? const [
                Color(0xFFFFF9E6),
                Color(0xFFF3C769),
                Color(0xFF9E7719),
                Color(0xFFFFECB3),
                Color(0xFF7A5C14),
              ]
            : const [
                Color(0xFFFFFFFF),
                Color(0xFFD4D4D8),
                Color(0xFF71717A),
                Color(0xFFFFFFFF),
              ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(path, borderPaint);

    // 3. Dynamic Shimmer Glint Sweep
    if (shimmerProgress >= -0.5 && shimmerProgress <= 1.5) {
      final shimmerPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..shader = LinearGradient(
          begin: Alignment(-2.0 + shimmerProgress * 3, -1.0),
          end: Alignment(-0.5 + shimmerProgress * 3, 1.0),
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.85),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h));

      canvas.drawPath(path, shimmerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FutShieldCardPainter oldDelegate) =>
      oldDelegate.shimmerProgress != shimmerProgress ||
      oldDelegate.isGold != isGold;
}

/// Background Watermark Painter (Crystal Geometric Facets & 3D Gold Shards)
class _FutWatermarkPainter extends CustomPainter {
  final bool isGold;
  _FutWatermarkPainter({required this.isGold});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;

    final facetColor = isGold ? const Color(0xFFC7912E) : const Color(0xFF71717A);

    // A. Subtle diagonal crystal facet shard texture in upper half
    final facetPaint = Paint()
      ..color = facetColor.withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;

    // Angled geometric polygon crystal facets (matching FIFA 22 card texture)
    for (int col = 0; col < 6; col++) {
      final xOff = col * (w / 4.5);
      final p1 = Path()
        ..moveTo(xOff, 15)
        ..lineTo(xOff + 28, 45)
        ..lineTo(xOff + 14, 85)
        ..lineTo(xOff - 12, 55)
        ..close();
      canvas.drawPath(p1, facetPaint);

      final p2 = Path()
        ..moveTo(xOff + 14, 85)
        ..lineTo(xOff + 42, 115)
        ..lineTo(xOff + 28, 155)
        ..lineTo(xOff, 125)
        ..close();
      canvas.drawPath(p2, facetPaint);
    }

    // B. Iconic 3D Metallic Chevron Slash on right side (behind player)
    final slashPaint1 = Paint()
      ..color = (isGold ? const Color(0xFF9E7719) : const Color(0xFF52525B)).withValues(alpha: 0.22)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    final slashPaint2 = Paint()
      ..color = (isGold ? const Color(0xFFFFF5D1) : Colors.white).withValues(alpha: 0.45)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final slashPath = Path()
      ..moveTo(w * 0.95, 35)
      ..lineTo(w * 0.72, 85)
      ..lineTo(w * 0.88, 125)
      ..lineTo(w * 0.65, 175);

    canvas.drawPath(slashPath, slashPaint1);
    canvas.drawPath(slashPath, slashPaint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Birthday Celebration Particle Model
class _BirthdayParticle {
  final double dx;
  final double dy;
  final double size;
  final Color color;
  final double rotationSpeed;
  final int shapeType; // 0=confetti rectangle, 1=star, 2=dot, 3=ribbon

  const _BirthdayParticle({
    required this.dx,
    required this.dy,
    required this.size,
    required this.color,
    required this.rotationSpeed,
    required this.shapeType,
  });
}

/// Full-Screen Celebratory Birthday Party Pop CustomPainter
class _FullScreenBirthdayPartyPainter extends CustomPainter {
  final double progress;
  final List<_BirthdayParticle> particles;

  _FullScreenBirthdayPartyPainter({
    required this.progress,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0) return;

    final centerX = size.width / 2;
    final centerY = size.height * 0.45;

    // 1. Festive Radial Flash & Shockwave Halo
    if (progress < 0.70) {
      final flashProgress = progress / 0.70;
      final flashRadius = size.width * 0.95 * flashProgress;
      final flashOpacity = (1.0 - flashProgress).clamp(0.0, 0.45);
      final flashPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFD700).withValues(alpha: flashOpacity),
            const Color(0xFFFF3D00).withValues(alpha: flashOpacity * 0.6),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: Offset(centerX, centerY), radius: flashRadius));
      canvas.drawCircle(Offset(centerX, centerY), flashRadius, flashPaint);
    }

    // 2. Confetti, Star, and Ribbon Flutter Blast
    final fadeOut = (1.0 - progress * 0.82).clamp(0.0, 1.0);

    for (final p in particles) {
      // Dynamic physics: radial explosion with gravity arc
      final currentX = centerX + p.dx * size.width * 0.88 * progress;
      final currentY = centerY + p.dy * size.height * 0.82 * progress + (progress * progress * 150);
      final angle = progress * p.rotationSpeed * math.pi * 2;
      final paint = Paint()
        ..color = p.color.withValues(alpha: fadeOut)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(currentX, currentY);
      canvas.rotate(angle);

      switch (p.shapeType) {
        case 0:
          // Streamer Confetti Rectangle
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: p.size * 1.5, height: p.size * 0.7),
              const Radius.circular(2),
            ),
            paint,
          );
          break;
        case 1:
          // 5-Point Festive Star
          _drawStar(canvas, p.size * 0.8, paint);
          break;
        case 2:
          // Sparkle Dot / Disc
          canvas.drawCircle(Offset.zero, p.size * 0.48, paint);
          break;
        case 3:
          // Fluttering Ribbon Streamer
          final ribbonPath = Path();
          ribbonPath.moveTo(-p.size, -p.size * 0.35);
          ribbonPath.quadraticBezierTo(0, p.size * 0.55, p.size, -p.size * 0.35);
          ribbonPath.lineTo(p.size, p.size * 0.35);
          ribbonPath.quadraticBezierTo(0, -p.size * 0.55, -p.size, p.size * 0.35);
          ribbonPath.close();
          canvas.drawPath(ribbonPath, paint);
          break;
      }

      canvas.restore();
    }
  }

  void _drawStar(Canvas canvas, double radius, Paint paint) {
    final path = Path();
    final double innerRadius = radius * 0.42;
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? radius : innerRadius;
      final a = (i * math.pi / 5) - math.pi / 2;
      final x = r * math.cos(a);
      final y = r * math.sin(a);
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
  bool shouldRepaint(covariant _FullScreenBirthdayPartyPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Diamond Grid Pattern Painter for Card Back
class _FutShieldBackPatternPainter extends CustomPainter {
  final bool isGold;
  const _FutShieldBackPatternPainter({required this.isGold});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = (isGold ? const Color(0xFFFFD700) : Colors.white).withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (double y = 20; y < h; y += 40) {
      final p = Path();
      p.moveTo(0, y);
      p.lineTo(w / 2, y + 20);
      p.lineTo(w, y);
      canvas.drawPath(p, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

