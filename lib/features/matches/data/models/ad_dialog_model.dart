import '../../domain/entities/ad_dialog_entity.dart';

abstract final class AdDialogModel {
  static AdDialogEntity fromJson(Map<String, dynamic> json) {
    return AdDialogEntity(
      id: (json['id'] ?? '') as String,
      imageUrl: (json['imageUrl'] ?? json['image_url'] ?? '') as String,
      heading: (json['heading'] ?? '') as String,
      mainText: (json['mainText'] ?? json['main_text'] ?? '') as String,
      route: (json['route'] ?? '') as String,
      isActive: (json['isActive'] ?? json['is_active'] ?? true) as bool,
      scheduledAt: json['scheduledAt'] != null || json['scheduled_at'] != null
          ? DateTime.parse((json['scheduledAt'] ?? json['scheduled_at']) as String)
          : null,
    );
  }

  static Map<String, dynamic> toJson(AdDialogEntity entity) {
    return {
      'id': entity.id,
      'imageUrl': entity.imageUrl,
      'heading': entity.heading,
      'mainText': entity.mainText,
      'route': entity.route,
      'isActive': entity.isActive,
      'scheduledAt': entity.scheduledAt?.toIso8601String(),
    };
  }
}
