import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_style_of.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/close_hit_redirect.dart';
import 'package:flutter_stratum_ui/src/src.dart';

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
/// - Reads the [label] in full; the [icon] and the [avatar] are decorative and
///   hidden from the screen reader
/// - The close button reads "Remove {label}", or [removeLabel] when set;
///   activating it announces "Removed {label}" and then calls [onRemove]
/// - Moving focus on after a removal is the app's or the field's job
class StratumTag extends StratumStatelessWidget {
  const new({
    super.key,
    required this.label,
    this.variant = StratumTagVariant.shaded,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.icon,
    this.avatar,
    this.maxLines,
    this.onRemove,
    this.removeLabel,
    this.customStyle,
  }) : assert(label != '', 'A StratumTag needs a label.'),
       assert(removeLabel != '', 'A StratumTag removeLabel must not be empty.');

  /// The picked value as the user knows it, such as "Jane Cooper".
  final String label;

  /// The look: an outlined, shaded, or text only box.
  final StratumTagVariant variant;

  /// Shown at the start, before the [label], when there is no [avatar]; sized
  /// by the tag and hidden from the screen reader.
  final Widget? icon;

  /// Shown at the start, before the [label], in place of [icon]; sized by the
  /// tag and hidden from the screen reader.
  final Widget? avatar;

  /// The label's line limit, with an ellipsis; null follows the text scale.
  final int? maxLines;

  /// Called by the close button, which shows only when this is set.
  final VoidCallback? onRemove;

  /// The close button's name; null reads the built-in "Remove {label}".
  final String? removeLabel;

  /// The tag's own style over the theme's, field by field.
  final StratumChipStyle? customStyle;

  /// The steps the tag ladders draw, ascending.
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
    final ladder = theme.component.tag;
    final fit = resolveBoxSize(
      context,
      boxOf: ladder.height,
      steps: _steps,
      bounds: customStyle?.box,
    );
    final size = fit.step;
    final custom = chipStyleOf(context, this, StratumTag, customStyle);
    final colors = theme.color;
    final foreground = colors.text.defaults.primary;
    final border = _borderOf(colors);
    return ChipRow(
      size: size,
      label: label,
      labelStyle: StratumTextStyle.body.size(ladder.labelSize(size)).medium,
      labelColor: foreground,
      leading: _leadingSlot(
        ladder,
        size,
        color: custom?.iconColor ?? foreground,
      ),
      maxLines: maxLines,
      onRemove: onRemove == null ? null : () => _remove(context),
      removeLabel: removeLabel,
      labelPaddingStart: _labelStartOf(ladder, size),
      labelPaddingEnd: _labelEndOf(ladder, size),
      closeBox: ladder.closeBox(size),
      closeGlyphInset: SpaceDirectional.insetOnly(
        start: ladder.closePaddingStart(size),
        end: ladder.closePaddingEnd(size),
      ),
      slotsWidth: _slotsWidthOf(ladder, size),
      customWidth: fit.width,
      customHeight: fit.height,
      box: WidgetStyle(
        height: ladder.height(size),
        padding: SpaceDirectional.insetOnly(
          start: ladder.paddingStart(size),
          end: ladder.paddingEnd(size),
          top: ladder.paddingY(size),
          bottom: ladder.paddingY(size),
        ),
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

  /// The space before the label: its frame's inset, plus the gap to the avatar
  /// (the tag's own gap) or to the icon (the inner gap) when one shows.
  double _labelStartOf(StratumTagLadders ladder, WidgetSize size) {
    final start = ladder.labelPaddingStart(size);
    if (avatar != null) return start + ladder.gap(size);
    if (icon != null) return math.max(0, start + ladder.innerGap(size));
    return start;
  }

  /// The space after the label: its frame's inset, plus the inner gap to the
  /// close button when one shows.
  double _labelEndOf(StratumTagLadders ladder, WidgetSize size) {
    final end = ladder.labelPaddingEnd(size);
    if (onRemove == null) return end;
    return math.max(0, end + ladder.innerGap(size));
  }

  /// The width of the avatar, else of the icon with its inset, as the leading
  /// slot takes it.
  double _slotsWidthOf(StratumTagLadders ladder, WidgetSize size) {
    if (avatar != null) return ladder.avatar(size);
    if (icon != null) return ladder.icon(size) + ladder.iconPaddingStart(size);
    return 0;
  }

  /// The avatar when there is one, else the icon, each in its ladder side.
  Widget? _leadingSlot(
    StratumTagLadders ladder,
    WidgetSize size, {
    required Color color,
  }) {
    final avatar = this.avatar;
    if (avatar != null) {
      return ExcludeSemantics(
        child: SizedBox.square(dimension: ladder.avatar(size), child: avatar),
      );
    }
    final icon = this.icon;
    if (icon == null) return null;
    final side = ladder.icon(size);
    return ContainerLayout(
      style: WidgetStyle(
        padding: SpaceDirectional.insetOnly(
          start: ladder.iconPaddingStart(size),
        ),
      ),
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: side,
          child: IconTheme.merge(
            data: IconThemeData(color: color, size: side),
            child: icon,
          ),
        ),
      ),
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
