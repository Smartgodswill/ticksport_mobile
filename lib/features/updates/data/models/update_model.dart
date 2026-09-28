import 'package:flutter/foundation.dart';

@immutable
class UpdateCommentAuthor {
  final String id;
  final String name;
  final String? avatar;
  final bool isVip;
  final int streakCount;

  const UpdateCommentAuthor({
    required this.id,
    required this.name,
    this.avatar,
    this.isVip = false,
    this.streakCount = 0,
  });

  factory UpdateCommentAuthor.fromJson(Map<String, dynamic> json) {
    return UpdateCommentAuthor(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Predict Fan',
      avatar: json['avatar']?.toString(),
      isVip: json['isVip'] == true,
      streakCount: (json['streakCount'] is num)
          ? (json['streakCount'] as num).toInt()
          : int.tryParse(json['streakCount']?.toString() ?? '0') ?? 0,
    );
  }
}

@immutable
class UpdateCommentItem {
  final String id;
  final String updateId;
  final String? parentId;
  final String content;
  final int likesCount;
  final bool isLikedByMe;
  final DateTime createdAt;
  final UpdateCommentAuthor author;
  final List<UpdateCommentItem> replies;

  const UpdateCommentItem({
    required this.id,
    required this.updateId,
    this.parentId,
    required this.content,
    required this.likesCount,
    required this.isLikedByMe,
    required this.createdAt,
    required this.author,
    this.replies = const [],
  });

  factory UpdateCommentItem.fromJson(Map<String, dynamic> json) {
    final rawReplies = (json['replies'] as List<dynamic>?) ?? [];
    return UpdateCommentItem(
      id: json['id']?.toString() ?? '',
      updateId: json['updateId']?.toString() ?? '',
      parentId: json['parentId']?.toString(),
      content: json['content']?.toString() ?? '',
      likesCount: (json['likesCount'] is num)
          ? (json['likesCount'] as num).toInt()
          : int.tryParse(json['likesCount']?.toString() ?? '0') ?? 0,
      isLikedByMe: json['isLikedByMe'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      author: UpdateCommentAuthor.fromJson((json['author'] as Map<String, dynamic>?) ?? {}),
      replies: rawReplies
          .map((r) => UpdateCommentItem.fromJson(r as Map<String, dynamic>))
          .toList(),
    );
  }

  UpdateCommentItem copyWith({
    int? likesCount,
    bool? isLikedByMe,
    List<UpdateCommentItem>? replies,
  }) {
    return UpdateCommentItem(
      id: id,
      updateId: updateId,
      parentId: parentId,
      content: content,
      likesCount: likesCount ?? this.likesCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      createdAt: createdAt,
      author: author,
      replies: replies ?? this.replies,
    );
  }
}

@immutable
class UpdateModel {
  final String id;
  final String? title;
  final String content;
  final String mediaType; // 'NONE', 'IMAGE', 'VIDEO'
  final String? mediaUrl;
  final String? thumbnailUrl;
  final String category;
  final String authorName;
  final String? authorAvatar;
  final bool isVerified;
  final bool isPinned;
  final bool isActive;
  final DateTime createdAt;
  final int totalReactions;
  final Map<String, int> reactions;
  final String? userReaction;
  final int commentsCount;

  const UpdateModel({
    required this.id,
    this.title,
    required this.content,
    required this.mediaType,
    this.mediaUrl,
    this.thumbnailUrl,
    required this.category,
    required this.authorName,
    this.authorAvatar,
    required this.isVerified,
    required this.isPinned,
    required this.isActive,
    required this.createdAt,
    required this.totalReactions,
    required this.reactions,
    this.userReaction,
    this.commentsCount = 0,
  });

  factory UpdateModel.fromJson(Map<String, dynamic> json) {
    final rawReactions = json['reactions'] as Map<String, dynamic>? ?? {};
    final parsedReactions = <String, int>{};
    rawReactions.forEach((k, v) {
      parsedReactions[k] = (v is num) ? v.toInt() : int.tryParse(v.toString()) ?? 0;
    });

    return UpdateModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString(),
      content: json['content']?.toString() ?? '',
      mediaType: json['mediaType']?.toString().toUpperCase() ?? 'NONE',
      mediaUrl: json['mediaUrl']?.toString(),
      thumbnailUrl: json['thumbnailUrl']?.toString(),
      category: json['category']?.toString() ?? 'Official',
      authorName: json['authorName']?.toString() ?? 'Predict Official',
      authorAvatar: json['authorAvatar']?.toString(),
      isVerified: json['isVerified'] == true,
      isPinned: json['isPinned'] == true,
      isActive: json['isActive'] != false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      totalReactions: (json['totalReactions'] is num)
          ? (json['totalReactions'] as num).toInt()
          : int.tryParse(json['totalReactions']?.toString() ?? '0') ?? 0,
      reactions: parsedReactions,
      userReaction: json['userReaction']?.toString(),
      commentsCount: (json['commentsCount'] is num)
          ? (json['commentsCount'] as num).toInt()
          : int.tryParse(json['commentsCount']?.toString() ?? '0') ?? 0,
    );
  }

  UpdateModel copyWith({
    String? userReaction,
    Map<String, int>? reactions,
    int? totalReactions,
    int? commentsCount,
  }) {
    return UpdateModel(
      id: id,
      title: title,
      content: content,
      mediaType: mediaType,
      mediaUrl: mediaUrl,
      thumbnailUrl: thumbnailUrl,
      category: category,
      authorName: authorName,
      authorAvatar: authorAvatar,
      isVerified: isVerified,
      isPinned: isPinned,
      isActive: isActive,
      createdAt: createdAt,
      totalReactions: totalReactions ?? this.totalReactions,
      reactions: reactions ?? this.reactions,
      userReaction: userReaction,
      commentsCount: commentsCount ?? this.commentsCount,
    );
  }
}
