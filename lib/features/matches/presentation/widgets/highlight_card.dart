import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';
import '../../domain/entities/highlight_entity.dart';
import '../../../../config/routes/route_names.dart';
import 'team_logo.dart';

class HighlightCard extends StatelessWidget {
  final HighlightEntity highlight;
  final bool locked;

  const HighlightCard({super.key, required this.highlight, required this.locked});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: locked
              ? null
              : () => context.push(RouteNames.newsDetail, extra: highlight),
          child: _CardContent(highlight: highlight),
        ),
        if (locked)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_rounded, color: Colors.white, size: 26),
                      const SizedBox(height: 6),
                      Text(
                        'Upgrade to Pro to read more',
                        style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CardContent extends StatelessWidget {
  final HighlightEntity highlight;
  const _CardContent({required this.highlight});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (highlight.thumbnailUrl != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
              child: CachedNetworkImage(
                imageUrl: highlight.thumbnailUrl!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  height: 160,
                  color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                ),
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TeamLogo(url: highlight.teamLogo, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        highlight.teamName,
                        style: AppTextStyles.labelLarge.copyWith(color: AppColors.brandGreen),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      _timeAgo(highlight.postedAt),
                      style: AppTextStyles.labelSmall.copyWith(color: textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  highlight.postText,
                  style: AppTextStyles.bodyMedium.copyWith(color: textPrimary),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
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