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
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/daily_reward_dialog.dart';
import '../../../../config/routes/route_names.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/world_cup_groups_sheet.dart';
import '../../../matches/presentation/pages/live_tab.dart';
import '../../../matches/presentation/pages/schedule_tab.dart';
import '../../../matches/presentation/providers/matches_provider.dart';
import '../../../matches/domain/entities/match_entity.dart';
import '../../../matches/presentation/widgets/match_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  bool _bannerDismissed = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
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
              backgroundColor: AppColors.brandGreen,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        ref.read(authNotifierProvider.notifier).clearRewardFlags();
      });
    });

    final isDark =
        ref.watch(appDataProvider.select((s) => s.themeMode)) ==
            ThemeMode.dark;
    final user = ref.watch(authNotifierProvider).user;
    final displayName = user?.displayName ?? 'there';
    final statusAsync = ref.watch(userStatusProvider);
    final status = statusAsync.valueOrNull;
    final wcActive = ref.watch(
      worldCupStandingsProvider.select((v) => v.valueOrNull?.isActive ?? true),
    );

    final showBanner = !_bannerDismissed &&
        status != null &&
        status.isBasic &&
        status.features.welcomeCoins > 0;

    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: 16,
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
            // ── FIFA World Cup groups button — hidden when isActive = false ─
            if (wcActive)
              GestureDetector(
                onTap: () => showWorldCupGroupsSheet(context),
                child: Container(
                  width: 36,
                  height: 36,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.06),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(
                    'assets/images/png/fifa.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            IconButton(
              tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => RotationTransition(
                  turns: anim,
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  key: ValueKey(isDark),
                  color: isDark ? AppColors.brandGreen : AppColors.brandGreenDark,
                ),
              ),
              onPressed: () => ref
                  .read(appDataProvider.notifier)
                  .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF001A0A), const Color(0xFF08090B)]
                  : [const Color(0xFFE8F8EF), const Color(0xFFF4F6F9)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: NestedScrollView(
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
                            color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                            borderRadius: BorderRadius.circular(44),
                            border: isDark
                                ? Border.all(
                                    color: Colors.white.withValues(alpha: 0.10),
                                    width: 1,
                                  )
                                : null,
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 10,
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
                          labelColor: isDark ? Colors.white : Colors.black87,
                          unselectedLabelColor: isDark
                              ? Colors.white.withValues(alpha: 0.35)
                              : Colors.black38,
                          labelStyle: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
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
                                      color: AppColors.brandGreen,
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
        ),
    );
  }

  Widget _buildUserStatusCard(BuildContext context, UserStatus status, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 18,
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
                        const Color(0xFF111813).withValues(alpha: 0.70),
                        const Color(0xFF090D0A).withValues(alpha: 0.85),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.75),
                        const Color(0xFFF0F5F2).withValues(alpha: 0.80),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // Watermark — football player striking, right-aligned
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Opacity(
                      opacity: isDark ? 0.10 : 0.18,
                      child: CachedNetworkImage(
                        imageUrl: 'https://cdn-icons-png.flaticon.com/512/27/27204.png',
                        width: 120,
                        height: 120,
                        fit: BoxFit.contain,
                        color: Colors.grey,
                        colorBlendMode: BlendMode.srcIn,
                        placeholder: (_, _) => const SizedBox.shrink(),
                        errorWidget: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Row: Balance Label only
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => context.push(RouteNames.packages),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Coin Balance',
                                  style: AppTextStyles.titleSmall.copyWith(
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Middle Row: Coin Balance Text
                      GestureDetector(
                        onTap: () => context.push(RouteNames.packages),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/images/svg/coinicon.svg',
                              width: 36,
                              height: 36,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${status.coinBalance}',
                              style: AppTextStyles.displayMedium.copyWith(
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'coins',
                              style: AppTextStyles.labelMedium.copyWith(
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                fontWeight: FontWeight.w600,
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
    final glassBg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.03);
    final glassBorder = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.black.withValues(alpha: 0.06);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: glassBorder, width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            color: glassBg,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.brandGreen,
                strokeWidth: 2,
              ),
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
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A3D1F), Color(0xFF011A0A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.lgAll,
        border:
            Border.all(color: AppColors.brandGreen.withValues(alpha: 0.35)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Text('🎁', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome bonus: $welcomeCoins coins',
                  style: AppTextStyles.titleSmall
                      .copyWith(color: AppColors.darkTextPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  'Use your welcome coins to watch live matches or get AI predictions!',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.darkTextSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onSpendNow,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.brandGreen,
                borderRadius: AppRadius.pillAll,
              ),
              child: Text(
                'Spend Now →',
                style:
                    AppTextStyles.labelSmall.copyWith(color: AppColors.black),
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onDismiss,
            child: const Icon(Icons.close_rounded,
                size: 18, color: AppColors.darkTextSecondary),
          ),
        ],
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
            color: AppColors.brandGreen.withValues(alpha: _pulse.value),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandGreen.withValues(alpha: _pulse.value * 0.35),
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
        color: const Color(0xFF0A2E1A),
        child: const Icon(
          Icons.person_rounded,
          color: AppColors.brandGreen,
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
        backgroundColor: isDark ? const Color(0xFF090D0A) : const Color(0xFFF0F5F2),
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
                ? [const Color(0xFF001A0A), const Color(0xFF08090B)]
                : [const Color(0xFFE8F8EF), const Color(0xFFF4F6F9)],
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
              ? [const Color(0xFF001A0A), const Color(0xFF08090B)]
              : [const Color(0xFFE8F8EF), const Color(0xFFF4F6F9)],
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

