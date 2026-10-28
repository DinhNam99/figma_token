import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:figma_token/auto_ui.dart';

import 'support/harness.dart';

void main() {
  setUp(TokenFallbacks.resetReportedGaps);

  group('AutoButton', () {
    testWidgets('fires onPressed on tap', (tester) async {
      var fired = false;
      await pumpTokenSurface(
        tester,
        AutoButton(onPressed: () => fired = true, child: const Text('Go')),
      );

      await tester.tap(find.text('Go'));
      await tester.pump();

      expect(fired, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('disabled button never fires', (tester) async {
      var fired = false;
      await pumpTokenSurface(
        tester,
        const AutoButton(
          onPressed: null,
          semanticLabel: 'Disabled action',
          child: Text('Go'),
        ),
      );

      await tester.tap(find.text('Go'));
      await tester.pump();

      expect(fired, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Enter key activates a focused button', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      var fired = false;

      await pumpTokenSurface(
        tester,
        AutoButton(
          onPressed: () => fired = true,
          focusNode: node,
          child: const Text('Go'),
        ),
      );

      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(fired, isTrue);
    });

    testWidgets('primary background follows the active theme', (tester) async {
      const customPrimary = Color(0xFF123456);
      final customColors = AppColors.light.copyWith(primary: customPrimary);
      final customTheme = AppThemeData.light().copyWith(
        extensions: <ThemeExtension<dynamic>>[customColors],
      );

      await pumpTokenSurface(
        tester,
        AutoButton(onPressed: () {}, child: const Text('Go')),
        themeOverride: customTheme,
      );

      expect(decoratedColorOf(tester, customPrimary), isNotNull);
    });

    testWidgets('dark mode renders dark-mode token colors', (tester) async {
      await pumpTokenSurface(
        tester,
        AutoButton(onPressed: () {}, child: const Text('Go')),
        themeMode: ThemeMode.dark,
      );

      expect(decoratedColorOf(tester, AppColors.dark.primary), isNotNull);
    });
  });

  group('AutoCheckbox', () {
    testWidgets('tap reports the next state', (tester) async {
      bool? got;
      await pumpTokenSurface(
        tester,
        AutoCheckbox(value: false, onChanged: (v) => got = v),
      );

      await tester.tap(find.byType(AutoCheckbox));
      await tester.pump();

      expect(got, isTrue);
    });

    testWidgets('tristate cycles null → true → false → null', (tester) async {
      Future<bool?> tapOnce(bool? initial) async {
        bool? got;
        await pumpTokenSurface(
          tester,
          AutoCheckbox(
            value: initial,
            tristate: true,
            onChanged: (v) => got = v,
          ),
        );
        await tester.tap(find.byType(AutoCheckbox));
        await tester.pump();
        return got;
      }

      expect(await tapOnce(null), isTrue);
      expect(await tapOnce(true), isFalse);
      expect(await tapOnce(false), isNull);
    });
  });

  group('AutoKeyboard', () {
    testWidgets('keys report characters, backspace, and confirm', (
      tester,
    ) async {
      var chars = '';
      var backspaces = 0;
      var confirmed = 0;

      await pumpTokenSurface(
        tester,
        AutoKeyboard(
          onKey: (c) => chars += c,
          onBackspace: () => backspaces++,
          onConfirm: () => confirmed++,
        ),
      );

      await tester.tap(find.text('q'));
      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.tap(find.text('Done'));
      await tester.pump();

      expect(chars, 'q');
      expect(backspaces, 1);
      expect(confirmed, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('AutoList / AutoListTile', () {
    testWidgets('row tap reports its index', (tester) async {
      int? tapped;
      await pumpTokenSurface(
        tester,
        SizedBox(
          height: 300,
          child: AutoList(
            itemCount: 3,
            itemBuilder: (context, index) =>
                AutoListTile(title: 'Item $index', onTap: () => tapped = index),
          ),
        ),
      );

      await tester.tap(find.text('Item 1'));
      await tester.pump();

      expect(tapped, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('missing divider token is reported loudly on first use', (
      tester,
    ) async {
      await pumpTokenSurface(
        tester,
        SizedBox(
          height: 300,
          child: AutoList(
            itemCount: 2,
            itemBuilder: (context, index) =>
                AutoListTile(title: 'Item $index', selected: index == 0),
          ),
        ),
      );

      expect(TokenFallbacks.reportedGaps, contains('color/divider'));
      expect(TokenFallbacks.reportedGaps, contains('color/selected-surface'));
    });
  });

  group('AutoTextField', () {
    testWidgets('reports entered text', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? changed;

      await pumpTokenSurface(
        tester,
        AutoTextField(controller: controller, onChanged: (v) => changed = v),
      );

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();

      expect(changed, 'abc');
    });

    testWidgets(
      'useOnScreenKeyboard requests the docked keyboard instead of the IME',
      (tester) async {
        var requested = false;

        await pumpTokenSurface(
          tester,
          AutoTextField(
            useOnScreenKeyboard: true,
            onKeyboardRequested: () => requested = true,
          ),
        );

        await tester.tap(find.byType(TextField));
        await tester.pump();

        expect(requested, isTrue);
      },
    );
  });

  group('AutoCard', () {
    testWidgets('renders content and fires onTap', (tester) async {
      var fired = false;
      await pumpTokenSurface(
        tester,
        SizedBox(
          width: 300,
          child: AutoCard(
            onTap: () => fired = true,
            child: const Text('Card body'),
          ),
        ),
      );

      expect(find.text('Card body'), findsOneWidget);
      await tester.tap(find.text('Card body'));
      await tester.pump();
      expect(fired, isTrue);
    });
  });

  group('AutoMenu', () {
    testWidgets('opens, reports the selected value, and closes', (
      tester,
    ) async {
      String? selected;
      await pumpTokenSurface(
        tester,
        AutoMenu<String>(
          label: 'Drive mode',
          items: const [
            AutoMenuItem(value: 'comfort', label: 'Comfort'),
            AutoMenuItem(value: 'sport', label: 'Sport'),
          ],
          onSelected: (v) => selected = v,
        ),
      );

      await tester.tap(find.text('Drive mode'));
      await tester.pumpAndSettle();
      expect(find.text('Sport'), findsOneWidget);

      await tester.tap(find.text('Sport'));
      await tester.pumpAndSettle();

      expect(selected, 'sport');
      expect(find.text('Sport'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('AutoScrollBar', () {
    testWidgets('scrolls a list without layout exceptions', (tester) async {
      await pumpTokenSurface(
        tester,
        SizedBox(
          height: 300,
          child: AutoScrollBar(
            child: AutoList(
              itemCount: 30,
              itemBuilder: (context, index) =>
                  AutoListTile(title: 'Row $index'),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.drag(find.text('Row 1'), const Offset(0, -200));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('AutoQuickControl', () {
    testWidgets('toggle reports the inverted state', (tester) async {
      bool? got;
      await pumpTokenSurface(
        tester,
        SizedBox(
          width: 400,
          child: AutoQuickControl.toggle(
            label: 'A/C',
            value: false,
            onToggle: (v) => got = v,
          ),
        ),
      );

      await tester.tap(find.byType(AutoQuickControl));
      await tester.pump();

      expect(got, isTrue);
    });

    testWidgets('disabled toggle never fires', (tester) async {
      bool? got;
      await pumpTokenSurface(
        tester,
        const SizedBox(
          width: 400,
          child: AutoQuickControl(label: 'A/C', value: true),
        ),
      );

      await tester.tap(find.byType(AutoQuickControl));
      await tester.pump();

      expect(got, isNull);
    });

    testWidgets('stepper reports increment and decrement', (tester) async {
      var increments = 0;
      var decrements = 0;
      await pumpTokenSurface(
        tester,
        SizedBox(
          width: 400,
          child: AutoQuickControl.stepper(
            label: 'Fan',
            valueLabel: 'Level 3',
            onIncrement: () => increments++,
            onDecrement: () => decrements++,
          ),
        ),
      );

      await tester.tap(
        find.descendant(
          of: find.byType(AutoQuickControl),
          matching: find.byIcon(Icons.add),
        ),
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AutoQuickControl),
          matching: find.byIcon(Icons.remove),
        ),
      );
      await tester.pump();

      expect(increments, 1);
      expect(decrements, 1);
    });
  });

  group('AutoAppBar', () {
    testWidgets('renders title, status, and fires action taps', (tester) async {
      var fired = false;
      await pumpTokenSurface(
        tester,
        AutoAppBar(
          title: 'Cluster',
          status: 'Ready',
          actions: [
            AutoButton(
              onPressed: () => fired = true,
              child: const Text('Save'),
            ),
          ],
        ),
      );

      expect(find.text('Cluster'), findsOneWidget);
      expect(find.text('Ready'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(fired, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('TokenFallbacks', () {
    testWidgets('gaps accumulate and reset loudly', (tester) async {
      expect(TokenFallbacks.reportedGaps, isEmpty);

      await pumpTokenSurface(
        tester,
        const SizedBox(height: 100, width: 200, child: Text('warmup')),
      );
      // warmup uses nothing; force a gap through a list with dividers.
      await pumpTokenSurface(
        tester,
        SizedBox(
          height: 200,
          child: AutoList(
            itemCount: 2,
            itemBuilder: (context, index) => AutoListTile(title: 'Row $index'),
          ),
        ),
      );

      expect(TokenFallbacks.reportedGaps, isNotEmpty);

      TokenFallbacks.resetReportedGaps();
      expect(TokenFallbacks.reportedGaps, isEmpty);
    });

    test('reported gaps are read-only', () {
      expect(
        () => TokenFallbacks.reportedGaps.add('x'),
        throwsUnsupportedError,
      );
    });
  });
}
