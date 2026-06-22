import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/news_entity.dart';
import '../../../../config/routes/route_names.dart';

class NewsCard extends StatelessWidget {
  final NewsEntity newsItem;

  const NewsCard({
    super.key,
    required this.newsItem,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(RouteNames.newsDetail, extra: newsItem),
      child: _NewsCardContent(newsItem: newsItem),
    );
  }
}

class _NewsCardContent extends StatelessWidget {
  final NewsEntity newsItem;
  const _NewsCardContent({required this.newsItem});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.04)
                : Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.08),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          // Header: Source Info + Menu Button
          Row(
            children: [
              _buildSourceLogo(newsItem.source),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            newsItem.source,
                            style: AppTextStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          color: Color(0xFF1D9BF0), // Verified Twitter/Meta Blue
                          size: 16,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _timeAgo(newsItem.publishedAt),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              
            ],
          ),
          const SizedBox(height: 14),

          // News Title
          Text(
            newsItem.title,
            style: AppTextStyles.titleMedium.copyWith(
              color: textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 17,
              height: 1.35,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),

          // Main Image
          if (newsItem.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: newsItem.imageUrl!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 180,
                  color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                ),
                errorWidget: (context, url, error) => const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    ),
   ),
  );
 }

  Widget _buildSourceLogo(String source) {
    final cleanSource = source.trim().toLowerCase();
    String initials = '';
    Color bg = Colors.grey;
    IconData? icon;

    if (cleanSource.contains('twitter') || cleanSource.contains('x (')) {
      initials = 'X';
      bg = Colors.black;
      icon = Icons.alternate_email;
    } else if (cleanSource.contains('instagram')) {
      initials = 'IG';
      bg = const Color(0xFFE1306C);
      icon = Icons.camera_alt_outlined;
    } else if (cleanSource.contains('tiktok')) {
      initials = 'TT';
      bg = const Color(0xFF010101);
      icon = Icons.play_circle_outline;
    } else if (cleanSource.contains('youtube')) {
      initials = 'YT';
      bg = const Color(0xFFFF0000);
      icon = Icons.play_arrow;
    } else if (cleanSource.contains('sky')) {
      initials = 'SKY';
      bg = const Color(0xFFE51A24);
    } else if (cleanSource.contains('bbc')) {
      initials = 'BBC';
      bg = const Color(0xFFB00000);
    } else if (cleanSource.contains('supersport')) {
      initials = 'SS';
      bg = const Color(0xFF0033A0);
      icon = Icons.sports_soccer_rounded;
    } else if (cleanSource.contains('afrik-foot')) {
      initials = 'AF';
      bg = const Color(0xFF1E824C);
      icon = Icons.sports_soccer_rounded;
    } else if (cleanSource.contains('goal')) {
      initials = 'GOAL';
      bg = const Color(0xFF0C2440);
      icon = Icons.sports_soccer_rounded;
    } else if (cleanSource.contains('arsenal')) {
      initials = 'ARS';
      bg = const Color(0xFFEF0107);
      icon = Icons.sports_soccer_rounded;
    } else if (cleanSource.contains('chelsea')) {
      initials = 'CHE';
      bg = const Color(0xFF034694);
      icon = Icons.sports_soccer_rounded;
    } else if (cleanSource.contains('liverpool')) {
      initials = 'LIV';
      bg = const Color(0xFFC8102E);
      icon = Icons.sports_soccer_rounded;
    } else if (cleanSource.contains('manchester city') || cleanSource.contains('mancity')) {
      initials = 'MCI';
      bg = const Color(0xFF6CABDD);
      icon = Icons.sports_soccer_rounded;
    } else if (cleanSource.contains('manchester united') || cleanSource.contains('manutd')) {
      initials = 'MUN';
      bg = const Color(0xFFDA291C);
      icon = Icons.sports_soccer_rounded;
    } else if (cleanSource.contains('tottenham') || cleanSource.contains('spurs')) {
      initials = 'TOT';
      bg = const Color(0xFF132257);
      icon = Icons.sports_soccer_rounded;
    } else if (cleanSource.contains('romano') || cleanSource.contains('fabrizio')) {
      initials = 'FR';
      bg = const Color(0xFF1C1C1E);
      icon = Icons.campaign_rounded;
    } else if (cleanSource.contains('ticksport') || cleanSource.contains('web')) {
      initials = 'TS';
      bg = AppColors.brandGreen;
      icon = Icons.sports_soccer_rounded;
    } else {
      initials = source.substring(0, source.length >= 3 ? 3 : source.length).toUpperCase();
      bg = AppColors.brandGreenSurface;
    }

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 1.5,
        ),
      ),
      child: Center(
        child: icon != null
            ? Icon(icon, color: Colors.white, size: 18)
            : Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 0.5,
                ),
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
