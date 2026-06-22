import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/avatar_option.dart';

class AvatarDatasource {
  final Dio _dio;
  const AvatarDatasource(this._dio);

  Future<List<AvatarOption>> getAvatars() async {
    final response = await _dio.get(ApiConstants.avatarList);
    final list = (response.data['avatars'] as List<dynamic>);
    return list
        .map((j) => AvatarOption.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  /// Returns the new avatarUrl from the server response.
  Future<String> updateAvatar(String avatarUrl) async {
    final response = await _dio.patch(
      ApiConstants.avatarUpdate,
      data: {'avatarUrl': avatarUrl},
    );
    return response.data['user']['avatarUrl'] as String;
  }
}

final avatarDatasourceProvider = Provider<AvatarDatasource>((ref) {
  return AvatarDatasource(ref.read(dioClientProvider));
});
