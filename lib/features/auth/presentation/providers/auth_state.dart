import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthState extends Equatable {
  final AuthStatus status;
  final UserEntity? user;
  final String? error;
  final bool isNewUser;
  final bool dailyRewardClaimed;
  final int coinsAwarded;

  const AuthState({
    required this.status,
    this.user,
    this.error,
    this.isNewUser = false,
    this.dailyRewardClaimed = false,
    this.coinsAwarded = 0,
  });

  bool get isLoading => status == AuthStatus.loading;
  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    String? error,
    bool? isNewUser,
    bool? dailyRewardClaimed,
    int? coinsAwarded,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        error: error,
        isNewUser: isNewUser ?? this.isNewUser,
        dailyRewardClaimed: dailyRewardClaimed ?? this.dailyRewardClaimed,
        coinsAwarded: coinsAwarded ?? this.coinsAwarded,
      );

  @override
  List<Object?> get props => [status, user, error, isNewUser, dailyRewardClaimed, coinsAwarded];
}
