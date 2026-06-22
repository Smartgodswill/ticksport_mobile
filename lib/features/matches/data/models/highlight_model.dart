import '../../domain/entities/highlight_entity.dart';

abstract final class HighlightModel {
  static HighlightEntity fromJson(Map<String, dynamic> json) {
    return HighlightEntity(
      id: json['id'].toString(),
      teamName: (json['account']?['name'] ?? '') as String,
      teamLogo: null,
      postText: (json['text'] ?? '') as String,
      thumbnailUrl: json['thumbnail'] as String?,
      postedAt: DateTime.parse(
        (json['published_at'] ?? DateTime.now().toIso8601String()) as String,
      ),
    );
  }
}