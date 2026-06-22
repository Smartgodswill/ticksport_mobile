class TransactionModel {
  final String id;
  final String type; // 'STAKE_PREDICTION' | 'COIN_PURCHASE' | 'COIN_SWAP'
  final String title;
  final int coins;
  final double? amount;
  final String status;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  TransactionModel({
    required this.id,
    required this.type,
    required this.title,
    required this.coins,
    this.amount,
    required this.status,
    required this.createdAt,
    this.metadata,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      type: json['type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      coins: json['coins'] as int? ?? 0,
      amount: (json['amount'] as num?)?.toDouble(),
      status: json['status'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String? ?? json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'coins': coins,
        'amount': amount,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'metadata': metadata,
      };
}
