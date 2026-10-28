// GENERATED CODE - DO NOT MODIFY BY HAND.
// Design tokens synced from Figma Variables.

import 'package:flutter/material.dart';

/// Design tokens generated from Figma (string category).
///
/// Mode dependent: read via `Theme.of(context)`.
@immutable
class AppStrings extends ThemeExtension<AppStrings> {
  const AppStrings({required this.appName});

  /// `string/app-name` — collection `Semantic`.
  ///
  /// Displayed application name
  final String appName;

  /// Values of the Figma mode `Light`.
  static const AppStrings light = AppStrings(appName: 'Figma Tokens');

  /// Values of the Figma mode `Dark`.
  static const AppStrings dark = AppStrings(appName: 'Figma Tokens');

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
  AppStrings copyWith({String? appName}) =>
      AppStrings(appName: appName ?? this.appName);

  @override
  AppStrings lerp(AppStrings? other, double t) {
    if (other == null) return this;
    return AppStrings(appName: t < 0.5 ? appName : other.appName);
  }
}
