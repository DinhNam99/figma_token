import 'package:flutter/material.dart';

import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// Token-styled vertical list with optional hairline dividers
/// (`color/divider`, `size/stroke/hairline`).
///
/// Rows are produced by [itemBuilder] — typically returning an
/// [AutoListTile]. When nested in another scroll view, pass
/// `shrinkWrap: true` + `NeverScrollableScrollPhysics`.
class AutoList extends StatelessWidget {
  const AutoList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.dividers = true,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Draw a hairline between rows (default true).
  final bool dividers;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    final separator = Container(
      height: TokenFallbacks.strokeHairline(context),
      color: TokenFallbacks.divider(context),
    );

    return ListView.separated(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      separatorBuilder: dividers
          ? (_, __) => separator
          : (_, __) => const SizedBox.shrink(),
      padding: padding,
      shrinkWrap: shrinkWrap,
      // A shrink-wrapped list is always nested: never claim the enclosing
      // PrimaryScrollController (an outer AutoScrollBar owns it).
      primary: shrinkWrap ? false : null,
      physics: physics,
    );
  }
}
