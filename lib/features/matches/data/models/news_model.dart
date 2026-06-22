import '../../domain/entities/news_entity.dart';

class NewsPage {
  final List<NewsEntity> items;
  final int page;
  final bool hasMore;
  final int total;

  const NewsPage({
    required this.items,
    required this.page,
    required this.hasMore,
    required this.total,
  });
}

abstract final class NewsModel {
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    final dateStr = value.toString().trim();
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      try {
        final parts = dateStr.split(RegExp(r'\s+'));
        if (parts.length >= 5) {
          final day = int.parse(parts[1]);
          final monthStr = parts[2].toLowerCase();
          final year = int.parse(parts[3]);
          
          final timeParts = parts[4].split(':');
          final hour = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);
          final second = int.parse(timeParts[2]);

          const months = {
            'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
            'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12
          };
          final monthName = monthStr.length >= 3 ? monthStr.substring(0, 3) : monthStr;
          final month = months[monthName] ?? 1;

          return DateTime.utc(year, month, day, hour, minute, second);
        }
      } catch (e) {
        // Fallback below
      }
    }
    return DateTime.now();
  }

  static NewsEntity fromJson(Map<String, dynamic> json) {
    return NewsEntity(
      id: (json['id'] ?? '') as String,
      title: (json['title'] ?? '') as String,
      summary: (json['summary'] ?? '') as String,
      content: (json['content'] ?? '') as String,
      imageUrl: json['imageUrl'] as String?,
      link: (json['link'] ?? '') as String,
      source: (json['source'] ?? 'Sky Sports') as String,
      publishedAt: _parseDateTime(json['publishedAt']),
    );
  }
}
