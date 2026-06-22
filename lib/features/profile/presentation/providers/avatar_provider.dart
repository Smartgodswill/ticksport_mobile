import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/avatar_datasource.dart';
import '../../data/models/avatar_option.dart';

final avatarListProvider = FutureProvider<List<AvatarOption>>((ref) {
  return ref.read(avatarDatasourceProvider).getAvatars();
});
