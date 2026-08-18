import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../core/providers/version_check_provider.dart';
import 'route_names.dart';

/// Bridges Riverpod auth & version check states into a [ChangeNotifier] so [GoRouter] can
/// listen and re-evaluate its redirect guard whenever status changes.
class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authNotifierProvider, (_, next) => notifyListeners());
    _ref.listen<VersionCheckState>(versionCheckProvider, (_, next) => notifyListeners());
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final versionCheck = _ref.read(versionCheckProvider);
    final loc = state.matchedLocation;

    if (versionCheck.status == VersionStatus.updateRequired) {
      if (loc == RouteNames.forceUpdate) return null;
      return RouteNames.forceUpdate;
    }

    // If version is valid and we are somehow on /force-update, send to splash to recheck auth
    if (loc == RouteNames.forceUpdate) {
      return RouteNames.splash;
    }

    final auth = _ref.read(authNotifierProvider);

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
