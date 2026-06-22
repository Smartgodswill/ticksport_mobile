import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/match_entity.dart';

abstract interface class HomeRepository {
  Future<Either<Failure, List<MatchEntity>>> getLiveAndUpcomingMatches({String? sport});
}
