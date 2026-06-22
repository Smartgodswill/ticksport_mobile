import 'dart:ui';
import 'package:flutter/material.dart';

/// Liquid-glass card.
/// Dark theme: pure dark mirror (almost black, no colour tint).
/// Light theme: frosted white glass.
class GlassCard extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final bool isDark;
  final double blurSigma;
  final List<BoxShadow>? shadows;
  final Color? accentBorderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.isDark = true,
    this.blurSigma = 22,
    this.shadows,
    this.accentBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = accentBorderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.88));

    // Dark = pure black mirror; Light = frosted white.
    final topColor = isDark
        ? const Color(0xFF0D0D0D).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.82);
    final bottomColor = isDark
        ? const Color(0xFF050505).withValues(alpha: 0.88)
        : Colors.white.withValues(alpha: 0.55);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadows ??
            [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.40 : 0.10),
                blurRadius: 24,
                spreadRadius: -4,
                offset: const Offset(0, 8),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Stack(
            children: [
              // ── Glass body ─────────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [topColor, bottomColor],
                  ),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: child,
              ),

              // ── Top specular edge highlight ─────────────────────────────
              Positioned(
                top: 0,
                left: 20,
                right: 20,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: isDark ? 0.30 : 0.90),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.5, 1.0],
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
}
