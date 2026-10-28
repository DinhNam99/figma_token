import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// Visual weight of an [AutoButton], expressed through token categories.
enum AutoButtonVariant {
  /// Filled with `color/primary` — the dominant action.
  primary,

  /// Outlined with `color/primary` — supporting actions.
  secondary,

  /// Text-only — tertiary actions and icon-only affordances.
  ghost,
}

/// Automotive button built entirely from generated design tokens.
///
/// Colors come from `context.appColors`, spacing/radius from `AppSpacing`/
/// `AppRadius`, typography from `AppTypography`; token gaps resolve through
/// [TokenFallbacks]. Interaction states (pressed, disabled, focused) are
/// derived from the same tokens, so Light/Dark switching works with no
/// component changes.
///
/// Activation works for pointer taps and, when [focusNode] is attached,
/// for Enter/Space key activation (D-pad / rotary fallback).
class AutoButton extends StatefulWidget {
  const AutoButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = AutoButtonVariant.primary,
    this.semanticLabel,
    this.focusNode,
    this.expanded = false,
  });

  /// Called on tap/activation; `null` renders the button disabled.
  final VoidCallback? onPressed;

  /// Button content (usually a [Text]).
  final Widget child;

  final AutoButtonVariant variant;

  /// Accessibility label; falls back to [child] semantics when null.
  final String? semanticLabel;

  /// Optional external focus node — attach one to enable key activation.
  final FocusNode? focusNode;

  /// Stretch to the incoming width.
  final bool expanded;

  bool get enabled => onPressed != null;

  @override
  State<AutoButton> createState() => _AutoButtonState();
}

class _AutoButtonState extends State<AutoButton> {
  bool _pressed = false;
  bool _focused = false;

  void _activate() => widget.onPressed?.call();

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      _activate();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = widget.enabled;

    late final Color background;
    late final Color foreground;
    Color? ring;

    switch (widget.variant) {
      case AutoButtonVariant.primary:
        background = enabled
            ? (_pressed
                  ? colors.primary.withValues(alpha: 0.80)
                  : colors.primary)
            : colors.primary.withValues(alpha: 0.38);
        foreground = enabled
            ? colors.onPrimary
            : TokenFallbacks.disabledForeground(context);
      case AutoButtonVariant.secondary:
        background = enabled
            ? (_pressed
                  ? colors.primary.withValues(alpha: 0.12)
                  : Colors.transparent)
            : Colors.transparent;
        foreground = enabled
            ? colors.primary
            : TokenFallbacks.disabledForeground(context);
      case AutoButtonVariant.ghost:
        background = _pressed && enabled
            ? colors.primary.withValues(alpha: 0.12)
            : Colors.transparent;
        foreground = enabled
            ? colors.primary
            : TokenFallbacks.disabledForeground(context);
    }

    if (enabled && _focused) {
      ring = colors.accent.withValues(alpha: 0.60);
    }

    final borderSide = widget.variant == AutoButtonVariant.secondary
        ? BorderSide(
            color: foreground,
            width: TokenFallbacks.strokeControl(context),
          )
        : BorderSide.none;

    final decoration = BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: widget.variant == AutoButtonVariant.secondary
          ? Border.fromBorderSide(borderSide)
          : null,
      boxShadow: ring == null
          ? null
          : [
              BoxShadow(
                color: ring,
                spreadRadius: TokenFallbacks.strokeFocus(context),
              ),
            ],
    );

    const padding = EdgeInsets.symmetric(
      horizontal: AppSpacing.spacing16,
      vertical: AppSpacing.spacing8,
    );

    Widget content = Container(
      constraints: BoxConstraints(
        minHeight: TokenFallbacks.touchTargetMin(context),
      ),
      padding: padding,
      decoration: decoration,
      alignment: Alignment.center,
      child: DefaultTextStyle.merge(
        style: AppTypography.bodyRegular.copyWith(color: foreground),
        textAlign: TextAlign.center,
        child: widget.child,
      ),
    );

    if (widget.expanded) {
      content = SizedBox(width: double.infinity, child: content);
    }

    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (focused) => setState(() => _focused = focused),
      onKeyEvent: _handleKey,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: widget.semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTap: enabled ? _activate : null,
          child: MouseRegion(
            cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
