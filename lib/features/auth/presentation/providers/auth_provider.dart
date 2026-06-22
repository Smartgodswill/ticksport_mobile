import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/cache/cache_manager.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/use_case.dart';
import '../../../../core/constants/api_constants.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/usecases/login_with_google_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../../profile/data/datasources/avatar_datasource.dart';
import 'auth_state.dart';

// ─── Use-case providers ────────────────────────────────────────────────────

final loginWithGoogleUseCaseProvider = Provider<LoginWithGoogleUseCase>((ref) {
  return LoginWithGoogleUseCase(ref.read(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.read(authRepositoryProvider));
});

// ─── Auth notifier ─────────────────────────────────────────────────────────

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Wire up the global 401 handler so any Dio request can trigger logout.
    AuthInterceptor.onUnauthorized = () => forceLogout().ignore();
    Future.microtask(_checkExistingAuth);
    return const AuthState(status: AuthStatus.initial);
  }

  // ── Startup auth check ──────────────────────────────────────────────────

  Future<void> _checkExistingAuth() async {
    try {
      final token = await CacheManager().getJwt();
      if (token != null) {
        ref.read(dioClientProvider).options.headers['Authorization'] =
            'Bearer $token';

        // Fetch fresh user profile from backend
        final dio = ref.read(dioClientProvider);
        final response = await dio.get(ApiConstants.userMe);
        final userJson = response.data['user'] != null
            ? (response.data['user'] as Map<String, dynamic>)
            : (response.data as Map<String, dynamic>);
        final user = UserModel.fromJson(userJson).toEntity();

        state = AuthState(status: AuthStatus.authenticated, user: user);
      } else {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (_) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  // ── Sign in ─────────────────────────────────────────────────────────────

  Future<void> signInWithGoogle() async {
    state = const AuthState(status: AuthStatus.loading);
    final result =
        await ref.read(loginWithGoogleUseCaseProvider).call(const NoParams());
    result.fold(
      (failure) => state = AuthState(
        status: AuthStatus.unauthenticated,
        error: failure.message,
      ),
      (loginResult) => state = AuthState(
        status: AuthStatus.authenticated,
        user: loginResult.user,
        isNewUser: loginResult.isNewUser,
        dailyRewardClaimed: loginResult.dailyRewardClaimed,
        coinsAwarded: loginResult.coinsAwarded,
      ),
    );
  }

  /// Updates the user's avatar via PATCH /users/avatar and refreshes local state.
  Future<void> updateAvatar(String avatarUrl) async {
    if (state.user == null) return;
    try {
      final newUrl = await ref
          .read(avatarDatasourceProvider)
          .updateAvatar(avatarUrl);
      final updatedUser = state.user!.copyWith(avatarUrl: newUrl);
      state = state.copyWith(user: updatedUser);
    } catch (_) {
      // Silently ignore — avatar update is non-critical
    }
  }

  /// Call after showing the reward popup so it doesn't fire again on rebuild.
  void clearRewardFlags() {
    state = state.copyWith(
      isNewUser: false,
      dailyRewardClaimed: false,
      coinsAwarded: 0,
    );
  }

  // ── Sign out ────────────────────────────────────────────────────────────

  Future<void> logout() async {
    state = const AuthState(status: AuthStatus.loading);
    await ref.read(logoutUseCaseProvider).call(const NoParams());
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Called automatically by [AuthInterceptor] on any 401 response.
  Future<void> forceLogout() async {
    await CacheManager().clearAuth();
    ref.read(dioClientProvider).options.headers.remove('Authorization');
    await FirebaseAuth.instance.signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
