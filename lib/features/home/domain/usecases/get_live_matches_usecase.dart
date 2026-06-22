import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/match_entity.dart';
import '../repositories/home_repository.dart';

class GetLiveMatchesUseCase implements UseCase<List<MatchEntity>, GetLiveMatchesParams> {
  final HomeRepository repository;
  const GetLiveMatchesUseCase(this.repository);

  @override
  Future<Either<Failure, List<MatchEntity>>> call(GetLiveMatchesParams params) {
    return repository.getLiveAndUpcomingMatches(sport: params.sport);
  }
}

class GetLiveMatchesParams extends Equatable {
  final String? sport;
  const GetLiveMatchesParams({this.sport});

  @override
  List<Object?> get props => [sport];
}
