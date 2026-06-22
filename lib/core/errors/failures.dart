import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;
  const Failure({required this.message});

  @override
  List<Object> get props => [message];
}

final class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure({required super.message, this.statusCode});
}

final class NetworkFailure extends Failure {
  const NetworkFailure() : super(message: 'No internet connection');
}

final class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure() : super(message: 'Unauthorized. Please log in again.');
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({required super.message});
}

final class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}
