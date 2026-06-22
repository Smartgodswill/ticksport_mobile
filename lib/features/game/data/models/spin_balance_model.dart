class SpinBalanceModel {
  final int coinBalance;
  final int freeSpinsAvailable;
  final bool canSpinFree;
  final double pendingPayout;
  final int adsWatchedToday;
  final int adLimit;
  final DateTime? nextAdReset;
  final int bubbleBalance;

  const SpinBalanceModel({
    required this.coinBalance,
    required this.freeSpinsAvailable,
    required this.canSpinFree,
    required this.pendingPayout,
    required this.adsWatchedToday,
    required this.adLimit,
    this.nextAdReset,
    required this.bubbleBalance,
  });

  factory SpinBalanceModel.fromJson(Map<String, dynamic> json) {
    return SpinBalanceModel(
      coinBalance: (json['coinBalance'] as int?) ?? 0,
      freeSpinsAvailable: (json['freeSpinsAvailable'] as int?) ?? 0,
      canSpinFree: (json['canSpinFree'] as bool?) ?? false,
      pendingPayout: (json['pendingPayout'] is int)
          ? (json['pendingPayout'] as int).toDouble()
          : ((json['pendingPayout'] as num?) ?? 0.0).toDouble(),
      adsWatchedToday: (json['adsWatchedToday'] as int?) ?? 0,
      adLimit: (json['adLimit'] as int?) ?? 4,
      nextAdReset: json['nextAdReset'] != null
          ? DateTime.tryParse(json['nextAdReset'] as String)
          : null,
      bubbleBalance: (json['bubbleBalance'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'coinBalance': coinBalance,
        'freeSpinsAvailable': freeSpinsAvailable,
        'canSpinFree': canSpinFree,
        'pendingPayout': pendingPayout,
        'adsWatchedToday': adsWatchedToday,
        'adLimit': adLimit,
        'nextAdReset': nextAdReset?.toIso8601String(),
        'bubbleBalance': bubbleBalance,
      };
}
