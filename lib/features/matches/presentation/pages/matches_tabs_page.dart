import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'live_tab.dart';
import 'schedule_tab.dart';
import '../../../updates/presentation/pages/updates_tab.dart';

class MatchesTabsPage extends StatefulWidget {
  const MatchesTabsPage({super.key});

  @override
  State<MatchesTabsPage> createState() => _MatchesTabsPageState();
}

class _MatchesTabsPageState extends State<MatchesTabsPage> {
  int _outerIndex = 0; // 0 = Matches, 1 = News
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: _OuterTabBar(
          selectedIndex: _outerIndex,
          onTabSelected: (i) {
            setState(() => _outerIndex = i);
            _pageController.animateToPage(
              i,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
            );
          },
        ),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (i) => setState(() => _outerIndex = i),
        children: const [
          _MatchesInnerTabs(),
          UpdatesTab(),
        ],
      ),
    );
  }
}

// ── Outer tab bar (Matches | News) ───────────────────────────────────────────

class _OuterTabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const _OuterTabBar({
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 16),
        _Tab(
          label: 'Matches',
          selected: selectedIndex == 0,
          onTap: () => onTabSelected(0),
        ),
        const SizedBox(width: 4),
        _Tab(
          label: 'Updates',
          selected: selectedIndex == 1,
          onTap: () => onTabSelected(1),
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.brandBlue.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTextStyles.titleSmall.copyWith(
            color: selected
                ? AppColors.brandBlue
                : Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ── Inner Matches page (Live | Schedule tabs) ────────────────────────────────

class _MatchesInnerTabs extends StatelessWidget {
  const _MatchesInnerTabs();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            tabs: const [
              Tab(text: 'Live'),
              Tab(text: 'Schedule'),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [
                LiveTab(),
                ScheduleTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
