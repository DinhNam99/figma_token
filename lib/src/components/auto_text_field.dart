import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// Token-styled text input for head-unit forms.
///
/// * Fill/border/focus come from `color/surface`, `color/primary`,
///   `radius/md` and [TokenFallbacks] stroke/divider gaps.
/// * Typography from `AppTypography.bodyRegular`.
/// * `useOnScreenKeyboard: true` makes the field read-only (suppressing the
///   system IME) and fires [onKeyboardRequested] on tap — the host screen
///   then shows a docked [AutoKeyboard] wired to [controller].
class AutoTextField extends StatelessWidget {
  const AutoTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.errorText,
    this.onChanged,
    this.onKeyboardRequested,
    this.useOnScreenKeyboard = false,
    this.semanticLabel,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  /// Fired when a `useOnScreenKeyboard` field is tapped.
  final VoidCallback? onKeyboardRequested;

  /// Suppress the system keyboard and expect a docked [AutoKeyboard].
  final bool useOnScreenKeyboard;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final radius = BorderRadius.circular(AppRadius.md);
    final borderSide = BorderSide(
      color: colors.onBackground,
      width: TokenFallbacks.strokeControl(context),
    );

    return Semantics(
      textField: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        readOnly: useOnScreenKeyboard,
        showCursor: !useOnScreenKeyboard,
        onChanged: onChanged,
        onTap: useOnScreenKeyboard ? onKeyboardRequested : null,
        style: AppTypography.bodyRegular.copyWith(color: colors.onBackground),
        cursorColor: colors.primary,
        decoration: InputDecoration(
          filled: true,
          fillColor: colors.surface,
          labelText: label,
          labelStyle: AppTypography.bodyRegular.copyWith(
            color: TokenFallbacks.mutedForeground(context),
          ),
          hintText: hint,
          hintStyle: AppTypography.bodyRegular.copyWith(
            color: TokenFallbacks.mutedForeground(context),
          ),
          errorText: errorText,
          errorStyle: AppTypography.bodyRegular.copyWith(
            color: colors.error,
            fontSize: AppSpacing.spacing8 + AppSpacing.spacing4,
          ),
          contentPadding: const EdgeInsets.all(AppSpacing.spacing16),
          border: OutlineInputBorder(borderRadius: radius),
          enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: borderSide,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(
              color: colors.primary,
              width: TokenFallbacks.strokeFocus(context),
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(
              color: colors.error,
              width: TokenFallbacks.strokeControl(context),
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(
              color: colors.error,
              width: TokenFallbacks.strokeFocus(context),
            ),
          ),
        ),
      ),
    );
  }
}
