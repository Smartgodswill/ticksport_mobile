import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ticksport/features/matches/domain/entities/ad_dialog_entity.dart';
import 'package:ticksport/features/matches/presentation/providers/ad_dialog_provider.dart';
import '../env/app_env.dart';
import 'package:ticksport/features/matches/domain/entities/news_entity.dart';
import 'package:ticksport/features/matches/presentation/pages/news_details_reader.dart';
import 'route_names.dart';
import 'router_notifier.dart';
import '../../core/theme/app_colors.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/splash/presentation/pages/force_update_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/tournament_list_page.dart';
import '../../features/matches/presentation/pages/news_tab.dart';
import '../../features/matches/presentation/pages/match_detail_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/coins/presentation/pages/packages_page.dart';
import '../../features/game/presentation/pages/game_page.dart';
import '../../features/game/presentation/pages/games_lobby_page.dart';
import 'package:ticksport/features/game/presentation/pages/spin_history_page.dart';
import 'package:ticksport/features/game/presentation/pages/manager_game_page.dart';
import 'package:ticksport/features/predictions/presentation/pages/predictions_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);
  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RouteNames.forceUpdate,
        builder: (context, state) => const ForceUpdatePage(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RouteNames.newsDetail,
        builder: (context, state) =>
            NewsDetailScreen(newsItem: state.extra as NewsEntity),
      ),

      // Main shell — 4 tabs
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _MainShell(navigationShell: navigationShell),
        branches: [
          // 0 – Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          // 1 – News / Matches
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.matches,
                builder: (context, state) => Scaffold(
                  appBar: AppBar(title: const Text('News')),
                  body: const NewsTab(),
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => MatchDetailPage(
                      matchId: state.pathParameters['id'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          // 2 – Predictions / Transactions
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.predictions,
                builder: (context, state) => const PredictionsPage(),
              ),
            ],
          ),
          // 3 – Games lobby
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.game,
                builder: (context, state) => const GamesLobbyPage(),
                routes: [
                  GoRoute(
                    path: 'spinner',
                    builder: (context, state) => const GamePage(),
                    routes: [
                      GoRoute(
                        path: 'history',
                        builder: (context, state) => const SpinHistoryPage(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'manager',
                    builder: (context, state) => const ManagerGamePage(),
                  ),
                ],
              ),
            ],
          ),
          // 4 – Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // Top-level routes (outside shell)
      GoRoute(
        path: RouteNames.packages,
        builder: (context, state) => const PackagesPage(),
      ),
      GoRoute(
        path: RouteNames.tournaments,
        builder: (context, state) => const TournamentListPage(),
      ),
      GoRoute(
        path: RouteNames.subscription,
        redirect: (context, state) => RouteNames.packages,
      ),
    ],
  );
});

// ── Shell with floating nav ───────────────────────────────────────────────────

