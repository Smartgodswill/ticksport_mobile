import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/providers/user_status_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../config/routes/route_names.dart';
import '../providers/leaderboard_provider.dart';
import '../../data/models/leaderboard_model.dart';

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  String _selectedCategory = "predictions"; // 'predictions' | 'coins'

  String _maskName(String name) {
    if (name.contains("@")) {
      final parts = name.split("@");
      final userPart = parts[0];
      if (userPart.length > 4) {
        return "${userPart.substring(0, 2)}***${userPart.substring(userPart.length - 2)}";
      }
      return name;
    }
    if (name.length > 5) {
      return "${name.substring(0, 2)}***${name.substring(name.length - 2)}";
    }
    return name;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF09090B) : const Color(0xFFF4F6F9);
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderColor = isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);

    final statusAsync = ref.watch(userStatusProvider);
    final coinBalance = statusAsync.valueOrNull?.coinBalance ?? 0;
    final leaderboardAsync = ref.watch(weeklyLeaderboardProvider(_selectedCategory));
    final isCoinsCategory = _selectedCategory == "coins";

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "Weekly Leaderboard",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        automaticallyImplyLeading: true,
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
                    color: isDark ? Colors.white12 : Colors.black12,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      "assets/images/svg/coinicon.svg",
                      width: 16,
                      height: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "$coinBalance",
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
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
            // ── Category Switcher (Predictions vs Top Coins) ────────────
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF14151D) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black12,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildPillTab(
                      cat: "predictions",
                      icon: Icons.track_changes_rounded,
                      label: "Top Predictors",
                      isDark: isDark,
                      textSecondary: textSecondary,
                    ),
                  ),
                  Expanded(
                    child: _buildPillTab(
                      cat: "coins",
                      icon: Icons.monetization_on_rounded,
                      label: "Top Coin Earners",
                      isDark: isDark,
                      textSecondary: textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // ── Standings Body ──────────────────────────────────────────
            Expanded(
              child: leaderboardAsync.when(
                loading: () => _buildShimmer(isDark),
                error: (e, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                      const SizedBox(height: 12),
                      const Text("Failed to load standings"),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(weeklyLeaderboardProvider(_selectedCategory)),
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                ),
                data: (data) {
                  final topThree = data.topThree;
                  final standings = data.standings;
                  final userStanding = data.userStanding;
                  final isUserRanked = userStanding != null && userStanding.score > 0;

                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(weeklyLeaderboardProvider(_selectedCategory));
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                      children: [
                        // ── 1. Top Podium Hub Card (Liquid Glass) ──────
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF13141C) : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.06),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Reset Pill Header (Liquid Glass)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1C1D26) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black12,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.timer_outlined,
                                      size: 14,
                                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Weekly Leaders • ${data.timeRemainingFormatted}",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Top 3 Visual Podium
                              if (topThree.isNotEmpty)
                                _buildModernPodium(topThree, isCoinsCategory, isDark)
                              else
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 24),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.workspace_premium_outlined,
                                        size: 44,
                                        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "No Results Settled This Week",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Be the first to predict matches and lead Sunday's prize podium!",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 12, color: textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // ── 2. User Status Banner (Liquid Glass) ───────
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF13141C) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isUserRanked
                                  ? (isDark ? Colors.white.withValues(alpha: 0.15) : Colors.black26)
                                  : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black12),
                              width: 1.2,
                            ),
                          ),
                          child: isUserRanked
                              ? Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF59E0B),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        "#${userStanding.rank}",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 12,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "YOUR CURRENT STANDING",
                                            style: TextStyle(
                                              color: textSecondary,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                          Text(
                                            isCoinsCategory
                                                ? "+${userStanding.score} Coins Won"
                                                : "${userStanding.score} Correct Wins",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                              color: textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (userStanding.prizePreview != null && userStanding.prizePreview != "—")
                                      Text(
                                        userStanding.prizePreview!,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFF59E0B),
                                        ),
                                      ),
                                  ],
                                )
                              : Text(
                                  isCoinsCategory
                                      ? "You're not on the leaderboard yet. Win coins to rank and earn weekly prizes."
                                      : "You're not on the leaderboard yet. Predict matches correctly to rank and earn rewards.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: textSecondary,
                                    height: 1.3,
                                  ),
                                ),
                        ),

                        const SizedBox(height: 18),

                        // ── 3. Standings List Header ───────────────────
                        if (standings.isNotEmpty) ...[
                          Text(
                            "STANDINGS DIRECTORY",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Standings Rows
                          ...standings.map((entry) {
                            final isUser = entry.userId == userStanding?.userId;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: isUser
                                    ? (isDark ? const Color(0xFF1B1D28) : const Color(0xFFF0FDF4))
                                    : (isDark ? const Color(0xFF13141C) : Colors.white),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isUser
                                      ? (isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black26)
                                      : (isDark ? Colors.white.withValues(alpha: 0.08) : borderColor),
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 30,
                                    child: Text(
                                      "#${entry.rank}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                        color: entry.rank <= 3 ? const Color(0xFFF59E0B) : textSecondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: Colors.white.withValues(alpha: isDark ? 0.08 : 0.06),
                                    child: Text(
                                      entry.displayName.isNotEmpty ? entry.displayName[0].toUpperCase() : "P",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        color: textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _maskName(entry.displayName),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: isDark ? 0.06 : 0.04),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: isDark ? 0.1 : 0.08),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (isCoinsCategory) ...[
                                          SvgPicture.asset("assets/images/svg/coinicon.svg", width: 14, height: 14),
                                          const SizedBox(width: 5),
                                          Text(
                                            "+${entry.score}",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 12,
                                              color: Color(0xFFF59E0B),
                                            ),
                                          ),
                                        ] else ...[
                                          Text(
                                            "${entry.score} Wins",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 12,
                                              color: textPrimary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPillTab({
    required String cat,
    required IconData icon,
    required String label,
    required bool isDark,
    required Color textSecondary,
  }) {
    final isSelected = _selectedCategory == cat;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = cat),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF222430) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? (isDark ? Colors.white : Colors.black) : textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? (isDark ? Colors.white : Colors.black) : textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top Podium Layout (Liquid Glass & Clean Rings) ───────────────────────────
  Widget _buildModernPodium(
    List<LeaderboardEntryModel> topThree,
    bool isCoinsCategory,
    bool isDark,
  ) {
    final first = topThree.isNotEmpty ? topThree[0] : null;
    final second = topThree.length > 1 ? topThree[1] : null;
    final third = topThree.length > 2 ? topThree[2] : null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // 2nd Place (Left)
        if (second != null)
          Expanded(
            child: _ModernPodiumPillar(
              entry: second,
              rank: 2,
              medalLabel: "2",
              ringColor: const Color(0xFFCBD5E1),
              avatarBg: const Color(0xFF1E293B),
              isCoinsCategory: isCoinsCategory,
              isDark: isDark,
            ),
          )
        else
          const Spacer(),

        const SizedBox(width: 10),

        // 1st Place (Center - Elevated)
        if (first != null)
          Expanded(
            child: _ModernPodiumPillar(
              entry: first,
              rank: 1,
              medalLabel: "1",
              ringColor: const Color(0xFFF59E0B),
              avatarBg: const Color(0xFF78350F),
              isCoinsCategory: isCoinsCategory,
              isDark: isDark,
              isChampion: true,
            ),
          ),

        const SizedBox(width: 10),

        // 3rd Place (Right)
        if (third != null)
          Expanded(
            child: _ModernPodiumPillar(
              entry: third,
              rank: 3,
              medalLabel: "3",
              ringColor: const Color(0xFFD97706),
              avatarBg: const Color(0xFF451A03),
              isCoinsCategory: isCoinsCategory,
              isDark: isDark,
            ),
          )
        else
          const Spacer(),
      ],
    );
  }

  Widget _buildShimmer(bool isDark) {
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF1C1D26) : Colors.grey.shade300,
      highlightColor: isDark ? const Color(0xFF282A36) : Colors.grey.shade100,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(height: 160, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24))),
          const SizedBox(height: 16),
          Container(height: 52, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
          const SizedBox(height: 16),
          ...List.generate(
            4,
            (_) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              height: 52,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Modern Podium Pillar ──────────────────────────────────────────────────────
class _ModernPodiumPillar extends StatelessWidget {
  final LeaderboardEntryModel entry;
  final int rank;
  final String medalLabel;
  final Color ringColor;
  final Color avatarBg;
  final bool isCoinsCategory;
  final bool isDark;
  final bool isChampion;

  const _ModernPodiumPillar({
    required this.entry,
    required this.rank,
    required this.medalLabel,
    required this.ringColor,
    required this.avatarBg,
    required this.isCoinsCategory,
    required this.isDark,
    this.isChampion = false,
  });

  String _maskName(String name) {
    if (name.contains("@")) {
      final parts = name.split("@");
      final userPart = parts[0];
      if (userPart.length > 4) {
        return "${userPart.substring(0, 2)}***${userPart.substring(userPart.length - 2)}";
      }
      return name;
    }
    if (name.length > 5) {
      return "${name.substring(0, 2)}***${name.substring(name.length - 2)}";
    }
    return name;
  }

  @override
  Widget build(BuildContext context) {
    final avatarSize = isChampion ? 66.0 : 54.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Masked User Name
        Text(
          _maskName(entry.displayName),
          style: TextStyle(
            fontSize: isChampion ? 12 : 11,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white70 : Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),

        // Stack with Avatar Circle + Medal Badge at bottom
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            _buildUserAvatar(
              avatarUrl: entry.avatarUrl,
              displayName: entry.displayName,
              size: avatarSize,
              ringColor: ringColor,
              fallbackBg: avatarBg,
              borderWidth: isChampion ? 2.5 : 1.8,
            ),

            // Medal Ribbon Badge
            Positioned(
              bottom: -9,
              child: Container(
                width: isChampion ? 24 : 20,
                height: isChampion ? 24 : 20,
                decoration: BoxDecoration(
                  color: ringColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? const Color(0xFF13141C) : Colors.white,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  medalLabel,
                  style: TextStyle(
                    fontSize: isChampion ? 11 : 9.5,
                    fontWeight: FontWeight.w900,
                    color: rank == 1 ? Colors.black : Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildUserAvatar({
    required String? avatarUrl,
    required String displayName,
    required double size,
    required Color ringColor,
    required Color fallbackBg,
    double borderWidth = 2.0,
  }) {
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : "P";
    final hasUrl = avatarUrl != null && avatarUrl.trim().isNotEmpty;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: ringColor.withValues(alpha: 0.25),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipOval(
        child: hasUrl
            ? CachedNetworkImage(
                imageUrl: avatarUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildFallbackAvatar(initial, fallbackBg, size),
                errorWidget: (context, url, err) => _buildFallbackAvatar(initial, fallbackBg, size),
              )
            : _buildFallbackAvatar(initial, fallbackBg, size),
      ),
    );
  }

  Widget _buildFallbackAvatar(String initial, Color bg, double size) {
    return Container(
      color: bg,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: Colors.white,
          fontSize: size * 0.42,
        ),
      ),
    );
  }
}
