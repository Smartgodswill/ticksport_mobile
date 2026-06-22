import 'user_model.dart';

class AuthResponseModel {
  final String token;
  final UserModel user;
  final bool isNewUser;
  final bool dailyRewardClaimed;
  final int coinsAwarded;

  const AuthResponseModel({
    required this.token,
    required this.user,
    required this.isNewUser,
    required this.dailyRewardClaimed,
    required this.coinsAwarded,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) =>
      AuthResponseModel(
        token: json['token'] as String,
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
        isNewUser: (json['isNewUser'] as bool?) ?? false,
        dailyRewardClaimed: (json['dailyRewardClaimed'] as bool?) ?? false,
        coinsAwarded: (json['coinsAwarded'] as int?) ?? 0,
      );
}
