import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";
import "package:intl/intl.dart";
import "package:shimmer/shimmer.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/providers/user_status_provider.dart";
import "../../../../config/routes/route_names.dart";
import "../../data/models/transaction_model.dart";
import "../providers/predictions_provider.dart";

class PredictionsPage extends ConsumerStatefulWidget {
  const PredictionsPage({super.key});

  @override
  ConsumerState<PredictionsPage> createState() => _PredictionsPageState();
}

class _PredictionsPageState extends ConsumerState<PredictionsPage> {
  final _scrollController = ScrollController();
  String _selectedCategory = "All";

  final List<Map<String, String>> _categories = const [
    {"id": "All", "label": "🌟 All"},
    {"id": "Rewards", "label": "🔥 Rewards"},
    {"id": "Wins", "label": "🏆 Wins"},
    {"id": "Stakes", "label": "🎯 Predictions"},
    {"id": "Purchases", "label": "💎 Coin Packs"},
  ];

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
      ref.read(predictionsProvider.notifier).loadNextPage();
    }
  }

  List<TransactionModel> _getFilteredItems(List<TransactionModel> items) {
    if (_selectedCategory == "All") return items;
    return items.where((item) {
      switch (_selectedCategory) {
                case "Rewards":
          return item.category == TransactionCategory.reward;
        case "Wins":
          return item.category == TransactionCategory.win;
        case "Stakes":
          return item.category == TransactionCategory.stake;
        case "Purchases":
          return item.category == TransactionCategory.purchase;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF09090B) : const Color(0xFFF4F6F9);
    final cardBg = isDark ? const Color(0xFF141418) : Colors.white;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderColor = isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);

    final statusAsync = ref.watch(userStatusProvider);
    final coinBalance = statusAsync.valueOrNull?.coinBalance ?? 0;
    final state = ref.watch(predictionsProvider);
    final filteredItems = _getFilteredItems(state.items);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "Transaction History",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => context.push(RouteNames.packages),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1A1E) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? const Color(0xFF2E2E33) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      "assets/images/svg/coinicon.svg",
                      width: 16,
                      height: 16,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      NumberFormat("#,###").format(coinBalance),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Category Filter Pills
            Container(
              height: 42,
              margin: const EdgeInsets.only(top: 8, bottom: 12),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat["id"];
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() {
                        _selectedCategory = cat["id"]!;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFF59E0B)
                            : (isDark ? const Color(0xFF18181B) : Colors.white),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFF59E0B)
                              : (isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7)),
                        ),
                      ),
                      child: Text(
                        cat["label"]!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected
                              ? Colors.black
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Transactions List
            Expanded(
              child: state.isLoading && state.items.isEmpty
                  ? _buildShimmer(isDark)
                  : filteredItems.isEmpty
                      ? _buildEmptyState(textPrimary, textSecondary)
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          itemCount: filteredItems.length + (state.isLoadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == filteredItems.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2.5),
                                  ),
                                ),
                              );
                            }

                            final tx = filteredItems[index];
                            return _TransactionLedgerCard(
                              tx: tx,
                              isDark: isDark,
                              cardBg: cardBg,
                              borderColor: borderColor,
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color textPrimary, Color textSecondary) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 28,
                color: Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "No Transactions Found",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Transactions in this category will appear here.",
              style: TextStyle(fontSize: 12.5, color: textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer(bool isDark) {
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF1E1E24) : const Color(0xFFE2E8F0),
      highlightColor: isDark ? const Color(0xFF2E2E38) : const Color(0xFFF1F5F9),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Transaction Ledger Card ───────────────────────────────────────────────────
class _TransactionLedgerCard extends StatelessWidget {
  final TransactionModel tx;
  final bool isDark;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _TransactionLedgerCard({
    required this.tx,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  IconData _getCategoryIcon() {
    switch (tx.category) {
      case TransactionCategory.reward:
        return Icons.local_fire_department_rounded;
      case TransactionCategory.win:
        return Icons.emoji_events_rounded;
      case TransactionCategory.stake:
        return Icons.sports_soccer_rounded;
      case TransactionCategory.purchase:
        return Icons.account_balance_wallet_rounded;
      case TransactionCategory.exchange:
        return Icons.swap_horiz_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  Color _getCategoryColor() {
    switch (tx.category) {
      case TransactionCategory.reward:
        return const Color(0xFFF97316);
      case TransactionCategory.win:
        return const Color(0xFF10B981);
      case TransactionCategory.stake:
        return const Color(0xFF38BDF8);
      case TransactionCategory.purchase:
        return const Color(0xFFA855F7);
      case TransactionCategory.exchange:
        return const Color(0xFF06B6D4);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCredit = tx.coins > 0;
    final sign = isCredit ? "+" : "";
    final coinColor = isCredit ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final dateStr = DateFormat("MMM dd, yyyy • HH:mm").format(tx.createdAt.toLocal());
    final catColor = _getCategoryColor();

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push('/transactions/${tx.id}', extra: tx.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            // Category Icon Badge
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(_getCategoryIcon(), color: catColor, size: 20),
              ),
            ),
            const SizedBox(width: 12),

            // Title + Date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontSize: 11,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Coin Amount Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: coinColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: coinColor.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset("assets/images/svg/coinicon.svg", width: 13, height: 13),
                  const SizedBox(width: 5),
                  Text(
                    "$sign${tx.coins}",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                      color: coinColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
