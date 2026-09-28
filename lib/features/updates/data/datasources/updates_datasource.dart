import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../models/update_model.dart';

final updatesDatasourceProvider = Provider<UpdatesDatasource>((ref) {
  final dio = ref.watch(dioClientProvider);
  return UpdatesDatasource(dio);
});

class UpdatesDatasource {
  final Dio _dio;
  UpdatesDatasource(this._dio);

  Future<List<UpdateModel>> getUpdates({int page = 1, int limit = 20}) async {
    final res = await _dio.get('/updates', queryParameters: {'page': page, 'limit': limit});
    final data = res.data;
    if (data['success'] == true && data['data']?['items'] is List) {
      return (data['data']['items'] as List)
          .map((e) => UpdateModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> reactToUpdate(String id, String emoji) async {
    final res = await _dio.post('/updates//react', data: {'emoji': emoji});
    return res.data as Map<String, dynamic>;
  }

  Future<List<UpdateCommentItem>> getComments(String updateId) async {
    final res = await _dio.get('/updates//comments');
    final data = res.data;
    if (data['success'] == true && data['data']?['comments'] is List) {
      return (data['data']['comments'] as List)
          .map((e) => UpdateCommentItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<UpdateCommentItem> addComment(
    String updateId,
    String content, {
    String? parentId,
  }) async {
    final payload = <String, dynamic>{'content': content};
    if (parentId != null) {
      payload['parentId'] = parentId;
    }
    final res = await _dio.post(
      '/updates//comments',
      data: payload,
    );
    final data = res.data;
    if (data['success'] == true && data['data'] != null) {
      return UpdateCommentItem.fromJson(data['data'] as Map<String, dynamic>);
    }
    throw Exception(data['message'] ?? 'Failed to post comment');
  }

  Future<Map<String, dynamic>> toggleCommentLike(String commentId) async {
    final res = await _dio.post('/updates/comments//like');
    return res.data as Map<String, dynamic>;
  }

  Future<void> deleteComment(String commentId) async {
    await _dio.delete('/updates/comments/');
  }
}
