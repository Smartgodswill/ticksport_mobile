import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/prediction_model.dart';
import '../models/transaction_model.dart';
import '../models/transaction_detail_model.dart';

class PredictionsRemoteDataSource {
  final Dio _dio;
  const PredictionsRemoteDataSource(this._dio);

  List<dynamic> _extractList(dynamic data) {
    if (data == null) return [];
    if (data is List) return data;
    if (data is Map) {
      if (data['transactions'] is List) return data['transactions'] as List<dynamic>;
      if (data['data'] is List) return data['data'] as List<dynamic>;
      if (data['items'] is List) return data['items'] as List<dynamic>;
      if (data['results'] is List) return data['results'] as List<dynamic>;
      if (data['response'] is List) return data['response'] as List<dynamic>;
    }
    return [];
  }

  Future<List<PredictionModel>> getPredictions() async {
    final res = await _dio.get(ApiConstants.predictions);
    final list = _extractList(res.data);
    return list.map((e) => PredictionModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PredictionModel> getPredictionDetail(String id) async {
    final res = await _dio.get('${ApiConstants.predictions}/$id');
    return PredictionModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<TransactionModel>> getMergedTransactions() async {
    final res = await _dio.get(ApiConstants.coinTransactionsMerged);
    final list = _extractList(res.data);
    return list.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<TransactionModel>> getMergedTransactionsPaginated({required int page, required int limit}) async {
    final res = await _dio.get(
      ApiConstants.coinTransactionsMerged,
      queryParameters: {
        'page': page,
        'limit': limit,
      },
    );
    final list = _extractList(res.data);
    return list.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<TransactionDetailModel> getTransactionDetail(String id) async {
    final res = await _dio.get('${ApiConstants.coinTransactionDetail}/$id');
    return TransactionDetailModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<PredictionModel> placePrediction({
    required String match,
    required String prediction,
    required int coinsStaked,
    required double odds,
    int? fixtureId,
  }) async {
    final res = await _dio.post(
      ApiConstants.predictions,
      data: {
        'match': match,
        'prediction': prediction,
        'coinsStaked': coinsStaked,
        'metadata': {
          'odds': odds,
          'fixtureId': fixtureId,
        },
      },
    );
    return PredictionModel.fromJson(res.data as Map<String, dynamic>);
  }
}

final predictionsRemoteDataSourceProvider = Provider<PredictionsRemoteDataSource>((ref) {
  return PredictionsRemoteDataSource(ref.read(dioClientProvider));
});
