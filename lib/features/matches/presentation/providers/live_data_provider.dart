import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/matches_datasource.dart';
import '../providers/matches_provider.dart';

final matchLiveDataProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, matchId) async {
  final datasource = ref.read(matchesDatasourceProvider);
  final data = await datasource.getLiveData(matchId);
  return data;
});
