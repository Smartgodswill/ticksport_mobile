import 'package:equatable/equatable.dart';

class NewsEntity extends Equatable {
  final String id;
  final String title;
  final String summary;
  final String content;
  final String? imageUrl;
  final String link;
  final String source;
  final DateTime publishedAt;

  const NewsEntity({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    this.imageUrl,
    required this.link,
    required this.source,
    required this.publishedAt,
  });

  @override
  List<Object?> get props => [id];
}
