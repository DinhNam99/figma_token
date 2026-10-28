import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';

/// Central fallbacks for design tokens the Figma variables do not define yet.
///
/// Every entry names the exact Figma variable path that should replace it.
/// Components must resolve gaps through this class — never inline a default —
/// so a missing token stays visible and gets fixed at the source (Figma),
/// not scattered through the widget library.
///
/// In debug mode the first use of each gap is reported once via [debugPrint]
/// and recorded in [reportedGaps], so tests and development runs surface the
/// gap loudly instead of hiding it. Runtime (release) behavior is a quiet,
/// documented minimal default derived from existing tokens.
abstract final class TokenFallbacks {
  static final Set<String> _reported = <String>{};

  /// Figma paths reported since the last [resetReportedGaps].
  ///
  /// Exposed as a read-only seam for tests and debug tooling.
  static Set<String> get reportedGaps => Set.unmodifiable(_reported);

  /// Clears the recorded gaps (test seam).
  static void resetReportedGaps() => _reported.clear();

  static void _gap(String figmaPath) {
    if (!kDebugMode) return;
    if (!_reported.add(figmaPath)) return;
    debugPrint(
      'TokenFallbacks: Figma token `$figmaPath` is missing — '
      'add it to the Figma variables; using documented fallback for now.',
    );
  }

  // ── Colors ────────────────────────────────────────────────────────────

  /// Figma `color/disabled-foreground` — text/icon color of disabled controls.
  static Color disabledForeground(BuildContext context) {
    _gap('color/disabled-foreground');
    return context.appColors.onBackground.withValues(alpha: 0.38);
  }

  /// Figma `color/muted-foreground` — secondary/supporting text.
  static Color mutedForeground(BuildContext context) {
    _gap('color/muted-foreground');
    return context.appColors.onBackground.withValues(alpha: 0.60);
  }

  /// Figma `color/divider` — hairline separators between rows/sections.
  static Color divider(BuildContext context) {
    _gap('color/divider');
    return context.appColors.onBackground.withValues(alpha: 0.12);
  }

  /// Figma `color/selected-surface` — background of a selected list row.
  static Color selectedSurface(BuildContext context) {
    _gap('color/selected-surface');
    return context.appColors.primary.withValues(alpha: 0.12);
  }

  /// Figma `color/scrollbar-thumb` — thumb of an active scrollbar.
  static Color scrollbarThumb(BuildContext context) {
    _gap('color/scrollbar-thumb');
    return context.appColors.onBackground.withValues(alpha: 0.40);
  }

  // ── Sizes ─────────────────────────────────────────────────────────────

  /// Figma `size/stroke/hairline` — 1px separators.
  static double strokeHairline(BuildContext context) {
    _gap('size/stroke/hairline');
    return 1.0;
  }

  /// Figma `size/stroke/control` — control borders (secondary buttons, fields).
  static double strokeControl(BuildContext context) {
    _gap('size/stroke/control');
    return 2.0;
  }

  /// Figma `size/stroke/focus` — focus-ring spread around focused controls.
  static double strokeFocus(BuildContext context) {
    _gap('size/stroke/focus');
    return 3.0;
  }

  /// Figma `size/touch-target/min` — minimum interactive target (driver-safe).
  static double touchTargetMin(BuildContext context) {
    _gap('size/touch-target/min');
    return 48.0;
  }

  /// Figma `size/scrollbar/thickness` — scrollbar thumb thickness.
  static double scrollbarThickness(BuildContext context) {
    _gap('size/scrollbar/thickness');
    return 8.0;
  }
}
