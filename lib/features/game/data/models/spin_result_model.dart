class SpinResultModel {
  final String? id;
  final String segment;
  final int coinsWon;
  final int? coinsCharged;
  final int? newBalance;
  final int? freeSpinsAvailable;
  final String? message;
  final bool wasFreeSpin;
  final DateTime? createdAt;

  const SpinResultModel({
    this.id,
    required this.segment,
    required this.coinsWon,
    this.coinsCharged,
    this.newBalance,
    this.freeSpinsAvailable,
    this.message,
    required this.wasFreeSpin,
    this.createdAt,
  });

  factory SpinResultModel.fromJson(Map<String, dynamic> json) {
    return SpinResultModel(
      id: json['id'] as String?,
      segment: (json['segment'] as String?) ?? '',
      coinsWon: (json['coinsWon'] as int?) ?? 0,
      coinsCharged: json['coinsCharged'] as int?,
      newBalance: json['newBalance'] as int?,
      freeSpinsAvailable: json['freeSpinsAvailable'] as int?,
      message: json['message'] as String?,
      wasFreeSpin: (json['wasFreeSpin'] as bool?) ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'segment': segment,
        'coinsWon': coinsWon,
        if (coinsCharged != null) 'coinsCharged': coinsCharged,
        if (newBalance != null) 'newBalance': newBalance,
        if (freeSpinsAvailable != null) 'freeSpinsAvailable': freeSpinsAvailable,
        if (message != null) 'message': message,
        'wasFreeSpin': wasFreeSpin,
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      };
}
