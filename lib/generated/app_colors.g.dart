// GENERATED CODE - DO NOT MODIFY BY HAND.
// Design tokens synced from Figma Variables.
// Source: design tokens from `tool/fixtures/variables.sample.json` + `tool/fixtures/tokens`.

import 'package:flutter/material.dart';

/// Mode dependent colors, one instance per Figma mode.
///
/// Never read these from a static field: resolve them through
/// `Theme.of(context).extension<AppColors>()` (or the generated
/// `context.appColors`) so Light/Dark switching works.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.accent,
    required this.background,
    required this.error,
    required this.onBackground,
    required this.onPrimary,
    required this.primary,
    required this.surface,
  });

  /// `color/accent` — collection `Semantic`.
  ///
  /// Accent, points at primitives
  final Color accent;

  /// `color/background` — collection `Semantic`.
  ///
  /// Scaffold background
  final Color background;

  /// `color/error` — collection `Semantic`.
  final Color error;

  /// `color/on-background` — collection `Semantic`.
  final Color onBackground;

  /// `color/on-primary` — collection `Semantic`.
  final Color onPrimary;

  /// `color/primary` — collection `Semantic`.
  ///
  /// Primary action color (2-hop alias chain)
  final Color primary;

  /// `color/surface` — collection `Semantic`.
  final Color surface;

  /// Values of the Figma mode `Light`.
  static const AppColors light = AppColors(
    accent: Color(0xFF2F6FED),
    background: Color(0xFFFFFFFF),
    error: Color(0xFFDC2626),
    onBackground: Color(0xFF111827),
    onPrimary: Color(0xFFFFFFFF),
    primary: Color(0xFF2F6FED),
    surface: Color(0xFFFFFFFF),
  );

  /// Values of the Figma mode `Dark`.
  static const AppColors dark = AppColors(
    accent: Color(0xFF4F8CFF),
    background: Color(0xFF0B1220),
    error: Color(0xFFDC2626),
    onBackground: Color(0xFFF3F4F6),
    onPrimary: Color(0xFFFFFFFF),
    primary: Color(0xFF4F8CFF),
    surface: Color(0xFF374151),
  );

  /// Resolves this extension for a Figma [mode] name.
  static AppColors fromMode(String mode) => switch (mode.trim().toLowerCase()) {
    'light' => light,
    'dark' => dark,
    _ => throw ArgumentError.value(
      mode,
      'mode',
      'Unknown AppColors mode (available: Light, Dark)',
    ),
  };

  @override
  AppColors copyWith({
    Color? accent,
    Color? background,
    Color? error,
    Color? onBackground,
    Color? onPrimary,
    Color? primary,
    Color? surface,
  }) => AppColors(
    accent: accent ?? this.accent,
    background: background ?? this.background,
    error: error ?? this.error,
    onBackground: onBackground ?? this.onBackground,
    onPrimary: onPrimary ?? this.onPrimary,
    primary: primary ?? this.primary,
    surface: surface ?? this.surface,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      background: Color.lerp(background, other.background, t) ?? background,
      error: Color.lerp(error, other.error, t) ?? error,
      onBackground:
          Color.lerp(onBackground, other.onBackground, t) ?? onBackground,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
    );
  }
}
