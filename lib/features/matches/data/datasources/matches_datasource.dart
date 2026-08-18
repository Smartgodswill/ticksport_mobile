import 'dart:developer' as dev;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/match_model.dart';
import '../models/highlight_model.dart';
import '../models/news_model.dart';
import '../models/carousel_item_model.dart';
import '../models/ad_dialog_model.dart';
import '../models/tournament_model.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/entities/highlight_entity.dart';
import '../../domain/entities/carousel_item_entity.dart';
import '../../domain/entities/ad_dialog_entity.dart';
import '../../domain/entities/tournament_entity.dart';

class MatchesDatasource {
  final Dio _dio;
  const MatchesDatasource(this._dio);

  List<dynamic> _extractList(dynamic data) {
    if (data == null) return [];
    if (data is Map) {
      final responseList = data['response'];
      if (responseList is List) {
        return responseList;
      }
      final resultsList = data['results'];
      if (resultsList is List) {
        return resultsList;
      }
    } else if (data is List) {
      return data;
    }
    return [];
  }

  Future<List<MatchEntity>> getLiveMatches() async {
    final res = await _dio.get(ApiConstants.liveMatches);
    final list = _extractList(res.data);
    return list
        .map((e) => MatchModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MatchEntity>> getFixtures(String date) async {
    final res = await _dio.get(
      ApiConstants.fixtures,
      queryParameters: {'date': date},
    );
    final list = _extractList(res.data);
    if (list.isNotEmpty) {
      dev.log('First fixture: ${list[0]}', name: 'MatchesDatasource');
    }
    return list
        .map((e) => MatchModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MatchEntity> getMatchById(String id) async {
    final res = await _dio.get('${ApiConstants.matches}/$id');
    final data = res.data as Map<String, dynamic>;
    final details = data['details'] as Map<String, dynamic>? ?? {};
    final merged = {
      ...details,
      'odds': data['odds'],
      'broadcast': data['broadcast'],
      'stats': data['stats'],
      'lineups': data['lineups'],
      'events': data['events'],
    };
    return MatchModel.fromJson(merged);
  }

  Future<List<HighlightEntity>> getHighlights({int offset = 0}) async {
    final res = await _dio.get(
      ApiConstants.highlights,
      queryParameters: {'offset': offset},
    );
    final list = _extractList(res.data);
    return list
        .map((e) => HighlightModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<NewsPage> getNews({int page = 1, bool refresh = false}) async {
    final res = await _dio.get(
      '/news/football',
      queryParameters: {'page': page, if (refresh) 'refresh': true},
    );
    final data = res.data;
    // Support both new paginated shape { items, page, hasMore, total }
    // and legacy plain-array response.
    if (data is Map) {
      final rawItems =
          (data['items'] ?? data['results'] ?? []) as List<dynamic>;
      return NewsPage(
        items: rawItems
            .map((e) => NewsModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        page: (data['page'] as int?) ?? page,
        hasMore: (data['hasMore'] as bool?) ?? false,
        total: (data['total'] as int?) ?? rawItems.length,
      );
    }
    // Legacy: plain array — treat as single page with no more.
    final list = data is List ? data : [];
    return NewsPage(
      items: list
          .map((e) => NewsModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: 1,
      hasMore: false,
      total: list.length,
    );
  }

  Future<int> getCoinBalance() async {
    final res = await _dio.get(ApiConstants.coinBalance);
    return (res.data['coinBalance'] as int?) ?? 0;
  }

  Future<WatchMatchResult> watchMatch(String id) async {
    final res = await _dio.post('/matches/$id/watch');
    final data = res.data;

    // Check if feature is unavailable
    final status = (data['status'] ?? '') as String;
    if (status == 'unavailable') {
      return WatchMatchResult(
        coinsDeducted: 0,
        remainingBalance: 0,
        match: null,
        widgetHtml: '',
        status: 'unavailable',
        message:
            (data['message'] ?? 'Feature temporarily unavailable') as String,
      );
    }

    if (status == 'available') {
      return WatchMatchResult(
        coinsDeducted: (data['coinsDeducted'] as int?) ?? 0,
        remainingBalance: (data['remainingBalance'] as int?) ?? 0,
        status: 'available',
        streamUrl: (data['streamUrl'] ?? data['stream_url'] ?? '') as String,
        message: (data['message'] ?? '') as String,
      );
    }

    final matchMap = data['match'] as Map<String, dynamic>? ?? {};
    final detailsMap =
        (matchMap['details'] ?? matchMap) as Map<String, dynamic>;
    final widgetHtml =
        (data['widgetHtml'] ?? data['widget_html'] ?? '') as String;

    final matchEntity = MatchModel.fromJson(detailsMap);

    return WatchMatchResult(
      coinsDeducted: (data['coinsDeducted'] as int?) ?? 0,
      remainingBalance: (data['remainingBalance'] as int?) ?? 0,
      match: matchEntity,
      widgetHtml: widgetHtml,
    );
  }

  Future<WatchMatchResult> getLiveCenter(String id) async {
    final res = await _dio.get('/matches/$id/live-center');
    final data = res.data;

    final matchMap = data['match'] as Map<String, dynamic>? ?? {};
    final detailsMap =
        (matchMap['details'] ?? matchMap) as Map<String, dynamic>;
    final widgetHtml =
        (data['widgetHtml'] ?? data['widget_html'] ?? '') as String;

    final matchEntity = MatchModel.fromJson(detailsMap);

    return WatchMatchResult(
      coinsDeducted: 0,
      remainingBalance: 0,
      match: matchEntity,
      widgetHtml: widgetHtml,
    );
  }

  Future<Map<String, dynamic>> getLiveData(String id) async {
    final res = await _dio.get('/matches/$id/live-data');
    return res.data as Map<String, dynamic>;
  }

  Future<List<CarouselItemEntity>> getCarouselItems() async {
    final res = await _dio.get('/news/carousel');
    final list = res.data as List<dynamic>? ?? [];
    return list
        .map((e) => CarouselItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<AdDialogEntity>> getAdDialogs() async {
    final res = await _dio.get('/news/ad-dialog');
    final list = res.data as List<dynamic>? ?? [];
    return list
        .map((e) => AdDialogModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CarouselItemEntity>> getAdminCarouselItems(String adminToken) async {
    final res = await _dio.get(
      '/admin/carousel',
      options: Options(
        headers: {
          'Authorization': 'Bearer $adminToken',
        },
      ),
    );
    final list = res.data as List<dynamic>? ?? [];
    return list
        .map((e) => CarouselItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CarouselItemEntity> createCarouselItem(String adminToken, CarouselItemEntity item) async {
    final res = await _dio.post(
      '/admin/carousel',
      data: CarouselItemModel.toJson(item),
      options: Options(
        headers: {
          'Authorization': 'Bearer $adminToken',
        },
      ),
    );
    return CarouselItemModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<CarouselItemEntity> updateCarouselItem(String adminToken, CarouselItemEntity item) async {
    final res = await _dio.put(
      '/admin/carousel/${item.id}',
      data: CarouselItemModel.toJson(item),
      options: Options(
        headers: {
          'Authorization': 'Bearer $adminToken',
        },
      ),
    );
    return CarouselItemModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteCarouselItem(String adminToken, String id) async {
    await _dio.delete(
      '/admin/carousel/$id',
      options: Options(
        headers: {
          'Authorization': 'Bearer $adminToken',
        },
      ),
    );
  }

  Future<List<TournamentEntity>> getTournaments() async {
    final res = await _dio.get('/news/tournaments');
    final list = _extractList(res.data);
    return list
        .map((e) => TournamentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class WatchMatchResult {
  final int coinsDeducted;
  final int remainingBalance;
  final MatchEntity? match;
  final String? widgetHtml;
  final String? status;
  final String? message;
  final String? streamUrl;

  WatchMatchResult({
    required this.coinsDeducted,
    required this.remainingBalance,
    this.match,
    this.widgetHtml,
    this.status,
    this.message,
    this.streamUrl,
  });
}

final matchesDatasourceProvider = Provider<MatchesDatasource>((ref) {
  return MatchesDatasource(ref.read(dioClientProvider));
});