class _MainShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;
  const _MainShell({required this.navigationShell});

  @override
  ConsumerState<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<_MainShell> {
  Timer? _checkTimer;
  final List<String> _shownAdIds = [];
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    // Check every 10 seconds for scheduled ad dialogs
    _checkTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkAndShowScheduledAds();
    });
    // Run initial check after build is completed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Timer(const Duration(seconds: 2), () {
        _checkAndShowScheduledAds();
      });
    });
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    super.dispose();
  }

  void _checkAndShowScheduledAds() {
    if (!mounted || _isDialogShowing) return;

    final adsAsync = ref.read(adDialogProvider);
    final ads = adsAsync.valueOrNull ?? [];
    if (ads.isEmpty) return;

    final now = DateTime.now();
    for (final ad in ads) {
      if (!ad.isActive) continue;
      if (_shownAdIds.contains(ad.id)) continue;

      // Show if scheduled time has reached or is null (immediate)
      final shouldShow = ad.scheduledAt == null || now.isAfter(ad.scheduledAt!);
      
      if (shouldShow) {
        _shownAdIds.add(ad.id);
        _showPopupAd(ad);
        break; // Only show one ad dialog popup at a time
      }
    }
  }

  void _showPopupAd(AdDialogEntity ad) {
    if (!mounted) return;
    setState(() {
      _isDialogShowing = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _PopupAdDialog(
          ad: ad,
          onDismiss: () {
            Navigator.of(context).pop();
            setState(() {
              _isDialogShowing = false;
            });
          },
          onNavigate: (route) {
            Navigator.of(context).pop();
            setState(() {
              _isDialogShowing = false;
            });
            _handleNavigation(route);
          },
        );
      },
    );
  }

  void _handleNavigation(String route) {
    if (route.startsWith('http://') || route.startsWith('https://')) {
      final uri = Uri.parse(route);
      canLaunchUrl(uri).then((canLaunch) {
        if (canLaunch) {
          launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      });
    } else {
      final tabRoutes = ['/home', '/matches', '/predictions', '/game', '/profile'];
      if (tabRoutes.contains(route)) {
        try {
          context.go(route);
        } catch (_) {}
      } else {
        try {
          context.push(route);
        } catch (_) {
          try {
            context.go(route);
          } catch (_) {}
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep the ad dialog config provider warm
    ref.watch(adDialogProvider);

    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Push content up so it doesn't hide under floating nav
          MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: MediaQuery.of(context).padding.copyWith(
                bottom: bottomPad + 84,
              ),
            ),
            child: widget.navigationShell,
          ),
          // Floating nav bar
          Positioned(
            bottom: bottomPad + 10,
            left: 16,
            right: 16,
            child: _FloatingNavBar(
              currentIndex: widget.navigationShell.currentIndex,
              onTap: widget.navigationShell.goBranch,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Floating nav bar ──────────────────────────────────────────────────────────

class _FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onTap;

  const _FloatingNavBar(
      {required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: const Color(0xFF141417).withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: const Color(0xFF27272A),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_rounded,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  index: 0,
                  currentIndex: currentIndex,
                  onTap: onTap,
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.newspaper_outlined,
                  activeIcon: Icons.newspaper_rounded,
                  label: 'News',
                  index: 1,
                  currentIndex: currentIndex,
                  onTap: onTap,
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.history_toggle_off_rounded,
                  activeIcon: Icons.history_rounded,
                  label: 'Transactions',
                  index: 2,
                  currentIndex: currentIndex,
                  onTap: onTap,
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.sports_esports_outlined,
                  activeIcon: Icons.sports_esports,
                  label: 'Games',
                  index: 3,
                  currentIndex: currentIndex,
                  onTap: onTap,
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profile',
                  index: 4,
                  currentIndex: currentIndex,
                  onTap: onTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final int currentIndex;
  final void Function(int) onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = index == currentIndex;
    final activeColor = AppColors.brandBlue;
    final inactiveColor = AppColors.darkTextSecondary;

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: 68,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon with subtle active pill background
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isActive ? activeIcon : icon,
                color: isActive ? activeColor : inactiveColor,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive ? activeColor : inactiveColor,
                fontSize: 10,
                fontWeight:
                    isActive ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopupAdDialog extends StatelessWidget {
  final AdDialogEntity ad;
  final VoidCallback onDismiss;
  final ValueChanged<String> onNavigate;

  const _PopupAdDialog({
    required this.ad,
    required this.onDismiss,
    required this.onNavigate,
  });

  String _resolveImageUrl(String url) {
    if (url.contains('localhost') || url.contains('127.0.0.1')) {
      try {
        final baseUri = Uri.parse(AppEnv.apiBaseUrl);
        final imageUri = Uri.parse(url);
        final newUri = imageUri.replace(
          host: baseUri.host,
          port: baseUri.port,
        );
        return newUri.toString();
      } catch (_) {
        return url;
      }
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      elevation: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main Dialog Card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1F1F23), Color(0xFF141417)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.darkBorder,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 32,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo/Badge at the Top
                  Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 8),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'HOT PROMO',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Heading
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Text(
                      ad.heading,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Main Cover Image
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                            width: 1,
                          ),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: _resolveImageUrl(ad.imageUrl),
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandBlue),
                            ),
                          ),
                          errorWidget: (context, url, error) => const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: Colors.white24,
                              size: 44,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Main Text / Description
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Text(
                      ad.mainText,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 14,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Action Button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                    child: ElevatedButton(
                      onPressed: () => onNavigate(ad.route),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.12),
                            width: 1,
                          ),
                        ),
                        elevation: 4,
                      ),
                      child: const Text(
                        'Watch Now',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Floating Outline Close Button at the bottom
          GestureDetector(
            onTap: onDismiss,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                color: Colors.black45,
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


