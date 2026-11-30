// GENERATED CODE - DO NOT MODIFY BY HAND.
// Design tokens synced from Figma Variables.
// Source: design tokens from `tool/fixtures/variables.sample.json` + `tool/fixtures/tokens`.

import 'package:flutter/material.dart';

/// Design tokens generated from Figma (boolean category).
///
/// Mode dependent: read via `Theme.of(context)`.
@immutable
class AppBooleans extends ThemeExtension<AppBooleans> {
  const AppBooleans({required this.featureEnableBeta});

  /// `feature/enable-beta` — collection `Semantic`.
  final bool featureEnableBeta;

  /// Values of the Figma mode `Light`.
  static const AppBooleans light = AppBooleans(featureEnableBeta: true);

  /// Values of the Figma mode `Dark`.
  static const AppBooleans dark = AppBooleans(featureEnableBeta: true);

  /// Resolves this extension for a Figma [mode] name.
  static AppBooleans fromMode(String mode) =>
      switch (mode.trim().toLowerCase()) {
        'light' => light,
        'dark' => dark,
        _ => throw ArgumentError.value(
          mode,
          'mode',
          'Unknown AppBooleans mode (available: Light, Dark)',
        ),
      };

  @override
  AppBooleans copyWith({bool? featureEnableBeta}) => AppBooleans(
    featureEnableBeta: featureEnableBeta ?? this.featureEnableBeta,
  );

  @override
  AppBooleans lerp(AppBooleans? other, double t) {
    if (other == null) return this;
    return AppBooleans(
      featureEnableBeta: t < 0.5 ? featureEnableBeta : other.featureEnableBeta,
    );
  }
}
