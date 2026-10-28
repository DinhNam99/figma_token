import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// Token-styled scrollbar for any scrollable descendant (list, grid, column).
///
/// Owns a [ScrollController] and provides it to primary descendant
/// scrollables via [PrimaryScrollController], so `thumbVisibility` works
/// without the host wiring a controller. Thumb color/thickness/radius come
/// from [TokenFallbacks] and `radius/full`; Light/Dark follows the theme.
///
/// Requires a scrollable descendant — wrapping a non-scrollable child is a
/// contract violation and fails loudly in debug.
class AutoScrollBar extends StatefulWidget {
  const AutoScrollBar({
    super.key,
    required this.child,
    this.thumbVisibility = true,
    this.interactive = true,
  });

  final Widget child;

  /// Keep the thumb visible (default) — glanceable affordance for drivers.
  final bool thumbVisibility;

  /// Allow drag-to-scroll on the thumb.
  final bool interactive;

  @override
  State<AutoScrollBar> createState() => _AutoScrollBarState();
}

class _AutoScrollBarState extends State<AutoScrollBar> {
  late final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final thumb = TokenFallbacks.scrollbarThumb(context);

    return ScrollbarTheme(
      data: ScrollbarThemeData(
        thickness: WidgetStateProperty.all(
          TokenFallbacks.scrollbarThickness(context),
        ),
        thumbColor: WidgetStateProperty.all(thumb),
        radius: const Radius.circular(AppRadius.full),
        interactive: widget.interactive,
      ),
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: widget.thumbVisibility,
        child: PrimaryScrollController(
          controller: _controller,
          child: widget.child,
        ),
      ),
    );
  }
}
