import 'package:flutter/material.dart';

import 'package:figma_token/generated/app_tokens.dart';
import 'package:figma_token/src/components/auto_button.dart';
import 'package:figma_token/src/tokens/token_fallbacks.dart';

/// Frequent-action tile used across head-unit screens (HVAC, drive mode,
/// media). Two modes:
///
/// * [AutoQuickControlMode.toggle] — boolean state ([value]/[onToggle]).
/// * [AutoQuickControlMode.stepper] — value adjuster with − / + controls
///   ([valueLabel], [onIncrement], [onDecrement]).
///
/// All colors/spacing/radii come from the generated tokens; the track,
/// stroke, and touch-target gaps resolve through [TokenFallbacks].
class AutoQuickControl extends StatelessWidget {
  const AutoQuickControl({
    super.key,
    required this.label,
    this.mode = AutoQuickControlMode.toggle,
    this.value = false,
    this.onToggle,
    this.valueLabel,
    this.onIncrement,
    this.onDecrement,
    this.semanticLabel,
    this.enabled = true,
  });

  /// Toggle mode: horizontal pill indicator driven by [value].
  ///
  /// Prototype-derived decision: pill width = `size/icon/md * 2 + spacing/8`,
  /// pill height = `size/icon/md + spacing/8`, knob diameter = `size/icon/md`
  /// — sized only from tokens so the control scales with the design system.
  const AutoQuickControl.toggle({
    super.key,
    required this.label,
    required this.value,
    required ValueChanged<bool> this.onToggle,
    this.semanticLabel,
    this.enabled = true,
  }) : mode = AutoQuickControlMode.toggle,
       onIncrement = null,
       onDecrement = null,
       valueLabel = null;

  /// Stepper mode: − value + adjusters; [valueLabel] shows the current value.
  const AutoQuickControl.stepper({
    super.key,
    required this.label,
    this.valueLabel,
    required VoidCallback this.onIncrement,
    required VoidCallback this.onDecrement,
    this.semanticLabel,
    this.enabled = true,
  }) : mode = AutoQuickControlMode.stepper,
       value = false,
       onToggle = null;

  final String label;
  final AutoQuickControlMode mode;
  final bool value;

  /// Toggle mode: receives the new (inverted) state.
  final ValueChanged<bool>? onToggle;
  final String? valueLabel;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final String? semanticLabel;
  final bool enabled;

  bool get _interactive =>
      enabled &&
      (mode == AutoQuickControlMode.toggle
          ? onToggle != null
          : (onIncrement != null || onDecrement != null));

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final labelStyle = AppTypography.bodyRegular.copyWith(
      color: enabled
          ? colors.onBackground
          : TokenFallbacks.disabledForeground(context),
    );

    return Semantics(
      button: mode == AutoQuickControlMode.toggle,
      toggled: mode == AutoQuickControlMode.toggle && _interactive
          ? value
          : null,
      enabled: _interactive,
      label: semanticLabel ?? label,
      child: GestureDetector(
        // Whole tile is the hit target — driver-safe large control.
        behavior: HitTestBehavior.opaque,
        onTap: mode == AutoQuickControlMode.toggle && _interactive
            ? () => onToggle?.call(!value)
            : null,
        child: Container(
          constraints: BoxConstraints(
            minHeight: TokenFallbacks.touchTargetMin(context),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing16,
            vertical: AppSpacing.spacing8,
          ),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: TokenFallbacks.divider(context),
              width: TokenFallbacks.strokeHairline(context),
            ),
          ),
          child: mode == AutoQuickControlMode.toggle
              ? _buildToggle(context, colors, labelStyle)
              : _buildStepper(context, colors, labelStyle),
        ),
      ),
    );
  }

  Widget _buildToggle(
    BuildContext context,
    AppColors colors,
    TextStyle labelStyle,
  ) {
    const pillWidth = AppSizes.iconMd * 2 + AppSpacing.spacing8;
    const pillHeight = AppSizes.iconMd + AppSpacing.spacing8;

    return Row(
      children: [
        Expanded(child: Text(label, style: labelStyle)),
        const SizedBox(width: AppSpacing.spacing16),
        // Pill is a visual affordance; the whole tile handles the tap.
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: pillWidth,
          height: pillHeight,
          padding: const EdgeInsets.all(AppSpacing.spacing4),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: value ? colors.primary : TokenFallbacks.divider(context),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: AppSizes.iconMd,
            height: AppSizes.iconMd,
            decoration: BoxDecoration(
              color: value
                  ? colors.onPrimary
                  : (enabled
                        ? colors.onBackground
                        : TokenFallbacks.disabledForeground(context)),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepper(
    BuildContext context,
    AppColors colors,
    TextStyle labelStyle,
  ) {
    return Row(
      children: [
        Expanded(child: Text(label, style: labelStyle)),
        if (valueLabel != null)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.spacing8),
            child: Text(valueLabel!, style: labelStyle),
          ),
        AutoButton(
          variant: AutoButtonVariant.ghost,
          semanticLabel: '$label decrease',
          onPressed: enabled ? onDecrement : null,
          child: const Icon(Icons.remove, size: AppSizes.iconMd),
        ),
        const SizedBox(width: AppSpacing.spacing4),
        AutoButton(
          variant: AutoButtonVariant.ghost,
          semanticLabel: '$label increase',
          onPressed: enabled ? onIncrement : null,
          child: const Icon(Icons.add, size: AppSizes.iconMd),
        ),
      ],
    );
  }
}

/// Interaction mode of an [AutoQuickControl].
enum AutoQuickControlMode {
  /// Boolean on/off tile.
  toggle,

  /// − / + value adjuster.
  stepper,
}
