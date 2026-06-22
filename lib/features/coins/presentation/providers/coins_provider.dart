import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/coins_datasource.dart';

/// Fetches the list of available coin packages from the backend.
/// These IDs must match the consumable product IDs registered in
/// Google Play Console exactly.
final packagesProvider = FutureProvider<List<CoinPackage>>((ref) {
  return ref.read(coinsDatasourceProvider).getPackages();
});
