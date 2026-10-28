import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token/src/components/auto_button.dart';
import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// On-screen keyboard layout presets.
enum AutoKeyboardLayout {
  /// QWERTY alphanumeric rows + space/backspace/confirm controls.
  qwerty,

  /// Digits and punctuation for numeric entry (PIN, temperature, …).
  numeric,
}

/// Dockable on-screen keyboard for touch panels without a physical keyboard.
///
/// Every key is an [AutoButton] (`secondary` variant); the dock uses
/// `color/surface`, a top divider hairline, and `spacing/8` gutters — no
/// hardcoded values. Typed characters are reported through [onKey].
class AutoKeyboard extends StatelessWidget {
  const AutoKeyboard({
    super.key,
    required this.onKey,
    this.onBackspace,
    this.onConfirm,
    this.layout = AutoKeyboardLayout.qwerty,
    this.confirmLabel = 'Done',
    this.semanticLabel = 'On-screen keyboard',
  });

  /// Reports one entered character (letters, digits, space, punctuation).
  final ValueChanged<String> onKey;

  /// Backspace pressed; defaults to no-op when null.
  final VoidCallback? onBackspace;

  /// Confirm/done pressed; the confirm key is hidden when null.
  final VoidCallback? onConfirm;

  final AutoKeyboardLayout layout;
  final String confirmLabel;
  final String semanticLabel;

  static const List<String> _qwertyRows = [
    'qwertyuiop',
    'asdfghjkl',
    'zxcvbnm',
  ];

  static const List<List<String>> _numericRows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', '-'],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final rows = layout == AutoKeyboardLayout.qwerty
        ? _qwertyRows.map((r) => r.split('')).toList()
        : _numericRows;

    return Semantics(
      label: semanticLabel,
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(
            top: BorderSide(
              color: TokenFallbacks.divider(context),
              width: TokenFallbacks.strokeHairline(context),
            ),
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.spacing8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final row in rows) ...[
              _buildRow(context, [
                for (final char in row)
                  Expanded(
                    child: AutoButton(
                      variant: AutoButtonVariant.secondary,
                      semanticLabel: char,
                      onPressed: () => onKey(char),
                      child: Text(char),
                    ),
                  ),
              ]),
              const SizedBox(height: AppSpacing.spacing8),
            ],
            _buildRow(context, [
              Expanded(
                flex: 2,
                child: AutoButton(
                  variant: AutoButtonVariant.ghost,
                  semanticLabel: 'Space',
                  onPressed: () => onKey(' '),
                  child: const Text('Space'),
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                flex: 2,
                child: AutoButton(
                  variant: AutoButtonVariant.ghost,
                  semanticLabel: 'Backspace',
                  onPressed: onBackspace,
                  child: const Icon(
                    Icons.backspace_outlined,
                    size: AppSizes.iconMd,
                  ),
                ),
              ),
              if (onConfirm != null) ...[
                const SizedBox(width: AppSpacing.spacing8),
                Expanded(
                  flex: 3,
                  child: AutoButton(
                    variant: AutoButtonVariant.primary,
                    semanticLabel: confirmLabel,
                    onPressed: onConfirm,
                    child: Text(confirmLabel),
                  ),
                ),
              ],
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, List<Widget> children) {
    return Semantics(
      container: true,
      child: ConstrainedBox(
        // Rows never exceed the driver-safe touch target height.
        constraints: BoxConstraints(
          maxHeight: TokenFallbacks.touchTargetMin(context),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}
