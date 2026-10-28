import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// Automotive list row: leading slot, title/subtitle, trailing slot, and a
/// token-driven selected state ([TokenFallbacks.selectedSurface]).
///
/// Row content is laid out with `spacing/16` padding, typography from
/// `AppTypography`; the minimum height honors the touch-target fallback.
class AutoListTile extends StatelessWidget {
  const AutoListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;

  /// Overrides the accessibility label (defaults to [title]).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final row = Container(
      constraints: BoxConstraints(
        minHeight: TokenFallbacks.touchTargetMin(context),
      ),
      color: selected ? TokenFallbacks.selectedSurface(context) : null,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing16,
        vertical: AppSpacing.spacing16,
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.spacing16),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyRegular.copyWith(
                    color: colors.onBackground,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTypography.bodyRegular.copyWith(
                      color: TokenFallbacks.mutedForeground(context),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.spacing16),
            trailing!,
          ],
        ],
      ),
    );

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: semanticLabel ?? title,
      onTap: onTap,
      excludeSemantics: true,
      child: onTap == null
          ? row
          : Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap, child: row),
            ),
    );
  }
}
