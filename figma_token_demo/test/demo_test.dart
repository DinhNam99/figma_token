import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:figma_token/auto_ui.dart';
import 'package:figma_token_demo/demo_app.dart';
import 'package:figma_token_demo/panel.dart';

import 'support/harness.dart';

void main() {
  group('demo screens render on every target panel', () {
    for (final panel in PanelResolution.all) {
      testWidgets('home screen on ${panel.name}', (tester) async {
        applyPanel(tester, panel);
        await tester.pumpWidget(const AutoDemoApp(themeMode: ThemeMode.light));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Figma Tokens'), findsOneWidget); // app-name token
        expect(find.text('Quick controls'), findsOneWidget);
        expect(find.text('A/C'), findsOneWidget);
        expect(find.text('Seat heating'), findsOneWidget);
        expect(find.text('Recent destinations'), findsOneWidget);
        expect(find.text('Enter destination'), findsOneWidget);
        expect(find.byType(AutoListTile), findsWidgets);
        expect(find.byType(AutoCard), findsWidgets);
        expect(find.byType(AutoScrollBar), findsOneWidget);
      });
    }

    testWidgets('home screen renders in dark mode without exceptions', (
      tester,
    ) async {
      applyPanel(tester, PanelResolution.panel14_6);
      await tester.pumpWidget(const AutoDemoApp(themeMode: ThemeMode.dark));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Quick controls'), findsOneWidget);
    });
  });

  testWidgets('quick control interaction does not break the panel layout', (
    tester,
  ) async {
    applyPanel(tester, PanelResolution.panel14_3);
    await tester.pumpWidget(const AutoDemoApp(themeMode: ThemeMode.light));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Seat heating'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Quick controls'), findsOneWidget);
  });

  testWidgets('drive-mode menu updates the AppBar status', (tester) async {
    applyPanel(tester, PanelResolution.panel14_6);
    await tester.pumpWidget(const AutoDemoApp(themeMode: ThemeMode.light));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Drive mode'));
    await tester.pumpAndSettle();
    expect(find.text('Sport'), findsOneWidget);

    await tester.tap(find.text('Sport'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Drive mode: sport'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'entry flow: navigate, type with on-screen keyboard, pick a suggestion',
    (tester) async {
      applyPanel(tester, PanelResolution.panel12_3);
      await tester.pumpWidget(const AutoDemoApp(themeMode: ThemeMode.light));
      await tester.pumpAndSettle();

      // Navigate (the call-to-action sits below the fold on the 720px panel).
      final enter = find.text('Enter destination');
      await tester.scrollUntilVisible(
        enter,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(enter);
      await tester.pumpAndSettle();
      expect(find.text('Destination'), findsOneWidget);
      expect(find.byType(AutoKeyboard), findsOneWidget);

      // Type through the docked keyboard.
      await tester.tap(find.text('q'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'q'), findsOneWidget);
      expect(find.text('0 match(es)'), findsOneWidget);

      // Backspace clears the query.
      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Enter a place'), findsOneWidget);

      // Pick a suggestion (may require scrolling on the small panel).
      final suggestion = find.text('Home — 12 Maple Avenue');
      await tester.scrollUntilVisible(
        suggestion,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(suggestion);
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(TextField, 'Home — 12 Maple Avenue'),
        findsOneWidget,
      );
      expect(find.text('1 match(es)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
