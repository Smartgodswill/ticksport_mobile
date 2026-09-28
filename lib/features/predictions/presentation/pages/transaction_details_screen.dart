import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/routes/route_names.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../data/models/transaction_detail_model.dart';
import '../providers/predictions_provider.dart';
import '../../../gamification/data/models/weekly_reward_model.dart';
import '../../../gamification/presentation/widgets/weekly_pro_drop_dialog.dart';

class TransactionDetailsScreen extends ConsumerWidget {
  final String transactionId;

  const TransactionDetailsScreen({
    super.key,
    required this.transactionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF09090D) : const Color(0xFFF4F6F9);
    final cardBg = isDark ? const Color(0xFF14141A) : Colors.white;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderColor = isDark ? const Color(0xFF22222A) : const Color(0xFFE4E4E7);

    final detailAsync = ref.watch(transactionDetailProvider(transactionId));

    void handleBack() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else if (context.canPop()) {
        context.pop();
      } else {
        context.go(RouteNames.transactions);
      }
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textPrimary, size: 20),
          onPressed: handleBack,
        ),
        title: Text(
          "Transaction Details",
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.share_outlined, color: textPrimary, size: 22),
            onPressed: () {
              HapticFeedback.lightImpact();
              AppToast.showSuccess(context, "Transaction link copied to clipboard!");
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: detailAsync.when(
        loading: () => _buildShimmerLoading(isDark, cardBg, borderColor),
        error: (err, _) => _buildErrorState(context, ref, err.toString(), textPrimary, textSecondary),
        data: (tx) => _buildDetailContent(context, tx, isDark, cardBg, borderColor, textPrimary, textSecondary),
      ),
    );
  }

  // ── Main Content View ────────────────────────────────────────────────────────
  Widget _buildDetailContent(
    BuildContext context,
    TransactionDetailModel tx,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final isCredit = tx.coins >= 0;
    final sign = isCredit ? "+" : "";
    final coinColor = isCredit ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final catColor = _getCategoryColor(tx.category);
    final formattedDate = DateFormat("EEEE, MMM dd, yyyy • hh:mm a").format(tx.createdAt.toLocal());

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── 1. Hero Glow Header Card ──────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: catColor.withValues(alpha: 0.25)),
              boxShadow: [
                BoxShadow(
                  color: catColor.withValues(alpha: isDark ? 0.12 : 0.06),
                  blurRadius: 30,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                // Glowing Category Aura Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: catColor.withValues(alpha: 0.35), width: 1.5),
                  ),
                  child: Center(
                    child: Icon(_getCategoryIcon(tx), color: catColor, size: 30),
                  ),
                ),
                const SizedBox(height: 16),

                // Main Title
                Text(
                  tx.title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: textPrimary,
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),

                // Category & Date
                Text(
                  formattedDate,
                  style: TextStyle(fontSize: 12, color: textSecondary, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 18),

                // Large Coin Amount Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: coinColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: coinColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset("assets/images/svg/coinicon.svg", width: 22, height: 22),
                      const SizedBox(width: 8),
                      Text(
                        "$sign${NumberFormat('#,###').format(tx.coins)} Coins",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: coinColor,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Status Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF10B981),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tx.status.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF10B981),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── 2. Context-Specific Deep Dive Card ────────────────────────────
          
          if (tx.predictionDetail != null)
            _buildPredictionCard(context, tx.predictionDetail!, cardBg, borderColor, textPrimary, textSecondary),

          if (tx.streakDetail != null)
            _buildStreakCard(tx.streakDetail!, cardBg, borderColor, textPrimary, textSecondary),

          if (tx.spinDetail != null)
            _buildSpinCard(tx.spinDetail!, cardBg, borderColor, textPrimary, textSecondary),

          if (tx.iapDetail != null)
            _buildIapCard(tx.iapDetail!, cardBg, borderColor, textPrimary, textSecondary),

          if (tx.weeklyDropDetail != null)
            _buildWeeklyDropCard(context, tx.weeklyDropDetail!, cardBg, borderColor, textPrimary, textSecondary),

          const SizedBox(height: 20),

          // ── 3. Financial Ledger & Audit Card ──────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.receipt_long_rounded, color: Color(0xFFF59E0B), size: 18),
                    const SizedBox(width: 8),
                    Text(
                      "FINANCIAL LEDGER AUDIT",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildInfoRow("Transaction Type", tx.type.toUpperCase(), textPrimary, textSecondary, borderColor),
                _buildInfoRow("Ledger Purpose", tx.ledger.purpose.replaceAll('_', ' '), textPrimary, textSecondary, borderColor),
                _buildInfoRow("Channel / Source", tx.ledger.channel, textPrimary, textSecondary, borderColor),
                if (tx.amountUsd != null && tx.amountUsd! > 0)
                  _buildInfoRow("USD Value", "\$${tx.amountUsd!.toStringAsFixed(2)} USD", const Color(0xFF10B981), textSecondary, borderColor, isBold: true),
                _buildCopyableRow(context, "Reference Code", tx.reference, textPrimary, textSecondary, borderColor),
                _buildCopyableRow(context, "Transaction ID", tx.id, textPrimary, textSecondary, borderColor, isLast: true),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ── 4. Quick Action Shortcuts ─────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Clipboard.setData(ClipboardData(text: tx.reference));
                    AppToast.showSuccess(context, "Reference code copied to clipboard!");
                  },
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text("Copy Ref", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textPrimary,
                    side: BorderSide(color: borderColor),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(RouteNames.transactions);
                    }
                  },
                  icon: const Icon(Icons.history_rounded, size: 16),
                  label: const Text("Done", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Context Card: Match Prediction ──────────────────────────────────────────

  // ── Context Card: Weekly Pro FUT Mystery Drop ──────────────────────────────
  Widget _buildWeeklyDropCard(
    BuildContext context,
    WeeklyRewardDropModel drop,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final isGold = drop.isGoldTier;
    final goldColor = isGold ? const Color(0xFFF59E0B) : const Color(0xFFE4E4E7);
    final wonDateStr = drop.claimedAt != null
        ? DateFormat('EEEE, MMM d, yyyy · h:mm a').format(drop.claimedAt!.toLocal())
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: goldColor.withValues(alpha: 0.45), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: goldColor.withValues(alpha: 0.12),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: goldColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.military_tech_rounded, color: goldColor, size: 20),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'WEEKLY PRO FUT CARD',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: goldColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: goldColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: goldColor.withValues(alpha: 0.5)),
                ),
                child: Text(
                  drop.chestTier,
                  style: TextStyle(
                    color: goldColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // OVR Rating & Card Summary
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: isGold
                        ? const [Color(0xFFF59E0B), Color(0xFFB45309)]
                        : const [Color(0xFF71717A), Color(0xFF3F3F46)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: Colors.white24),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${drop.card.ovrRating}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'monospace',
                        height: 1.0,
                      ),
                    ),
                    const Text(
                      'OVR',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      drop.card.rankTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (wonDateStr != null)
                      Text(
                        'Won: $wonDateStr',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Mini 6-Stat Grid
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _miniStat('ACC', '${drop.card.stats.acc}%', goldColor),
                _miniStat('WIN', '${drop.card.stats.win}', textPrimary),
                _miniStat('STR', '${drop.card.stats.str}', textPrimary),
                _miniStat('FIQ', '${drop.card.stats.fiq}', goldColor),
                _miniStat('PTS', '${drop.card.stats.pts}', textPrimary),
                _miniStat('MVP', '${drop.card.stats.mvp}', textPrimary),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // View Full FUT Card Modal Button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                WeeklyProDropDialog.show(context, drop);
              },
              icon: const Icon(Icons.style_rounded, size: 18),
              label: const Text(
                'VIEW MY FUT CARD',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 0.8,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: goldColor,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String val, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          val,
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF71717A),
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildPredictionCard(
    BuildContext context,
    PredictionDetail pred,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final statusColor = pred.status == 'WON'
        ? const Color(0xFF10B981)
        : (pred.status == 'LOST' ? const Color(0xFFEF4444) : const Color(0xFF38BDF8));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.sports_soccer_rounded, color: statusColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    "MATCH FIXTURE DETAILS",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  pred.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            pred.match,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "League: ${pred.league ?? 'Football Championship'}",
            style: TextStyle(fontSize: 12, color: textSecondary),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text("YOUR PICK", style: TextStyle(fontSize: 10, color: textSecondary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(pred.pick, style: const TextStyle(fontSize: 13.5, color: Color(0xFF38BDF8), fontWeight: FontWeight.w900)),
                  ],
                ),
                Container(width: 1, height: 28, color: const Color(0xFF334155)),
                Column(
                  children: [
                    Text("COINS COMMITTED", style: TextStyle(fontSize: 10, color: textSecondary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text("${pred.coinsStaked}", style: const TextStyle(fontSize: 13.5, color: Colors.white, fontWeight: FontWeight.w900)),
                  ],
                ),
                if (pred.coinsWon != null && pred.coinsWon! > 0) ...[
                  Container(width: 1, height: 28, color: const Color(0xFF334155)),
                  Column(
                    children: [
                      Text("COINS WON", style: TextStyle(fontSize: 10, color: textSecondary, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("+${pred.coinsWon}", style: const TextStyle(fontSize: 13.5, color: Color(0xFF10B981), fontWeight: FontWeight.w900)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Context Card: Streak Reward ─────────────────────────────────────────────
  Widget _buildStreakCard(
    StreakDetail streak,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF97316).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_fire_department_rounded, color: Color(0xFFF97316), size: 20),
              const SizedBox(width: 8),
              Text(
                "LOGIN STREAK REWARD",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            "Day ${streak.day} Claimed • Streak ${streak.streakCount} Days",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            streak.isVip ? "👑 VIP 2x Streak Multiplier applied!" : "Keep checking in daily to reach Day 7 jackpot rewards!",
            style: TextStyle(fontSize: 12, color: textSecondary),
          ),
        ],
      ),
    );
  }

  // ── Context Card: Spin Wheel ────────────────────────────────────────────────
  Widget _buildSpinCard(
    SpinDetail spin,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEAB308).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.casino_rounded, color: Color(0xFFEAB308), size: 20),
              const SizedBox(width: 8),
              Text(
                "SPIN WHEEL RESULT",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            spin.isVip ? "👑 VIP Gold Wheel Win" : "Wheel Sector Landed: ${spin.segment}",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary),
          ),
          if (spin.cashPendingIncrement != null && spin.cashPendingIncrement! > 0) ...[
            const SizedBox(height: 6),
            Text(
              "+\$${spin.cashPendingIncrement!.toStringAsFixed(2)} Real Cash added to Pending Payout!",
              style: const TextStyle(fontSize: 12, color: Color(0xFF10B981), fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }

  // ── Context Card: IAP Purchase ──────────────────────────────────────────────
  Widget _buildIapCard(
    IapDetail iap,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.credit_card_rounded, color: Color(0xFFA855F7), size: 20),
              const SizedBox(width: 8),
              Text(
                "IN-APP PURCHASE DETAILS",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            iap.packageName ?? "Coin Package Top-up",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            "Billing: ${iap.channel}",
            style: TextStyle(fontSize: 12, color: textSecondary),
          ),
        ],
      ),
    );
  }

  // ── Helper Row Builders ─────────────────────────────────────────────────────
  Widget _buildInfoRow(
    String label,
    String value,
    Color valueColor,
    Color labelColor,
    Color borderColor, {
    bool isBold = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: labelColor, fontWeight: FontWeight.w500)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                color: valueColor,
                fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyableRow(
    BuildContext context,
    String label,
    String value,
    Color valueColor,
    Color labelColor,
    Color borderColor, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: borderColor, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: labelColor, fontWeight: FontWeight.w500)),
          const SizedBox(width: 16),
          InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              Clipboard.setData(ClipboardData(text: value));
              AppToast.showSuccess(context, "$label copied!");
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value.length > 20 ? "${value.substring(0, 8)}...${value.substring(value.length - 6)}" : value,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: const Color(0xFF38BDF8),
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.copy_rounded, color: Color(0xFF38BDF8), size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Shimmer Skeleton View ───────────────────────────────────────────────────
  Widget _buildShimmerLoading(bool isDark, Color cardBg, Color borderColor) {
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF1A1A22) : const Color(0xFFE2E8F0),
      highlightColor: isDark ? const Color(0xFF282834) : const Color(0xFFF1F5F9),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              height: 240,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Error State View ────────────────────────────────────────────────────────
  Widget _buildErrorState(
    BuildContext context,
    WidgetRef ref,
    String error,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 48),
            const SizedBox(height: 16),
            Text(
              "Failed to load transaction",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              error,
              style: TextStyle(fontSize: 12, color: textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => ref.invalidate(transactionDetailProvider(transactionId)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.black),
              child: const Text("Retry", style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(TransactionDetailModel tx) {
    switch (tx.category) {
      case 'MARKETPLACE':
        final t = tx.title.toLowerCase();
        if (t.contains('shield') || t.contains('freeze')) return Icons.shield_rounded;
        if (t.contains('key') || t.contains('spin')) return Icons.key_rounded;
        if (t.contains('ai') || t.contains('analysis')) return Icons.auto_awesome_rounded;
        return Icons.shopping_bag_rounded;
      case 'REWARD':
        return Icons.local_fire_department_rounded;
      case 'WIN':
        return Icons.emoji_events_rounded;
      case 'STAKE':
        return Icons.sports_soccer_rounded;
      case 'PURCHASE':
        return Icons.account_balance_wallet_rounded;
      case 'EXCHANGE':
        return Icons.swap_horiz_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'MARKETPLACE':
        return const Color(0xFFF59E0B);
      case 'REWARD':
        return const Color(0xFFF97316);
      case 'WIN':
        return const Color(0xFF10B981);
      case 'STAKE':
        return const Color(0xFF38BDF8);
      case 'PURCHASE':
        return const Color(0xFFA855F7);
      case 'EXCHANGE':
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  }
