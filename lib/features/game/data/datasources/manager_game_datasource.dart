import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';

class ManagerStatus {
  final int coinBalance;
  final int matchCost;
  final int poolProgressPercent;
  final bool poolThresholdReached;
  final int winnersLeft;
  final int userMatchesThisCycle;

  const ManagerStatus({
    required this.coinBalance,
    required this.matchCost,
    required this.poolProgressPercent,
    required this.poolThresholdReached,
    required this.winnersLeft,
    required this.userMatchesThisCycle,
  });

  factory ManagerStatus.fromJson(Map<String, dynamic> json) => ManagerStatus(
        coinBalance: json['coinBalance'] as int? ?? 0,
        matchCost: json['matchCost'] as int? ?? 20,
        poolProgressPercent: json['poolProgressPercent'] as int? ?? 0,
        poolThresholdReached: json['poolThresholdReached'] as bool? ?? false,
        winnersLeft: json['winnersLeft'] as int? ?? 3,
        userMatchesThisCycle: json['userMatchesThisCycle'] as int? ?? 0,
      );
}

class SimEvent {
  final int min;
  final String text;

  const SimEvent({required this.min, required this.text});

  factory SimEvent.fromJson(Map<String, dynamic> json) => SimEvent(
        min: json['min'] as int? ?? 0,
        text: json['text'] as String? ?? '',
      );
}

class ActionMoment {
  final int index;
  final int min;
  final String type;
  final String commentary;

  const ActionMoment({
    required this.index,
    required this.min,
    required this.type,
    required this.commentary,
  });

  factory ActionMoment.fromJson(Map<String, dynamic> json) => ActionMoment(
        index: json['index'] as int? ?? 0,
        min: json['min'] as int? ?? 0,
        type: json['type'] as String? ?? '',
        commentary: json['commentary'] as String? ?? '',
      );
}

class TriviaQuestionModel {
  final String category;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const TriviaQuestionModel({
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory TriviaQuestionModel.fromJson(Map<String, dynamic> json) =>
      TriviaQuestionModel(
        category: json['category'] as String? ?? 'FOOTBALL ⚽',
        question: json['question'] as String? ?? '',
        options: (json['options'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        correctIndex: json['correctIndex'] as int? ?? 0,
        explanation: json['explanation'] as String? ?? '',
      );
}

class StartMatchResult {
  final String matchId;
  final List<ActionMoment> actionMoments;
  final List<SimEvent> events;
  final List<TriviaQuestionModel> triviaQuestions;

  const StartMatchResult({
    required this.matchId,
    required this.actionMoments,
    required this.events,
    this.triviaQuestions = const [],
  });

  factory StartMatchResult.fromJson(Map<String, dynamic> json) {
    final moments = (json['actionMoments'] as List<dynamic>?)
            ?.map((e) => ActionMoment.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    final evs = (json['events'] as List<dynamic>?)
            ?.map((e) => SimEvent.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    final questions = (json['triviaQuestions'] as List<dynamic>?)
            ?.map((e) => TriviaQuestionModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return StartMatchResult(
      matchId: json['matchId'] as String? ?? '',
      actionMoments: moments,
      events: evs,
      triviaQuestions: questions,
    );
  }
}

class ActionResult {
  final bool isGoal;
  final String aiDirection;
  final int scoreUser;
  final int scoreAi;
  final List<SimEvent> events;

  const ActionResult({
    required this.isGoal,
    required this.aiDirection,
    required this.scoreUser,
    required this.scoreAi,
    required this.events,
  });

  factory ActionResult.fromJson(Map<String, dynamic> json) {
    final evs = (json['events'] as List<dynamic>?)
            ?.map((e) => SimEvent.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return ActionResult(
      isGoal: json['isGoal'] as bool? ?? false,
      aiDirection: json['aiDirection'] as String? ?? 'LEFT',
      scoreUser: json['scoreUser'] as int? ?? 0,
      scoreAi: json['scoreAi'] as int? ?? 0,
      events: evs,
    );
  }
}

class MatchResult {
  final bool isWin;
  final int scoreUser;
  final int scoreAi;
  final int coinsWon;
  final int newBalance;
  final int poolProgressPercent;
  final bool poolThresholdReached;
  final String message;
  final List<SimEvent> events;

  const MatchResult({
    required this.isWin,
    required this.scoreUser,
    required this.scoreAi,
    required this.coinsWon,
    required this.newBalance,
    required this.poolProgressPercent,
    required this.poolThresholdReached,
    required this.message,
    required this.events,
  });

  factory MatchResult.fromJson(Map<String, dynamic> json) {
    final evs = (json['events'] as List<dynamic>?)
            ?.map((e) => SimEvent.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return MatchResult(
      isWin: json['isWin'] as bool? ?? false,
      scoreUser: json['scoreUser'] as int? ?? 0,
      scoreAi: json['scoreAi'] as int? ?? 0,
      coinsWon: json['coinsWon'] as int? ?? 0,
      newBalance: json['newBalance'] as int? ?? 0,
      poolProgressPercent: json['poolProgressPercent'] as int? ?? 0,
      poolThresholdReached: json['poolThresholdReached'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      events: evs,
    );
  }
}

class ManagerGameDatasource {
  final Dio _dio;
  const ManagerGameDatasource(this._dio);

  Future<ManagerStatus> getStatus() async {
    final res = await _dio.get('/manager-game/status');
    return ManagerStatus.fromJson(res.data as Map<String, dynamic>);
  }

  Future<StartMatchResult> startMatch(String formation, String tactic) async {
    final res = await _dio.post(
      '/manager-game/start',
      data: {'formation': formation, 'tactic': tactic},
    );
    return StartMatchResult.fromJson(res.data as Map<String, dynamic>);
  }

  Future<ActionResult> submitAction(
    String matchId,
    int momentIndex,
    String direction,
  ) async {
    final res = await _dio.post(
      '/manager-game/action',
      data: {
        'matchId': matchId,
        'momentIndex': momentIndex,
        'direction': direction,
      },
    );
    return ActionResult.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> cancelMatch(String matchId) async {
    await _dio.post(
      '/manager-game/cancel',
      data: {'matchId': matchId},
    );
  }

  Future<MatchResult> finishMatch(String matchId) async {
    final res = await _dio.post(
      '/manager-game/finish',
      data: {'matchId': matchId},
    );
    return MatchResult.fromJson(res.data as Map<String, dynamic>);
  }
}

final managerGameDatasourceProvider = Provider<ManagerGameDatasource>((ref) {
  return ManagerGameDatasource(ref.read(dioClientProvider));
});
