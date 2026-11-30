// GENERATED CODE - DO NOT MODIFY BY HAND.
// Design tokens synced from Figma Variables.
// Source: design tokens from `tool/fixtures/variables.sample.json` + `tool/fixtures/tokens`.

import 'package:flutter/material.dart';

/// Text styles composed from Figma typography tokens.
abstract final class AppTypography {
  /// Text style `font`.
  static const TextStyle font = TextStyle(fontFamily: 'Inter');

  /// Text style `typography/body/regular`.
  static const TextStyle bodyRegular = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
    fontSize: 16.0,
    height: 1.5,
  );

  /// Text style `typography/heading/h1`.
  ///
  /// Inherits the semantic primary color
  static const TextStyle headingH1 = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w700,
    fontSize: 32.0,
    height: 1.25,
    letterSpacing: -0.5,
    color: Color(0xFF2F6FED),
  );
}
