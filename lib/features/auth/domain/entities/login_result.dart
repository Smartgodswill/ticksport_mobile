import 'user_entity.dart';

class LoginResult {
  final UserEntity user;
  final bool isNewUser;
  final bool dailyRewardClaimed;
  final int coinsAwarded;

  const LoginResult({
    required this.user,
    required this.isNewUser,
    required this.dailyRewardClaimed,
    required this.coinsAwarded,
  });
}
