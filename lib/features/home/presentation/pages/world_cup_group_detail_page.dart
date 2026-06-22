import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/world_cup_group.dart';

class WorldCupGroupDetailPage extends StatelessWidget {
  final WcGroup group;

  const WorldCupGroupDetailPage({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF08090B) : const Color(0xFFF4F6F9);
    final cardBg = isDark ? const Color(0xFF111214) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.07);
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: textPrimary, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.brandGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                group.name,
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.brandGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'FIFA World Cup 2026',
                style:
                    AppTextStyles.bodySmall.copyWith(color: textSecondary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Fixed column widths — calculated once from available width.
          // Bar(3) + gap(6) + rank(20) + gap(6) + flag(22) + gap(6) = 63px left fixed
          // stat × 8 + gap(4) = 8 cols, last5 = 5 dots × 14px + spacing
          // Remaining width goes to team name (min 70px).
          const double barW = 3;
          const double barGap = 6;
          const double rankW = 20;
          const double rankGap = 6;
          const double flagW = 22;
          const double flagGap = 6;
          const double statW = 26;
          const int numStats = 8;
          const double dotSize = 13;
          const int numDots = 5;
          const double dotSpacing = 2;
          const double rightPad = 12;

          final lastFiveW =
              numDots * dotSize + (numDots - 1) * dotSpacing; // ~71
          final fixedW = barW +
              barGap +
              rankW +
              rankGap +
              flagW +
              flagGap +
              numStats * statW +
              4 +
              lastFiveW +
              rightPad;

          // Available width inside card (card has no extra padding)
          final cardW = constraints.maxWidth - 32; // 16px screen padding each side
          final nameW = max(70.0, cardW - fixedW);

          // Minimum table width — if screen is very narrow, allow h-scroll
          final tableMinW = fixedW + 70;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: max(tableMinW, cardW),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Header ──────────────────────────────────────
                      _TableHeader(
                        nameW: nameW,
                        statW: statW,
                        lastFiveW: lastFiveW,
                        rankW: rankW,
                        flagW: flagW,
                        barW: barW + barGap,
                        textSecondary: textSecondary,
                      ),
                      Divider(
                          height: 1,
                          thickness: 1,
                          color: borderColor,
                          indent: 12,
                          endIndent: 12),

                      // ── Team rows ─────────────────────────────────
                      ...group.teams.asMap().entries.map((e) {
                        final rank = e.key + 1;
                        final team = e.value;
                        final isLast = rank == group.teams.length;
                        return Column(
                          children: [
                            _TeamRow(
                              rank: rank,
                              team: team,
                              isQualified: rank <= 2,
                              isDark: isDark,
                              nameW: nameW,
                              statW: statW,
                              dotSize: dotSize,
                              dotSpacing: dotSpacing,
                              numDots: numDots,
                              lastFiveW: lastFiveW,
                              rankW: rankW,
                              flagW: flagW,
                              barW: barW,
                              barGap: barGap,
                              rankGap: rankGap,
                              flagGap: flagGap,
                              rightPad: rightPad,
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                            if (!isLast)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: borderColor,
                                indent: 48,
                                endIndent: 12,
                              ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Table header ──────────────────────────────────────────────────────────────

class _TableHeader extends StatelessWidget {
  final double nameW;
  final double statW;
  final double lastFiveW;
  final double rankW;
  final double flagW;
  final double barW;
  final Color textSecondary;

  const _TableHeader({
    required this.nameW,
    required this.statW,
    required this.lastFiveW,
    required this.rankW,
    required this.flagW,
    required this.barW,
    required this.textSecondary,
  });

  TextStyle get _style => TextStyle(
        fontSize: 11,
        color: textSecondary,
        fontWeight: FontWeight.w500,
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(width: barW), // space for qualified bar
          SizedBox(
            width: rankW,
            child: Text('#', style: _style, textAlign: TextAlign.center),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: flagW,
            child: const SizedBox.shrink(), // flag col
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: nameW,
            child: Text('Team', style: _style),
          ),
          _Col('MP', statW, textSecondary),
          _Col('W', statW, textSecondary),
          _Col('D', statW, textSecondary),
          _Col('L', statW, textSecondary),
          _Col('GF', statW, textSecondary),
          _Col('GA', statW, textSecondary),
          _Col('GD', statW, textSecondary),
          _Col('Pts', statW, textSecondary, bold: true),
          const SizedBox(width: 4),
          SizedBox(
            width: lastFiveW,
            child: Text('Last 5', style: _style, textAlign: TextAlign.center),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}

class _Col extends StatelessWidget {
  final String label;
  final double width;
  final Color color;
  final bool bold;
  const _Col(this.label, this.width, this.color, {this.bold = false});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      );
}

// ── Team row ──────────────────────────────────────────────────────────────────

class _TeamRow extends StatelessWidget {
  final int rank;
  final WcTeam team;
  final bool isQualified;
  final bool isDark;
  final double nameW;
  final double statW;
  final double dotSize;
  final double dotSpacing;
  final int numDots;
  final double lastFiveW;
  final double rankW;
  final double flagW;
  final double barW;
  final double barGap;
  final double rankGap;
  final double flagGap;
  final double rightPad;
  final Color textPrimary;
  final Color textSecondary;

  const _TeamRow({
    required this.rank,
    required this.team,
    required this.isQualified,
    required this.isDark,
    required this.nameW,
    required this.statW,
    required this.dotSize,
    required this.dotSpacing,
    required this.numDots,
    required this.lastFiveW,
    required this.rankW,
    required this.flagW,
    required this.barW,
    required this.barGap,
    required this.rankGap,
    required this.flagGap,
    required this.rightPad,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final gd = team.goalDiff;
    final gdStr = gd > 0 ? '+$gd' : '$gd';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Qualified accent bar
          Container(
            width: barW,
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isQualified ? AppColors.brandGreen : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: barGap),

          // Rank
          SizedBox(
            width: rankW,
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isQualified ? AppColors.brandGreen : textSecondary,
                ),
              ),
            ),
          ),
          SizedBox(width: rankGap),

          // Flag
          SizedBox(
            width: flagW,
            child: Center(
              child: SizedBox(
                width: flagW,
                height: 16,
                child: team.logo.isNotEmpty
                    ? Image.network(
                        team.logo,
                        fit: BoxFit.cover,
                        errorBuilder: (_, e, s) => Text(team.flag,
                            style: const TextStyle(fontSize: 13)),
                      )
                    : Text(team.flag,
                        style: const TextStyle(fontSize: 13)),
              ),
            ),
          ),
          SizedBox(width: flagGap),

          // Team name
          SizedBox(
            width: nameW,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                team.name,
                style: TextStyle(
                  fontSize: 13,
                  color: textPrimary,
                  fontWeight:
                      isQualified ? FontWeight.w700 : FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          // Stats
          _Cell(team.played.toString(), statW, textSecondary),
          _Cell(team.won.toString(), statW, textSecondary),
          _Cell(team.drawn.toString(), statW, textSecondary),
          _Cell(team.lost.toString(), statW, textSecondary),
          _Cell(team.goalsFor.toString(), statW, textSecondary),
          _Cell(team.goalsAgainst.toString(), statW, textSecondary),
          _Cell(gdStr, statW, textSecondary),
          _Cell(
            team.points.toString(),
            statW,
            isQualified ? AppColors.brandGreen : textPrimary,
            bold: true,
          ),
          const SizedBox(width: 4),

          // Last 5
          SizedBox(
            width: lastFiveW,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(numDots, (i) {
                  final ch = i < team.form.length
                      ? team.form[i].toUpperCase()
                      : '';
                  return Padding(
                    padding: EdgeInsets.only(
                        left: i == 0 ? 0 : dotSpacing),
                    child:
                        _FormDot(result: ch, size: dotSize, isDark: isDark),
                  );
                }),
              ),
            ),
          ),
          SizedBox(width: rightPad),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String text;
  final double width;
  final Color color;
  final bool bold;
  const _Cell(this.text, this.width, this.color, {this.bold = false});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
          ),
        ),
      );
}

// ── Form dot ──────────────────────────────────────────────────────────────────

class _FormDot extends StatelessWidget {
  final String result;
  final double size;
  final bool isDark;

  const _FormDot(
      {required this.result, required this.size, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (result == 'W') {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
            color: AppColors.brandGreen, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: size * 0.7, color: Colors.white),
      );
    }
    if (result == 'L') {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: Colors.red.shade600, shape: BoxShape.circle),
        child:
            Icon(Icons.close_rounded, size: size * 0.7, color: Colors.white),
      );
    }
    if (result == 'D') {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark
              ? Colors.white.withValues(alpha: 0.18)
              : Colors.black.withValues(alpha: 0.12),
        ),
        child: Center(
          child: Text('D',
              style: TextStyle(
                  fontSize: size * 0.55,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white54 : Colors.black45)),
        ),
      );
    }
    // Empty / future game
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.20)
              : Colors.black.withValues(alpha: 0.15),
        ),
      ),
    );
  }
}
