import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import 'route_names.dart';

/// Bridges Riverpod auth state into a [ChangeNotifier] so [GoRouter] can
/// listen and re-evaluate its redirect guard whenever auth status changes.
class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authNotifierProvider, (_, next) => notifyListeners());
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final auth = _ref.read(authNotifierProvider);
    final loc = state.matchedLocation;

    // Keep showing splash while the JWT check is still running.
    if (auth.status == AuthStatus.initial) return null;

    // Once auth resolves, splash must always exit — never stay there.
    if (loc == RouteNames.splash) {
      return auth.isAuthenticated ? RouteNames.home : RouteNames.login;
    }

    final isAuthScreen =
        loc == RouteNames.login || loc == RouteNames.register;

    if (auth.isAuthenticated && isAuthScreen) return RouteNames.home;
    if (!auth.isAuthenticated && !isAuthScreen) return RouteNames.login;

    return null;
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});
