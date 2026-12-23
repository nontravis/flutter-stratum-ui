import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_style_of.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';

/// Shows one value the user picked, often a person, ready to be removed.
///
/// Also called: Chip, Token. Sits inside a multi-select field or a filter
/// bar.
///
/// Hugs its content at the theme's default size. [variant] picks one of the
/// three Figma looks. A [label] that does not fit ends in an ellipsis on one
/// line at the unscaled text size and wraps onto more lines once the platform
/// enlarges text; a [maxLines] limit and its ellipsis hold at every text
/// scale. With [onRemove] the tag shows a close button, its one Tab stop, and
/// the app removes the item. The close glyph rests at 0.6 opacity, under the
/// 3:1 contrast of a non-text mark; set [customStyle]'s `iconColor` to a
/// color that passes at that resting opacity.
///
/// ## Use when
///
/// - Showing people or items selected in a multi-select field
/// - Representing an applied filter the user can remove
///
/// ## Don't use when
///
/// - The label is a status or category on a record; use the badge instead
/// - The label is a number; use the counter instead
///
/// ## Accessibility
///
/// - Reads the [label] in full; the [lead] is decorative and hidden from the
///   screen reader
/// - The close button reads "Remove {label}", or [removeLabel] when set;
///   activating it announces "Removed {label}" and then calls [onRemove]
/// - Moving focus on after a removal is the app's or the field's job
class StratumTag extends StratumStatelessWidget {
  const new({
    super.key,
    required this.label,
    this.lead,
    this.leadStyle = StratumIconStyle.ghost,
    this.maxLines,
    this.removeLabel,
    @internal this.closeTrimmedTargetWidth,
    this.variant = StratumTagVariant.shaded,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onRemove,
    this.customStyle,
    this.metrics,
    this.closeButtonMetrics,
  }) : assert(label != '', 'A StratumTag needs a label.'),
       assert(removeLabel != '', 'A StratumTag removeLabel must not be empty.');

  /// The picked value as the user knows it, such as "Jane Cooper".
  final String label;

  /// The look: an outlined, shaded, or text only box.
  final StratumTagVariant variant;

  /// Shown at the start, before the [label], as a decorative icon at the step
  /// the tag's size picks; hidden from the screen reader.
  final StratumIconContent? lead;

  /// How the [lead] draws its box: no fill, a brand tint, or a solid fill.
  final StratumIconStyle leadStyle;

  /// The label's line limit, with an ellipsis; null follows the text scale.
  final int? maxLines;

  /// Called by the close button, which shows only when this is set.
  final VoidCallback? onRemove;

  /// The close button's name; null reads the built-in "Remove {label}".
  final String? removeLabel;

  /// The lengths this tag draws in place of its step's, such as label
  /// padding or lead step; null draws the step. A custom width or height sets
  /// the box and `metrics` the rest, and [customStyle] wins over both.
  final StratumTagMetrics? metrics;

  /// The close button's glyph in place of its step's; null draws the step.
  /// Its `box` has no effect on a tag, which draws the `closeBox` of
  /// [metrics]. The tap area is at least 24 px square, or the drawn box when
  /// larger, and a field that lays tags out may grow it.
  final StratumBadgeCloseButtonMetrics? closeButtonMetrics;

  /// The width of the close button's tap area, in place of a 24 px square; it
  /// then runs as tall as the tag when a box above trims it. The drawn button
  /// stays.
  @internal
  final double? closeTrimmedTargetWidth;

  /// The tag's own style over the theme's, field by field.
  final StratumChipStyle? customStyle;

