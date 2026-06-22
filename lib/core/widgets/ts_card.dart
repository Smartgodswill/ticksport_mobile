import 'package:flutter/material.dart';
import '../theme/theme_barrel.dart';

class TsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final bool showBorder;

  const TsCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: backgroundColor ?? scheme.surface,
      borderRadius: AppRadius.lgAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        splashColor: AppColors.brandGreen.withValues(alpha: 0.08),
        highlightColor: AppColors.brandGreen.withValues(alpha: 0.04),
        child: Container(
          padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: showBorder
              ? BoxDecoration(
                  borderRadius: AppRadius.lgAll,
                  border: Border.all(color: scheme.outline, width: 1),
                )
              : null,
          child: child,
        ),
      ),
    );
  }
}
