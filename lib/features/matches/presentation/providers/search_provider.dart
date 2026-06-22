import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared search query used by both LiveTab and ScheduleTab.
/// Filters by team name (home or away) or league name, case-insensitive.
final matchSearchQueryProvider = StateProvider<String>((ref) => '');
