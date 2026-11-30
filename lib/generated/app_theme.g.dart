// GENERATED CODE - DO NOT MODIFY BY HAND.
// Design tokens synced from Figma Variables.
// Source: design tokens from `tool/fixtures/variables.sample.json` + `tool/fixtures/tokens`.

import 'package:flutter/material.dart';
import 'app_colors.g.dart';
import 'app_strings.g.dart';
import 'app_booleans.g.dart';
import 'app_typography_variants.g.dart';

/// Theme factories wired to the generated design tokens.
///
/// `AppThemeData.light()` / `AppThemeData.dark()` map Figma modes
/// (`Light` / `Dark`) onto Flutter's
/// theme system. Widgets must resolve colors through
/// `Theme.of(context)` (or the `context.appColors` style getters below)
/// so Light/Dark switching works without rebuilding token files.
abstract final class AppThemeData {
  /// Theme for the Figma `Light` mode.
  static ThemeData light() => _build(Brightness.light, const [
    AppColors.light,
    AppStrings.light,
    AppBooleans.light,
    AppTypographyVariants.infiniti,
  ]);

  /// Theme for the Figma `Dark` mode.
  static ThemeData dark() => _build(Brightness.dark, const [
    AppColors.dark,
    AppStrings.dark,
    AppBooleans.dark,
    AppTypographyVariants.nissan,
  ]);

  static ThemeData _build(
    Brightness brightness,
    List<ThemeExtension<dynamic>> extensions,
  ) {
    final colorScheme = brightness == Brightness.light
        ? ColorScheme.light(
            primary: AppColors.light.primary,
            onPrimary: AppColors.light.onPrimary,
            error: AppColors.light.error,
            surface: AppColors.light.surface,
            onSurface: AppColors.light.onBackground,
          )
        : ColorScheme.dark(
            primary: AppColors.dark.primary,
            onPrimary: AppColors.dark.onPrimary,
            error: AppColors.dark.error,
            surface: AppColors.dark.surface,
            onSurface: AppColors.dark.onBackground,
          );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: extensions,
    );
  }
}

/// Mode aware `AppColors` for the current theme.
extension AppColorsContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}

/// Mode aware `AppStrings` for the current theme.
extension AppStringsContext on BuildContext {
  AppStrings get appStrings =>
      Theme.of(this).extension<AppStrings>() ?? AppStrings.light;
}

/// Mode aware `AppBooleans` for the current theme.
extension AppBooleansContext on BuildContext {
  AppBooleans get appBooleans =>
      Theme.of(this).extension<AppBooleans>() ?? AppBooleans.light;
}

/// Mode aware `AppTypographyVariants` for the current theme.
extension AppTypographyVariantsContext on BuildContext {
  AppTypographyVariants get appTypographyVariants =>
      Theme.of(this).extension<AppTypographyVariants>() ??
      AppTypographyVariants.infiniti;
}
