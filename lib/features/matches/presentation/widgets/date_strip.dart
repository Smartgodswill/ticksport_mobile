import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class DateStrip extends StatefulWidget {
  final void Function(String dateKey) onDateSelected;
  final String initialDate;

  const DateStrip({
    super.key,
    required this.onDateSelected,
    required this.initialDate,
  });

  @override
  State<DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<DateStrip> {
  late String _selected;
  late final List<DateTime> _dates;
  final _fmt = DateFormat('yyyy-MM-dd');
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
    _scrollController = ScrollController();
    final today = DateTime.now();
    // 7 days in the past to 28 days in future: user can swipe across dates naturally
    _dates = List.generate(36, (i) => today.add(Duration(days: i - 7)));
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected(animate: false));
  }

  @override
  void didUpdateWidget(covariant DateStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != oldWidget.initialDate) {
      setState(() => _selected = widget.initialDate);
      _scrollToSelected(animate: true);
    }
  }

  void _scrollToSelected({bool animate = true}) {
    if (!_scrollController.hasClients) return;
    final idx = _dates.indexWhere((d) => _fmt.format(d) == _selected);
    if (idx == -1) return;
    const itemWidth = 66.0;
    final screenWidth = MediaQuery.of(context).size.width;
    final targetOffset = (idx * itemWidth) - (screenWidth / 2) + (itemWidth / 2);
    final clamped = targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent);
    if (animate) {
      _scrollController.animateTo(
        clamped,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollController.jumpTo(clamped);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final todayKey = _fmt.format(DateTime.now());

    return Container(
      height: 88,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _dates.length,
        itemBuilder: (_, i) {
          final date = _dates[i];
          final key = _fmt.format(date);
          final isSelected = key == _selected;
          final isToday = key == todayKey;

          return GestureDetector(
            onTap: () {
              setState(() => _selected = key);
              widget.onDateSelected(key);
              _scrollToSelected(animate: true);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 60,
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brandBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: isSelected
                    ? null
                    : Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isToday ? 'Today' : DateFormat('EEE').format(date),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isSelected
                          ? AppColors.black
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                      letterSpacing: 0,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('d').format(date),
                    style: AppTextStyles.titleSmall.copyWith(
                      color: isSelected
                          ? AppColors.black
                          : (isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary),
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
