import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class PredictionBarChart extends StatefulWidget {
  final int homeWin;
  final int draw;
  final int awayWin;
  final String prediction;
  final String homeRecentForm;
  final String awayRecentForm;

  const PredictionBarChart({
    super.key,
    required this.homeWin,
    required this.draw,
    required this.awayWin,
    required this.prediction,
    required this.homeRecentForm,
    required this.awayRecentForm,
  });

  @override
  State<PredictionBarChart> createState() => _PredictionBarChartState();
}

class _PredictionBarChartState extends State<PredictionBarChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _Bar(
                    label: 'HOME WIN',
                    percent: widget.homeWin,
                    animValue: _anim.value,
                    color: AppColors.success,
                    isWinner: widget.prediction == 'HOME_WIN',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Bar(
                    label: 'DRAW',
                    percent: widget.draw,
                    animValue: _anim.value,
                    color: AppColors.info,
                    isWinner: widget.prediction == 'DRAW',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Bar(
                    label: 'AWAY WIN',
                    percent: widget.awayWin,
                    animValue: _anim.value,
                    color: AppColors.error,
                    isWinner: widget.prediction == 'AWAY_WIN',
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _FormPills(
                    form: widget.homeRecentForm,
                    label: 'Home form',
                    textSecondary: textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _FormPills(
                    form: widget.awayRecentForm,
                    label: 'Away form',
                    textSecondary: textSecondary,
                    reverse: true,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  final String label;
  final int percent;
  final double animValue;
  final Color color;
  final bool isWinner;
  final bool isDark;

  const _Bar({
    required this.label,
    required this.percent,
    required this.animValue,
    required this.color,
    required this.isWinner,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    const maxBarHeight = 100.0;
    final barHeight = maxBarHeight * (percent / 100) * animValue;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isWinner)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Icon(Icons.star_rounded, color: color, size: 16),
          )
        else
          const SizedBox(height: 20),
        Text(
          '$percent%',
          style: AppTextStyles.labelLarge.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: maxBarHeight,
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: Duration.zero,
            height: barHeight,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isWinner ? 0.9 : 0.55),
              borderRadius: BorderRadius.circular(8),
              boxShadow: isWinner
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.35),
                        blurRadius: 12,
                        spreadRadius: 0,
                      ),
                    ]
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTextStyles.chip.copyWith(
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
            fontSize: 9,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _FormPills extends StatelessWidget {
  final String form;
  final String label;
  final Color textSecondary;
  final bool reverse;

  const _FormPills({
    required this.form,
    required this.label,
    required this.textSecondary,
    this.reverse = false,
  });

  @override
  Widget build(BuildContext context) {
    if (form.isEmpty) return const SizedBox.shrink();

    final pills = form.toUpperCase().split('').take(5).map((c) {
      Color color;
      switch (c) {
        case 'W':
          color = AppColors.success;
        case 'D':
          color = AppColors.darkTextSecondary;
        default:
          color = AppColors.error;
      }
      return Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.85),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            c,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }).toList();

    return Column(
      crossAxisAlignment:
          reverse ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(color: textSecondary),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment:
              reverse ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: pills
              .expand((p) => [p, const SizedBox(width: 3)])
              .toList()
            ..removeLast(),
        ),
      ],
    );
  }
}
