import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_response_model.dart';

class AuthRemoteDataSource {
  final Dio _dio;
  const AuthRemoteDataSource(this._dio);

  /// POST /auth/login — passes the Firebase ID token as Bearer.
  /// The backend treats this identically for new and existing users.
  Future<AuthResponseModel> login({required String firebaseIdToken}) async {
    final response = await _dio.post(
      ApiConstants.login,
      options: Options(
        headers: {
          'Authorization': 'Bearer $firebaseIdToken',
        },
      ),
    );
    return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
  }
}

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.read(dioClientProvider));
});
