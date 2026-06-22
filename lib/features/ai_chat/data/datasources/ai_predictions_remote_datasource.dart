import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/ai_prediction_model.dart';

class AiPredictionsRemoteDataSource {
  final Dio _dio;
  const AiPredictionsRemoteDataSource(this._dio);

  Future<List<AiPredictionModel>> getAiPredictions() async {
    final res = await _dio.get(ApiConstants.aiPredictions);
    final list = res.data as List<dynamic>;
    return list
        .map((e) => AiPredictionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<GenerateAiPredictionResult> generateAiPrediction({
    required String matchId,
    required String homeTeam,
    required String awayTeam,
    required String date,
    required String time,
  }) async {
    final res = await _dio.post(
      ApiConstants.aiPredictions,
      data: {
        'matchId': int.tryParse(matchId) ?? matchId,
        'homeTeam': homeTeam,
        'awayTeam': awayTeam,
        'date': date,
        'time': time,
      },
    );
    return GenerateAiPredictionResult.fromJson(
        res.data as Map<String, dynamic>);
  }
}

final aiPredictionsRemoteDataSourceProvider =
    Provider<AiPredictionsRemoteDataSource>((ref) {
  return AiPredictionsRemoteDataSource(ref.read(dioClientProvider));
});
