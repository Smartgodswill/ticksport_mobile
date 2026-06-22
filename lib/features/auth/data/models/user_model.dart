import '../../domain/entities/user_entity.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final String plan;
  final int coinBalance;

  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.avatarUrl,
    required this.plan,
    required this.coinBalance,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String,
        displayName: (json['displayName'] as String?) ?? '',
        avatarUrl: json['avatarUrl'] as String?,
        plan: (json['plan'] as String?) ?? 'FREE',
        coinBalance: (json['coinBalance'] as int?) ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        'plan': plan,
        'coinBalance': coinBalance,
      };

  UserEntity toEntity() => UserEntity(
        id: id,
        email: email,
        displayName: displayName,
        plan: plan,
        coinBalance: coinBalance,
        avatarUrl: avatarUrl,
      );
}
