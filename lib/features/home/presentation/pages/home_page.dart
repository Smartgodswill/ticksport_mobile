import 'dart:ui';
import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/app_data_provider.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/daily_reward_dialog.dart';
import '../../../../config/routes/route_names.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../matches/presentation/pages/live_tab.dart';
import '../../../matches/presentation/pages/schedule_tab.dart';
import '../../../matches/presentation/providers/matches_provider.dart';
import '../../../matches/domain/entities/match_entity.dart';
import '../../../matches/presentation/widgets/match_card.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../matches/presentation/providers/tournament_provider.dart';
import 'package:shimmer/shimmer.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with TickerProviderStateMixin {
  bool _bannerDismissed = false;
  late TabController _tabController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good Morning ☀️';
    if (hour >= 12 && hour < 18) return 'Good Afternoon ⛅';
    if (hour >= 18 && hour < 22) return 'Good Evening 🌙';
    return 'Good Night 🌙';
  }

  @override
  Widget build(BuildContext context) {
    // Daily reward → simple toast; new-user welcome → full dialog.
    ref.listen(authNotifierProvider, (_, next) {
      if (!next.isAuthenticated || next.coinsAwarded == 0) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (next.isNewUser) {
          DailyRewardDialog.show(
            context,
            isNewUser: true,
            coinsAwarded: next.coinsAwarded,
          );
        } else if (next.dailyRewardClaimed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('+${next.coinsAwarded} coins — daily reward!'),
              backgroundColor: AppColors.brandBlue,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        ref.read(authNotifierProvider.notifier).clearRewardFlags();
      });
    });

    final tournamentsAsync = ref.watch(tournamentProvider);
    final hasTournaments = tournamentsAsync.valueOrNull?.isNotEmpty ?? false;

    final isDark =
        ref.watch(appDataProvider.select((s) => s.themeMode)) ==
            ThemeMode.dark;
    final user = ref.watch(authNotifierProvider).user;
    final displayName = user?.displayName ?? 'there';
    final statusAsync = ref.watch(userStatusProvider);
    final status = statusAsync.valueOrNull;
    final showBanner = !_bannerDismissed &&
        status != null &&
        status.isBasic &&
        status.features.welcomeCoins > 0;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        backgroundColor: isDark
            ? const Color(0xFF020406).withValues(alpha: 0.75)
            : Colors.white.withValues(alpha: 0.75),
        elevation: 0,
        scrolledUnderElevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(color: Colors.transparent),
          ),
        ),
        title: Row(
          children: [
            _AnimatedAvatar(avatarUrl: user?.avatarUrl),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _greeting(),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  displayName,
                  style: AppTextStyles.titleLarge.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Search matches',
            onPressed: () {
              showSearch(
                context: context,
                delegate: MatchSearchDelegate(ref),
              );
            },
          ),
          hasTournaments
              ? ScaleTransition(
                  scale: _pulseAnimation,
                  child: AnimeZigzagButton(
                    text: 'Tournament',
                    onTap: () => context.push(RouteNames.tournaments),
                    animate: true,
                  ),
                )
              : AnimeZigzagButton(
                  text: 'Tournament',
                  onTap: () => context.push(RouteNames.tournaments),
                  animate: false,
                ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF020406), const Color(0xFF080C14)]
                : [const Color(0xFFE6EFF5), const Color(0xFFF4F6F9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            // Cyber glow mesh backgrounds (dark mode only)
            if (isDark) ...[
              Positioned(
                top: 40,
                left: -60,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.brandBlue.withValues(alpha: 0.05),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brandBlue.withValues(alpha: 0.08),
                        blurRadius: 100,
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                right: -80,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.withValues(alpha: 0.04),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withValues(alpha: 0.06),
                        blurRadius: 120,
                        spreadRadius: 30,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            NestedScrollView(
              headerSliverBuilder: (_, _) => [
                SliverToBoxAdapter(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ── Welcome bonus banner ────────────────────────────────
                      if (showBanner) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _WelcomeBonusBanner(
                            welcomeCoins: status.features.welcomeCoins,
                            onDismiss: () => setState(() => _bannerDismissed = true),
                            onSpendNow: () => context.go(RouteNames.matches),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      // ── User Status Card ────────────────────────────────────
                      statusAsync.when(
                        data: (statusVal) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildUserStatusCard(context, statusVal, isDark),
                            const SizedBox(height: 4),
                          ],
                        ),
                        loading: () => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildLoadingCard(isDark),
                            const SizedBox(height: 4),
                          ],
                        ),
                        error: (_, _) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ],
              body: Column(
                children: [
                  // ── Tab switcher pill (stays pinned while header scrolls) ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF0D0D0D).withValues(alpha: 0.82)
                                : Colors.white.withValues(alpha: 0.60),
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.white.withValues(alpha: 0.85),
                              width: 1.5,
                            ),
                          ),
                          child: TabBar(
                            controller: _tabController,
                            indicator: BoxDecoration(
                              color: isDark ? const Color(0xFF131D2A) : Colors.white,
                              borderRadius: BorderRadius.circular(44),
                              border: isDark
                                  ? Border.all(
                                      color: AppColors.brandBlue.withValues(alpha: 0.25),
                                      width: 1,
                                    )
                                  : null,
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? AppColors.brandBlue.withValues(alpha: 0.15)
                                      : Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            indicatorPadding: EdgeInsets.zero,
                            dividerColor: Colors.transparent,
                            splashFactory: NoSplash.splashFactory,
                            overlayColor:
                                WidgetStateProperty.all(Colors.transparent),
                            labelColor: isDark ? AppColors.brandBlue : Colors.black87,
                            unselectedLabelColor: isDark
                                ? Colors.white.withValues(alpha: 0.35)
                                : Colors.black38,
                            labelStyle: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.2),
                            unselectedLabelStyle: const TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 14),
                            padding: const EdgeInsets.all(5),
                            tabs: [
                              Tab(
                                height: 40,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.brandBlue,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text('Live'),
                                  ],
                                ),
                              ),
                              const Tab(height: 40, text: 'Schedule'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Tab content ─────────────────────────────────────────────
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: const [
                        LiveTab(),
                        ScheduleTab(),
                      ],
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

  Widget _buildUserStatusCard(BuildContext context, UserStatus status, bool isDark) {
    final String planLabel = status.plan.toUpperCase();
    final Color badgeColor;
    final Color badgeTextColor;
    
    if (status.isPro) {
      badgeColor = AppColors.brandBlue.withValues(alpha: 0.20);
      badgeTextColor = AppColors.brandBlue;
    } else if (status.isStandard) {
      badgeColor = Colors.orange.withValues(alpha: 0.15);
      badgeTextColor = Colors.orange;
    } else {
      badgeColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06);
      badgeTextColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? AppColors.brandBlue.withValues(alpha: 0.22)
              : Colors.black.withValues(alpha: 0.06),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          if (isDark)
            BoxShadow(
              color: AppColors.brandBlue.withValues(alpha: 0.06),
              blurRadius: 24,
              spreadRadius: -4,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        const Color(0xFF0F1722).withValues(alpha: 0.75),
                        const Color(0xFF06090D).withValues(alpha: 0.90),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.75),
                        const Color(0xFFEDF1F5).withValues(alpha: 0.80),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // Top-right glowing neon accent blur orb (dark mode only)
                if (isDark)
                  Positioned(
                    top: -40,
                    right: -40,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.brandBlue.withValues(alpha: 0.08),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brandBlue.withValues(alpha: 0.12),
                            blurRadius: 40,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                    ),
                  ),

                // Watermark — football player striking, right-aligned
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Opacity(
                      opacity: isDark ? 0.08 : 0.14,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: CachedNetworkImage(
                          imageUrl: 'https://cdn-icons-png.flaticon.com/512/27/27204.png',
                          width: 110,
                          height: 110,
                          fit: BoxFit.contain,
                          color: isDark ? AppColors.brandBlue : Colors.grey,
                          colorBlendMode: BlendMode.srcIn,
                          placeholder: (_, _) => const SizedBox.shrink(),
                          errorWidget: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Row: Balance Label + Badge Option
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => context.push(RouteNames.packages),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: isDark ? AppColors.brandBlue : AppColors.lightTextSecondary,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Coin Balance',
                                  style: AppTextStyles.titleSmall.copyWith(
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextSecondary,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: isDark ? AppColors.brandBlue : AppColors.lightTextSecondary,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                          // Plan Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: badgeColor,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: badgeTextColor.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              planLabel,
                              style: TextStyle(
                                color: badgeTextColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Middle Row: Coin Balance Text
                      GestureDetector(
                        onTap: () => context.push(RouteNames.packages),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/images/svg/coinicon.svg',
                              width: 38,
                              height: 38,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${status.coinBalance}',
                              style: AppTextStyles.displayMedium.copyWith(
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'COINS',
                              style: TextStyle(
                                color: isDark ? AppColors.brandBlue : AppColors.lightTextSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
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
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingCard(bool isDark) {
    final baseColor = isDark ? const Color(0xFF0F1722) : const Color(0xFFE8ECF2);
    final highlightColor = isDark ? const Color(0xFF1E2836) : const Color(0xFFF4F6F9);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? AppColors.brandBlue.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.06),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Shimmer.fromColors(
          baseColor: baseColor,
          highlightColor: highlightColor,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 90,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 58,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 110,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 48,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Welcome bonus banner ──────────────────────────────────────────────────────

class _WelcomeBonusBanner extends StatelessWidget {
  final int welcomeCoins;
  final VoidCallback onDismiss;
  final VoidCallback onSpendNow;

  const _WelcomeBonusBanner({
    required this.welcomeCoins,
    required this.onDismiss,
    required this.onSpendNow,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassCard(
      accentBorderColor: AppColors.brandBlue.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.brandBlue.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.brandBlue.withValues(alpha: 0.30),
                ),
              ),
              child: const Text('🎁', style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Welcome Bonus: $welcomeCoins Coins',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Use your welcome coins to watch live matches or get AI predictions!',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: onSpendNow,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.brandBlue,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.brandBlue.withValues(alpha: 0.30),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Text(
                      'Spend Now →',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: onDismiss,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      'Dismiss',
                      style: TextStyle(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Animated avatar ───────────────────────────────────────────────────────────

class _AnimatedAvatar extends StatefulWidget {
  final String? avatarUrl;
  const _AnimatedAvatar({this.avatarUrl});

  @override
  State<_AnimatedAvatar> createState() => _AnimatedAvatarState();
}

class _AnimatedAvatarState extends State<_AnimatedAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.25, end: 0.85).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.brandBlue.withValues(alpha: _pulse.value),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandBlue.withValues(alpha: _pulse.value * 0.35),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipOval(
          child: widget.avatarUrl != null
              ? CachedNetworkImage(
                  imageUrl: widget.avatarUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, url) => _defaultAvatar(),
                  errorWidget: (_, url, err) => _defaultAvatar(),
                )
              : _defaultAvatar(),
        ),
      ),
    );
  }

  Widget _defaultAvatar() => Container(
        color: const Color(0xFF0A1A2E),
        child: const Icon(
          Icons.person_rounded,
          color: AppColors.brandBlue,
          size: 26,
        ),
      );
}

class StarburstPainter extends CustomPainter {
  final Color fillColor;
  final Color strokeColor;

  StarburstPainter({required this.fillColor, required this.strokeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final path = Path();
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rxMax = size.width / 2;
    final ryMax = size.height / 2;
    final rxMin = rxMax * 0.76;
    final ryMin = ryMax * 0.70;

    const spikes = 12;
    for (int i = 0; i < spikes * 2; i++) {
      final angle = (i * math.pi) / spikes;
      final isOuter = i.isEven;
      final rx = isOuter ? rxMax : rxMin;
      final ry = isOuter ? ryMax : ryMin;
      final x = cx + rx * math.cos(angle);
      final y = cy + ry * math.sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MatchSearchDelegate extends SearchDelegate {
  final WidgetRef ref;
  MatchSearchDelegate(this.ref);

  @override
  ThemeData appBarTheme(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: isDark ? const Color(0xFF08090B) : const Color(0xFFF4F6F9),
        elevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: Colors.grey),
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear_rounded),
          onPressed: () {
            query = '';
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (query.trim().isEmpty) {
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
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.20),
            Center(
              child: Text(
                'Type to search teams or leagues',
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final queryLower = query.toLowerCase().trim();

    // Watch live matches and fixtures
    final liveMatches = ref.read(liveMatchesProvider).valueOrNull ?? [];
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final fixtures = ref.read(fixturesProvider(todayKey)).valueOrNull ?? [];

    // Combine them and filter
    final allMatches = [...liveMatches, ...fixtures];
    final seenIds = <String>{};
    final uniqueMatches = <MatchEntity>[];
    for (final m in allMatches) {
      if (!seenIds.contains(m.id)) {
        seenIds.add(m.id);
        uniqueMatches.add(m);
      }
    }

    final filtered = uniqueMatches.where((m) {
      return m.homeTeamName.toLowerCase().contains(queryLower) ||
          m.awayTeamName.toLowerCase().contains(queryLower) ||
          m.leagueName.toLowerCase().contains(queryLower);
    }).toList();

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
      child: filtered.isEmpty
          ? ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.20),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'No matches found for "$query"',
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black54,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final match = filtered[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: MatchCard(
                    match: match,
                    onTap: () {
                      close(context, null);
                      context.push('/matches/${match.id}');
                    },
                  ),
                );
              },
            ),
    );
  }
}

class AnimeZigzagButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool animate;

  const AnimeZigzagButton({
    super.key,
    required this.text,
    required this.onTap,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: AnimeZigzagPainter(
          gradientColors: const [Color(0xFF00E5FF), Color(0xFF0072FF)],
          fillColor: const Color(0xFF00E5FF),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: Colors.white,
                size: 15,
              ),
              const SizedBox(width: 5),
              Text(
                text.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnimeZigzagPainter extends CustomPainter {
  final Color fillColor;
  final List<Color> gradientColors;

  AnimeZigzagPainter({
    required this.fillColor,
    required this.gradientColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    
    // Build zigzag path
    final path = Path();
    final double left = rect.left + 4;
    final double top = rect.top + 4;
    final double right = rect.right - 4;
    final double bottom = rect.bottom - 4;
    final double width = right - left;
    final double height = bottom - top;

    const int stepsX = 12;
    const int stepsY = 6;
    const double spikeHeight = 3.5;

    path.moveTo(left, top);

    // Top edge
    for (int i = 0; i <= stepsX; i++) {
      final double x = left + (width * i / stepsX);
      final double y = top + (i % 2 == 0 ? 0 : -spikeHeight);
      path.lineTo(x, y);
    }
    // Right edge
    for (int i = 0; i <= stepsY; i++) {
      final double x = right + (i % 2 == 1 ? spikeHeight : 0);
      final double y = top + (height * i / stepsY);
      path.lineTo(x, y);
    }
    // Bottom edge
    for (int i = stepsX; i >= 0; i--) {
      final double x = left + (width * i / stepsX);
      final double y = bottom + (i % 2 == 1 ? spikeHeight : 0);
      path.lineTo(x, y);
    }
    // Left edge
    for (int i = stepsY; i >= 0; i--) {
      final double x = left + (i % 2 == 0 ? -spikeHeight : 0);
      final double y = top + (height * i / stepsY);
      path.lineTo(x, y);
    }
    path.close();

    // 1. Draw black cartoon shadow block
    final shadowPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    canvas.drawPath(path.shift(const Offset(3.5, 3.5)), shadowPaint);

    // 2. Draw fill with gradient
    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: gradientColors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 3. Draw thick black border
    final borderPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter;
    canvas.drawPath(path, borderPaint);
    
    // Draw an inner accent highlight line (white) for a glossy manga look
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path.shift(const Offset(1.5, 1.5)), highlightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

