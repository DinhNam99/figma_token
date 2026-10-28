import 'package:flutter/widgets.dart';

/// A target automotive panel: physical pixel resolution + device pixel ratio.
///
/// Spec decision: all three panels run at DPR 2.0, yielding logical canvases
/// of 960×360, 1120×410, and 960×540 — sane Flutter logical sizes while
/// preserving each panel's exact aspect ratio and pixel dimensions.
///
/// Screens must adapt through `MediaQuery`/`LayoutBuilder` (no branching on a
/// specific pixel size); this class only defines the render targets shared by
/// the demo app and the widget-test harness.
class PanelResolution {
  const PanelResolution(this.name, this.physicalSize, this.devicePixelRatio);

  /// Human-readable target id, e.g. `12.3_1920x720`.
  final String name;

  /// Exact physical pixel resolution of the panel.
  final Size physicalSize;

  /// Device pixel ratio used to derive logical size.
  final double devicePixelRatio;

  /// Logical canvas the Flutter layout engine sees.
  Size get logicalSize => Size(
    physicalSize.width / devicePixelRatio,
    physicalSize.height / devicePixelRatio,
  );

  /// 12.3″ panel — 1920×720.
  static const PanelResolution panel12_3 = PanelResolution(
    '12.3_1920x720',
    Size(1920, 720),
    2.0,
  );

  /// 14.3″ panel — 2240×820.
  static const PanelResolution panel14_3 = PanelResolution(
    '14.3_2240x820',
    Size(2240, 820),
    2.0,
  );

  /// 14.6″ panel — 1920×1080.
  static const PanelResolution panel14_6 = PanelResolution(
    '14.6_1920x1080',
    Size(1920, 1080),
    2.0,
  );

  /// Every supported panel, in spec order.
  static const List<PanelResolution> all = [panel12_3, panel14_3, panel14_6];
}
