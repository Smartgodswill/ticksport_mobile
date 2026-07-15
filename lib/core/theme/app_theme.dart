import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'app_radius.dart';

/// Global theme factory for TickSport.
/// Usage:
///   MaterialApp(
///     theme: AppTheme.light,
///     darkTheme: AppTheme.dark,
///     themeMode: ThemeMode.system,
///   )
abstract final class AppTheme {
  // ─── Dark Theme (Primary) ──────────────────────────────────────────────────
  static ThemeData get dark => _build(isDark: true);

  // ─── Light Theme ──────────────────────────────────────────────────────────
  static ThemeData get light => _build(isDark: false);

  static ThemeData _build({required bool isDark}) {
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final elevated = isDark ? AppColors.darkElevated : AppColors.lightElevated;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final overlay = isDark ? AppColors.darkOverlay : AppColors.lightOverlay;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final textDisabled = isDark ? AppColors.darkTextDisabled : AppColors.lightTextDisabled;

    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: AppColors.brandBlue,
      onPrimary: AppColors.black,
      primaryContainer: AppColors.brandBlueSurface,
      onPrimaryContainer: AppColors.brandBlueLight,
      secondary: AppColors.brandBlueLight,
      onSecondary: AppColors.black,
      secondaryContainer: isDark ? AppColors.darkElevated : AppColors.lightElevated,
      onSecondaryContainer: textPrimary,
      tertiary: AppColors.info,
      onTertiary: AppColors.white,
      tertiaryContainer: const Color(0xFF0A2540),
      onTertiaryContainer: AppColors.infoLight,
      error: AppColors.error,
      onError: AppColors.white,
      errorContainer: const Color(0xFF3D0010),
      onErrorContainer: AppColors.errorLight,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: overlay,
      shadow: AppColors.black,
      scrim: AppColors.black,
      inverseSurface: isDark ? AppColors.lightSurface : AppColors.darkSurface,
      onInverseSurface: isDark ? AppColors.lightTextPrimary : AppColors.darkTextPrimary,
      inversePrimary: AppColors.brandBlueDark,
      surfaceTint: AppColors.brandBlue.withValues(alpha: 0.05),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,

      // ─── Typography ─────────────────────────────────────────────────────────
      textTheme: GoogleFonts.interTextTheme(
        TextTheme(
          displayLarge: AppTextStyles.displayLarge.copyWith(color: textPrimary),
          displayMedium: AppTextStyles.displayMedium.copyWith(color: textPrimary),
          displaySmall: AppTextStyles.displaySmall.copyWith(color: textPrimary),
          headlineLarge: AppTextStyles.headlineLarge.copyWith(color: textPrimary),
          headlineMedium: AppTextStyles.headlineMedium.copyWith(color: textPrimary),
          headlineSmall: AppTextStyles.headlineSmall.copyWith(color: textPrimary),
          titleLarge: AppTextStyles.titleLarge.copyWith(color: textPrimary),
          titleMedium: AppTextStyles.titleMedium.copyWith(color: textPrimary),
          titleSmall: AppTextStyles.titleSmall.copyWith(color: textSecondary),
          bodyLarge: AppTextStyles.bodyLarge.copyWith(color: textPrimary),
          bodyMedium: AppTextStyles.bodyMedium.copyWith(color: textPrimary),
          bodySmall: AppTextStyles.bodySmall.copyWith(color: textSecondary),
          labelLarge: AppTextStyles.labelLarge.copyWith(color: textPrimary),
          labelMedium: AppTextStyles.labelMedium.copyWith(color: textSecondary),
          labelSmall: AppTextStyles.labelSmall.copyWith(color: textDisabled),
        ),
      ),

      // ─── AppBar ─────────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.titleLarge.copyWith(color: textPrimary),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
            : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        iconTheme: IconThemeData(color: textPrimary, size: 24),
      ),

