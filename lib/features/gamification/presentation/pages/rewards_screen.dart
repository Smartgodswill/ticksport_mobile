import "dart:async";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";

import "../../../../core/providers/user_status_provider.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/theme/app_text_styles.dart";
import "../../../../core/widgets/app_toast.dart";
import "../providers/streak_provider.dart";
import "../../data/models/streak_model.dart";

class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  bool _isClaiming = false;
  Timer? _countdownTimer;
  String _timeUntilReset = "Calculating...";

  @override
  void initState() {
    super.initState();
    _updateCountdown();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _updateCountdown() {
    final now = DateTime.now().toUtc();
    final nextMidnight = DateTime.utc(now.year, now.month, now.day + 1);
    final diff = nextMidnight.difference(now);

    if (diff.isNegative) {
      if (mounted) setState(() => _timeUntilReset = "00:00:00");
      return;
    }

    final hours = diff.inHours.toString().padLeft(2, "0");
    final minutes = (diff.inMinutes % 60).toString().padLeft(2, "0");
    final seconds = (diff.inSeconds % 60).toString().padLeft(2, "0");

    if (mounted) {
      setState(() {
        _timeUntilReset = "${hours}h ${minutes}m ${seconds}s";
      });
    }
  }

  void _handleClaim(int rewardCoins) async {
    setState(() => _isClaiming = true);
    try {
      final res = await ref.read(streakActionProvider.notifier).claimReward();
      ref.invalidate(streakStatusProvider);
      ref.invalidate(userStatusProvider);
      if (mounted) {
        setState(() => _isClaiming = false);
        final msg = res?["message"] ?? "Claimed +$rewardCoins coins for today!";
        AppToast.showSuccess(context, msg, title: "Streak Reward Claimed");
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isClaiming = false);
        AppToast.showError(
          context,
          e.toString().replaceAll("Exception: ", ""),
        );
      }
    }
  }

  void _showRewardVaultDialog(BuildContext context, int balance) {
    HapticFeedback.lightImpact();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.of(ctx).padding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkElevated : const Color(0xFFE4E4E7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : const Color(0xFFD4D4D8),
                    ),
                  ),
                  child: Icon(
                    Icons.savings_rounded,
                    color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Cashback & Reward Vault",
                        style: AppTextStyles.titleMedium.copyWith(
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Current Balance: +$balance Coins",
                        style: TextStyle(
                          color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF52525B),
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkElevated : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                children: [
                  _buildVaultPerkRow(
                    icon: Icons.card_giftcard_rounded,
                    title: "Digital Gift Cards",
                    subtitle: "Redeemable soon for Amazon, Apple, and Airtime cards.",
                    isDark: isDark,
                  ),
                  const SizedBox(height: 14),
                  _buildVaultPerkRow(
                    icon: Icons.diamond_rounded,
                    title: "VIP Subscription Discounts",
                    subtitle: "Use accumulated vault coins to unlock Pro discounts.",
                    isDark: isDark,
                  ),
                  const SizedBox(height: 14),
                  _buildVaultPerkRow(
                    icon: Icons.auto_graph_rounded,
                    title: "Compounding Growth",
                    subtitle: "Check in daily to build compounding streak bonus multipliers.",
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Got it",
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVaultPerkRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    final silverColor = isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A);
    final iconBg = isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: silverColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final statusAsync = ref.watch(userStatusProvider);
    final streakAsync = ref.watch(streakStatusProvider);
    final cashbackBalance = statusAsync.valueOrNull?.cashbackBalance ??
        streakAsync.valueOrNull?.cashbackBalance ??
        0;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "Rewards",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        automaticallyImplyLeading: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => _showRewardVaultDialog(context, cashbackBalance),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkElevated : const Color(0xFFE4E4E7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : const Color(0xFFD4D4D8),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.savings_rounded,
                      size: 15,
                      color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "+$cashbackBalance Vault",
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                        letterSpacing: 0.1,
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
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(streakStatusProvider);
            ref.invalidate(userStatusProvider);
          },
          child: streakAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.brandBlue),
            ),
            error: (e, _) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    "Could not load streak status",
                    style: AppTextStyles.titleMedium.copyWith(color: textPrimary),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(streakStatusProvider),
                    child: const Text("Retry"),
                  ),
                ],
              ),
            ),
            data: (status) {
              final days = status.days;
              final currentStreak = status.currentStreak;
              final canClaim = status.canClaimToday;
              final todayRewardCoins = status.todayReward.coins;
              final cycleDay = status.activeCycleDay.clamp(1, 7);
              final progressPercent = (cycleDay / 7.0).clamp(0.0, 1.0);

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  // ── 1. Hero Streak Hub ────────────────────────────────────
                  _HeroStreakHub(
                    currentStreak: currentStreak,
                    progressPercent: progressPercent,
                    canClaim: canClaim,
                    timeUntilReset: _timeUntilReset,
                    streakFreezeTokens: status.streakFreezeTokens,
                    isDark: isDark,
                  ),

                  const SizedBox(height: 12),

                  // ── 2. Persistent Silver Reward Vault Card ─────────────────
                  _RewardVaultCard(
                    cashbackBalance: cashbackBalance,
                    isDark: isDark,
                    onTap: () => _showRewardVaultDialog(context, cashbackBalance),
                  ),

                  const SizedBox(height: 20),

                  // ── 3. 7-Day Reward Journey ───────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "7-DAY REWARD JOURNEY",
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: textSecondary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkElevated : const Color(0xFFE4E4E7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : const Color(0xFFD4D4D8),
                          ),
                        ),
                        child: Text(
                          "Day $cycleDay of 7",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Bento Grid of Days 1 to 6 (3x2)
                  Row(
                    children: days.take(3).map((d) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _RewardNodeCard(
                            dayReward: d,
                            activeCycleDay: cycleDay,
                            isDark: isDark,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: days.skip(3).take(3).map((d) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _RewardNodeCard(
                            dayReward: d,
                            activeCycleDay: cycleDay,
                            isDark: isDark,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),

                  // Day 7 VIP Grand Reward Card
                  if (days.length >= 7)
                    _Day7GrandRewardCard(
                      dayReward: days[6],
                      isDark: isDark,
                      isToday: cycleDay == 7,
                    ),

                  const SizedBox(height: 20),

                  // ── 4. Claim Action Center ─────────────────────────────────
                  if (canClaim)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isClaiming ? null : () => _handleClaim(todayRewardCoins),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
                          foregroundColor: isDark ? Colors.black : Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isClaiming
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: isDark ? Colors.black : Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    "assets/images/svg/coinicon.svg",
                                    width: 18,
                                    height: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      "Claim Day $cycleDay (+$todayRewardCoins Coins)",
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.2,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F1E16) : const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF10B981).withValues(alpha: isDark ? 0.35 : 0.4),
                          width: 1.1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 18),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              "Checked In for Today • Next in $_timeUntilReset",
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF10B981),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 26),

                  // ── 5. How Daily Streaks & Vault Work ─────────────────────
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 15,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "HOW STREAKS & VAULT WORK",
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Note Form Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StreakNoteItem(
                          icon: Icons.bolt_rounded,
                          title: "Daily Boost",
                          description:
                              "Open the app every 24 hours to claim escalating coin rewards and build your streak.",
                          isDark: isDark,
                        ),
                        Divider(
                          height: 20,
                          thickness: 1,
                          color: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
                        ),
                        _StreakNoteItem(
                          icon: Icons.military_tech_rounded,
                          title: "Day 7 Grand Jackpot",
                          description:
                              "Reach Day 7 to unlock bonus jackpot coins, free lucky spins, and streak shields.",
                          isDark: isDark,
                        ),
                        Divider(
                          height: 20,
                          thickness: 1,
                          color: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
                        ),
                        _StreakNoteItem(
                          icon: Icons.savings_rounded,
                          title: "Cashback & Reward Vault",
                          description:
                              "Streak rewards and match cashback compound in your vault, redeemable soon for gift cards & perks.",
                          isDark: isDark,
                        ),
                        Divider(
                          height: 20,
                          thickness: 1,
                          color: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
                        ),
                        _StreakNoteItem(
                          icon: Icons.shield_rounded,
                          title: "Freeze Shield Protection",
                          description:
                              "If you miss a day, an active Streak Shield automatically prevents your progress from resetting.",
                          isDark: isDark,
                        ),
                        Divider(
                          height: 20,
                          thickness: 1,
                          color: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
                        ),
                        _StreakNoteItem(
                          icon: Icons.refresh_rounded,
                          title: "Reset Rule",
                          description:
                              "Missing a check-in without an active shield resets your streak back to Day 1. Stay consistent!",
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Hero Streak Hub Widget ───────────────────────────────────────────────────
class _HeroStreakHub extends StatelessWidget {
  final int currentStreak;
  final double progressPercent;
  final bool canClaim;
  final String timeUntilReset;
  final int streakFreezeTokens;
  final bool isDark;

  const _HeroStreakHub({
    required this.currentStreak,
    required this.progressPercent,
    required this.canClaim,
    required this.timeUntilReset,
    required this.streakFreezeTokens,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  AppColors.darkElevated,
                  AppColors.darkSurface,
                ]
              : [
                  const Color(0xFFF8FAFC),
                  Colors.white,
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Radial Streak Meter with persistent silver/flame styling
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: CircularProgressIndicator(
                      value: progressPercent,
                      strokeWidth: 4.5,
                      backgroundColor: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkElevated : const Color(0xFFE4E4E7),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : const Color(0xFFD4D4D8),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.local_fire_department_rounded,
                        color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "$currentStreak",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: textPrimary,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          currentStreak == 1 ? "Day Streak" : "Days Streak",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: textPrimary,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (canClaim)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkElevated : const Color(0xFFE4E4E7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : const Color(0xFFD4D4D8),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "✨ Reward ready to claim!",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFF10B981).withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.timer_outlined, size: 12, color: Color(0xFF10B981)),
                            const SizedBox(width: 4),
                            Text(
                              "Next check-in unlocks in $timeUntilReset",
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (streakFreezeTokens > 0) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkElevated : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.shield_rounded,
                    size: 14,
                    color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF475569),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "$streakFreezeTokens Streak Shield Active (Protected)",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Persistent Silver Reward Vault Card ──────────────────────────────────────
class _RewardVaultCard extends StatelessWidget {
  final int cashbackBalance;
  final bool isDark;
  final VoidCallback onTap;

  const _RewardVaultCard({
    required this.cashbackBalance,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    AppColors.darkElevated,
                    AppColors.darkSurface,
                  ]
                : [
                    const Color(0xFFF8FAFC),
                    Colors.white,
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkElevated : const Color(0xFFE4E4E7),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : const Color(0xFFD4D4D8),
                ),
              ),
              child: Icon(
                Icons.savings_rounded,
                color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A),
                size: 22,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'CASHBACK VAULT',
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.info_outline_rounded,
                        color: textSecondary,
                        size: 13,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '+$cashbackBalance Cashback Coins',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Compounding streak earnings • Gift cards soon',
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.black12,
                  width: 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_clock_rounded,
                    size: 12,
                    color: isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Redeem Soon',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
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

// ── Reward Node Card (Days 1–6) ─────────────────────────────────────────────────
class _RewardNodeCard extends StatelessWidget {
  final StreakDayReward dayReward;
  final int activeCycleDay;
  final bool isDark;

  const _RewardNodeCard({
    required this.dayReward,
    required this.activeCycleDay,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = dayReward.status == "COMPLETED";
    final isAvailable = dayReward.status == "AVAILABLE" || dayReward.day == activeCycleDay;

    Color bgCol;
    Color borderCol;
    Widget statusIcon;

    if (isCompleted) {
      bgCol = isDark ? const Color(0xFF0D1D15) : const Color(0xFFECFDF5);
      borderCol = const Color(0xFF10B981).withValues(alpha: 0.45);
      statusIcon = const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 20);
    } else if (isAvailable) {
      bgCol = isDark ? AppColors.darkElevated : Colors.white;
      borderCol = isDark ? Colors.white70 : Colors.black87;
      statusIcon = Icon(
        Icons.stars_rounded,
        color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A),
        size: 20,
      );
    } else {
      bgCol = isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC);
      borderCol = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
      statusIcon = Icon(
        Icons.lock_outline_rounded,
        color: isDark ? Colors.white30 : Colors.black26,
        size: 18,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: bgCol,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderCol, width: 1.1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Day ${dayReward.day}",
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: isCompleted
                  ? const Color(0xFF10B981)
                  : isAvailable
                      ? (isDark ? Colors.white : Colors.black)
                      : (isDark ? Colors.white60 : Colors.black54),
            ),
          ),
          const SizedBox(height: 6),
          statusIcon,
          const SizedBox(height: 6),
          Text(
            "+${dayReward.coins}",
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: isCompleted
                  ? const Color(0xFF10B981)
                  : isAvailable
                      ? (isDark ? Colors.white : Colors.black)
                      : (isDark ? Colors.white54 : Colors.black45),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Day 7 Grand Reward VIP Card ────────────────────────────────────────────────
class _Day7GrandRewardCard extends StatelessWidget {
  final StreakDayReward dayReward;
  final bool isDark;
  final bool isToday;

  const _Day7GrandRewardCard({
    required this.dayReward,
    required this.isDark,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = dayReward.status == "COMPLETED";

    Color bg;
    Color border;
    if (isCompleted) {
      bg = isDark ? const Color(0xFF0F1B14) : const Color(0xFFECFDF5);
      border = const Color(0xFF10B981);
    } else {
      bg = isDark ? AppColors.darkElevated : const Color(0xFFF8FAFC);
      border = isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.military_tech_rounded,
              color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A),
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Day 7 Grand Jackpot",
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white : Colors.black,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "TODAY",
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.black : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  "200 Coins + 1 Free Spin + 1 Shield",
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : const Color(0xFFE4E4E7),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : const Color(0xFFD4D4D8),
              ),
            ),
            child: Text(
              "+200",
              style: TextStyle(
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Streak Note Form Item Widget ──────────────────────────────────────────────
class _StreakNoteItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isDark;

  const _StreakNoteItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final silverColor = isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A);
    final iconBg = isDark ? AppColors.darkElevated : const Color(0xFFE4E4E7);
    final borderCol = isDark ? AppColors.darkBorder : const Color(0xFFD4D4D8);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 2),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderCol, width: 1),
          ),
          child: Icon(
            icon,
            color: silverColor,
            size: 15,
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
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
