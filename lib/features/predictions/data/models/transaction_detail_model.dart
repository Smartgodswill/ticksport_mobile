import '../../../gamification/data/models/weekly_reward_model.dart';
class PredictionDetail {
  final String predictionId;
  final String match;
  final String? league;
  final String pick;
  final int coinsStaked;
  final int? coinsWon;
  final String status;
  final String? matchDate;
  final String? homeTeam;
  final String? awayTeam;
  final int? homeScore;
  final int? awayScore;
  final bool isWon;

  PredictionDetail({
    required this.predictionId,
    required this.match,
    this.league,
    required this.pick,
    required this.coinsStaked,
    this.coinsWon,
    required this.status,
    this.matchDate,
    this.homeTeam,
    this.awayTeam,
    this.homeScore,
    this.awayScore,
    this.isWon = false,
  });

  factory PredictionDetail.fromJson(Map<String, dynamic> json) {
    return PredictionDetail(
      predictionId: json['predictionId']?.toString() ?? '',
      match: json['match']?.toString() ?? '',
      league: json['league']?.toString(),
      pick: json['pick']?.toString() ?? '',
      coinsStaked: (json['coinsStaked'] as num?)?.toInt() ?? 0,
      coinsWon: (json['coinsWon'] as num?)?.toInt(),
      status: json['status']?.toString() ?? 'PENDING',
      matchDate: json['matchDate']?.toString(),
      homeTeam: json['homeTeam']?.toString(),
      awayTeam: json['awayTeam']?.toString(),
      homeScore: (json['homeScore'] as num?)?.toInt(),
      awayScore: (json['awayScore'] as num?)?.toInt(),
      isWon: json['isWon'] as bool? ?? false,
    );
  }
}

class StreakDetail {
  final int day;
  final int streakCount;
  final bool isVip;
  final int freeSpinsAwarded;
  final int bubblesAwarded;
  final int streakShieldsAwarded;

  StreakDetail({
    required this.day,
    required this.streakCount,
    this.isVip = false,
    this.freeSpinsAwarded = 0,
    this.bubblesAwarded = 0,
    this.streakShieldsAwarded = 0,
  });

  factory StreakDetail.fromJson(Map<String, dynamic> json) {
    return StreakDetail(
      day: (json['day'] as num?)?.toInt() ?? 1,
      streakCount: (json['streakCount'] as num?)?.toInt() ?? 1,
      isVip: json['isVip'] as bool? ?? false,
      freeSpinsAwarded: (json['freeSpinsAwarded'] as num?)?.toInt() ?? 0,
      bubblesAwarded: (json['bubblesAwarded'] as num?)?.toInt() ?? 0,
      streakShieldsAwarded: (json['streakShieldsAwarded'] as num?)?.toInt() ?? 0,
    );
  }
}

class SpinDetail {
  final String segment;
  final bool wasFreeSpin;
  final bool isVip;
  final int coinsWon;
  final double? cashPendingIncrement;

  SpinDetail({
    required this.segment,
    this.wasFreeSpin = false,
    this.isVip = false,
    this.coinsWon = 0,
    this.cashPendingIncrement,
  });

  factory SpinDetail.fromJson(Map<String, dynamic> json) {
    return SpinDetail(
      segment: json['segment']?.toString() ?? '',
      wasFreeSpin: json['wasFreeSpin'] as bool? ?? false,
      isVip: json['isVip'] as bool? ?? false,
      coinsWon: (json['coinsWon'] as num?)?.toInt() ?? 0,
      cashPendingIncrement: (json['cashPendingIncrement'] as num?)?.toDouble(),
    );
  }
}

class IapDetail {
  final String? packageId;
  final String? packageName;
  final double? amountUsd;
  final String channel;

  IapDetail({
    this.packageId,
    this.packageName,
    this.amountUsd,
    this.channel = 'Google Play Store',
  });

