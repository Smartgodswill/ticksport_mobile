import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/login_result.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, LoginResult>> loginWithGoogle();
  Future<Either<Failure, void>> logout();
}
