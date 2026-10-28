import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token_demo/screens/home_screen.dart';

/// Demo application: token-driven theme + [HomeScreen].
///
/// Run with `flutter run` from `figma_token_demo/` and resize the window to a
/// target panel size (see [PanelResolution]).
class AutoDemoApp extends StatelessWidget {
  const AutoDemoApp({super.key, this.themeMode = ThemeMode.system});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Figma Tokens — Automotive Demo',
      debugShowCheckedModeBanner: false,
      theme: AppThemeData.light(),
      darkTheme: AppThemeData.dark(),
      themeMode: themeMode,
      home: const HomeScreen(),
    );
  }
}
