import '../../domain/entities/tournament_entity.dart';

abstract final class TournamentModel {
  static TournamentEntity fromJson(Map<String, dynamic> json) {
    return TournamentEntity(
      id: (json['id'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      country: (json['country'] ?? '') as String,
      imageUrl: (json['imageUrl'] ?? json['image_url'] ?? '') as String,
      color: (json['color'] ?? '#3D195B') as String,
      apiLeagueId: json['apiLeagueId'] != null
          ? (json['apiLeagueId'] as num).toInt()
          : null,
      isActive: (json['isActive'] ?? json['is_active'] ?? true) as bool,
    );
  }

  static Map<String, dynamic> toJson(TournamentEntity entity) {
    return {
      'id': entity.id,
      'name': entity.name,
      'country': entity.country,
      'imageUrl': entity.imageUrl,
      'color': entity.color,
      'apiLeagueId': entity.apiLeagueId,
      'isActive': entity.isActive,
    };
  }
}
