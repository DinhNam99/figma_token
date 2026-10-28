import 'package:flutter_test/flutter_test.dart';

import 'package:figma_token_demo/panel.dart';

/// Pins the test view to a target automotive panel (physical size + DPR)
/// and restores the default surface afterwards.
void applyPanel(WidgetTester tester, PanelResolution panel) {
  tester.view.physicalSize = panel.physicalSize;
  tester.view.devicePixelRatio = panel.devicePixelRatio;
  addTearDown(tester.view.reset);
}
