import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:figma_token/generated/app_tokens.dart';

/// Pumps [child] inside the generated token theme (Light/Dark) — the single
/// surface every widget test renders against.
Future<void> pumpTokenSurface(
  WidgetTester tester,
  Widget child, {
  ThemeMode themeMode = ThemeMode.light,
  ThemeData? themeOverride,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: themeOverride ?? AppThemeData.light(),
      darkTheme: AppThemeData.dark(),
      themeMode: themeMode,
      home: Scaffold(body: child),
    ),
  );
}

/// Finds the rendered background color of a token-driven decorated container
/// (used to assert that colors follow the active theme).
Color? decoratedColorOf(WidgetTester tester, Color color) {
  final matches = tester
      .widgetList<Container>(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == color,
        ),
      )
      .toList();
  return matches.isEmpty ? null : color;
}
