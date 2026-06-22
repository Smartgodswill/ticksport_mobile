import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/datasources/spin_datasource.dart';
import '../../data/models/spin_result_model.dart';


class SpinHistoryPageState {
  final List<SpinResultModel> items;
  final int currentPage;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const SpinHistoryPageState({
    this.items = const [],
    this.currentPage = 0,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  SpinHistoryPageState copyWith({
    List<SpinResultModel>? items,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return SpinHistoryPageState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SpinHistoryNotifier extends StateNotifier<SpinHistoryPageState> {
  final SpinDatasource _datasource;

  SpinHistoryNotifier(this._datasource) : super(const SpinHistoryPageState()) {
    loadNextPage();
  }

  Future<void> loadNextPage() async {
    final s = state;
    if (!s.hasMore || s.isLoading || s.isLoadingMore) return;

    final isFirst = s.currentPage == 0;
    state = state.copyWith(
      isLoading: isFirst,
      isLoadingMore: !isFirst,
      clearError: true,
    );

    try {
      final nextPage = s.currentPage + 1;
      final json = await _datasource.getHistoryPaginated(nextPage);

      final rawList = json['data'] as List<dynamic>;
      final newItems = rawList
          .map((e) => SpinResultModel.fromJson(e as Map<String, dynamic>))
          .toList();

      state = state.copyWith(
        items: [...s.items, ...newItems],
        currentPage: nextPage,
        hasMore: json['hasMore'] as bool? ?? false,
        isLoading: false,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refresh() async {
    state = const SpinHistoryPageState();
    await loadNextPage();
  }
}

final spinHistoryProvider =
    StateNotifierProvider.autoDispose<SpinHistoryNotifier, SpinHistoryPageState>(
  (ref) => SpinHistoryNotifier(ref.read(spinDatasourceProvider)),
);

// ── Page ─────────────────────────────────────────────────────────────────────

class SpinHistoryPage extends ConsumerStatefulWidget {
  const SpinHistoryPage({super.key});

  @override
  ConsumerState<SpinHistoryPage> createState() => _SpinHistoryPageState();
}

class _SpinHistoryPageState extends ConsumerState<SpinHistoryPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(spinHistoryProvider.notifier).loadNextPage();
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  ({Color color, String label, IconData icon}) _outcomeFor(String segment) {
    switch (segment) {
      case r'$5+500coins':
        return (
          color: AppColors.brandGreen,
          label: r'Won $5 + 500c',
          icon: Icons.star_rounded,
        );
      case r'$100+10000coins':
        return (
          color: const Color(0xFFFFD700),
          label: r'Won $100 + 10,000c',
          icon: Icons.emoji_events_rounded,
        );
      case 'free_spin':
        return (
          color: AppColors.info,
          label: 'Won Free Spin',
          icon: Icons.autorenew_rounded,
        );
      case 'lost_all':
        return (
          color: AppColors.error,
          label: 'Lost All (Penalty)',
          icon: Icons.trending_down_rounded,
        );
      default:
        return (
          color: Colors.grey,
          label: 'No Win',
          icon: Icons.remove_circle_outline,
        );
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(spinHistoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spin History'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () =>
                ref.read(spinHistoryProvider.notifier).refresh(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(spinHistoryProvider.notifier).refresh(),
        color: AppColors.brandGreen,
        child: _buildBody(
          s: s,
          isDark: isDark,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          surfaceColor: surfaceColor,
          borderColor: borderColor,
        ),
      ),
    );
  }

  Widget _buildBody({
    required SpinHistoryPageState s,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color surfaceColor,
    required Color borderColor,
  }) {
    // First load
    if (s.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.brandGreen),
      );
    }

    // Error on first load
    if (s.error != null && s.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: AppColors.error, size: 48),
            const SizedBox(height: 12),
            Text(
              'Failed to load history',
              style: AppTextStyles.titleMedium.copyWith(color: textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              s.error!,
              style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () =>
                  ref.read(spinHistoryProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    // Empty
    if (s.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 12),
            Text(
              'No spins yet',
              style: AppTextStyles.titleMedium.copyWith(color: textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Your spin history will appear here.',
              style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: s.items.length + (s.hasMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        // Loading indicator at the bottom
        if (index == s.items.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: s.isLoadingMore
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.brandGreen,
                      ),
                    )
                  : TextButton(
                      onPressed: () =>
                          ref.read(spinHistoryProvider.notifier).loadNextPage(),
                      child: Text(
                        'Load more',
                        style: TextStyle(color: AppColors.brandGreen),
                      ),
                    ),
            ),
          );
        }

        final item = s.items[index];
        final outcome = _outcomeFor(item.segment);

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: outcome.color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(outcome.icon, color: outcome.color, size: 20),
              ),
              const SizedBox(width: 14),

              // Text block
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      outcome.label,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.createdAt != null
                          ? DateFormat('MMM d, yyyy · h:mm a')
                              .format(item.createdAt!.toLocal())
                          : '—',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: textSecondary),
                    ),
                  ],
                ),
              ),

              // Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item.wasFreeSpin
                      ? AppColors.info.withValues(alpha: 0.12)
                      : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: item.wasFreeSpin
                        ? AppColors.info.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Text(
                  item.wasFreeSpin ? 'Free' : 'Paid',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: item.wasFreeSpin ? AppColors.info : textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
