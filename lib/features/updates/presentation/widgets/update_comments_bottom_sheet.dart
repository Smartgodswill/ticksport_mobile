import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/updates_datasource.dart';
import '../../data/models/update_model.dart';
import '../providers/updates_provider.dart';

class UpdateCommentsBottomSheet extends ConsumerStatefulWidget {
  final String updateId;
  final String postTitle;

  const UpdateCommentsBottomSheet({
    super.key,
    required this.updateId,
    required this.postTitle,
  });

  static Future<void> show(BuildContext context, {required String updateId, required String postTitle}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (context) => UpdateCommentsBottomSheet(
        updateId: updateId,
        postTitle: postTitle,
      ),
    );
  }

  @override
  ConsumerState<UpdateCommentsBottomSheet> createState() => _UpdateCommentsBottomSheetState();
}

class _UpdateCommentsBottomSheetState extends ConsumerState<UpdateCommentsBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = true;
  bool _isPosting = false;
  List<UpdateCommentItem> _comments = [];
  UpdateCommentItem? _replyingTo;

  @override
  void initState() {
    super.initState();
    _fetchComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchComments() async {
    setState(() => _isLoading = true);
    try {
      final datasource = ref.read(updatesDatasourceProvider);
      final comments = await datasource.getComments(widget.updateId);
      if (mounted) {
        setState(() {
          _comments = comments;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _startReply(UpdateCommentItem comment) {
    HapticFeedback.lightImpact();
    setState(() {
      _replyingTo = comment;
    });
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingTo = null;
    });
  }

  Future<void> _postComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _isPosting) return;

    HapticFeedback.mediumImpact();
    setState(() => _isPosting = true);
    _commentController.clear();
    _focusNode.unfocus();

    final parentId = _replyingTo?.id;
    final replyingToComment = _replyingTo;

    try {
      final datasource = ref.read(updatesDatasourceProvider);
      final newComment = await datasource.addComment(
        widget.updateId,
        text,
        parentId: parentId,
      );

      if (mounted) {
        setState(() {
          if (replyingToComment != null) {
            final parentIdx = _comments.indexWhere((c) => c.id == replyingToComment.id);
            if (parentIdx != -1) {
              final parent = _comments[parentIdx];
              final updatedReplies = [...parent.replies, newComment];
              _comments[parentIdx] = parent.copyWith(replies: updatedReplies);
            }
          } else {
            _comments.insert(0, newComment);
          }
          _replyingTo = null;
          _isPosting = false;
        });

        ref.read(updatesProvider.notifier).incrementComments(widget.updateId);

        if (parentId == null && _scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPosting = false);
        AppToast.showError(context, e);
      }
    }
  }

  void _toggleCommentLike(UpdateCommentItem comment, {int? parentIndex, int? replyIndex}) {
    HapticFeedback.lightImpact();
    final isLiked = comment.isLikedByMe;
    final newCount = isLiked ? comment.likesCount - 1 : comment.likesCount + 1;

    setState(() {
      if (parentIndex != null && replyIndex != null) {
        final parent = _comments[parentIndex];
        final replies = [...parent.replies];
        replies[replyIndex] = comment.copyWith(
          isLikedByMe: !isLiked,
          likesCount: newCount < 0 ? 0 : newCount,
        );
        _comments[parentIndex] = parent.copyWith(replies: replies);
      } else if (parentIndex != null) {
        _comments[parentIndex] = comment.copyWith(
          isLikedByMe: !isLiked,
          likesCount: newCount < 0 ? 0 : newCount,
        );
      }
    });

    ref.read(updatesDatasourceProvider).toggleCommentLike(comment.id).catchError((dynamic _) {
      if (mounted) {
        setState(() {
          if (parentIndex != null && replyIndex != null) {
            final parent = _comments[parentIndex];
            final replies = [...parent.replies];
            replies[replyIndex] = comment;
            _comments[parentIndex] = parent.copyWith(replies: replies);
          } else if (parentIndex != null) {
            _comments[parentIndex] = comment;
          }
        });
      }
      return <String, dynamic>{};
    });
  }

  void _showUserFlairDialog(UpdateCommentAuthor author) {
    HapticFeedback.selectionClick();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasAvatar = author.avatar != null && author.avatar!.trim().isNotEmpty;

    showDialog(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Dialog(
          backgroundColor: isDark ? const Color(0xFF18181D) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: author.isVip
                  ? const Color(0xFFFFD700).withValues(alpha: 0.5)
                  : (isDark ? Colors.white12 : Colors.black12),
              width: author.isVip ? 1.5 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar with crown
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: author.isVip
                              ? [const Color(0xFFFFD700), const Color(0xFFF59E0B)]
                              : [AppColors.brandBlue, const Color(0xFF1E40AF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (author.isVip ? const Color(0xFFFFD700) : AppColors.brandBlue).withValues(alpha: 0.35),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: hasAvatar
                            ? CachedNetworkImage(
                                imageUrl: author.avatar!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(color: Colors.white12),
                                errorWidget: (context, url, error) => _buildInitials(author.name, 22),
                              )
                            : _buildInitials(author.name, 22),
                      ),
                    ),
                    if (author.isVip)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1E1E24),
                          shape: BoxShape.circle,
                        ),
                        child: const Text('👑', style: TextStyle(fontSize: 16)),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // Name
                Text(
                  author.name,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),

                // VIP Status Chip
                if (author.isVip)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFF59E0B)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('👑', style: TextStyle(fontSize: 12)),
                        SizedBox(width: 4),
                        Text(
                          'VIP PRO PREDICTOR',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    '⚽ Verified Predict Fan',
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.black54,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? Colors.white12 : Colors.black12,
                      foregroundColor: isDark ? Colors.white : Colors.black87,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    int totalComments = _comments.length;
    for (final c in _comments) {
      totalComments += c.replies.length;
    }

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.82,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF121216).withValues(alpha: 0.98) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // ── Handle & Header ─────────────────────────────────────────
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4.5,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black26,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Comments',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$totalComments',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: textSecondary, size: 22),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFF27272A)),

              // ── Comments List ───────────────────────────────────────────
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(strokeWidth: 2.5))
                    : _comments.isEmpty
                        ? _buildEmptyState(isDark)
                        : ListView.separated(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            itemCount: _comments.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final comment = _comments[index];
                              return _buildCommentWithReplies(comment, index, isDark, textPrimary, textSecondary);
                            },
                          ),
              ),

              // ── Sticky Input Field (With Reply Indicator) ───────────────
              _buildStickyInput(isDark, textPrimary, textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentWithReplies(
    UpdateCommentItem comment,
    int index,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Parent Comment Tile
        _buildCommentRow(
          comment: comment,
          isReply: false,
          isDark: isDark,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          onLike: () => _toggleCommentLike(comment, parentIndex: index),
          onReply: () => _startReply(comment),
        ),

        // Nested Replies
        if (comment.replies.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 36, top: 10),
            child: Column(
              children: List.generate(comment.replies.length, (repIdx) {
                final reply = comment.replies[repIdx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Thread Connector Line
                      Container(
                        width: 2,
                        height: 32,
                        margin: const EdgeInsets.only(right: 10, top: 4),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      Expanded(
                        child: _buildCommentRow(
                          comment: reply,
                          isReply: true,
                          isDark: isDark,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          onLike: () => _toggleCommentLike(
                            reply,
                            parentIndex: index,
                            replyIndex: repIdx,
                          ),
                          onReply: () => _startReply(comment),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCommentRow({
    required UpdateCommentItem comment,
    required bool isReply,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required VoidCallback onLike,
    required VoidCallback onReply,
  }) {
    final author = comment.author;
    final hasAvatar = author.avatar != null && author.avatar!.trim().isNotEmpty;
    final avatarSize = isReply ? 30.0 : 36.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Exact User Avatar with tap flair
        GestureDetector(
          onTap: () => _showUserFlairDialog(author),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: author.isVip
                        ? [const Color(0xFFFFD700), const Color(0xFFF59E0B)]
                        : [AppColors.brandBlue, const Color(0xFF1E40AF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: author.isVip ? const Color(0xFFFFD700) : Colors.white24,
                    width: author.isVip ? 1.5 : 1,
                  ),
                ),
                child: ClipOval(
                  child: hasAvatar
                      ? CachedNetworkImage(
                          imageUrl: author.avatar!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.white12),
                          errorWidget: (context, url, error) => _buildInitials(author.name, isReply ? 10 : 12),
                        )
                      : _buildInitials(author.name, isReply ? 10 : 12),
                ),
              ),
              if (author.isVip)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Text('👑', style: TextStyle(fontSize: isReply ? 10 : 11)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),

        // Comment content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Clean Author Header: Name + VIP Crown + Time
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _showUserFlairDialog(author),
                    child: Text(
                      author.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: isReply ? 12.5 : 13.5,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  if (author.isVip) ...[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFF59E0B)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('👑', style: TextStyle(fontSize: 8)),
                          SizedBox(width: 2),
                          Text(
                            'PRO',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w900,
                              fontSize: 8.5,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Text(
                    _timeAgo(comment.createdAt),
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),

              // Comment text
              Text(
                comment.content,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: isReply ? 13 : 14,
                  height: 1.4,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),

              // Reply Action Button
              GestureDetector(
                onTap: onReply,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 2, right: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.reply_rounded, size: 13, color: textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        'Reply',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Like Heart
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onLike,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                Icon(
                  comment.isLikedByMe ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: isReply ? 14 : 16,
                  color: comment.isLikedByMe ? const Color(0xFFEF4444) : textSecondary,
                ),
                if (comment.likesCount > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${comment.likesCount}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: comment.isLikedByMe ? const Color(0xFFEF4444) : textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInitials(String name, double fontSize) {
    return Center(
      child: Text(
        name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 44,
            color: isDark ? Colors.white24 : Colors.black26,
          ),
          const SizedBox(height: 12),
          Text(
            'No comments yet',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Be the first to share your take on this story! ⚽',
            style: TextStyle(
              fontSize: 12.5,
              color: isDark ? Colors.white38 : Colors.black45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyInput(bool isDark, Color textPrimary, Color textSecondary) {
    final user = ref.watch(authNotifierProvider).user;
    final hasUserAvatar = user?.avatarUrl != null && user!.avatarUrl!.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181D) : const Color(0xFFF8FAFC),
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Replying-to Banner
          if (_replyingTo != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: isDark ? const Color(0xFF22222A) : const Color(0xFFF1F5F9),
              child: Row(
                children: [
                  Icon(Icons.reply_rounded, size: 14, color: AppColors.brandBlue),
                  const SizedBox(width: 6),
                  Text(
                    'Replying to @${_replyingTo!.author.name}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandBlue,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _cancelReply,
                    child: Icon(Icons.close_rounded, size: 16, color: textSecondary),
                  ),
                ],
              ),
            ),

          // Input Row
          Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 8,
              bottom: MediaQuery.of(context).viewInsets.bottom + 14,
            ),
            child: Row(
              children: [
                // Current User Exact Avatar
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.brandBlue,
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: hasUserAvatar
                        ? CachedNetworkImage(
                            imageUrl: user.avatarUrl!,
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) => _buildInitials(user.email, 11),
                          )
                        : _buildInitials(user?.displayName ?? user?.email ?? 'Me', 11),
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF222228) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark ? const Color(0xFF33333E) : const Color(0xFFCBD5E1),
                      ),
                    ),
                    child: TextField(
                      controller: _commentController,
                      focusNode: _focusNode,
                      style: TextStyle(color: textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        fillColor: Colors.transparent,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        hintText: _replyingTo != null
                            ? 'Reply to @${_replyingTo!.author.name}...'
                            : 'Add a comment...',
                        hintStyle: TextStyle(color: textSecondary, fontSize: 13),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _postComment(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: _isPosting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 20),
                    onPressed: _isPosting ? null : _postComment,
                  ),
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
