import 'package:flutter/material.dart';
import '../theme/theme_barrel.dart';

enum TsButtonVariant { primary, outlined, ghost, danger }

class TsButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final TsButtonVariant variant;
  final bool isLoading;
  final bool fullWidth;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final double? height;

  const TsButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = TsButtonVariant.primary,
    this.isLoading = false,
    this.fullWidth = false,
    this.prefixIcon,
    this.suffixIcon,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    Widget child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _foregroundColor(context),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (prefixIcon != null) ...[prefixIcon!, const SizedBox(width: 8)],
              Text(label, style: AppTextStyles.buttonLarge.copyWith(color: _foregroundColor(context))),
              if (suffixIcon != null) ...[const SizedBox(width: 8), suffixIcon!],
            ],
          );

    final button = SizedBox(
      height: height ?? 52,
      child: switch (variant) {
        TsButtonVariant.primary => ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandGreen,
              foregroundColor: AppColors.black,
              disabledBackgroundColor: AppColors.darkOverlay,
            ),
            child: child,
          ),
        TsButtonVariant.outlined => OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        TsButtonVariant.ghost => TextButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        TsButtonVariant.danger => ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
            ),
            child: child,
          ),
      },
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }

  Color _foregroundColor(BuildContext context) => switch (variant) {
        TsButtonVariant.primary || TsButtonVariant.danger => AppColors.black,
        TsButtonVariant.outlined || TsButtonVariant.ghost =>
          Theme.of(context).colorScheme.primary,
      };
}
