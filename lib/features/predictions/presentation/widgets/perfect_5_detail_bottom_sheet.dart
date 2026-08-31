import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_svg/flutter_svg.dart";
import "../../data/models/prediction_model.dart";
import "../../data/models/transaction_model.dart";

class Perfect5DetailBottomSheet extends StatelessWidget {
  final TransactionModel? tx;
  final PredictionModel? pred;

  const Perfect5DetailBottomSheet({super.key, this.tx, this.pred});

  static void show(BuildContext context, TransactionModel tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Perfect5DetailBottomSheet(tx: tx),
    );
  }

  static void showPrediction(BuildContext context, PredictionModel pred) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Perfect5DetailBottomSheet(pred: pred),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meta = (pred != null ? pred!.metadata : tx?.metadata) ?? {};
    final roomTitle = pred?.title ?? meta["roomTitle"]?.toString() ?? tx?.title ?? "Arena • Perfect 5";
    final roomSubtitle = pred?.subtitle ?? meta["roomSubtitle"]?.toString() ?? "5-Match Weekend Predictor";
    final dateRange = pred?.dateRange ?? meta["dateRange"]?.toString() ?? "Thu – Sun";
    final finalPayoutTime = pred?.finalPayoutTime ?? meta["finalPayoutTime"]?.toString() ?? meta["payoutTime"]?.toString() ?? "End of Round";
    final jackpotPrize = pred?.jackpotPrize ?? (meta["jackpotPrize"] as num?)?.toInt() ?? 1000;
    final coinsStaked = pred?.coinsStaked ?? (meta["coinsStaked"] as num?)?.toInt() ?? ((tx != null && tx!.coins < 0) ? -tx!.coins : 20);
    final rawFixtures = pred?.fixtures ?? (meta["fixtures"] as List<dynamic>?) ?? [];
    final rawLogos = pred?.clubLogos ?? (meta["clubLogos"] as List<dynamic>?) ?? [];
    final clubLogos = rawLogos.map((l) => l.toString()).toList();
    final picks = (meta["picks"] as Map<String, dynamic>?) ?? {};
    final gradeBreakdown = pred?.gradeBreakdown ?? (meta["gradeBreakdown"] as Map<String, dynamic>?) ?? {};
    final correctCount = pred?.correctCount ?? meta["correctCount"] as int?;

    final status = (pred?.status ?? tx?.status ?? "PENDING").toUpperCase();
    final isWon = status == "WON";
    final isLost = status == "LOST";

    final statusColor = isWon
        ? const Color(0xFF00D264)
        : isLost
            ? const Color(0xFFEF4444)
            : const Color(0xFFFFB800);

    final statusText = isWon
        ? "JACKPOT WON (1,000 COINS)"
        : isLost
            ? (correctCount != null ? "MISSED ($correctCount/5)" : "MISSED (0/5 – 4/5)")
            : "PENDING (IN PLAY)";

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0E0E11),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // Scrollable Content
            Flexible(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shrinkWrap: true,
                children: [
                  // Header Title Card
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF00D264).withValues(alpha: 0.15),
                          border: Border.all(color: const Color(0xFF00D264).withValues(alpha: 0.4)),
                        ),
                        child: const Center(
                          child: Icon(Icons.sports_soccer_rounded, color: Color(0xFF00D264), size: 26),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              roomTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              roomSubtitle,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // ── Hero Info Grid ──
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF18181B),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF27272A)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("ENTRY STAKE", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    SvgPicture.asset("assets/images/svg/coinicon.svg", width: 14, height: 14),
                                    const SizedBox(width: 4),
                                    Text("$coinsStaked Coins", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text("JACKPOT PRIZE", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    SvgPicture.asset("assets/images/svg/coinicon.svg", width: 14, height: 14),
                                    const SizedBox(width: 4),
                                    Text("+$jackpotPrize Coins", style: const TextStyle(color: Color(0xFF00D264), fontWeight: FontWeight.w900, fontSize: 14)),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(color: Color(0xFF27272A), height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("DATE & ROUND", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                                const SizedBox(height: 4),
                                Text(dateRange, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 12)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                statusText,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 11,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ── 5 Match Predictions Section ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "YOUR 5 PREDICTION PICKS",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                      if (clubLogos.isNotEmpty) _buildStackedClubBadges(clubLogos),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (rawFixtures.isNotEmpty)
                    ...rawFixtures.asMap().entries.map((fEntry) {
                      final idx = fEntry.key + 1;
                      final f = fEntry.value as Map<String, dynamic>;
                      final home = f["homeTeam"]?.toString() ?? "Home Team";
                      final away = f["awayTeam"]?.toString() ?? "Away Team";
                      final homeLogo = f["homeLogo"]?.toString();
                      final awayLogo = f["awayLogo"]?.toString();
                      final league = f["league"]?.toString() ?? "Match $idx";
                      final matchTime = f["matchTime"]?.toString() ?? "";
                      final fId = f["id"]?.toString() ?? f["fixtureId"]?.toString() ?? "$idx";
                      final userPick = picks[fId] ?? f["userPick"] ?? "HOME";
                      final pickLabel = userPick == "HOME" ? "$home Win" : userPick == "AWAY" ? "$away Win" : "Draw (X)";

                      // Check grade if available
                      final grade = gradeBreakdown[fId] as Map<String, dynamic>?;
                      final isCorrect = grade != null ? grade["isCorrect"] == true : null;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141418),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isCorrect == true
                                ? const Color(0xFF00D264).withValues(alpha: 0.5)
                                : isCorrect == false
                                    ? const Color(0xFFEF4444).withValues(alpha: 0.4)
                                    : const Color(0xFF27272A),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  league,
                                  style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  matchTime,
                                  style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      if (homeLogo != null && homeLogo.isNotEmpty)
                                        CachedNetworkImage(
                                          imageUrl: homeLogo,
                                          width: 20,
                                          height: 20,
                                          errorWidget: (context, url, err) => const Icon(Icons.sports_soccer, size: 20, color: Colors.white54),
                                        )
                                      else
                                        const Icon(Icons.sports_soccer, size: 20, color: Colors.white54),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          home,
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.5),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Text("vs", style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          away,
                                          textAlign: TextAlign.end,
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.5),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      if (awayLogo != null && awayLogo.isNotEmpty)
                                        CachedNetworkImage(
                                          imageUrl: awayLogo,
                                          width: 20,
                                          height: 20,
                                          errorWidget: (context, url, err) => const Icon(Icons.sports_soccer, size: 20, color: Colors.white54),
                                        )
                                      else
                                        const Icon(Icons.sports_soccer, size: 20, color: Colors.white54),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Pick Outcome Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: (isCorrect == true
                                        ? const Color(0xFF00D264)
                                        : isCorrect == false
                                            ? const Color(0xFFEF4444)
                                            : const Color(0xFFF59E0B))
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: (isCorrect == true
                                          ? const Color(0xFF00D264)
                                          : isCorrect == false
                                              ? const Color(0xFFEF4444)
                                              : const Color(0xFFF59E0B))
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isCorrect == true
                                        ? Icons.check_circle_rounded
                                        : isCorrect == false
                                            ? Icons.cancel_rounded
                                            : Icons.check_circle_outline_rounded,
                                    color: isCorrect == true
                                        ? const Color(0xFF00D264)
                                        : isCorrect == false
                                            ? const Color(0xFFEF4444)
                                            : const Color(0xFFF59E0B),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Your Pick: $pickLabel",
                                    style: TextStyle(
                                      color: isCorrect == true
                                          ? const Color(0xFF00D264)
                                          : isCorrect == false
                                              ? const Color(0xFFEF4444)
                                              : const Color(0xFFF59E0B),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    })
                  else ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF18181B),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF27272A)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: picks.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Match Pick (${entry.key}):", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                Text(entry.value.toString(), style: const TextStyle(color: Color(0xFF00D264), fontWeight: FontWeight.bold, fontSize: 12)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // Settlement Rule Note
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF27272A)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded, color: Color(0xFFFFB800), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Results settle immediately after the round final match ($finalPayoutTime). Score 5/5 to take home the 1,000 Coins Jackpot!",
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 11,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Close Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF27272A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).pop();
                      },
                      child: const Text("Close", style: TextStyle(fontWeight: FontWeight.bold)),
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

  Widget _buildStackedClubBadges(List<String> logos) {
    if (logos.isEmpty) return const SizedBox();
    final displayLogos = logos.take(6).toList();

    return SizedBox(
      height: 28,
      width: (displayLogos.length * 18.0) + 10,
      child: Stack(
        children: displayLogos.asMap().entries.map((entry) {
          final idx = entry.key;
          final url = entry.value;

          return Positioned(
            left: idx * 18.0,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1C1C20),
                border: Border.all(color: const Color(0xFF27272A), width: 1.5),
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, err) => const Icon(Icons.sports_soccer, size: 14, color: Colors.white54),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