      // ─── Bottom Navigation ───────────────────────────────────────────────────
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: AppColors.brandBlue,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: AppTextStyles.labelSmall,
        unselectedLabelStyle: AppTextStyles.labelSmall,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: AppColors.brandBlue.withValues(alpha: 0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: AppColors.brandBlue, size: 24);
          }
          return IconThemeData(color: textSecondary, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTextStyles.labelSmall.copyWith(color: AppColors.brandBlue);
          }
          return AppTextStyles.labelSmall.copyWith(color: textSecondary);
        }),
        elevation: 0,
        height: 64,
      ),

      // ─── Cards ──────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // ─── Elevated Button (Primary CTA) ──────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandBlue,
          foregroundColor: AppColors.black,
          disabledBackgroundColor: overlay,
          disabledForegroundColor: textDisabled,
          elevation: 0,
          shadowColor: isDark ? AppColors.brandBlue.withValues(alpha: 0.35) : Colors.black26,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
          textStyle: AppTextStyles.buttonLarge,
        ).copyWith(
          elevation: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) return 2;
            return 0;
          }),
        ),
      ),

      // ─── Outlined Button ────────────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brandBlue,
          side: const BorderSide(color: AppColors.brandBlue, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
          textStyle: AppTextStyles.buttonLarge,
        ),
      ),

      // ─── Text Button ────────────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brandBlue,
          textStyle: AppTextStyles.buttonMedium,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        ),
      ),

      // ─── Input Fields ───────────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: overlay,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: border, width: 1),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.brandBlue, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.error, width: 2),
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: textDisabled),
        labelStyle: AppTextStyles.labelMedium.copyWith(color: textSecondary),
        errorStyle: AppTextStyles.labelSmall.copyWith(color: AppColors.error),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
      ),

      // ─── Chips ──────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: overlay,
        selectedColor: AppColors.brandBlueSurface,
        labelStyle: AppTextStyles.chip.copyWith(color: textPrimary),
        secondaryLabelStyle: AppTextStyles.chip.copyWith(color: AppColors.brandBlue),
        side: BorderSide(color: border, width: 1),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        elevation: 0,
        pressElevation: 0,
      ),

      // ─── Tab Bar ────────────────────────────────────────────────────────────
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.brandBlue,
        unselectedLabelColor: textSecondary,
        labelStyle: AppTextStyles.sportTab,
        unselectedLabelStyle: AppTextStyles.sportTab,
        indicatorColor: AppColors.brandBlue,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
      ),

      // ─── Divider ────────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),

      // ─── Bottom Sheet ───────────────────────────────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
        ),
        elevation: 0,
        dragHandleColor: border,
        dragHandleSize: const Size(36, 4),
      ),

      // ─── Dialog ─────────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        elevation: 0,
        titleTextStyle: AppTextStyles.headlineMedium.copyWith(color: textPrimary),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
      ),

      // ─── Snack Bar ──────────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: elevated,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(color: textPrimary),
        actionTextColor: AppColors.brandBlue,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),

      // ─── Switch ─────────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.black;
          return textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.brandBlue;
          return overlay;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // ─── Slider ─────────────────────────────────────────────────────────────
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.brandBlue,
        inactiveTrackColor: overlay,
        thumbColor: AppColors.brandBlue,
        overlayColor: AppColors.brandBlue.withValues(alpha: 0.15),
        valueIndicatorColor: AppColors.brandBlue,
        valueIndicatorTextStyle: AppTextStyles.labelMedium.copyWith(color: AppColors.black),
      ),

      // ─── Progress Indicator ─────────────────────────────────────────────────
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.brandBlue,
        linearTrackColor: Colors.transparent,
        circularTrackColor: Colors.transparent,
      ),

      // ─── List Tile ──────────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        iconColor: textSecondary,
        textColor: textPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),

      // ─── Icon ───────────────────────────────────────────────────────────────
      iconTheme: IconThemeData(color: textPrimary, size: 24),
      primaryIconTheme: const IconThemeData(color: AppColors.brandBlue, size: 24),
    );
  }
}
