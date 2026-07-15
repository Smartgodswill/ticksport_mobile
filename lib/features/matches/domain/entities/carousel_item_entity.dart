import 'package:equatable/equatable.dart';

class CarouselItemEntity extends Equatable {
  final String id;
  final String imageUrl;
  final String heading;
  final String mainText;
  final String route;
  final bool isActive;
  final int order;

  const CarouselItemEntity({
    required this.id,
    required this.imageUrl,
    required this.heading,
    required this.mainText,
    required this.route,
    required this.isActive,
    required this.order,
  });

  CarouselItemEntity copyWith({
    String? id,
    String? imageUrl,
    String? heading,
    String? mainText,
    String? route,
    bool? isActive,
    int? order,
  }) {
    return CarouselItemEntity(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      heading: heading ?? this.heading,
      mainText: mainText ?? this.mainText,
      route: route ?? this.route,
      isActive: isActive ?? this.isActive,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [id, imageUrl, heading, mainText, route, isActive, order];
}
