import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/news_entity.dart';
import '../providers/news_social_provider.dart';
import 'news_comments_bottom_sheet.dart';

class NewsCard extends ConsumerStatefulWidget {
  final NewsEntity newsItem;
  const NewsCard({super.key, required this.newsItem});

  @override
  ConsumerState<NewsCard> createState() => _NewsCardState();
}

class _NewsCardState extends ConsumerState<NewsCard> {
  bool _isBookmarked = false;

  void _toggleReaction(String type) {
    HapticFeedback.mediumImpact();
    ref.read(newsSocialProvider(widget.newsItem.id).notifier).toggleReaction(type);
  }

  void _openComments() {
    HapticFeedback.lightImpact();
    NewsCommentsBottomSheet.show(
      context,
      newsId: widget.newsItem.id,
      newsTitle: widget.newsItem.title,
    );
  }

  void _toggleBookmark() {
    HapticFeedback.lightImpact();
    setState(() {
      _isBookmarked = !_isBookmarked;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final social = ref.watch(newsSocialProvider(widget.newsItem.id));
    final isLiked = social.userReaction == 'LOVE';
    final isGoaled = social.userReaction == 'GOAL';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          HapticFeedback.selectionClick();
          context.push(RouteNames.newsDetail, extra: widget.newsItem);
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.08),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header: Predict News Branding + Time ──────────────────
                  Row(
                    children: [
                      _buildPredictNewsLogo(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Predict News',
                                  style: AppTextStyles.labelLarge.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: textPrimary,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.verified_rounded,
                                  color: Color(0xFF1D9BF0),
                                  size: 16,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _timeAgo(widget.newsItem.publishedAt),
                              style: AppTextStyles.labelSmall.copyWith(
                                color: textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1D9BF0).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF1D9BF0).withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt_rounded, size: 13, color: Color(0xFF1D9BF0)),
                            SizedBox(width: 3),
                            Text(
                              'Verified',
                              style: TextStyle(
                                color: Color(0xFF1D9BF0),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── News Title ────────────────────────────────────────────
                  Text(
                    widget.newsItem.title,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 16.5,
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // ── Main Image ────────────────────────────────────────────
                  if (widget.newsItem.imageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedNetworkImage(
                        imageUrl: widget.newsItem.imageUrl!,
                        height: 185,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          height: 185,
                          color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                        ),
                        errorWidget: (context, url, error) => const SizedBox.shrink(),
                      ),
                    ),

                  const SizedBox(height: 14),

                  // ── Instagram-Style Social Action Bar ─────────────────────
                  Row(
                    children: [
                      // Like (Heart)
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _toggleReaction('LOVE'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: isLiked ? const Color(0xFFEF4444) : (isDark ? Colors.white70 : Colors.black87),
                                size: 21,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${social.loveCount}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: isLiked ? const Color(0xFFEF4444) : textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Goal / Ball Reaction
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _toggleReaction('GOAL'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.sports_soccer_rounded,
                                color: isGoaled ? const Color(0xFF10B981) : (isDark ? Colors.white70 : Colors.black87),
                                size: 20,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${social.goalCount}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: isGoaled ? const Color(0xFF10B981) : textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Comment / Discussion
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: _openComments,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                color: isDark ? Colors.white70 : Colors.black87,
                                size: 19,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${social.commentsCount}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),

                      // Bookmark
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: _toggleBookmark,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          child: Icon(
                            _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            color: _isBookmarked ? const Color(0xFFF59E0B) : (isDark ? Colors.white60 : Colors.black45),
                            size: 21,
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
      ),
    );
  }

  Widget _buildPredictNewsLogo() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF60A5FA).withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.newspaper_rounded,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
