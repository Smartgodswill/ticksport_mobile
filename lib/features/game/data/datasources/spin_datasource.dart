import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/spin_balance_model.dart';
import '../models/spin_result_model.dart';

class SpinDatasource {
  final Dio _dio;
  const SpinDatasource(this._dio);

  Future<SpinBalanceModel> getBalance() async {
    final res = await _dio.get(ApiConstants.spinBalance);
    return SpinBalanceModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<SpinResultModel> spin() async {
    final res = await _dio.post(ApiConstants.spin);
    return SpinResultModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> watchAd() async {
    final res = await _dio.post(ApiConstants.adReward);
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> purchaseCoins(String packageId) async {
    final res = await _dio.post(
      ApiConstants.coinsPurchase,
      data: {'packageId': packageId},
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> convertCoins(int coins) async {
    final res = await _dio.post(
      ApiConstants.coinsConvert,
      data: {'coins': coins},
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> useBubbles() async {
    final res = await _dio.post(ApiConstants.useBubbles);
    return res.data as Map<String, dynamic>;
  }

  Future<List<SpinResultModel>> getHistory() async {
    final res = await _dio.get(ApiConstants.spinHistory);
    final list = res.data as List<dynamic>;
    return list
        .map((e) => SpinResultModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getHistoryPaginated(int page) async {
    final res = await _dio.get(
      ApiConstants.spinHistoryAll,
      queryParameters: {'page': page},
    );
    return res.data as Map<String, dynamic>;
  }
}

final spinDatasourceProvider = Provider<SpinDatasource>((ref) {
  return SpinDatasource(ref.read(dioClientProvider));
});