  factory IapDetail.fromJson(Map<String, dynamic> json) {
    return IapDetail(
      packageId: json['packageId']?.toString(),
      packageName: json['packageName']?.toString(),
      amountUsd: (json['amountUsd'] as num?)?.toDouble(),
      channel: json['channel']?.toString() ?? 'Google Play Store',
    );
  }
}

class LedgerAudit {
  final String? walletId;
  final String purpose;
  final String type;
  final String channel;
  final String reference;

  LedgerAudit({
    this.walletId,
    required this.purpose,
    required this.type,
    required this.channel,
    required this.reference,
  });

  factory LedgerAudit.fromJson(Map<String, dynamic> json) {
    return LedgerAudit(
      walletId: json['walletId']?.toString(),
      purpose: json['purpose']?.toString() ?? '',
      type: json['type']?.toString() ?? 'CREDIT',
      channel: json['channel']?.toString() ?? 'In-App Wallet',
      reference: json['reference']?.toString() ?? '',
    );
  }
}

class TransactionDetailModel {
  final String id;
  final String reference;
  final String category;
  final String type;
  final String title;
  final String description;
  final int coins;
  final double? amountUsd;
  final String status;
  final DateTime createdAt;
  final int? walletBalanceAfter;

  final PredictionDetail? predictionDetail;
  final StreakDetail? streakDetail;
  final SpinDetail? spinDetail;
  final IapDetail? iapDetail;
  final WeeklyRewardDropModel? weeklyDropDetail;
  final LedgerAudit ledger;

  TransactionDetailModel({
    required this.id,
    required this.reference,
    required this.category,
    required this.type,
    required this.title,
    required this.description,
    required this.coins,
    this.amountUsd,
    required this.status,
    required this.createdAt,
    this.walletBalanceAfter,
    this.predictionDetail,
    this.streakDetail,
    this.spinDetail,
    this.iapDetail,
    this.weeklyDropDetail,
    required this.ledger,
  });

  factory TransactionDetailModel.fromJson(Map<String, dynamic> json) {
    return TransactionDetailModel(
      id: json['id']?.toString() ?? '',
      reference: json['reference']?.toString() ?? '',
      category: json['category']?.toString() ?? 'OTHER',
      type: json['type']?.toString() ?? 'CREDIT',
      title: json['title']?.toString() ?? 'Transaction Detail',
      description: json['description']?.toString() ?? '',
      coins: (json['coins'] as num?)?.toInt() ?? 0,
      amountUsd: (json['amountUsd'] as num?)?.toDouble(),
      status: json['status']?.toString() ?? 'SUCCESS',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      walletBalanceAfter: (json['walletBalanceAfter'] as num?)?.toInt(),
      predictionDetail: json['predictionDetail'] != null
          ? PredictionDetail.fromJson(Map<String, dynamic>.from(json['predictionDetail'] as Map))
          : null,
      streakDetail: json['streakDetail'] != null
          ? StreakDetail.fromJson(Map<String, dynamic>.from(json['streakDetail'] as Map))
          : null,
      spinDetail: json['spinDetail'] != null
          ? SpinDetail.fromJson(Map<String, dynamic>.from(json['spinDetail'] as Map))
          : null,
      iapDetail: json['iapDetail'] != null
          ? IapDetail.fromJson(Map<String, dynamic>.from(json['iapDetail'] as Map))
          : null,
      weeklyDropDetail: json['weeklyDropDetail'] != null
          ? WeeklyRewardDropModel.fromJson(Map<String, dynamic>.from(json['weeklyDropDetail'] as Map))
          : null,
      ledger: json['ledger'] != null
          ? LedgerAudit.fromJson(Map<String, dynamic>.from(json['ledger'] as Map))
          : LedgerAudit(
              purpose: 'TRANSACTION',
              type: 'CREDIT',
              channel: 'In-App Wallet',
              reference: json['reference']?.toString() ?? '',
            ),
    );
  }
}
