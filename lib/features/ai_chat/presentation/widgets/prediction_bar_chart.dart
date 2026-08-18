import 'package:fl_chart/fl_chart.dart';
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
      duration: const Duration(milliseconds: 900),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutCubic);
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
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final homeY = widget.homeWin.toDouble();
    final drawY = widget.draw.toDouble();
    final awayY = widget.awayWin.toDouble();

    final isHomeDominant = widget.homeWin >= widget.awayWin;
    final lineColor = isHomeDominant
        ? AppColors.success
        : (widget.draw > widget.homeWin && widget.draw > widget.awayWin
            ? AppColors.warning
            : AppColors.error);

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final progress = _anim.value;
        final spots = [
          FlSpot(0, 50.0 + (homeY - 50.0) * progress * 0.4),
          FlSpot(1, 50.0 + (homeY - 50.0) * progress),
          FlSpot(2, 50.0 + (drawY - 50.0) * progress),
          FlSpot(3, 50.0 + (awayY - 50.0) * progress),
          FlSpot(4, 50.0),
        ];

        return Column(
          children: [
            // Top Crypto Momentum Header Chips
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _CryptoMetricChip(
                  label: 'HOME WIN',
                  value: '${widget.homeWin}%',
                  color: AppColors.success,
                  isWinner: widget.prediction == 'HOME_WIN',
                  icon: Icons.trending_up_rounded,
                ),
                _CryptoMetricChip(
                  label: 'DRAW',
                  value: '${widget.draw}%',
                  color: AppColors.warning,
                  isWinner: widget.prediction == 'DRAW',
                  icon: Icons.trending_flat_rounded,
                ),
                _CryptoMetricChip(
                  label: 'AWAY WIN',
                  value: '${widget.awayWin}%',
                  color: AppColors.error,
                  isWinner: widget.prediction == 'AWAY_WIN',
                  icon: Icons.trending_down_rounded,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // FL_Chart Crypto Style Line Graph Container
            Container(
              height: 140,
              padding: const EdgeInsets.only(right: 12, top: 10, bottom: 4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF141417) : const Color(0xFFF4F4F5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
                  width: 1,
                ),
              ),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 25,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.black.withValues(alpha: 0.05),
                        strokeWidth: 1,
                        dashArray: [4, 4],
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 20,
                        getTitlesWidget: (value, meta) {
                          String text = '';
                          if (value == 1) text = 'HOME';
                          if (value == 2) text = 'DRAW';
                          if (value == 3) text = 'AWAY';
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              text,
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 25,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}%',
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: 4,
                  minY: 0,
                  maxY: 100,
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (spot) => isDark ? const Color(0xFF1F1F23) : Colors.white,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          String label = 'Point';
                          if (spot.x == 1) label = 'Home Win: ${widget.homeWin}%';
                          if (spot.x == 2) label = 'Draw: ${widget.draw}%';
                          if (spot.x == 3) label = 'Away Win: ${widget.awayWin}%';
                          return LineTooltipItem(
                            label,
                            TextStyle(
                              color: textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: lineColor,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          if (index == 1 || index == 2 || index == 3) {
                            return FlDotCirclePainter(
                              radius: 5,
                              color: lineColor,
                              strokeWidth: 2,
                              strokeColor: isDark ? Colors.black : Colors.white,
                            );
                          }
                          return FlDotCirclePainter(
                            radius: 0,
                            color: Colors.transparent,
                            strokeWidth: 0,
                            strokeColor: Colors.transparent,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            lineColor.withValues(alpha: 0.35),
                            lineColor.withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Recent Form Pills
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

class _CryptoMetricChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isWinner;
  final IconData icon;

  const _CryptoMetricChip({
    required this.label,
    required this.value,
    required this.color,
    required this.isWinner,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isWinner
            ? color.withValues(alpha: 0.15)
            : (isDark ? const Color(0xFF141417) : const Color(0xFFF4F4F5)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWinner ? color : (isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7)),
          width: isWinner ? 1.5 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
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
          color = AppColors.warning;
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
