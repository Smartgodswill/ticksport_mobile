import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/news_entity.dart';

class NewsDetailScreen extends StatelessWidget {
  final NewsEntity? newsItem;
  const NewsDetailScreen({super.key, this.newsItem});

  @override
  Widget build(BuildContext context) {
    if (newsItem == null) {
      return const Scaffold(
        body: Center(child: Text('News details not available.')),
      );
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    // Stable dummy likes count based on title hashing
    final likesCount = (newsItem!.title.hashCode.abs() % 900) + 100;

    final String contentRaw = newsItem!.content.isNotEmpty
        ? newsItem!.content
        : newsItem!.summary;
    String mainText = contentRaw;
    String? originalPostUrl;

    final matchIndex = contentRaw.indexOf('\n\nOriginal Post: ');
    if (matchIndex != -1) {
      originalPostUrl = contentRaw.substring(matchIndex + 17).trim();
      mainText = contentRaw.substring(0, matchIndex);
    }

    return Scaffold(
      body: Stack(
        children: [
          //  Background News Image 
          if (newsItem!.imageUrl != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 420,
              child: CachedNetworkImage(
                imageUrl: newsItem!.imageUrl!,
                width: double.infinity,
                height: 420,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.brandGreenSurface,
                ),
              ),
            )
          else
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 420,
              child: Container(
                color: AppColors.brandGreenSurface,
              ),
            ),

          //Scrollable Sheet Content
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Space overlaying the cover image
                  const SizedBox(height: 280),

                  // Liquid Glass News Details Panel
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkBg.withValues(alpha: 0.85)
                              : Colors.white.withValues(alpha: 0.85),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.12)
                                : Colors.black.withValues(alpha: 0.08),
                            width: 1.5,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Source Details Header Row
                            Row(
                              children: [
                                _buildSourceLogo(newsItem!.source),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              newsItem!.source,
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
                                            color: Color(0xFF1D9BF0),
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _timeAgo(newsItem!.publishedAt),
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
                            const SizedBox(height: 20),

                            // Main Title
                            Text(
                              '${newsItem!.title} 🔥',
                              style: AppTextStyles.headlineMedium.copyWith(
                                color: textPrimary,
                                fontWeight: FontWeight.w900,
                                fontSize: 24,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Display Date
                            Text(
                              _formatFullDate(newsItem!.publishedAt),
                              style: AppTextStyles.labelSmall.copyWith(
                                color: textSecondary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Premium Metadata Badges
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Row(
                                children: [
                                  _buildMetadataBadge('By Sports Desk', textSecondary, isDark),
                                  const SizedBox(width: 8),
                                  _buildMetadataBadge(newsItem!.source, AppColors.brandGreen, isDark),
                                  const SizedBox(width: 8),
                                  _buildMetadataBadge('👍 $likesCount liked', textSecondary, isDark),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // News Summary Content
                            Text(
                              mainText,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: textPrimary,
                                fontSize: 16,
                                height: 1.7,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            if (originalPostUrl != null) ...[
                              const SizedBox(height: 24),
                              GestureDetector(
                                onTap: () async {
                                  final uri = Uri.parse(originalPostUrl!);
                                  if (await canLaunchUrl(uri)) {
                                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                                  }
                                },
                                child: Text(
                                  'View Original Post →',
                                  style: TextStyle(
                                    color: AppColors.brandGreen,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.brandGreen,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 80), // extra bottom padding for scroll
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating Action Bar (Back / Menu)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildGlassCircleButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onPressed: () => context.pop(),
                  isDark: isDark,
                  size: 40,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCircleButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool isDark,
    required double size,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24, width: 1),
      ),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: Icon(icon, color: Colors.white, size: 20),
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }



  Widget _buildMetadataBadge(String text, Color textColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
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
    } else {
      initials = source.substring(0, source.length >= 3 ? 3 : source.length).toUpperCase();
      bg = AppColors.brandGreenSurface;
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24, width: 1.5),
      ),
      child: Center(
        child: icon != null
            ? Icon(icon, color: Colors.white, size: 20)
            : Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }

  String _formatFullDate(DateTime dt) {
    return DateFormat('dd MMMM yyyy, hh:mm a').format(dt.toLocal());
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}