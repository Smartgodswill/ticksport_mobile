import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String displayName;
  final String plan;
  final int coinBalance;
  final String? avatarUrl;

  const UserEntity({
    required this.id,
    required this.email,
    required this.displayName,
    required this.plan,
    required this.coinBalance,
    this.avatarUrl,
  });

  bool get isPro => plan == 'PRO';
  bool get isStandard => plan == 'STANDARD';
  bool get isPremium => plan == 'STANDARD' || plan == 'PRO';

  UserEntity copyWith({
    String? id,
    String? email,
    String? displayName,
    String? plan,
    int? coinBalance,
    String? avatarUrl,
  }) =>
      UserEntity(
        id: id ?? this.id,
        email: email ?? this.email,
        displayName: displayName ?? this.displayName,
        plan: plan ?? this.plan,
        coinBalance: coinBalance ?? this.coinBalance,
        avatarUrl: avatarUrl ?? this.avatarUrl,
      );

  @override
  List<Object?> get props => [id, email];
}
