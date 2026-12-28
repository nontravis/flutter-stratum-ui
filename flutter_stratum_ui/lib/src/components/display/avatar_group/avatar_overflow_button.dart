import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_overflow_button/stratum_avatar_overflow_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_body.dart'
    show AvatarStateScope;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The most hidden members the count shows in full; a larger count reads
/// `99+`.
const _maxShownCount = 99;

/// The least side of a pressable button, the minimum target.
const _minimumTarget = 24.0;

/// The people an avatar group counts: [total], else [memberCount], and never
/// fewer than [memberCount], so a release build that skips the group's
/// assertion shows no negative hidden count.
int avatarGroupHeadcount({required int? total, required int memberCount}) =>
    math.max(total ?? memberCount, memberCount);

/// Shows how many members of an avatar group are hidden, as a button that
/// opens the full list.
///
/// Internal part of the avatar group; never placed alone and not exported for
/// apps. The text shows `+N`, `99+` above 99, and dots at the tiny size, where
/// a count does not fit. [state] draws a hovered or pressed fill that a
/// pointer does not hold, so a group can darken its avatars and this button
/// together. The tap area is the button's own box, so an [onPressed] needs a
/// side of at least 24 px; a group never makes this button pressable under
/// it, where the whole row is one target instead.
///
/// ## Accessibility
///
/// - Reads [label], such as "Show 9 more people", else the built-in
///   "Show 9 more people" in the locale's language; a button when
///   [onPressed] is set, plain text otherwise
/// - While disabled it dims once, as a disabled avatar does, and takes no
///   press or focus
/// - The secondary text on the surface fill is under 4.5:1 in the default
///   theme; that gap is the theme's, and [textColor] replaces it
// An internal part, sized by its owner's metrics.
// ignore: stratum_lint/stratum_custom_size_forwarding
class StratumAvatarOverflowButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.hiddenCount,
    this.label,
    this.textColor,
    super.size,
    super.state,
    super.disabled,
    this.onPressed,
    this.metrics,
  }) : assert(hiddenCount > 0, 'hiddenCount must be above zero.'),
       assert(
         label != '',
         'label must not be empty; pass null for the built-in name.',
       );

  /// The number of hidden members, not the group total.
  final int hiddenCount;

  /// The words read in place of the built-in name, such as "Show 9 more
  /// people"; null reads the built-in name.
  final String? label;

  /// Opens the full list; null takes no tap, hover, press, or focus.
  final VoidCallback? onPressed;

  /// The side and text style this button draws in place of its step's; null
  /// draws the step.
  final StratumAvatarOverflowButtonMetrics? metrics;

  /// The count's color in place of the theme's secondary text color; null
  /// draws the theme's.
  final Color? textColor;

  @override
  State<StratumAvatarOverflowButton> createState() =>
      _StratumAvatarOverflowButtonState();
}

class _StratumAvatarOverflowButtonState
    extends State<StratumAvatarOverflowButton> {
  @override
  Widget build(BuildContext context) {
    final widget = this.widget;
    final theme = StratumTheme.of(context);
    final size = widget.resolveDefaultSize(context);
    final step = widget.metrics ?? StratumAvatarOverflowButtonMetrics.of(size);
    final colors = theme.color;
    final onPressed = widget.onPressed;
    assert(
      onPressed == null || step.side >= _minimumTarget,
      'onPressed must be null when the side (${step.side}) is under the '
      '$_minimumTarget px minimum target: the whole group row is the target '
      'there.',
    );
    final held = AvatarStateScope.maybeOf(context) ?? widget.state;
    final box = WidgetStyle(
      width: step.side,
      height: step.side,
      backgroundColor: colors.background.defaults.surface,
      border: Border.all(
        color: colors.border.defaults.normal,
        width: theme.border.sm,
      ),
      borderRadius: BorderRadius.circular(theme.radius.full),
      clipBehavior: Clip.antiAlias,
      animationStyle: AnimationStyle.noAnimation,
    );
    final text = Text(
      _shownOf(size, widget.hiddenCount),
      style: step.textStyle
          .color(widget.textColor ?? colors.text.defaults.secondary)
          .textScaler(TextScaler.noScaling)
          .build(context),
      textScaler: TextScaler.noScaling,
      maxLines: 1,
      softWrap: false,
    );
    final label =
        widget.label ??
        builtInLabelsOf(context).avatarGroupOverflowLabel(widget.hiddenCount);
    Widget painted(InteractionState interaction) => ContainerLayout(
      style: box,
      child: ContainerLayout(
        style: WidgetStyle(
          alignment: Alignment.center,
          foregroundColor: _overlay(colors.state, interaction, held),
          animationStyle: context.reducesMotion
              ? AnimationStyle.noAnimation
              : theme.animation.fast,
        ),
        child: ExcludeSemantics(child: text),
      ),
    );
    if (onPressed == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: painted(const InteractionState()),
      );
    }
    return MediaRingScope(
      child: ContainerLayout(
        style: WidgetStyle(
          borderRadius: BorderRadius.circular(theme.radius.full),
        ),
        interaction: Interaction(
          onTap: onPressed,
          tapTargetSize: TapTargetSize.shrinkWrap,
          // The button paints the overlay its own look calls for.
          disabledPressAnimation: true,
        ),
        semantics: SemanticsProperties(label: label),
        builder: (context, interaction) => painted(interaction),
      ),
    );
  }

  /// The hover or press fill: the pointer's press or hover, else the `state`
  /// prop's; none while disabled or at rest.
  Color? _overlay(
    StratumColorStateTokens s,
    InteractionState interaction,
    FullWidgetState held,
  ) {
    if (interaction.disabled) return null;
    final shown = interaction.pressed
        ? FullWidgetState.pressed
        : interaction.hovered
        ? FullWidgetState.hovered
        : held;
    return switch (shown) {
      FullWidgetState.pressed => s.press,
      FullWidgetState.hovered => s.hover,
      _ => null,
    };
  }

  /// The text of [count] hidden members at [size].
  String _shownOf(WidgetSize size, int count) {
    if (size <= WidgetSize.tiny) return '···';
    return count > _maxShownCount ? '$_maxShownCount+' : '+$count';
  }
}
