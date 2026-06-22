import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../matches/domain/entities/match_entity.dart';
import '../../data/datasources/ai_predictions_remote_datasource.dart';
import '../../data/models/ai_prediction_model.dart';
import '../../../../core/providers/user_status_provider.dart';

final aiPredictionsProvider =
    FutureProvider<List<AiPredictionModel>>((ref) async {
  return ref
      .read(aiPredictionsRemoteDataSourceProvider)
      .getAiPredictions();
});

class GenerateAiPredictionState {
  final bool isLoading;
  final String? error;
  final GenerateAiPredictionResult? result;

  const GenerateAiPredictionState({
    this.isLoading = false,
    this.error,
    this.result,
  });
}

class GenerateAiPredictionNotifier
    extends StateNotifier<GenerateAiPredictionState> {
  final AiPredictionsRemoteDataSource _datasource;
  final Ref _ref;

  GenerateAiPredictionNotifier(this._datasource, this._ref)
      : super(const GenerateAiPredictionState());

  Future<GenerateAiPredictionResult?> generatePrediction({
    required String matchId,
    required String homeTeam,
    required String awayTeam,
    required String date,
    required String time,
  }) async {
    state = const GenerateAiPredictionState(isLoading: true);
    try {
      final res = await _datasource.generateAiPrediction(
        matchId: matchId,
        homeTeam: homeTeam,
        awayTeam: awayTeam,
        date: date,
        time: time,
      );
      state = GenerateAiPredictionState(result: res);
      _ref.read(userStatusProvider.notifier).refresh();
      _ref.invalidate(aiPredictionsProvider);
      return res;
    } catch (e) {
      state = GenerateAiPredictionState(error: e.toString());
      return null;
    }
  }

  void reset() => state = const GenerateAiPredictionState();
}

final generateAiPredictionNotifierProvider = StateNotifierProvider<
    GenerateAiPredictionNotifier, GenerateAiPredictionState>((ref) {
  return GenerateAiPredictionNotifier(
      ref.read(aiPredictionsRemoteDataSourceProvider), ref);
});

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;

  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
  });
}

final chatSelectedMatchProvider = StateProvider<MatchEntity?>((ref) => null);
final chatMessagesProvider = StateProvider<List<ChatMessage>>((ref) => []);
