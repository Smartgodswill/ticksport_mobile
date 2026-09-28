import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const List<String> kDefaultReactionEmojis = [
  '👍',
  '❤️',
  '😂',
  '😮',
  '😢',
  '🙏',
  '🔥',
  '⚽',
];

class WhatsAppReactionBar extends StatelessWidget {
  final String? currentReaction;
  final ValueChanged<String> onSelectEmoji;

  const WhatsAppReactionBar({
    super.key,
    this.currentReaction,
    required this.onSelectEmoji,
  });

  static void show(
    BuildContext context, {
    required GlobalKey targetKey,
    String? currentReaction,
    required ValueChanged<String> onSelectEmoji,
  }) {
    HapticFeedback.lightImpact();
    final renderBox = targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final targetOffset = renderBox.localToGlobal(Offset.zero);
    final screenSize = MediaQuery.of(context).size;

    final double top = (targetOffset.dy - 60).clamp(80.0, screenSize.height - 100);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => entry.remove(),
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              top: top,
              child: Center(
                child: Material(
                  color: Colors.transparent,
                  child: WhatsAppReactionBar(
                    currentReaction: currentReaction,
                    onSelectEmoji: (emoji) {
                      entry.remove();
                      onSelectEmoji(emoji);
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1F242F).withValues(alpha: 0.94) : Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.1),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...kDefaultReactionEmojis.map((emoji) {
                  final isSelected = currentReaction == emoji;
                  return _EmojiButton(
                    emoji: emoji,
                    isSelected: isSelected,
                    onTap: () => onSelectEmoji(emoji),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmojiButton extends StatefulWidget {
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _EmojiButton({
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_EmojiButton> createState() => _EmojiButtonState();
}

class _EmojiButtonState extends State<_EmojiButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 140));
    _scale = Tween<double>(begin: 1.0, end: 1.35).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        HapticFeedback.mediumImpact();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? const Color(0xFF3B82F6).withValues(alpha: 0.25)
                : Colors.transparent,
            shape: BoxShape.circle,
            border: widget.isSelected
                ? Border.all(color: const Color(0xFF3B82F6), width: 1.5)
                : null,
          ),
          child: Text(
            widget.emoji,
            style: const TextStyle(fontSize: 21),
          ),
        ),
      ),
    );
  }
}
