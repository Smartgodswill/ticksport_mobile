class StreakDayReward {
  final int day;
  final int coins;
  final int freeSpins;
  final int bubbles;
  final int streakFreeze;
  final String label;
  final String status; // 'COMPLETED' | 'AVAILABLE' | 'LOCKED'

  StreakDayReward({
    required this.day,
    required this.coins,
    required this.freeSpins,
    required this.bubbles,
    required this.streakFreeze,
    required this.label,
    required this.status,
  });

  factory StreakDayReward.fromJson(Map<String, dynamic> json) {
    return StreakDayReward(
      day: json["day"] ?? 1,
      coins: json["coins"] ?? 0,
      freeSpins: json["freeSpins"] ?? 0,
      bubbles: json["bubbles"] ?? 0,
      streakFreeze: json["streakFreeze"] ?? 0,
      label: json["label"] ?? "",
      status: json["status"] ?? "LOCKED",
    );
  }
}

class StreakStatusModel {
  final int currentStreak;
  final int longestStreak;
  final int streakFreezeTokens;
  final int cashbackBalance;
  final int walletBalance;
  final bool claimedToday;
  final bool canClaimToday;
  final bool streakSavedByFreeze;
  final int activeCycleDay;
  final StreakDayReward todayReward;
  final List<StreakDayReward> days;

  StreakStatusModel({
    required this.currentStreak,
    required this.longestStreak,
    required this.streakFreezeTokens,
    this.cashbackBalance = 0,
    this.walletBalance = 0,
    required this.claimedToday,
    required this.canClaimToday,
    required this.streakSavedByFreeze,
    required this.activeCycleDay,
    required this.todayReward,
    required this.days,
  });

  factory StreakStatusModel.fromJson(Map<String, dynamic> json) {
    final daysList = (json["days"] as List<dynamic>?) ?? [];
    return StreakStatusModel(
      currentStreak: json["currentStreak"] ?? 0,
      longestStreak: json["longestStreak"] ?? 0,
      streakFreezeTokens: json["streakFreezeTokens"] ?? 0,
      cashbackBalance: json["cashbackBalance"] ?? 0,
      walletBalance: json["walletBalance"] ?? 0,
      claimedToday: json["claimedToday"] ?? false,
      canClaimToday: json["canClaimToday"] ?? true,
      streakSavedByFreeze: json["streakSavedByFreeze"] ?? false,
      activeCycleDay: json["activeCycleDay"] ?? 1,
      todayReward: json["todayReward"] != null
          ? StreakDayReward.fromJson(json["todayReward"])
          : StreakDayReward(day: 1, coins: 10, freeSpins: 0, bubbles: 0, streakFreeze: 0, label: "10 Coins", status: "AVAILABLE"),
      days: daysList.map((d) => StreakDayReward.fromJson(d as Map<String, dynamic>)).toList(),
    );
  }
}
