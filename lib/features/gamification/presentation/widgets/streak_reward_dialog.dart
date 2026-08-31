import "dart:async";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/theme/app_text_styles.dart";
import "../providers/streak_provider.dart";

class StreakRewardDialog extends ConsumerStatefulWidget {
  const StreakRewardDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => const StreakRewardDialog(),
    );
  }

  @override
  ConsumerState<StreakRewardDialog> createState() => _StreakRewardDialogState();
}

class _StreakRewardDialogState extends ConsumerState<StreakRewardDialog> {
  bool _isClaiming = false;
  String? _successMessage;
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
      if (mounted) {
        setState(() {
          _isClaiming = false;
          _successMessage = res?["message"] ?? "Claimed +$rewardCoins coins for today!";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isClaiming = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll("Exception: ", "")),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final streakAsync = ref.watch(streakStatusProvider);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141418) : Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.12 : 0.08),
              blurRadius: 32,
              spreadRadius: 2,
            ),
          ],
        ),
        child: streakAsync.when(
          loading: () => const SizedBox(
            height: 260,
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFFF59E0B)),
            ),
          ),
          error: (e, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 44),
              const SizedBox(height: 12),
              const Text("Could not load streak status"),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Close"),
              ),
            ],
          ),
          data: (status) {
            final days = status.days;
            final currentStreak = status.currentStreak;
            final canClaim = status.canClaimToday && _successMessage == null;
            final cycleDay = status.activeCycleDay.clamp(1, 7);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF97316).withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xFFF97316),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "$currentStreak Day Streak",
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                              ),
                            ),
                            Text(
                              status.claimedToday
                                  ? "Claimed today. Next reward in 24h"
                                  : "Claim your daily login reward!",
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Shield Badge
                if (status.streakFreezeTokens > 0)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shield_rounded, size: 14, color: Color(0xFF38BDF8)),
                        const SizedBox(width: 6),
                        Text(
                          "${status.streakFreezeTokens} Streak Shield Active",
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF38BDF8),
                          ),
                        ),
                      ],
                    ),
                  ),

                // 7 Days Grid
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: days.map((dayReward) {
                    final isToday = dayReward.day == cycleDay;
                    final isCompleted = dayReward.status == "COMPLETED";
                    final isDay7 = dayReward.day == 7;

                    Color cardBg;
                    Color borderCol;

                    if (isCompleted) {
                      cardBg = isDark ? const Color(0xFF0F1B14) : const Color(0xFFECFDF5);
                      borderCol = const Color(0xFF10B981).withValues(alpha: 0.4);
                    } else if (isToday && canClaim) {
                      cardBg = isDark ? const Color(0xFF241A0E) : const Color(0xFFFEF3C7);
                      borderCol = const Color(0xFFF59E0B);
                    } else {
                      cardBg = isDark ? const Color(0xFF1B1B20) : const Color(0xFFF8FAFC);
                      borderCol = isDark ? const Color(0xFF2C2C32) : const Color(0xFFE2E8F0);
                    }

                    return Container(
                      width: isDay7 ? double.infinity : 68,
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: isDay7 ? 12 : 4),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: borderCol,
                          width: (isToday && canClaim) ? 1.5 : 1,
                        ),
                      ),
                      child: isDay7
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B), size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Day 7 Jackpot (Spins + Shield)",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  "+${dayReward.coins}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFF59E0B),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "Day ${dayReward.day}",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: isCompleted
                                        ? const Color(0xFF10B981)
                                        : isToday
                                            ? const Color(0xFFF59E0B)
                                            : (isDark ? Colors.white60 : Colors.black54),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (isCompleted)
                                  const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 16)
                                else if (isToday && canClaim)
                                  SvgPicture.asset("assets/images/svg/coinicon.svg", width: 16, height: 16)
                                else
                                  Icon(Icons.lock_outline_rounded, color: isDark ? Colors.white24 : Colors.black26, size: 15),
                                const SizedBox(height: 4),
                                Text(
                                  "+${dayReward.coins}",
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: isCompleted
                                        ? const Color(0xFF10B981)
                                        : isToday
                                            ? const Color(0xFFF59E0B)
                                            : (isDark ? Colors.white70 : Colors.black87),
                                  ),
                                ),
                              ],
                            ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 18),

                // Success Message or Claim Button
                if (_successMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      _successMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  )
                else if (canClaim)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isClaiming ? null : () => _handleClaim(status.todayReward.coins),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 4,
                      ),
                      child: _isClaiming
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                            )
                          : Text(
                              "Claim +${status.todayReward.coins} Coins",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.3,
                              ),
                            ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Checked In • Next reward in $_timeUntilReset",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
