import 'package:equatable/equatable.dart';

class HighlightEntity extends Equatable {
  final String id;
  final String teamName;
  final String? teamLogo;
  final String postText;
  final String? thumbnailUrl;
  final DateTime postedAt;

  const HighlightEntity({
    required this.id,
    required this.teamName,
    this.teamLogo,
    required this.postText,
    this.thumbnailUrl,
    required this.postedAt,
  });

  @override
  List<Object?> get props => [id];
}
