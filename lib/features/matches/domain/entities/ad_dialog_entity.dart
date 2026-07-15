import 'package:equatable/equatable.dart';

class AdDialogEntity extends Equatable {
  final String id;
  final String imageUrl;
  final String heading;
  final String mainText;
  final String route;
  final bool isActive;
  final DateTime? scheduledAt;

  const AdDialogEntity({
    required this.id,
    required this.imageUrl,
    required this.heading,
    required this.mainText,
    required this.route,
    required this.isActive,
    this.scheduledAt,
  });

  AdDialogEntity copyWith({
    String? id,
    String? imageUrl,
    String? heading,
    String? mainText,
    String? route,
    bool? isActive,
    DateTime? scheduledAt,
  }) {
    return AdDialogEntity(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      heading: heading ?? this.heading,
      mainText: mainText ?? this.mainText,
      route: route ?? this.route,
      isActive: isActive ?? this.isActive,
      scheduledAt: scheduledAt ?? this.scheduledAt,
    );
  }

  @override
  List<Object?> get props => [id, imageUrl, heading, mainText, route, isActive, scheduledAt];
}
