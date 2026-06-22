import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/login_result.dart';
import '../repositories/auth_repository.dart';

class LoginWithGoogleUseCase implements UseCase<LoginResult, NoParams> {
  final AuthRepository _repository;
  const LoginWithGoogleUseCase(this._repository);

  @override
  Future<Either<Failure, LoginResult>> call(NoParams params) =>
      _repository.loginWithGoogle();
}
