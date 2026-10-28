import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token/src/components/auto_button.dart';
import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// One entry of an [AutoMenu].
class AutoMenuItem<T> {
  const AutoMenuItem({
    required this.value,
    required this.label,
    this.leading,
    this.enabled = true,
  });

  final T value;
  final String label;
  final Widget? leading;
  final bool enabled;
}

/// Token-styled dropdown/overlay menu.
///
/// The trigger defaults to a secondary [AutoButton]; the opened surface uses
/// `color/surface`, `radius/lg`, the `shadow/1` elevation (mapped to
/// Material elevation), and the divider fallback for its outline.
class AutoMenu<T> extends StatelessWidget {
  const AutoMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.child,
    this.label = 'Menu',
    this.semanticLabel,
  });

  final List<AutoMenuItem<T>> items;
  final ValueChanged<T> onSelected;

  /// Custom trigger; defaults to a secondary [AutoButton] showing [label].
  final Widget? child;
  final String label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return MenuAnchor(
      menuChildren: [
        for (final item in items)
          MenuItemButton(
            onPressed: item.enabled ? () => onSelected(item.value) : null,
            leadingIcon: item.leading,
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.all(
                item.enabled
                    ? colors.onBackground
                    : TokenFallbacks.disabledForeground(context),
              ),
              textStyle: WidgetStateProperty.all(AppTypography.bodyRegular),
              minimumSize: WidgetStateProperty.all(
                Size.fromHeight(TokenFallbacks.touchTargetMin(context)),
              ),
            ),
            child: Text(item.label),
          ),
      ],
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(colors.surface),
        elevation: WidgetStateProperty.all(AppShadows.shadow1.blurRadius / 2),
        side: WidgetStateProperty.all(
          BorderSide(
            color: TokenFallbacks.divider(context),
            width: TokenFallbacks.strokeHairline(context),
          ),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.all(AppSpacing.spacing8),
        ),
      ),
      builder: (context, controller, child) =>
          child ??
          AutoButton(
            variant: AutoButtonVariant.secondary,
            semanticLabel: semanticLabel ?? label,
            onPressed: controller.open,
            child: Text(label),
          ),
      child: child,
    );
  }
}
