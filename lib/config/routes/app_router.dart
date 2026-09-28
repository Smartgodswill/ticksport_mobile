import 'package:ticksport/features/gamification/presentation/pages/rewards_screen.dart';
import 'package:ticksport/features/gamification/presentation/pages/leaderboard_screen.dart';
import 'package:ticksport/features/game/presentation/pages/match_predictor_page.dart';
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
import '../../features/updates/presentation/pages/updates_tab.dart';
import '../../features/matches/presentation/pages/match_detail_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/coins/presentation/pages/packages_page.dart';
import '../../features/game/presentation/pages/game_page.dart';
import '../../features/game/presentation/pages/games_lobby_page.dart';
import 'package:ticksport/features/game/presentation/pages/spin_history_page.dart';
import 'package:ticksport/features/game/presentation/pages/manager_game_page.dart';
import 'package:ticksport/features/predictions/presentation/pages/predictions_page.dart';
import 'package:ticksport/features/predictions/presentation/pages/predictions_history_page.dart';
import 'package:ticksport/features/predictions/presentation/pages/transaction_details_screen.dart';
import '../../features/fan_club/presentation/pages/fan_club_home_page.dart';
import '../../features/fan_club/presentation/pages/select_league_page.dart';
import '../../features/fan_club/presentation/pages/select_club_page.dart';
import '../../features/fan_club/presentation/pages/club_squad_roster_page.dart';
import '../../features/fan_club/presentation/pages/player_shortlist_page.dart';
import '../../features/fan_club/presentation/pages/vote_confirmation_page.dart';
import '../../features/fan_club/presentation/pages/results_winner_page.dart';
import '../../features/fan_club/data/models/fan_club_model.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.read(routerNotifierProvider);
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.splash,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.forceUpdate,
        builder: (context, state) => const ForceUpdatePage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.newsDetail,
        builder: (context, state) =>
            NewsDetailScreen(newsItem: state.extra as NewsEntity),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.matchDetail,
        builder: (context, state) => MatchDetailPage(
          matchId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.spinGame,
        builder: (context, state) => const GamePage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.spinHistory,
        builder: (context, state) => const SpinHistoryPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.managerGame,
        builder: (context, state) => const ManagerGamePage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.matchPredictor,
        builder: (context, state) => const MatchPredictorPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.fanClubHome,
        builder: (context, state) => const FanClubHomePage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.fanClubSelectLeague,
        builder: (context, state) => const SelectLeaguePage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.fanClubClubPlayers,
        builder: (context, state) {
          final clubId = int.tryParse(state.pathParameters['clubId'] ?? '') ?? 0;
          final club = state.extra is FanClubTeam ? state.extra as FanClubTeam : null;
          return ClubSquadRosterPage(clubId: clubId, club: club);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.fanClubSelectClub,
        builder: (context, state) {
          final leagueId = int.tryParse(state.pathParameters['leagueId'] ?? '') ?? 0;
          final league = state.extra as FanClubLeague?;
          return SelectClubPage(leagueId: leagueId, league: league);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.fanClubShortlist,
        builder: (context, state) {
          final cycleId = state.pathParameters['cycleId'] ?? '';
          return PlayerShortlistPage(cycleId: cycleId);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.fanClubConfirmation,
        builder: (context, state) {
          final cycleId = state.pathParameters['cycleId'] ?? '';
          final extraMap = state.extra as Map<String, dynamic>?;
          return VoteConfirmationPage(
            cycleId: cycleId,
            cycle: extraMap?['cycle'] as VotingCycleDetailModel?,
            nominee: extraMap?['nominee'] as CycleNomineeModel?,
            receipt: extraMap?['receipt'] as UserVoteReceipt?,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.fanClubResults,
        builder: (context, state) {
          final cycleId = state.pathParameters['cycleId'] ?? '';
          return ResultsWinnerPage(cycleId: cycleId);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.rewards,
        builder: (context, state) => const RewardsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.leaderboard,
        builder: (context, state) => const LeaderboardScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.predictions,
        builder: (context, state) => const PredictionsHistoryPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.transactions,
        builder: (context, state) => const PredictionsPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.transactionDetails,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? (state.extra as String? ?? '');
          return TransactionDetailsScreen(transactionId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.packages,
        builder: (context, state) => const PackagesPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: RouteNames.tournaments,
        builder: (context, state) => const TournamentListPage(),
      ),
      GoRoute(
        path: RouteNames.subscription,
        redirect: (context, state) => RouteNames.packages,
      ),

      // Main shell — 4 tabs (Home, News, Games, Profile)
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
          // 1 – Updates
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.matches,
                builder: (context, state) => const UpdatesTab(),
              ),
            ],
          ),
          // 2 – Games lobby
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.game,
                builder: (context, state) => const GamesLobbyPage(),
              ),
            ],
          ),
          // 3 – Profile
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

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: widget.navigationShell,
      bottomNavigationBar: _StandardNavBar(
        currentIndex: widget.navigationShell.currentIndex,
        onTap: widget.navigationShell.goBranch,
      ),
    );
  }
}

// ── Standard docked nav bar ───────────────────────────────────────────────────

class _StandardNavBar extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onTap;

  const _StandardNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE4E4E7);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
            color: borderColor,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
                index: 0,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
              _NavItem(
                icon: Icons.campaign_outlined,
                activeIcon: Icons.campaign_rounded,
                label: 'Updates',
                index: 1,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
              _NavItem(
                icon: Icons.stadium_outlined,
                activeIcon: Icons.stadium_rounded,
                label: 'Fan Zone',
                index: 2,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Profile',
                index: 3,
                currentIndex: currentIndex,
                onTap: onTap,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isActive = index == currentIndex;
    final activeColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final inactiveColor = isDark ? AppColors.darkTextSecondary : const Color(0xFF71717A);

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? activeColor : inactiveColor,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive ? activeColor : inactiveColor,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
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


