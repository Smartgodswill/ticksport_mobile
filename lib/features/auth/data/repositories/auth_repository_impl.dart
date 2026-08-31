import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/cache/cache_manager.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../firebase_options.dart';
import '../../../../core/utils/error_extractor.dart';
import '../../domain/entities/login_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final CacheManager _cache;
  final Dio _dio;
  final GoogleSignIn _googleSignIn;

  AuthRepositoryImpl({
    required this._remote,
    required this._cache,
    required this._dio,
    GoogleSignIn? googleSignIn,
  }) : _googleSignIn = googleSignIn ??
            GoogleSignIn(
              clientId: (defaultTargetPlatform == TargetPlatform.iOS ||
                      defaultTargetPlatform == TargetPlatform.macOS)
                  ? DefaultFirebaseOptions.ios.iosClientId
                  : null,
            );

  @override
  Future<Either<Failure, LoginResult>> loginWithGoogle() async {
    try {
      // 1. Trigger Google sign-in picker
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const Left(ValidationFailure(message: 'Sign-in cancelled'));
      }

      // 2. Exchange Google token for Firebase credential
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);

      // 3. Get the Firebase ID token to send to the backend
      final idToken = await FirebaseAuth.instance.currentUser!.getIdToken();

      // 4. POST to /auth/login — backend handles new & existing users identically
      final authResponse = await _remote.login(firebaseIdToken: idToken!);

      // 5. Persist JWT access token and refresh token
      await _cache.saveJwt(authResponse.token);
      await _cache.saveAccessToken(authResponse.token);
      if (authResponse.refreshToken != null) {
        await _cache.saveRefreshToken(authResponse.refreshToken!);
      }

      // 6. Attach JWT to every subsequent Dio request
      _dio.options.headers['Authorization'] = 'Bearer ${authResponse.token}';

      return Right(LoginResult(
        user: authResponse.user.toEntity(),
        isNewUser: authResponse.isNewUser,
        dailyRewardClaimed: authResponse.dailyRewardClaimed,
        coinsAwarded: authResponse.coinsAwarded,
      ));
    } on FirebaseAuthException catch (e) {
      return Left(ServerFailure(message: ErrorExtractor.extract(e)));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return const Left(UnauthorizedFailure());
      }
      return Left(
        ServerFailure(
          message: ErrorExtractor.extract(e),
          statusCode: e.response?.statusCode,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(message: ErrorExtractor.extract(e)));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await Future.wait([
        _cache.clearAuth(),
        FirebaseAuth.instance.signOut(),
        _googleSignIn.signOut(),
      ]);
      _dio.options.headers.remove('Authorization');
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: 'Logout error: $e'));
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remote: ref.read(authRemoteDataSourceProvider),
    cache: CacheManager(),
    dio: ref.read(dioClientProvider),
  );
});
