import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';

class CoinPackage {
  final String id;
  final String label;
  final int coins;
  final double price;
  final String currency;

  const CoinPackage({
    required this.id,
    required this.label,
    required this.coins,
    required this.price,
    required this.currency,
  });

  factory CoinPackage.fromJson(Map<String, dynamic> json) => CoinPackage(
        id: json['id'] as String,
        label: (json['label'] ?? '${json['coins']} Coins') as String,
        coins: json['coins'] as int,
        price: ((json['priceUsd'] ?? json['price'] ?? 0.0) as num).toDouble(),
        currency: (json['currency'] ?? 'USD') as String,
      );
}

class CoinsDatasource {
  final Dio _dio;
  const CoinsDatasource(this._dio);

  Future<List<CoinPackage>> getPackages() async {
    final res = await _dio.get(ApiConstants.coinPackages);
    final list = res.data as List<dynamic>;
    return list
        .map((e) => CoinPackage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> getBalance() async {
    final res = await _dio.get(ApiConstants.coinBalance);
    return (res.data['coinBalance'] as int?) ?? 0;
  }
}

final coinsDatasourceProvider = Provider<CoinsDatasource>((ref) {
  return CoinsDatasource(ref.read(dioClientProvider));
});
