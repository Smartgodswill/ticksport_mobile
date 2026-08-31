enum TransactionCategory {
  reward,
  win,
  stake,
  purchase,
  exchange,
  other,
}

class TransactionModel {
  final String id;
  final String type; // 'STAKE_PREDICTION' | 'COIN_PURCHASE' | 'COIN_SWAP'
  final String title;
  final int coins;
  final double? amount;
  final String status;
  final String? backendCategory;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  TransactionModel({
    required this.id,
    required this.type,
    required this.title,
    required this.coins,
    this.amount,
    required this.status,
    this.backendCategory,
    required this.createdAt,
    this.metadata,
  });

  TransactionCategory get category {
    if (backendCategory != null) {
      final bc = backendCategory!.toUpperCase();
      if (bc == 'REWARD') return TransactionCategory.reward;
      if (bc == 'WIN') return TransactionCategory.win;
      if (bc == 'STAKE') return TransactionCategory.stake;
      if (bc == 'PURCHASE') return TransactionCategory.purchase;
      if (bc == 'EXCHANGE') return TransactionCategory.exchange;
    }
    final t = type.toUpperCase();
    if (t.contains('REWARD') || t.contains('STREAK') || t.contains('BONUS') || t.contains('DAILY')) {
      return TransactionCategory.reward;
    }
    if (t.contains('WIN') || t.contains('PAYOUT') || t.contains('WON')) {
      return TransactionCategory.win;
    }
    if (t.contains('STAKE') || t.contains('BET') || t.contains('PREDICTION')) {
      return TransactionCategory.stake;
    }
    if (t.contains('PURCHASE') || t.contains('BUY') || t.contains('DEPOSIT') || t.contains('IAP')) {
      return TransactionCategory.purchase;
    }
    if (t.contains('SWAP') || t.contains('EXCHANGE') || t.contains('WITHDRAW')) {
      return TransactionCategory.exchange;
    }
    return TransactionCategory.other;
  }

  bool get isPredictorRoom {
    final t = type.toUpperCase();
    final m = metadata;
    if (t.contains('PERFECT_5') || t.contains('PREDICTOR_ROOM') || t.contains('ROOM')) {
      return true;
    }
    if (m != null) {
      if (m['roomType'] != null || m['isPredictorRoom'] == true || m['tournamentId'] != null || m['poolId'] != null) {
        return true;
      }
    }
    return false;
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      coins: (json['coins'] as num?)?.toInt() ?? int.tryParse(json['coins']?.toString() ?? '') ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? double.tryParse(json['amount']?.toString() ?? ''),
      status: (json['status'] ?? '').toString(),
      backendCategory: json['category']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? json['created_at']?.toString() ?? '') ?? DateTime.now(),
      metadata: json['metadata'] is Map ? Map<String, dynamic>.from(json['metadata'] as Map) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'coins': coins,
        'amount': amount,
        'status': status,
        'category': backendCategory,
        'createdAt': createdAt.toIso8601String(),
        'metadata': metadata,
      };
}
