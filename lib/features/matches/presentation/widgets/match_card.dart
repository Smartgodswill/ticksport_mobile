import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/match_entity.dart';
import '../../../ai_chat/presentation/pages/ai_chat_page.dart';
import 'team_logo.dart';

class MatchCard extends ConsumerWidget {
  final MatchEntity match;
  final VoidCallback onTap;

  const MatchCard({super.key, required this.match, required this.onTap});

  String _formatKickoff(DateTime time) {
    final localTime = time.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final matchDay = DateTime(localTime.year, localTime.month, localTime.day);

    final timeStr = DateFormat('HH:mm').format(localTime);
    if (matchDay == today) return 'Today $timeStr';
    if (matchDay == tomorrow) return 'Tomorrow $timeStr';
    return '${DateFormat('d MMM').format(localTime)} $timeStr';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final isLive = match.status == MatchStatus.live;
    final isFinished = match.status == MatchStatus.finished;

    final String centerLabel = (isLive || isFinished)
        ? '${match.homeScore ?? 0}  -  ${match.awayScore ?? 0}'
        : 'V/S';

    String? bottomText;
    if (isLive) {
      bottomText = match.minute != null ? "${match.minute}'" : 'LIVE';
    } else if (isFinished) {
      bottomText = 'FT';
    } else if (match.odds != null && match.odds!.isNotEmpty) {
      final v = double.tryParse(match.odds!.values.first.toString());
      if (v != null) bottomText = v.toStringAsFixed(2);
    }

    void gatedAction() {
      onTap();
    }

    void openPrediction() {
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => AiChatPage(match: match),
        ),
      );
    }
    final headerColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.35);
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GlassCard(
          isDark: isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: headerColor,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatKickoff(match.kickoffTime),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      match.leagueName,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Teams + score ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TeamLogo(url: match.homeTeamLogo, size: 44),
                          const SizedBox(height: 8),
                          Text(
                            match.homeTeamName,
                            style: AppTextStyles.labelLarge.copyWith(
                              color: textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Home',
                            style: AppTextStyles.labelSmall
                                .copyWith(color: textSecondary, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      child: Center(
                        child: Text(
                          centerLabel,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TeamLogo(url: match.awayTeamLogo, size: 44),
                          const SizedBox(height: 8),
                          Text(
                            match.awayTeamName,
                            style: AppTextStyles.labelLarge.copyWith(
                              color: textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Away',
                            style: AppTextStyles.labelSmall
                                .copyWith(color: textSecondary, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Live minute / odds pill ────────────────────────────────
              if (bottomText != null)
                Padding(
                  padding: EdgeInsets.only(bottom: isLive ? 8 : 12),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLive) ...[
                            const _PulsingDot(),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            bottomText,
                            style: TextStyle(
                              color: isLive ? AppColors.success : AppColors.darkTextPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              if (isLive)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: (() {
                    final pred = match.aiPrediction;
                    final h = (pred?['homeWin'] as num?)?.toInt() ?? 50;
                    final d = (pred?['draw'] as num?)?.toInt() ?? 25;
                    final a = (pred?['awayWin'] as num?)?.toInt() ?? 25;
                    return Row(
                      children: [
                        Text('AI Pick Win %: ', style: TextStyle(color: textSecondary, fontSize: 11)),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              height: 8,
                              child: Row(
                                children: [
                                  Expanded(flex: h, child: Container(color: AppColors.success)),
                                  Container(width: 2, color: isDark ? Colors.black : Colors.white),
                                  Expanded(flex: d, child: Container(color: AppColors.warning)),
                                  Container(width: 2, color: isDark ? Colors.black : Colors.white),
                                  Expanded(flex: a, child: Container(color: AppColors.error)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$h% / $d% / $a%',
                          style: TextStyle(color: textPrimary, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    );
                  })(),
                ),

              // ── Action Row (Compact & Modern) ─────────────────────────
              if (isLive || !isFinished) ...[
                Divider(
                  height: 1,
                  thickness: 1,
                  color: isDark
                      ? const Color(0xFF27272A)
                      : Colors.black.withValues(alpha: 0.06),
                  indent: 16,
                  endIndent: 16,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(
                    children: [
                      // Prominent AI Prediction Insight button
                      Expanded(
                        flex: isLive ? 3 : 1,
                        child: SizedBox(
                          height: 42,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? Colors.white : AppColors.brandBlue,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.smart_toy_rounded, size: 16, color: Colors.black),
                            label: const Text(
                              'Get AI Insight',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                              ),
                            ),
                            onPressed: openPrediction,
                          ),
                        ),
                      ),
                      if (isLive) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 42,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                side: BorderSide(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.15)
                                      : Colors.black.withValues(alpha: 0.15),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Icons.live_tv_rounded, size: 15),
                              label: const Text(
                                'Watch Live',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: gatedAction,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Action button ─────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isDark;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF27272A)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Pulsing live dot ──────────────────────────────────────────────────────────

class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.7, end: 1.3)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: AppColors.success,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

