import 'package:equatable/equatable.dart';

class TournamentEntity extends Equatable {
  final String id;
  final String name;
  final String country;
  final String imageUrl;
  final String color;
  final int? apiLeagueId;
  final bool isActive;

  const TournamentEntity({
    required this.id,
    required this.name,
    required this.country,
    required this.imageUrl,
    required this.color,
    this.apiLeagueId,
    required this.isActive,
  });

  TournamentEntity copyWith({
    String? id,
    String? name,
    String? country,
    String? imageUrl,
    String? color,
    int? apiLeagueId,
    bool? isActive,
  }) {
    return TournamentEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      imageUrl: imageUrl ?? this.imageUrl,
      color: color ?? this.color,
      apiLeagueId: apiLeagueId ?? this.apiLeagueId,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, name, country, imageUrl, color, apiLeagueId, isActive];
}
