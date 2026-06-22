import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ticksport/features/matches/domain/entities/news_entity.dart';
import 'package:ticksport/features/matches/presentation/pages/news_details_reader.dart';
import 'route_names.dart';
import 'router_notifier.dart';
import '../../core/theme/app_colors.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/ai_chat/presentation/pages/ai_chat_page.dart';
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
        path: RouteNames.aiChat,
        builder: (context, state) => const AiChatPage(),
      ),
      GoRoute(
        path: RouteNames.packages,
        builder: (context, state) => const PackagesPage(),
      ),
      GoRoute(
        path: RouteNames.subscription,
        redirect: (context, state) => RouteNames.packages,
      ),
    ],
  );
});

// ── Shell with floating nav ───────────────────────────────────────────────────

class _MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const _MainShell({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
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
            child: navigationShell,
          ),
          // Floating nav bar
          Positioned(
            bottom: bottomPad + 10,
            left: 16,
            right: 16,
            child: _FloatingNavBar(
              currentIndex: navigationShell.currentIndex,
              onTap: navigationShell.goBranch,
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
            color: const Color(0xFF0D0D12).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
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
    final activeColor = AppColors.brandGreen;
    final inactiveColor = Colors.white.withValues(alpha: 0.35);

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: 68,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon with subtle active background
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? activeColor.withValues(alpha: 0.15)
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


