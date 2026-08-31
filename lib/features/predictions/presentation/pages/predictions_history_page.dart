import "package:cached_network_image/cached_network_image.dart";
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
import "../../data/models/prediction_model.dart";
import "../providers/predictions_provider.dart";
import "../widgets/perfect_5_detail_bottom_sheet.dart";
import "../widgets/prediction_detail_bottom_sheet.dart";

class PredictionsHistoryPage extends ConsumerStatefulWidget {
  const PredictionsHistoryPage({super.key});

  @override
  ConsumerState<PredictionsHistoryPage> createState() => _PredictionsHistoryPageState();
}

class _PredictionsHistoryPageState extends ConsumerState<PredictionsHistoryPage> {
  String _selectedFilter = "all";
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _filterTabs = const [
    {"id": "all", "label": "🌟 All"},
    {"id": "pending", "label": "⏳ In Play"},
    {"id": "won", "label": "🏆 Won"},
    {"id": "lost", "label": "❌ Settled"},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

    final predictionsAsync = ref.watch(
      userPredictionsHistoryProvider((status: _selectedFilter, search: _searchQuery)),
    );

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "Predictions & Games",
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
                      "$coinBalance",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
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
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(userPredictionsHistoryProvider);
          ref.read(userStatusProvider.notifier).refresh();
        },
        child: Column(
          children: [
            // ── Search & Filter Header ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF141418) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: TextStyle(color: textPrimary, fontSize: 13.5),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    fillColor: Colors.transparent,
                    hintText: "Search teams, Arena, or leagues...",
                    hintStyle: TextStyle(color: textSecondary, fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Colors.white54),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = "");
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ),

            // ── Filter Tabs ───────────────────────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: _filterTabs.map((tab) {
                  final isSelected = _selectedFilter == tab["id"];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedFilter = tab["id"]!);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFF59E0B)
                              : (isDark ? const Color(0xFF18181C) : const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFF59E0B) : borderColor,
                          ),
                        ),
                        child: Text(
                          tab["label"]!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                            color: isSelected ? Colors.black : textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 8),

            // ── List of Predictions ───────────────────────────────────────
            Expanded(
              child: predictionsAsync.when(
                loading: () => _buildShimmer(isDark),
                error: (e, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 44, color: AppColors.error),
                      const SizedBox(height: 10),
                      Text("Failed to load predictions", style: TextStyle(color: textPrimary)),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(userPredictionsHistoryProvider),
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                ),
                data: (predictions) {
                  if (predictions.isEmpty) {
                    return _buildEmptyState(context, isDark, textPrimary, textSecondary);
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 40),
                    itemCount: predictions.length,
                    itemBuilder: (context, index) {
                      final pred = predictions[index];
                      return _PredictionSlipCard(
                        pred: pred,
                        isDark: isDark,
                        cardBg: cardBg,
                        borderColor: borderColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
              ),
              child: const Icon(
                Icons.sports_soccer_rounded,
                size: 32,
                color: Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "No Predictions Found",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No prediction matches "$_searchQuery".'
                  : "You have not made any predictions in this category yet.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.push(RouteNames.matchPredictor),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text(
                "Explore Fan Zone & Arena",
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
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
        itemCount: 5,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Interactive Prediction Slip Card ──────────────────────────────────────────
class _PredictionSlipCard extends StatelessWidget {
  final PredictionModel pred;
  final bool isDark;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _PredictionSlipCard({
    required this.pred,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final isPredictorRoom =
        pred.type == "5_MATCH_PREDICTOR" ||
        pred.match.startsWith("mp-room-") ||
        pred.prediction == "5_MATCH_PREDICTOR";

    final status = pred.status.toUpperCase();
    final isWon = status == "WON";
    final isLost = status == "LOST";
    final isPending = status == "PENDING";

    final statusColor = isWon
        ? const Color(0xFF10B981)
        : isLost
            ? const Color(0xFFEF4444)
            : const Color(0xFFF59E0B);

    final statusLabel = isWon
        ? "WON (+${pred.coinsWon ?? 1000} 🪙)"
        : isLost
            ? (pred.correctCount != null ? "MISSED (${pred.correctCount}/5)" : "LOST")
            : "IN PLAY";

    final dateStr = DateFormat("MMM dd, yyyy • HH:mm").format(pred.createdAt.toLocal());
    final title = pred.title ?? (isPredictorRoom ? "Arena • Perfect 5" : pred.match);
    final subtitle = pred.subtitle ?? (isPredictorRoom ? "5-Match Outcome Jackpot" : "Match Outcome Prediction");

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        if (isPredictorRoom) {
          Perfect5DetailBottomSheet.showPrediction(context, pred);
        } else {
          PredictionDetailBottomSheet.show(context, pred.id);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isWon
                ? const Color(0xFF10B981).withValues(alpha: 0.45)
                : isPending
                    ? const Color(0xFFF59E0B).withValues(alpha: 0.35)
                    : borderColor,
            width: isWon || isPending ? 1.2 : 1,
          ),
          boxShadow: [
            if (isWon)
              BoxShadow(
                color: const Color(0xFF10B981).withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Icon + Title + Status Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      isPredictorRoom ? Icons.sports_soccer_rounded : Icons.track_changes_rounded,
                      color: statusColor,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 10.5,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Logos / Match preview
            if (pred.clubLogos != null && pred.clubLogos!.isNotEmpty) ...[
              _buildStackedClubBadges(pred.clubLogos!),
              const SizedBox(height: 12),
            ],

            // Divider
            Divider(color: borderColor, height: 1),
            const SizedBox(height: 10),

            // Footer: Date + Stake + View Details Chevron
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateStr,
                  style: TextStyle(
                    fontSize: 11,
                    color: textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Row(
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset("assets/images/svg/coinicon.svg", width: 12, height: 12),
                        const SizedBox(width: 4),
                        Text(
                          "-${pred.coinsStaked} Entry",
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.white38),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStackedClubBadges(List<String> logos) {
    final displayLogos = logos.take(6).toList();
    return SizedBox(
      height: 24,
      width: (displayLogos.length * 16.0) + 10,
      child: Stack(
        children: displayLogos.asMap().entries.map((entry) {
          final idx = entry.key;
          final url = entry.value;
          return Positioned(
            left: idx * 16.0,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1C1C20),
                border: Border.all(color: const Color(0xFF27272A), width: 1.2),
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, err) => const Icon(Icons.sports_soccer, size: 12, color: Colors.white54),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
