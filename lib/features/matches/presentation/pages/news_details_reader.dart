import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../domain/entities/news_entity.dart';
import '../providers/news_social_provider.dart';
import '../widgets/news_comments_bottom_sheet.dart';

class NewsDetailScreen extends ConsumerStatefulWidget {
  final NewsEntity? newsItem;
  const NewsDetailScreen({super.key, this.newsItem});

  @override
  ConsumerState<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends ConsumerState<NewsDetailScreen> {
  bool _isBookmarked = false;

  void _toggleReaction(String type) {
    if (widget.newsItem == null) return;
    HapticFeedback.mediumImpact();
    ref.read(newsSocialProvider(widget.newsItem!.id).notifier).toggleReaction(type);
  }

  void _openComments() {
    if (widget.newsItem == null) return;
    HapticFeedback.lightImpact();
    NewsCommentsBottomSheet.show(
      context,
      newsId: widget.newsItem!.id,
      newsTitle: widget.newsItem!.title,
    );
  }

  void _toggleBookmark() {
    HapticFeedback.lightImpact();
    setState(() {
      _isBookmarked = !_isBookmarked;
    });
    AppToast.showSuccess(
      context,
      _isBookmarked ? 'Saved to Bookmarks 🔖' : 'Removed from Bookmarks',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.newsItem == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('News article not found')),
      );
    }

    final item = widget.newsItem!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final social = ref.watch(newsSocialProvider(item.id));
    final isLiked = social.userReaction == 'LOVE';
    final isGoaled = social.userReaction == 'GOAL';

    final String contentRaw = item.content.isNotEmpty ? item.content : item.summary;
    final paragraphs = contentRaw
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0C) : const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          // ── Background Header Image ───────────────────────────────────────
          if (item.imageUrl != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 340,
              child: CachedNetworkImage(
                imageUrl: item.imageUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: isDark ? const Color(0xFF18181B) : const Color(0xFFE2E8F0),
                ),
                errorWidget: (context, url, error) => const SizedBox.shrink(),
              ),
            ),

          // ── Gradient Overlay ──────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 340,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.transparent,
                    isDark ? const Color(0xFF0A0A0C) : const Color(0xFFF8FAFC),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // ── Article Scrollable Body ───────────────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 200, bottom: 50),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF141418).withValues(alpha: 0.96)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.black.withValues(alpha: 0.06),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── 1. Predict News Header ────────────────────────
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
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
                                ),
                                child: const Center(
                                  child: Icon(Icons.newspaper_rounded, color: Colors.white, size: 22),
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
                                          'Predict News',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                            color: isDark ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.verified_rounded,
                                          color: Color(0xFF1D9BF0),
                                          size: 17,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _timeAgo(item.publishedAt),
                                      style: TextStyle(
                                        color: textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1D9BF0).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF1D9BF0).withValues(alpha: 0.3),
                                  ),
                                ),
                                child: const Text(
                                  '⚡ Top Story',
                                  style: TextStyle(
                                    color: Color(0xFF1D9BF0),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // ── 2. Headline ───────────────────────────────────
                          Text(
                            item.title,
                            style: AppTextStyles.headlineSmall.copyWith(
                              color: textPrimary,
                              fontWeight: FontWeight.w900,
                              fontSize: 21,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Published Date
                          Text(
                            _formatFullDate(item.publishedAt),
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // ── 3. Instagram-Style Action Bar ─────────────────
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              border: Border.symmetric(
                                horizontal: BorderSide(
                                  color: isDark ? const Color(0xFF27272A) : const Color(0xFFF1F5F9),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                // Heart / Like
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => _toggleReaction('LOVE'),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                          color: isLiked ? const Color(0xFFEF4444) : (isDark ? Colors.white70 : Colors.black87),
                                          size: 24,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${social.loveCount}',
                                          style: TextStyle(
                                            color: isLiked ? const Color(0xFFEF4444) : textPrimary,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Football / Goal Reaction
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => _toggleReaction('GOAL'),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.sports_soccer_rounded,
                                          color: isGoaled ? const Color(0xFF10B981) : (isDark ? Colors.white70 : Colors.black87),
                                          size: 23,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${social.goalCount}',
                                          style: TextStyle(
                                            color: isGoaled ? const Color(0xFF10B981) : textPrimary,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Comment / Bubble
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: _openComments,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          color: isDark ? Colors.white70 : Colors.black87,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${social.commentsCount}',
                                          style: TextStyle(
                                            color: textPrimary,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const Spacer(),

                                // Bookmark / Save
                                IconButton(
                                  icon: Icon(
                                    _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                    color: _isBookmarked ? const Color(0xFFF59E0B) : (isDark ? Colors.white70 : Colors.black87),
                                    size: 24,
                                  ),
                                  onPressed: _toggleBookmark,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // ── 4. Full Structured Multi-Paragraph News ───────
                          if (paragraphs.isNotEmpty)
                            ...paragraphs.map(
                              (p) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Text(
                                  p,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: textPrimary,
                                    fontSize: 15.5,
                                    height: 1.75,
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                              ),
                            )
                          else
                            Text(
                              contentRaw,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: textPrimary,
                                fontSize: 15.5,
                                height: 1.75,
                              ),
                            ),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Floating Back Button ───────────────────────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24, width: 1),
              ),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                    onPressed: () => context.pop(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatFullDate(DateTime dt) {
    return DateFormat('dd MMMM yyyy • hh:mm a').format(dt.toLocal());
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
