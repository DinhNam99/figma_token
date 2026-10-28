import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';

/// Elevated content block built from `color/surface`, `radius/lg`, and the
/// `shadow/1` token.
class AutoCard extends StatelessWidget {
  const AutoCard({super.key, required this.child, this.padding, this.onTap});

  final Widget child;

  /// Defaults to the `spacing/16` token.
  final EdgeInsetsGeometry? padding;

  /// When set, the whole card becomes tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final content = Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(AppSpacing.spacing16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [AppShadows.shadow1],
      ),
      child: DefaultTextStyle.merge(
        style: AppTypography.bodyRegular.copyWith(color: colors.onBackground),
        child: child,
      ),
    );

    if (onTap == null) return content;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: content,
      ),
    );
  }
}
