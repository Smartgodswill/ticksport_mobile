import '../../domain/entities/carousel_item_entity.dart';

abstract final class CarouselItemModel {
  static CarouselItemEntity fromJson(Map<String, dynamic> json) {
    return CarouselItemEntity(
      id: (json['id'] ?? '') as String,
      imageUrl: (json['imageUrl'] ?? json['image_url'] ?? '') as String,
      heading: (json['heading'] ?? '') as String,
      mainText: (json['mainText'] ?? json['main_text'] ?? '') as String,
      route: (json['route'] ?? '') as String,
      isActive: (json['isActive'] ?? json['is_active'] ?? true) as bool,
      order: (json['order'] ?? 0) as int,
    );
  }

  static Map<String, dynamic> toJson(CarouselItemEntity entity) {
    return {
      'id': entity.id,
      'imageUrl': entity.imageUrl,
      'heading': entity.heading,
      'mainText': entity.mainText,
      'route': entity.route,
      'isActive': entity.isActive,
      'order': entity.order,
    };
  }
}