  /// The steps Figma draws for the tag, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  @override
  Widget wrapOutside(Widget child) => CloseHitRedirect(child: child);

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumTagMetrics.of(step).height,
      steps: _steps,
      bounds: customStyle?.box,
    );
    final size = fit.step;
    final step = metrics ?? StratumTagMetrics.of(size);
    final custom = chipStyleOf(context, this, StratumTag, customStyle);
    final colors = theme.color;
    final foreground = colors.text.defaults.primary;
    final border = _borderOf(colors);
    return ChipRow(
      size: size,
      label: label,
      labelStyle: _labelStyleOf(size).medium,
      labelColor: foreground,
      leading: _leadingSlot(step, iconColor: custom?.iconColor),
      maxLines: maxLines,
      onRemove: onRemove == null ? null : () => _remove(context),
      removeLabel: removeLabel,
      closeButtonMetrics: closeButtonMetrics,
      closeTrimmedTargetWidth: closeTrimmedTargetWidth,
      labelPaddingStart: _labelStartOf(step),
      labelPaddingEnd: _labelEndOf(step),
      closeBox: step.closeBox,
      closeGlyphInset: SpaceDirectional.insetOnly(
        start: step.closePaddingStart,
        end: step.closePaddingEnd,
      ),
      slotsWidth: _slotsWidthOf(step),
      customWidth: fit.width,
      customHeight: fit.height,
      box: WidgetStyle(
        height: step.height,
        padding: _paddingOf(theme, size),
        backgroundColor: _fillOf(colors),
        border: border == null
            ? null
            : Border.all(color: border, width: theme.border.sm),
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      customStyle: custom,
    );
  }

  /// Tells the screen reader the item is gone, then lets the app remove it:
  /// the app may take the tag out in the same frame, so the message goes
  /// first.
  void _remove(BuildContext context) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        builtInLabelsOf(context).removedItemLabel(label),
        Directionality.of(context),
      ),
    );
    onRemove?.call();
  }

  /// The padding of [size], from the theme's space tokens: `space.4xs` at the
  /// end of the small step, at both sides of the medium step, and around the
  /// large step but its end, which takes `space.2xs`.
  EdgeInsetsGeometry _paddingOf(StratumTheme theme, WidgetSize size) =>
      switch (size) {
        WidgetSize.extraTiny ||
        WidgetSize.tiny ||
        WidgetSize.small => SpaceDirectional.insetOnly(end: theme.space.xs4),
        WidgetSize.medium => SpaceDirectional.insetOnly(
          start: theme.space.xs4,
          end: theme.space.xs4,
        ),
        WidgetSize.large ||
        WidgetSize.huge ||
        WidgetSize.extraHuge => SpaceDirectional.insetOnly(
          start: theme.space.xs4,
          end: theme.space.xs2,
          top: theme.space.xs4,
          bottom: theme.space.xs4,
        ),
      };

  /// The text style Figma binds: the 12 px body at the small step, 14 px at
  /// the others.
  StratumTextStyle _labelStyleOf(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => StratumTextStyle.body.s12,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => StratumTextStyle.body.s14,
  };

  /// The space before the label: its frame's inset, plus the lead gap when a
  /// lead shows.
  double _labelStartOf(StratumTagMetrics step) {
    final start = step.labelPaddingStart;
    if (lead == null) return start;
    return math.max(0, start + step.leadGap);
  }

  /// The space after the label: its frame's inset, plus the close gap when a
  /// close button shows.
  double _labelEndOf(StratumTagMetrics step) {
    final end = step.labelPaddingEnd;
    if (onRemove == null) return end;
    return math.max(0, end + step.closeGap);
  }

  /// The width of the lead, as the leading slot takes it.
  double _slotsWidthOf(StratumTagMetrics step) {
    if (lead == null) return 0;
    return StratumIconMetrics.of(step.leadStep).side;
  }

  /// The lead as a decorative icon at its step; [iconColor] tints it only when
  /// it is a ghost glyph, the one lead that takes the chip style's icon color.
  Widget? _leadingSlot(StratumTagMetrics step, {required Color? iconColor}) {
    final content = lead;
    if (content == null) return null;
    final tinted =
        iconColor != null &&
        leadStyle == StratumIconStyle.ghost &&
        content is StratumIconGlyph;
    return StratumIcon.decorative(
      content: content,
      style: leadStyle,
      size: step.leadStep,
      customStyle: tinted
          ? StratumIconCustomStyle(foreground: iconColor)
          : null,
    );
  }

  Color? _fillOf(StratumColorTokens c) => switch (variant) {
    StratumTagVariant.outline => c.background.control.input,
    StratumTagVariant.shaded => c.button.shaded.normal,
    StratumTagVariant.ghost => null,
  };

  Color? _borderOf(StratumColorTokens c) => switch (variant) {
    StratumTagVariant.outline => c.border.defaults.normal,
    StratumTagVariant.shaded => c.border.control.shaded,
    StratumTagVariant.ghost => null,
  };
}
