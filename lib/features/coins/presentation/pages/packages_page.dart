import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "../../../../core/constants/api_constants.dart";
import "../../../../core/network/dio_client.dart";
import "../../../../core/providers/user_status_provider.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/widgets/app_toast.dart";
import "../../../iap/iap_provider.dart";
import "../../data/datasources/coins_datasource.dart";
import "../providers/coins_provider.dart";

class PackagesPage extends ConsumerStatefulWidget {
  const PackagesPage({super.key});

  @override
  ConsumerState<PackagesPage> createState() => _PackagesPageState();
}

class _PackagesPageState extends ConsumerState<PackagesPage> {
  int _activeTab = 0; // 0 = VIP Membership, 1 = Credit Packs
  String? _selectedId;
  String _selectedSubPlan = "monthly"; // monthly | yearly
  bool _isSimulating = false;

  Future<void> _simulatePurchaseDebug(String packageId) async {
    setState(() => _isSimulating = true);
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.post(ApiConstants.coinVerifyIap, data: {
        "productId": packageId,
        "purchaseToken": 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
        "orderId": 'mock_order_${DateTime.now().millisecondsSinceEpoch}',
        "platform": "google_play",
      });
      if (res.data["success"] == true) {
        if (mounted) {
          AppToast.showSuccess(context, res.data["message"] ?? "Purchase verified! Credits added.");
          ref.read(userStatusProvider.notifier).refresh();
          Navigator.of(context).maybePop();
        }
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, "Purchase failed: \$e");
      }
    } finally {
      if (mounted) setState(() => _isSimulating = false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final packages = await ref.read(packagesProvider.future);
      final ids = packages.map((p) => p.id).toSet();
      await ref.read(iapNotifierProvider.notifier).loadProducts(ids);
    });
  }

  @override
  Widget build(BuildContext context) {
    final packagesAsync = ref.watch(packagesProvider);
    final iapState = ref.watch(iapNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF09090C) : const Color(0xFFF4F6F9);
    final cardBg = isDark ? const Color(0xFF141418) : Colors.white;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderColor = isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);

    ref.listen(iapNotifierProvider, (_, next) {
      if (next.status == IapStatus.success) {
        AppToast.showSuccess(context, next.successMessage ?? "Credits added!");
        ref.read(userStatusProvider.notifier).refresh();
        ref.read(iapNotifierProvider.notifier).reset();
        Navigator.of(context).maybePop();
      }
      if (next.status == IapStatus.error && next.error != null) {
        AppToast.showError(context, next.error!);
        ref.read(iapNotifierProvider.notifier).reset();
      }
    });

    final statusAsync = ref.watch(userStatusProvider);
    final currentBalance = statusAsync.valueOrNull?.coinBalance ?? 0;
    final isVipActive = statusAsync.valueOrNull?.subscription.active == true;
    final activePeriod = statusAsync.valueOrNull?.subscription.period; // "MONTHLY" | "YEARLY"
    final daysRemaining = statusAsync.valueOrNull?.subscription.daysRemaining ?? 0;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "VIP & Credits",
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1A20) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset("assets/images/svg/coinicon.svg", width: 15, height: 15),
                  const SizedBox(width: 6),
                  Text(
                    currentBalance.toString(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Clean Segmented Toggle ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF141418) : const Color(0xFFE4E4E7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTabButton(
                      index: 0,
                      label: "VIP Membership",
                      isSelected: _activeTab == 0,
                      isDark: isDark,
                      activeColor: const Color(0xFFF59E0B),
                    ),
                  ),
                  Expanded(
                    child: _buildTabButton(
                      index: 1,
                      label: "Credit Packs",
                      isSelected: _activeTab == 1,
                      isDark: isDark,
                      activeColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: _activeTab == 0
                ? _buildVipMembershipTab(
                    isDark: isDark,
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    isVipActive: isVipActive,
                    activePeriod: activePeriod,
                    daysRemaining: daysRemaining,
                  )
                : _buildCoinPacksTab(packagesAsync, iapState, isDark, cardBg, borderColor, textPrimary, textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required int index,
    required String label,
    required bool isSelected,
    required bool isDark,
    required Color activeColor,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _activeTab = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? (isDark ? const Color(0xFF27272A) : Colors.white) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
            color: isSelected
                ? (isDark ? activeColor : Colors.black)
                : (isDark ? Colors.white60 : Colors.black54),
          ),
        ),
      ),
    );
  }

  // ── VIP Membership Screen (With Active Plan Lock/Graying) ───────────────────
  Widget _buildVipMembershipTab({
    required bool isDark,
    required Color cardBg,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
    required bool isVipActive,
    required String? activePeriod,
    required int daysRemaining,
  }) {
    final isAnnualSelected = _selectedSubPlan == "yearly";
    final isMonthlyActive = isVipActive && activePeriod == "MONTHLY";
    final isAnnualActive = isVipActive && activePeriod == "YEARLY";

    // Disable CTA button if user is already on the selected plan or on annual
    final isSelectedPlanActive = (isMonthlyActive && !isAnnualSelected) || isAnnualActive;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      children: [
        // VIP Hero Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E1B4B), Color(0xFF0F172A), Color(0xFF0284C7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0284C7).withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isVipActive ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isVipActive ? "ACTIVE VIP MEMBER" : "PRO MEMBERSHIP",
                      style: const TextStyle(color: Colors.black, fontSize: 10.5, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B), size: 28),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                "TickSport VIP Pro",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isVipActive
                    ? 'Your VIP Pro membership is active (${daysRemaining}d remaining). Enjoy all unlocked benefits!'
                    : "Unlock all match insights, regular credit drops, and maximum leaderboard multipliers.",
                style: const TextStyle(fontSize: 12.5, color: Colors.white70, height: 1.4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // What you gain list
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "WHAT YOU GET",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(height: 16),
              _buildBenefitRow(
                title: isAnnualSelected ? "6,000 Annual Credits" : "500 Monthly Credits",
                desc: isAnnualSelected
                    ? "Full +6,000 credit allowance deposited immediately to your wallet."
                    : "Deposited directly into your wallet on day 1 of every billing cycle.",
                icon: Icons.monetization_on_rounded,
                iconColor: const Color(0xFFF59E0B),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildBenefitRow(
                title: "Unlimited AI Match Predictions",
                desc: "Run complete Gemini AI simulation and head-to-head metrics for free.",
                icon: Icons.psychology_rounded,
                iconColor: const Color(0xFF38BDF8),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildBenefitRow(
                title: "2x Weekly Leaderboard Multiplier",
                desc: "Earn double points on every prediction to climb to weekly cash prizes.",
                icon: Icons.emoji_events_rounded,
                iconColor: const Color(0xFF10B981),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildBenefitRow(
                title: "Permanent Streak Shield",
                desc: "Never lose your 7-day reward streak even if you miss a daily check-in.",
                icon: Icons.shield_rounded,
                iconColor: const Color(0xFFA855F7),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildBenefitRow(
                title: "100% Ad-Free Experience",
                desc: "Enjoy instant wheel spins and uninterrupted match analysis without ads.",
                icon: Icons.block_rounded,
                iconColor: const Color(0xFFEC4899),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              if (isAnnualSelected) ...[
                const SizedBox(height: 14),
                _buildBenefitRow(
                  title: "Gold Crown VIP Profile",
                  desc: "Exclusive glowing gold podium ring and priority ranking badge.",
                  icon: Icons.military_tech_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Plan Selection: Monthly vs Annual (With Active Lock / Graying)
        Row(
          children: [
            Expanded(
              child: _buildPlanCard(
                planId: "monthly",
                title: "Monthly",
                price: "\$5.99",
                subtitle: "/month (+500 coins)",
                badge: isMonthlyActive ? "ACTIVE" : null,
                badgeColor: isMonthlyActive ? const Color(0xFF10B981) : null,
                isSelected: _selectedSubPlan == "monthly",
                isGrayedOut: isAnnualActive || isMonthlyActive,
                isDark: isDark,
                borderColor: borderColor,
                onTap: isAnnualActive ? null : () => setState(() => _selectedSubPlan = "monthly"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPlanCard(
                planId: "yearly",
                title: "Annual Pass",
                price: "\$49.99",
                subtitle: "\$4.16/mo (+6,000 coins)",
                badge: isAnnualActive ? "ACTIVE" : "SAVE 30%",
                badgeColor: isAnnualActive ? const Color(0xFF10B981) : const Color(0xFF10B981),
                isSelected: _selectedSubPlan == "yearly",
                isGrayedOut: isAnnualActive,
                isDark: isDark,
                borderColor: borderColor,
                onTap: () => setState(() => _selectedSubPlan = "yearly"),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Subscribe / Active Status CTA Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: isSelectedPlanActive
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    _simulatePurchaseDebug('sub_vip_pro_$_selectedSubPlan');
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: isSelectedPlanActive ? const Color(0xFF27272A) : const Color(0xFFF59E0B),
              foregroundColor: isSelectedPlanActive ? Colors.white60 : Colors.black,
              disabledBackgroundColor: const Color(0xFF27272A),
              disabledForegroundColor: Colors.white60,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: isSelectedPlanActive ? 0 : 4,
            ),
            child: Text(
              isSelectedPlanActive
                  ? 'Currently Active (${daysRemaining}d remaining)'
                  : (isMonthlyActive && isAnnualSelected
                      ? "Upgrade to Annual VIP (\$49.99)"
                      : (_selectedSubPlan == "monthly" ? "Start Monthly VIP (\$5.99)" : "Start Annual VIP (\$49.99)")),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitRow({
    required String title,
    required String desc,
    required IconData icon,
    required Color iconColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 17),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 11.5,
                  color: textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required String planId,
    required String title,
    required String price,
    required String subtitle,
    String? badge,
    Color? badgeColor,
    required bool isSelected,
    bool isGrayedOut = false,
    required bool isDark,
    required Color borderColor,
    VoidCallback? onTap,
  }) {
    return Opacity(
      opacity: isGrayedOut ? 0.65 : 1.0,
      child: GestureDetector(
        onTap: () {
          if (onTap != null) {
            HapticFeedback.selectionClick();
            onTap();
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? const Color(0xFF1E1B4B) : const Color(0xFFEFF6FF))
                : (isDark ? const Color(0xFF141418) : Colors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFF38BDF8) : borderColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: isSelected ? const Color(0xFF38BDF8) : Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeColor ?? const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(price, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 10.5, color: Colors.white60)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Consumable Coin Packs Tab ────────────────────────────────────────────────
  Widget _buildCoinPacksTab(
    AsyncValue<List<CoinPackage>> packagesAsync,
    IapState iapState,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    return packagesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.brandBlue)),
      error: (err, _) => Center(
        child: Text("Failed to load coin packages", style: TextStyle(color: textSecondary)),
      ),
      data: (packages) {
        if (_selectedId == null && packages.isNotEmpty) {
          _selectedId = packages.first.id;
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: [
            Text(
              "ONE-TIME COIN TOP-UPS",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 12),

            ...packages.map((pkg) {
              final isSelected = pkg.id == _selectedId;
              final isPopular = pkg.coins == 500;
              final isBestValue = pkg.coins == 1000;
              final priceLabel = '\$${pkg.price.toStringAsFixed(2)}';

              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedId = pkg.id);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark ? const Color(0xFF1C1A14) : const Color(0xFFFEF3C7))
                        : cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFF59E0B) : borderColor,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: SvgPicture.asset("assets/images/svg/coinicon.svg", width: 24, height: 24),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '${pkg.coins} Credits',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isPopular || isBestValue) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isPopular ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      isPopular ? "POPULAR" : "BEST VALUE",
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "Instant balance top-up for match arena & arcade",
                              style: TextStyle(fontSize: 11, color: textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFF59E0B) : (isDark ? const Color(0xFF27272E) : const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          priceLabel,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? Colors.black : textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 16),

            // Buy Selected Package CTA
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  if (_selectedId != null) {
                    _simulatePurchaseDebug(_selectedId!);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
                child: Text(
                  _isSimulating ? "Verifying..." : "Buy Credits",
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
