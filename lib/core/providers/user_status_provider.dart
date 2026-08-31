import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/dio_client.dart';
import '../constants/api_constants.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/providers/auth_state.dart';

// ── Model ───────────────────────────────────────────────────────────────────

class StatusFeatures {
  final bool liveMatches;
  final String aiPrompts;
  final int aiPromptCost;
  final int? matchWatchCost;
  final int monthlyCoins;
  final int welcomeCoins;

  const StatusFeatures({
    required this.liveMatches,
    required this.aiPrompts,
    required this.aiPromptCost,
    this.matchWatchCost,
    required this.monthlyCoins,
    required this.welcomeCoins,
  });

  bool get allNews => liveMatches;

  factory StatusFeatures.fromJson(Map<String, dynamic> json) => StatusFeatures(
        liveMatches: json['liveMatches'] as bool? ?? false,
        aiPrompts: (json['aiPrompts'] ?? '') as String,
        aiPromptCost: json['aiPromptCost'] as int? ?? 60,
        matchWatchCost: json['matchWatchCost'] as int?,
        monthlyCoins: json['monthlyCoins'] as int? ?? 0,
        welcomeCoins: json['welcomeCoins'] as int? ?? 0,
      );

  static const locked = StatusFeatures(
    liveMatches: false,
    aiPrompts: '5 total (lifetime)',
    aiPromptCost: 60,
    matchWatchCost: null,
    monthlyCoins: 0,
    welcomeCoins: 200,
  );
}

class UserSubscription {
  final String? period;
  final DateTime? start;
  final DateTime? end;
  final bool active;
  final int daysRemaining;

  const UserSubscription({
    this.period,
    this.start,
    this.end,
    required this.active,
    required this.daysRemaining,
  });

  factory UserSubscription.fromJson(Map<String, dynamic> json) => UserSubscription(
        period: json['period'] as String?,
        start: json['start'] != null ? DateTime.tryParse(json['start'] as String) : null,
        end: json['end'] != null ? DateTime.tryParse(json['end'] as String) : null,
        active: json['active'] as bool? ?? false,
        daysRemaining: json['daysRemaining'] as int? ?? 0,
      );

  static const inactive = UserSubscription(
    period: null,
    start: null,
    end: null,
    active: false,
    daysRemaining: 0,
  );
}

class UserStatus {
  final String plan;
  final int coinBalance;
  final int cashbackBalance;
  final int streakCount;
  final int aiPromptCount;
  final int? aiPromptsRemaining;
  final UserSubscription subscription;
  final StatusFeatures features;

  const UserStatus({
    required this.plan,
    required this.coinBalance,
    this.cashbackBalance = 0,
    this.streakCount = 0,
    required this.aiPromptCount,
    this.aiPromptsRemaining,
    required this.subscription,
    required this.features,
  });

  bool get isBasic => plan == 'FREE';
  bool get isStandard => plan == 'STANDARD';
  bool get isPro => plan == 'PRO';
  bool get isPremium => plan == 'STANDARD' || plan == 'PRO';

  factory UserStatus.fromJson(Map<String, dynamic> json) => UserStatus(
        plan: json['plan'] as String? ?? 'FREE',
        coinBalance: json['coinBalance'] as int? ?? 0,
        cashbackBalance: json['cashbackBalance'] as int? ?? 0,
        streakCount: json['streakCount'] as int? ?? 0,
        aiPromptCount: json['aiPromptCount'] as int? ?? 0,
        aiPromptsRemaining: json['aiPromptsRemaining'] as int?,
        subscription: UserSubscription.fromJson(
          json['subscription'] as Map<String, dynamic>? ?? {},
        ),
        features: StatusFeatures.fromJson(
          json['features'] as Map<String, dynamic>? ?? {},
        ),
      );

  static const empty = UserStatus(
    plan: 'FREE',
    coinBalance: 0,
    cashbackBalance: 0,
    streakCount: 0,
    aiPromptCount: 0,
    subscription: UserSubscription.inactive,
    features: StatusFeatures.locked,
  );}

// ── Notifier ────────────────────────────────────────────────────────────────

class UserStatusNotifier extends AsyncNotifier<UserStatus> {
  @override
  Future<UserStatus> build() async {
    final auth = ref.watch(authNotifierProvider);
    if (auth.status != AuthStatus.authenticated) return UserStatus.empty;
    final dio = ref.read(dioClientProvider);
    final res = await dio.get(ApiConstants.userStatus);
    return UserStatus.fromJson(res.data as Map<String, dynamic>);
  }

  void refresh() => ref.invalidateSelf();
}

final userStatusProvider =
    AsyncNotifierProvider<UserStatusNotifier, UserStatus>(
  UserStatusNotifier.new,
);
