import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/update_model.dart';
import '../providers/updates_provider.dart';
import 'whatsapp_reaction_bar.dart';
import 'update_video_player.dart';
import 'update_comments_bottom_sheet.dart';

class UpdateCard extends ConsumerStatefulWidget {
  final UpdateModel post;
  const UpdateCard({super.key, required this.post});

  @override
  ConsumerState<UpdateCard> createState() => _UpdateCardState();
}

class _UpdateCardState extends ConsumerState<UpdateCard> {
  final GlobalKey _reactButtonKey = GlobalKey();

  void _onReactionTap(String emoji) {
    HapticFeedback.selectionClick();
    ref.read(updatesProvider.notifier).toggleReaction(widget.post.id, emoji);
  }

  void _openReactionPicker() {
    WhatsAppReactionBar.show(
      context,
      targetKey: _reactButtonKey,
      currentReaction: widget.post.userReaction,
      onSelectEmoji: (emoji) {
        ref.read(updatesProvider.notifier).toggleReaction(widget.post.id, emoji);
      },
    );
  }

  void _openComments() {
    HapticFeedback.lightImpact();
    UpdateCommentsBottomSheet.show(
      context,
      updateId: widget.post.id,
      postTitle: widget.post.title ?? widget.post.content,
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes.clamp(1, 60)}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final post = widget.post;

    return Material(
      color: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.045)
                  : Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? (post.isPinned
                        ? const Color(0xFFF59E0B).withValues(alpha: 0.45)
                        : Colors.white.withValues(alpha: 0.12))
                    : (post.isPinned
                        ? const Color(0xFFF59E0B).withValues(alpha: 0.5)
                        : Colors.black.withValues(alpha: 0.08)),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header: Avatar, Brand, Badge, Pinned & Time ──────────
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1D9BF0).withValues(alpha: 0.12),
                        border: Border.all(
                          color: const Color(0xFF1D9BF0).withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.campaign_rounded, color: Color(0xFF1D9BF0), size: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                post.authorName,
                                style: AppTextStyles.labelLarge.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: textPrimary,
                                  letterSpacing: 0.2,
                                  fontSize: 15,
                                ),
                              ),
                              if (post.isVerified) ...[
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.verified_rounded,
                                  color: Color(0xFF1D9BF0),
                                  size: 16,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                _timeAgo(post.createdAt),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.black.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  post.category,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: textSecondary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (post.isPinned)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.push_pin_rounded, color: Color(0xFFF59E0B), size: 13),
                            SizedBox(width: 4),
                            Text(
                              'Pinned',
                              style: TextStyle(
                                color: Color(0xFFF59E0B),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                // ── Post Title ──────────────────────────────────────────
                if (post.title != null && post.title!.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    post.title!,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w900,
                      color: textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],

                // ── Post Content Text ───────────────────────────────────
                const SizedBox(height: 8),
                Text(
                  post.content,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: textPrimary.withValues(alpha: 0.9),
                    height: 1.45,
                    fontSize: 14.5,
                  ),
                ),

                // ── Media Attachment: Video, Image, or None ─────────────
                if (post.mediaType == 'VIDEO' && post.mediaUrl != null) ...[
                  const SizedBox(height: 12),
                  UpdateVideoPlayer(
                    videoUrl: post.mediaUrl!,
                    thumbnailUrl: post.thumbnailUrl,
                  ),
                ] else if (post.mediaType == 'IMAGE' && post.mediaUrl != null) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: CachedNetworkImage(
                        imageUrl: post.mediaUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1D9BF0)),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                          child: const Center(
                            child: Icon(Icons.broken_image_rounded, color: Colors.grey, size: 36),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],

                // ── Reactions & Comments Glassmorphism Footer ───────────
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // WhatsApp-style Reaction Picker Button (Frosted glass)
                    GestureDetector(
                      key: _reactButtonKey,
                      onTap: _openReactionPicker,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: post.userReaction != null
                              ? const Color(0xFF1D9BF0).withValues(alpha: 0.15)
                              : (isDark ? Colors.white.withValues(alpha: 0.07) : Colors.black.withValues(alpha: 0.05)),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: post.userReaction != null
                                ? const Color(0xFF1D9BF0).withValues(alpha: 0.45)
                                : (isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.08)),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              post.userReaction ?? '😀',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.add_rounded,
                              size: 14,
                              color: post.userReaction != null ? const Color(0xFF1D9BF0) : textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Reaction Count Pills
                    ...post.reactions.entries.map((entry) {
                      final emoji = entry.key;
                      final count = entry.value;
                      final isSelected = post.userReaction == emoji;

                      return GestureDetector(
                        onTap: () => _onReactionTap(emoji),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF1D9BF0).withValues(alpha: 0.2)
                                : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04)),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF1D9BF0).withValues(alpha: 0.5)
                                  : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.06)),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(emoji, style: const TextStyle(fontSize: 15)),
                              const SizedBox(width: 4),
                              Text(
                                '$count',
                                style: TextStyle(
                                  color: isSelected ? const Color(0xFF1D9BF0) : textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // ── Comments Button (Frosted glass) ──────────────────
                    GestureDetector(
                      onTap: _openComments,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.06),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 15,
                              color: Color(0xFF1D9BF0),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              post.commentsCount > 0 ? '${post.commentsCount}' : 'Reply',
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
