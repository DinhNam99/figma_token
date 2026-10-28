import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// Checkbox driven entirely by tokens: box size `size/icon/md`, radius
/// `radius/sm`, fill `color/primary`, tick `color/on-primary`; gaps
/// (stroke widths, disabled color) resolve through [TokenFallbacks].
///
/// Supports [tristate] (null = indeterminate) and key activation when an
/// external [focusNode] is attached.
class AutoCheckbox extends StatefulWidget {
  const AutoCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.semanticLabel,
    this.focusNode,
  });

  /// null = unchecked, true = checked, null-with-tristate = indeterminate.
  final bool? value;

  /// Called with the next state; `null` disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Allow the null (indeterminate) state and its toggle cycle.
  final bool tristate;

  final String? semanticLabel;

  final FocusNode? focusNode;

  @override
  State<AutoCheckbox> createState() => _AutoCheckboxState();
}

class _AutoCheckboxState extends State<AutoCheckbox> {
  bool _focused = false;

  bool? _next(bool? current) {
    if (!widget.tristate) return !(current ?? false);
    return switch (current) {
      null => true,
      true => false,
      false => null,
    };
  }

  void _activate() => widget.onChanged?.call(_next(widget.value));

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
    final enabled = widget.onChanged != null;
    const boxSize = AppSizes.iconMd;
    final radius = BorderRadius.circular(AppRadius.sm);

    final background = !enabled
        ? colors.primary.withValues(alpha: 0.38)
        : widget.value == true
        ? colors.primary
        : Colors.transparent;

    final checkColor = !enabled
        ? TokenFallbacks.disabledForeground(context)
        : colors.onPrimary;

    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (focused) => setState(() => _focused = focused),
      onKeyEvent: _handleKey,
      child: Semantics(
        toggled: widget.tristate ? null : widget.value,
        mixed: widget.tristate ? widget.value == null : null,
        button: true,
        enabled: enabled,
        label: widget.semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _activate : null,
          child: MouseRegion(
            cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: boxSize,
              height: boxSize,
              decoration: BoxDecoration(
                color: background,
                borderRadius: radius,
                border: widget.value == true
                    ? null
                    : Border.all(
                        color: enabled
                            ? colors.onBackground
                            : TokenFallbacks.disabledForeground(context),
                        width: TokenFallbacks.strokeControl(context),
                      ),
                boxShadow: _focused && enabled
                    ? [
                        BoxShadow(
                          color: colors.accent.withValues(alpha: 0.60),
                          spreadRadius: TokenFallbacks.strokeFocus(context),
                        ),
                      ]
                    : null,
              ),
              child: widget.value == null
                  ? Icon(Icons.remove, size: AppSizes.iconSm, color: checkColor)
                  : widget.value!
                  ? Icon(Icons.check, size: AppSizes.iconSm, color: checkColor)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
