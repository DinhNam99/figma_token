import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// Automotive app bar: title zone, status line, and action slots.
///
/// Surface color, divider hairline, spacing, and typography all come from
/// the generated token surface; the divider gap resolves via
/// [TokenFallbacks].
class AutoAppBar extends StatelessWidget {
  const AutoAppBar({
    super.key,
    this.title,
    this.status,
    this.actions = const <Widget>[],
    this.leading,
  });

  /// Screen title, rendered with the `typography/heading/h1` token.
  final String? title;

  /// Secondary status line (e.g. connection state) — muted foreground.
  final String? status;

  /// Trailing action widgets (buttons, menus).
  final List<Widget> actions;

  /// Leading widget (back button, logo).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: TokenFallbacks.divider(context),
            width: TokenFallbacks.strokeHairline(context),
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing24,
        vertical: AppSpacing.spacing16,
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.spacing16),
          ],
          if (title != null || status != null)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null)
                    Text(title!, style: AppTypography.headingH1),
                  if (status != null)
                    Text(
                      status!,
                      style: AppTypography.bodyRegular.copyWith(
                        color: TokenFallbacks.mutedForeground(context),
                      ),
                    ),
                ],
              ),
            )
          else
            const Spacer(),
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.spacing8),
            actions[i],
          ],
        ],
      ),
    );
  }
}
