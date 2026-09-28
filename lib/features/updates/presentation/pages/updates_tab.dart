import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/updates_provider.dart';
import '../widgets/update_card.dart';
import '../../../matches/presentation/providers/news_provider.dart';
import '../../../matches/presentation/widgets/news_card.dart';
import '../../../matches/presentation/widgets/shimmer_list.dart';
import '../../../matches/presentation/widgets/auto_scrolling_carousel.dart';
import '../../../matches/domain/entities/news_entity.dart';
import '../../data/models/update_model.dart';

enum UpdatesFeedFilter { all, updates, news }

class UpdatesTab extends ConsumerStatefulWidget {
  const UpdatesTab({super.key});

  @override
  ConsumerState<UpdatesTab> createState() => _UpdatesTabState();
}

class _UpdatesTabState extends ConsumerState<UpdatesTab> {
  final _scrollController = ScrollController();
  UpdatesFeedFilter _currentFilter = UpdatesFeedFilter.all;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (current >= maxScroll - 300) {
      ref.read(updatesProvider.notifier).loadMore();
    }
  }

  Future<void> _handleRefresh() async {
    HapticFeedback.lightImpact();
    await Future.wait([
      ref.read(updatesProvider.notifier).refresh(),
      ref.read(newsProvider.notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final updatesState = ref.watch(updatesProvider);
    final newsState = ref.watch(newsProvider);

    final isLoadingBoth = updatesState.isLoading && newsState.isLoading;

    // Build mixed feed items:
    // Pinned updates are prioritized at the top of 'all'.
    final pinnedUpdates = updatesState.items.where((u) => u.isPinned).toList();
    final nonPinnedUpdates = updatesState.items.where((u) => !u.isPinned).toList();
    final newsItems = newsState.items;

    // Filter items
    List<dynamic> feedItems = [];
    if (_currentFilter == UpdatesFeedFilter.updates) {
      feedItems = [...pinnedUpdates, ...nonPinnedUpdates];
    } else if (_currentFilter == UpdatesFeedFilter.news) {
      feedItems = [...newsItems];
    } else {
      // Mixed feed: Pinned updates first, followed by interleaved non-pinned updates and news
      feedItems = [...pinnedUpdates];
      final maxLen = (nonPinnedUpdates.length > newsItems.length)
          ? nonPinnedUpdates.length
          : newsItems.length;

      for (int i = 0; i < maxLen; i++) {
        if (i < nonPinnedUpdates.length) {
          feedItems.add(nonPinnedUpdates[i]);
        }
        if (i < newsItems.length) {
          feedItems.add(newsItems[i]);
        }
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: const Color(0xFF1D9BF0),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // ── Top Header with Brand & Live Feed Indicator ──────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Updates',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFF10B981).withValues(alpha: 0.35),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF10B981),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Live Official Feed',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: const Color(0xFF10B981),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Glassmorphic Filter Chips: All | Updates | News ────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _buildFilterPill(
                          label: '🔥 All Feed',
                          filter: UpdatesFeedFilter.all,
                          isDark: isDark,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          label: '⚡ Updates',
                          filter: UpdatesFeedFilter.updates,
                          isDark: isDark,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          label: '📰 News',
                          filter: UpdatesFeedFilter.news,
                          isDark: isDark,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // ── Breaking News / Hot Updates Carousel ─────────────────
            if (_currentFilter != UpdatesFeedFilter.updates && newsItems.isNotEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: AutoScrollingCarousel(),
                ),
              ),

            // ── Feed Content ──────────────────────────────────────────
            if (isLoadingBoth && feedItems.isEmpty)
              const SliverFillRemaining(
                child: ShimmerList(),
              )
            else if (feedItems.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.campaign_outlined,
                        size: 54,
                        color: textSecondary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No items in this feed yet',
                        style: AppTextStyles.titleSmall.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'New updates and match news will appear here.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = feedItems[index];
                      if (item is UpdateModel) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: UpdateCard(post: item),
                        );
                      } else if (item is NewsEntity) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: NewsCard(newsItem: item),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                    childCount: feedItems.length,
                  ),
                ),
              ),

            // Bottom loading spinner
            if (updatesState.isLoading && feedItems.isNotEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1D9BF0)),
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

  Widget _buildFilterPill({
    required String label,
    required UpdatesFeedFilter filter,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final isSelected = _currentFilter == filter;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _currentFilter = filter);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF1D9BF0)
                  : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04)),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF1D9BF0)
                    : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08)),
                width: 1,
              ),
            ),
            child: Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: isSelected ? Colors.white : textSecondary,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
