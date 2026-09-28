import '../../../gamification/presentation/providers/weekly_reward_provider.dart';
import '../../../gamification/presentation/widgets/weekly_pro_drop_dialog.dart';
import 'package:flutter/services.dart';
import '''../../../gamification/presentation/providers/streak_provider.dart''';
import 'dart:ui';
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/app_data_provider.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/daily_reward_dialog.dart';
import '../../../../config/routes/route_names.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../matches/presentation/pages/live_tab.dart';
import '../../../matches/presentation/pages/schedule_tab.dart' hide todayKey;
import '../../../matches/presentation/providers/matches_provider.dart';
import '../../../matches/domain/entities/match_entity.dart';
import '../../../matches/presentation/widgets/match_card.dart';
import '../../../../core/widgets/glass_card.dart';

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
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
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
          AppToast.showSuccess(
            context,
            '+${next.coinsAwarded} coins — daily reward!',
            title: 'Daily Reward',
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
            _AnimatedAvatar(avatarUrl: user?.avatarUrl, isPro: !(status?.isBasic ?? true)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _greeting(),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    displayName,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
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
          PremiumBubbleButton(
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
                ? [const Color(0xFF09090B), const Color(0xFF141417)]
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
            Column(
              children: [
                // ── Welcome bonus banner (if applicable) ──────────────────────
                if (showBanner) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _WelcomeBonusBanner(
                      welcomeCoins: status.features.welcomeCoins,
                      onDismiss: () => setState(() => _bannerDismissed = true),
                      onSpendNow: () => context.go(RouteNames.matches),
                    ),
                  ),
                ],

                // ── Daily Login Streak Banner ─────────────────────────────────
                                const _HomeStreakBanner(),
                const _HomeWeeklyProDropBanner(),

                // ── Tab switcher pill at the top ──────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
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
                            color: isDark ? const Color(0xFF1F1F23) : Colors.white,
                            borderRadius: BorderRadius.circular(44),
                            border: isDark
                                ? Border.all(
                                    color: const Color(0xFF3F3F46),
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
                // ── League filter chips bar ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _LeagueFilterBar(tabController: _tabController),
                ),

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
          ],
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
  final bool isPro;
  const _AnimatedAvatar({this.avatarUrl, this.isPro = false});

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
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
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
        ),
        if (widget.isPro)
          Positioned(
            top: -6,
            right: 0,
            child: Transform.rotate(
              angle: 0.22,
              child: const Text(
                '👑',
                style: TextStyle(
                  fontSize: 13,
                  shadows: [
                    Shadow(
                      color: Colors.black54,
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
      ],
    );
  }

  Widget _defaultAvatar() => Container(
        color: const Color(0xFF18181B),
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
                ? [const Color(0xFF18181B), const Color(0xFF09090B)]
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
              ? [const Color(0xFF18181B), const Color(0xFF09090B)]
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

class PremiumBubbleButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final bool animate;

  const PremiumBubbleButton({
    super.key,
    required this.text,
    required this.onTap,
    this.animate = false,
  });

  @override
  State<PremiumBubbleButton> createState() => _PremiumBubbleButtonState();
}

class _PremiumBubbleButtonState extends State<PremiumBubbleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _shimmerAnimation = Tween<double>(begin: -1.5, end: 1.5).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.easeInOut),
      ),
    );

    _glowAnimation = Tween<double>(begin: 4.0, end: 12.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    if (widget.animate) {
      _controller.repeat(reverse: true);
    } else {
      _controller.repeat(); // Keep shimmer and glow repeating for premium look
    }
  }

  @override
  void didUpdateWidget(covariant PremiumBubbleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate != oldWidget.animate) {
      if (widget.animate) {
        _controller.repeat(reverse: true);
      } else {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: widget.animate ? 0.45 : 0.2),
                  blurRadius: _glowAnimation.value,
                  spreadRadius: widget.animate ? _glowAnimation.value / 4 : 1,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  // Monochrome Titanium Gradient Background
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Color(0xFFD4D4D8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.6),
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Trophy icon with a gentle animation
                        Transform.rotate(
                          angle: widget.animate ? (0.05 * (_glowAnimation.value - 8) / 4) : 0,
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.black,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          widget.text.toUpperCase(),
                          style: GoogleFonts.inter(
                            color: Colors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Shimmer Effect Overlay
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Transform(
                          transform: Matrix4.translationValues(
                            _shimmerAnimation.value * constraints.maxWidth,
                            0.0,
                            0.0,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.0),
                                  Colors.white.withValues(alpha: 0.25),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}


class _HomeStreakBanner extends ConsumerWidget {
  const _HomeStreakBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakAsync = ref.watch(streakStatusProvider);
    final streak = streakAsync.valueOrNull;
    if (streak == null || !streak.canClaimToday) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canClaim = streak.canClaimToday;
    final reward = streak.todayReward.coins > 0 ? streak.todayReward.coins : 20;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF16161A).withValues(alpha: 0.95)
                  : Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: canClaim
                    ? const Color(0xFFF59E0B).withValues(alpha: 0.5)
                    : (isDark ? Colors.white10 : Colors.black12),
                width: canClaim ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: canClaim
                      ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                      : Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF7A00), Color(0xFFFF003D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF7A00).withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('🔥', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Daily Streak: ${streak.currentStreak} ${streak.currentStreak == 1 ? "Day" : "Days"}',
                            style: AppTextStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          if (streak.streakFreezeTokens > 0) ...[
                            const SizedBox(width: 6),
                            const Text('🛡️', style: TextStyle(fontSize: 11)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        canClaim
                            ? 'Claim your daily coin reward!'
                            : 'Keep it up to earn compounding coins!',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isDark ? Colors.white60 : Colors.black54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canClaim)
                  GestureDetector(
                    onTap: () async {
                      HapticFeedback.mediumImpact();
                      try {
                        await ref.read(streakActionProvider.notifier).claimReward();
                        ref.invalidate(streakStatusProvider);
                        if (context.mounted) {
                          AppToast.showSuccess(context, 'Claimed +$reward Coins! 🔥', title: 'Daily Streak');
                        }
                      } catch (e) {
                        if (context.mounted) {
                          AppToast.showError(context, e);
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFF59E0B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        'Claim +$reward',
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.success),
                        const SizedBox(width: 4),
                        Text(
                          'Claimed',
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black87,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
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
}

class LeagueFilterItem {
  final String name;
  final String? logo;
  final int count;

  const LeagueFilterItem({
    required this.name,
    this.logo,
    required this.count,
  });
}

class _LeagueFilterBar extends ConsumerWidget {
  final TabController tabController;
  const _LeagueFilterBar({required this.tabController});

  void _openLeagueSelector(
    BuildContext context,
    WidgetRef ref,
    List<LeagueFilterItem> leagues,
    String currentSelection,
    bool isLiveTab,
  ) {
    HapticFeedback.selectionClick();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _LeagueSelectorSheet(
        leagues: leagues,
        currentSelection: currentSelection,
        isLiveTab: isLiveTab,
        isDark: isDark,
        onSelect: (selected) {
          ref.read(selectedLeagueFilterProvider.notifier).state = selected;
          Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListenableBuilder(
      listenable: tabController,
      builder: (context, _) {
        final selected = ref.watch(selectedLeagueFilterProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLiveTab = tabController.index == 0;

    final Map<String, ({String? logo, int count})> leagueMap = {};
    int totalMatches = 0;

    if (isLiveTab) {
      final liveMatches = ref.watch(liveMatchesProvider).valueOrNull ?? [];
      totalMatches = liveMatches.length;
      for (final m in liveMatches) {
        final name = m.leagueName.trim();
        if (name.isNotEmpty) {
          final existing = leagueMap[name];
          leagueMap[name] = (
            logo: (m.leagueLogo != null && m.leagueLogo!.isNotEmpty) ? m.leagueLogo : existing?.logo,
            count: (existing?.count ?? 0) + 1,
          );
        }
      }
    } else {
      final scheduleDate = ref.watch(selectedScheduleDateProvider);
      final fixtures = ref.watch(fixturesProvider(scheduleDate)).valueOrNull ?? [];
      totalMatches = fixtures.length;
      for (final m in fixtures) {
        final name = m.leagueName.trim();
        if (name.isNotEmpty) {
          final existing = leagueMap[name];
          leagueMap[name] = (
            logo: (m.leagueLogo != null && m.leagueLogo!.isNotEmpty) ? m.leagueLogo : existing?.logo,
            count: (existing?.count ?? 0) + 1,
          );
        }
      }
    }

    if (totalMatches == 0 && leagueMap.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF18181D) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 14,
                    color: isDark ? const Color(0xFFA1A1AA) : const Color(0xFF52525B),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'All Leagues',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '0',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF141418) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Text(
                isLiveTab ? '0 Live' : '0 Matches',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final leagueItems = leagueMap.entries
        .map((e) => LeagueFilterItem(name: e.key, logo: e.value.logo, count: e.value.count))
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    final isFiltered = selected != 'All Matches' && selected != 'All';
    final selectedItem = leagueItems.cast<LeagueFilterItem?>().firstWhere(
          (item) => item?.name == selected,
          orElse: () => null,
        );
    final currentCount = isFiltered ? (selectedItem?.count ?? 0) : totalMatches;
    final displayTitle = isFiltered ? selected : 'All Leagues';
    final selectedLogo = selectedItem?.logo;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          // ── Compact Dropdown Pill ─────────────────────────────────
          GestureDetector(
            onTap: () => _openLeagueSelector(
              context,
              ref,
              leagueItems,
              selected,
              isLiveTab,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
              decoration: BoxDecoration(
                color: isFiltered
                    ? Colors.white
                    : (isDark ? const Color(0xFF18181D) : Colors.white),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isFiltered
                      ? Colors.white
                      : (isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0)),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isFiltered
                        ? Colors.white.withValues(alpha: 0.25)
                        : Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isFiltered && selectedLogo != null && selectedLogo.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: CachedNetworkImage(
                        imageUrl: selectedLogo,
                        width: 16,
                        height: 16,
                        fit: BoxFit.contain,
                        errorWidget: (context, url, error) => Icon(
                          Icons.emoji_events_outlined,
                          size: 14,
                          color: isFiltered ? Colors.black : (isDark ? const Color(0xFFA1A1AA) : const Color(0xFF52525B)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ] else ...[
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 14,
                      color: isFiltered ? Colors.black : (isDark ? const Color(0xFFA1A1AA) : const Color(0xFF52525B)),
                    ),
                    const SizedBox(width: 6),
                  ],
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.32,
                    ),
                    child: Text(
                      displayTitle,
                      style: TextStyle(
                        color: isFiltered ? Colors.black : (isDark ? Colors.white : Colors.black87),
                        fontWeight: isFiltered ? FontWeight.w900 : FontWeight.w700,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: isFiltered
                          ? Colors.black.withValues(alpha: 0.12)
                          : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$currentCount',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isFiltered ? Colors.black : (isDark ? Colors.white70 : Colors.black54),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: isFiltered ? Colors.black : (isDark ? const Color(0xFFA1A1AA) : const Color(0xFF52525B)),
                  ),
                ],
              ),
            ),
          ),

          // ── Quick Clear Filter Button (if a league is filtered) ────
          if (isFiltered) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                ref.read(selectedLeagueFilterProvider.notifier).state = 'All Matches';
              },
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF222228) : const Color(0xFFE4E4E7),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ),
          ],

          const Spacer(),

          // ── Live / Total Badge Status on Right ─────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF141418) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLiveTab) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  isLiveTab ? '$totalMatches Live' : '$totalMatches Matches',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}

class _LeagueSelectorSheet extends StatefulWidget {
  final List<LeagueFilterItem> leagues;
  final String currentSelection;
  final bool isLiveTab;
  final bool isDark;
  final ValueChanged<String> onSelect;

  const _LeagueSelectorSheet({
    required this.leagues,
    required this.currentSelection,
    required this.isLiveTab,
    required this.isDark,
    required this.onSelect,
  });

  @override
  State<_LeagueSelectorSheet> createState() => _LeagueSelectorSheetState();
}

class _LeagueSelectorSheetState extends State<_LeagueSelectorSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textPrimary = widget.isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = widget.isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final filteredLeagues = widget.leagues.where((item) {
      if (_searchQuery.isEmpty) return true;
      return item.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    int totalCount = 0;
    for (final e in widget.leagues) {
      totalCount += e.count;
    }

    final isAllSelected = widget.currentSelection == 'All Matches' || widget.currentSelection == 'All';

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.74,
          decoration: BoxDecoration(
            color: widget.isDark ? const Color(0xFF121216).withValues(alpha: 0.98) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: widget.isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4.5,
                decoration: BoxDecoration(
                  color: widget.isDark ? Colors.white24 : Colors.black26,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 12),

              // Header Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          widget.isLiveTab ? 'Live Competitions' : 'Scheduled Leagues',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: widget.isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${widget.leagues.length}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: textSecondary, size: 22),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: widget.isDark ? const Color(0xFF1E1E24) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: widget.isDark ? const Color(0xFF2E2E38) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: textSecondary, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) => setState(() => _searchQuery = val.trim()),
                          style: TextStyle(color: textPrimary, fontSize: 13.5),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            filled: false,
                            fillColor: Colors.transparent,
                            hintText: 'Search league or tournament...',
                            hintStyle: TextStyle(color: textSecondary, fontSize: 13),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          child: Icon(Icons.close_rounded, color: textSecondary, size: 16),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFF27272A)),

              // Material-wrapped list to eliminate invisible ListTile / ink warnings
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    children: [
                      // All Matches Row
                      _buildSelectorRow(
                        title: 'All Matches',
                        logoUrl: null,
                        count: totalCount,
                        isSelected: isAllSelected,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        isAllItem: true,
                        onTap: () => widget.onSelect('All Matches'),
                      ),
                      const Divider(height: 16, color: Color(0xFF27272A)),

                      // Individual Leagues with Official Logos
                      ...filteredLeagues.map((item) {
                        final isSelected = widget.currentSelection == item.name;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _buildSelectorRow(
                            title: item.name,
                            logoUrl: item.logo,
                            count: item.count,
                            isSelected: isSelected,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            isAllItem: false,
                            onTap: () => widget.onSelect(item.name),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorRow({
    required String title,
    required String? logoUrl,
    required int count,
    required bool isSelected,
    required Color textPrimary,
    required Color textSecondary,
    required bool isAllItem,
    required VoidCallback onTap,
  }) {
    final hasLogo = logoUrl != null && logoUrl.isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (widget.isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: isSelected
              ? Border.all(color: widget.isDark ? Colors.white12 : Colors.black12)
              : null,
        ),
        child: Row(
          children: [
            // League Logo or Soccer Ball
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isSelected
                    ? (widget.isDark ? const Color(0xFF222228) : Colors.white)
                    : (widget.isDark ? const Color(0xFF1E1E24) : const Color(0xFFF1F5F9)),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white24 : (widget.isDark ? Colors.white10 : Colors.black12),
                ),
              ),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: isAllItem
                      ? Center(
                          child: Icon(
                            Icons.sports_soccer_rounded,
                            size: 18,
                            color: textPrimary,
                          ),
                        )
                      : hasLogo
                          ? CachedNetworkImage(
                              imageUrl: logoUrl,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => Container(color: Colors.transparent),
                              errorWidget: (context, url, error) => Icon(
                                Icons.emoji_events_outlined,
                                size: 16,
                                color: textPrimary,
                              ),
                            )
                          : Icon(
                              Icons.emoji_events_outlined,
                              size: 16,
                              color: textPrimary,
                            ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // League Name
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                  fontSize: 14,
                  color: textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),

            // Match Count Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: widget.isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: textSecondary,
                ),
              ),
            ),

            // Selection Checkmark
            if (isSelected) ...[
              const SizedBox(width: 8),
              const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}


class _HomeWeeklyProDropBanner extends ConsumerWidget {
  const _HomeWeeklyProDropBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewardAsync = ref.watch(activeWeeklyRewardProvider);
    final data = rewardAsync.valueOrNull;
    if (data == null || !data.hasReward || data.reward == null) {
      return const SizedBox.shrink();
    }

    final drop = data.reward!;
    final isGoldTier = drop.isGoldTier;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tierColor = isGoldTier ? const Color(0xFFF59E0B) : const Color(0xFFE4E4E7);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: InkWell(
        onTap: () => WeeklyProDropDialog.show(context, drop),
        borderRadius: BorderRadius.circular(20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    tierColor.withValues(alpha: 0.18),
                    isDark ? const Color(0xFF141416) : Colors.white,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: tierColor.withValues(alpha: 0.55),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: tierColor.withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: tierColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: tierColor.withValues(alpha: 0.6), width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        isGoldTier ? '👑' : '🎁',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'WEEKLY PRO DROP',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: tierColor,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: tierColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                drop.chestTier,
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  color: tierColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isGoldTier
                              ? 'Your ${drop.card.ovrRating} OVR FUT Card + 200 Free Coins!'
                              : 'Your ${drop.card.ovrRating} OVR Weekly Card is ready!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: tierColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'OPEN 🎁',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}