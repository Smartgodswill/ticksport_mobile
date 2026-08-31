import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../utils/error_extractor.dart';

enum ToastType {
  error,
  success,
  warning,
  info,
}

class AppToast {
  static OverlayEntry? _currentEntry;
  static Timer? _dismissTimer;

  /// Shows a custom animated toast sliding down from the top.
  static void show(
    BuildContext context, {
    required dynamic message,
    String? title,
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    final cleanMessage = ErrorExtractor.extract(message);
    if (cleanMessage.isEmpty) return;

    // Dismiss any currently displayed toast before showing the new one
    hide();

    final overlay = Overlay.of(context, rootOverlay: true);

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _ToastOverlayWidget(
        title: title,
        message: cleanMessage,
        type: type,
        duration: duration,
        onDismiss: () => _dismissEntry(entry),
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);
  }

  /// Convenience shortcut for Error toasts
  static void showError(
    BuildContext context,
    dynamic message, {
    String? title = 'Error',
    Duration duration = const Duration(seconds: 4),
  }) {
    show(
      context,
      message: message,
      title: title,
      type: ToastType.error,
      duration: duration,
    );
  }

  /// Convenience shortcut for Success toasts
  static void showSuccess(
    BuildContext context,
    dynamic message, {
    String? title = 'Success',
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context,
      message: message,
      title: title,
      type: ToastType.success,
      duration: duration,
    );
  }

  /// Convenience shortcut for Warning toasts
  static void showWarning(
    BuildContext context,
    dynamic message, {
    String? title = 'Warning',
    Duration duration = const Duration(seconds: 4),
  }) {
    show(
      context,
      message: message,
      title: title,
      type: ToastType.warning,
      duration: duration,
    );
  }

  /// Convenience shortcut for Info toasts
  static void showInfo(
    BuildContext context,
    dynamic message, {
    String? title = 'Notice',
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context,
      message: message,
      title: title,
      type: ToastType.info,
      duration: duration,
    );
  }

  /// Dismisses active toast if any
  static void hide() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (_currentEntry != null) {
      _currentEntry?.remove();
      _currentEntry = null;
    }
  }

  static void _dismissEntry(OverlayEntry entry) {
    if (_currentEntry == entry) {
      _currentEntry = null;
    }
    try {
      entry.remove();
    } catch (_) {}
  }
}

class _ToastOverlayWidget extends StatefulWidget {
  final String? title;
  final String message;
  final ToastType type;
  final Duration duration;
  final VoidCallback onDismiss;

  const _ToastOverlayWidget({
    this.title,
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismiss,
  });

  @override
  State<_ToastOverlayWidget> createState() => _ToastOverlayWidgetState();
}

class _ToastOverlayWidgetState extends State<_ToastOverlayWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _autoCloseTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      reverseDuration: const Duration(milliseconds: 260),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();

    _autoCloseTimer = Timer(widget.duration, _handleDismiss);
  }

  Future<void> _handleDismiss() async {
    _autoCloseTimer?.cancel();
    if (!mounted) return;
    await _controller.reverse();
    if (mounted) {
      widget.onDismiss();
    }
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Color get _accentColor {
    switch (widget.type) {
      case ToastType.error:
        return AppColors.error;
      case ToastType.success:
        return AppColors.success;
      case ToastType.warning:
        return AppColors.warning;
      case ToastType.info:
        return AppColors.info;
    }
  }

  IconData get _icon {
    switch (widget.type) {
      case ToastType.error:
        return Icons.error_outline_rounded;
      case ToastType.success:
        return Icons.check_circle_outline_rounded;
      case ToastType.warning:
        return Icons.warning_amber_rounded;
      case ToastType.info:
        return Icons.info_outline_rounded;
    }
  }

  String get _defaultTitle {
    switch (widget.type) {
      case ToastType.error:
        return 'Error';
      case ToastType.success:
        return 'Success';
      case ToastType.warning:
        return 'Warning';
      case ToastType.info:
        return 'Notice';
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final accent = _accentColor;
    final displayTitle = widget.title ?? _defaultTitle;

    return Positioned(
      top: topPadding + 10.h,
      left: 14.w,
      right: 14.w,
      child: Material(
        color: Colors.transparent,
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                // Swipe up to dismiss
                if (details.primaryVelocity != null &&
                    details.primaryVelocity! < -100) {
                  _handleDismiss();
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.55),
                      blurRadius: 24,
                      spreadRadius: -2,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: accent.withValues(alpha: 0.18),
                      blurRadius: 18,
                      spreadRadius: -4,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18.r),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18.r),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF1C1C21).withValues(alpha: 0.94),
                            const Color(0xFF101014).withValues(alpha: 0.98),
                          ],
                        ),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.35),
                          width: 1.2.w,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 12.h,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Icon badge with glow
                                Container(
                                  width: 36.r,
                                  height: 36.r,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accent.withValues(alpha: 0.12),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.35),
                                      width: 1.2.w,
                                    ),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      _icon,
                                      color: accent,
                                      size: 20.r,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                // Title & Message
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        displayTitle,
                                        style: TextStyle(
                                          color: AppColors.darkTextPrimary,
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        widget.message,
                                        style: TextStyle(
                                          color: AppColors.darkTextSecondary,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w400,
                                          height: 1.35,
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                // Dismiss button
                                InkWell(
                                  onTap: _handleDismiss,
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: Padding(
                                    padding: EdgeInsets.all(6.r),
                                    child: Icon(
                                      Icons.close_rounded,
                                      color: AppColors.darkTextTertiary,
                                      size: 18.r,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Subtle progress indicator bar
                          _ToastProgressBar(
                            duration: widget.duration,
                            color: accent.withValues(alpha: 0.7),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastProgressBar extends StatefulWidget {
  final Duration duration;
  final Color color;

  const _ToastProgressBar({
    required this.duration,
    required this.color,
  });

  @override
  State<_ToastProgressBar> createState() => _ToastProgressBarState();
}

class _ToastProgressBarState extends State<_ToastProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _progressController.forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progressController,
      builder: (context, child) {
        return ClipRRect(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(18.r),
            bottomRight: Radius.circular(18.r),
          ),
          child: LinearProgressIndicator(
            value: 1.0 - _progressController.value,
            minHeight: 2.5.h,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(widget.color),
          ),
        );
      },
    );
  }
}
