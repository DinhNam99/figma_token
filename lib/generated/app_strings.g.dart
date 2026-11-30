// GENERATED CODE - DO NOT MODIFY BY HAND.
// Design tokens synced from Figma Variables.
// Source: design tokens from `tool/fixtures/variables.sample.json` + `tool/fixtures/tokens`.

import 'package:flutter/material.dart';

/// Design tokens generated from Figma (string category).
///
/// Mode dependent: read via `Theme.of(context)`.
@immutable
class AppStrings extends ThemeExtension<AppStrings> {
  const AppStrings({
    required this.fontFamilyIi02,
    required this.fontFamilyNi02,
    required this.appName,
  });

  /// `font-family/II02` — collection `Value`.
  final String fontFamilyIi02;

  /// `font-family/NI02` — collection `Value`.
  final String fontFamilyNi02;

  /// `string/app-name` — collection `Semantic`.
  ///
  /// Displayed application name
  final String appName;

  /// Values of the Figma mode `Light`.
  static const AppStrings light = AppStrings(
    fontFamilyIi02: 'II02',
    fontFamilyNi02: 'NI02',
    appName: 'Figma Tokens',
  );

  /// Values of the Figma mode `Dark`.
  static const AppStrings dark = AppStrings(
    fontFamilyIi02: 'II02',
    fontFamilyNi02: 'NI02',
    appName: 'Figma Tokens',
  );

  /// Resolves this extension for a Figma [mode] name.
  static AppStrings fromMode(String mode) =>
      switch (mode.trim().toLowerCase()) {
        'light' => light,
        'dark' => dark,
        _ => throw ArgumentError.value(
          mode,
          'mode',
          'Unknown AppStrings mode (available: Light, Dark)',
        ),
      };

  @override
  AppStrings copyWith({
    String? fontFamilyIi02,
    String? fontFamilyNi02,
    String? appName,
  }) => AppStrings(
    fontFamilyIi02: fontFamilyIi02 ?? this.fontFamilyIi02,
    fontFamilyNi02: fontFamilyNi02 ?? this.fontFamilyNi02,
    appName: appName ?? this.appName,
  );

  @override
  AppStrings lerp(AppStrings? other, double t) {
    if (other == null) return this;
    return AppStrings(
      fontFamilyIi02: t < 0.5 ? fontFamilyIi02 : other.fontFamilyIi02,
      fontFamilyNi02: t < 0.5 ? fontFamilyNi02 : other.fontFamilyNi02,
      appName: t < 0.5 ? appName : other.appName,
    );
  }
}
