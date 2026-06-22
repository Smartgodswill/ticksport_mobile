import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/prediction_model.dart';
import '../models/transaction_model.dart';

class PredictionsRemoteDataSource {
  final Dio _dio;
  const PredictionsRemoteDataSource(this._dio);

  Future<List<PredictionModel>> getPredictions() async {
    final res = await _dio.get(ApiConstants.predictions);
    final list = res.data as List<dynamic>;
    return list.map((e) => PredictionModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PredictionModel> getPredictionDetail(String id) async {
    final res = await _dio.get('${ApiConstants.predictions}/$id');
    return PredictionModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<TransactionModel>> getMergedTransactions() async {
    final res = await _dio.get(ApiConstants.coinTransactionsMerged);
    final list = res.data as List<dynamic>;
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
    final list = res.data as List<dynamic>;
    return list.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>)).toList();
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
