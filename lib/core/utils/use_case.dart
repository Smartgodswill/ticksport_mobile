import 'package:dartz/dartz.dart';
import '../errors/failures.dart';

/// Base interface for all use cases.
/// [Output] = return type, [Params] = input params.
abstract interface class UseCase<Output, Params> {
  Future<Either<Failure, Output>> call(Params params);
}

/// Use for use cases that take no parameters.
final class NoParams {
  const NoParams();
}
