import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/news_provider.dart';
import '../widgets/news_card.dart';
import '../widgets/shimmer_list.dart';
import '../widgets/auto_scrolling_carousel.dart';

class NewsTab extends ConsumerStatefulWidget {
  const NewsTab({super.key});

  @override
  ConsumerState<NewsTab> createState() => _NewsTabState();
}

class _NewsTabState extends ConsumerState<NewsTab> {
  final _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final newsState = ref.watch(newsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF041122), const Color(0xFF08090B)]
              : [const Color(0xFFEBF3F7), const Color(0xFFF4F6F9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: RefreshIndicator(
        color: AppColors.brandBlue,
        onRefresh: () => ref.read(newsProvider.notifier).refresh(),
        child: Builder(builder: (context) {
          if (newsState.isLoading) return const ShimmerList(count: 5);

          if (newsState.error != null && newsState.items.isEmpty) {
            return _errorState(context, isDark, newsState.error!);
          }

          if (newsState.items.isEmpty) {
            return Center(
              child: Text(
                'No news available right now.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            );
          }

          if (!newsState.isRefreshed) {
            // Initial load state: Show 2 items + Refresh Banner
            return ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                const AutoScrollingCarousel(),
                const SizedBox(height: 16),
                _buildRefreshBanner(context, isDark),
                const SizedBox(height: 16),
                ...List.generate(newsState.items.length, (idx) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: NewsCard(
                      newsItem: newsState.items[idx],
                    ),
                  );
                }),
              ],
            );
          }

          // Refreshed state: Show paginated items (5 per page)
          final items = newsState.items;
          final totalPages = (items.length / 5).ceil();
          final startIndex = (newsState.currentPage - 1) * 5;
          final endIndex = (startIndex + 5) > items.length ? items.length : (startIndex + 5);
          final pageItems = items.sublist(startIndex, endIndex);

          return Column(
            children: [
              _buildStatusHeader(isDark),
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  children: [
                    const AutoScrollingCarousel(),
                    const SizedBox(height: 16),
                    ...List.generate(pageItems.length, (idx) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: NewsCard(
                          newsItem: pageItems[idx],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              _buildPaginationControls(newsState.currentPage, totalPages, isDark),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildRefreshBanner(BuildContext context, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0C2038), const Color(0xFF041122)]
              : [const Color(0xFFE2EDF4), const Color(0xFFCBDDF0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.black.withValues(alpha: 0.08),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.brandBlue.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.brandBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Live Football Feed',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w900,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Search real-time match news, transfers, and viral clips from Twitter/X, Instagram, TikTok & YouTube.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref.read(newsProvider.notifier).refresh(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: const Text(
              'Fetch 20 Latest News',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls(int currentPage, int totalPages, bool isDark) {
    if (totalPages <= 1) return const SizedBox.shrink();

    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.05),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: currentPage > 1
                ? () => ref.read(newsProvider.notifier).changePage(currentPage - 1)
                : null,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            style: IconButton.styleFrom(
              foregroundColor: AppColors.brandBlue,
              disabledForegroundColor: Colors.grey.withValues(alpha: 0.5),
            ),
          ),
          Text(
            'Page $currentPage of $totalPages',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          IconButton(
            onPressed: currentPage < totalPages
                ? () => ref.read(newsProvider.notifier).changePage(currentPage + 1)
                : null,
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
            style: IconButton.styleFrom(
              foregroundColor: AppColors.brandBlue,
              disabledForegroundColor: Colors.grey.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.brandBlue,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Live Social Feed',
                style: AppTextStyles.labelMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
            ],
          ),
          Text(
            'X • Instagram • TikTok',
            style: AppTextStyles.labelSmall.copyWith(
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorState(BuildContext context, bool isDark, String error) {
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                error,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}