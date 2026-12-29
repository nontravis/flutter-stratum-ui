import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_shadow.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_style_of.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';

/// Labels a record's status or category, such as "In review" or "Archived",
/// in a compact lozenge.
///
/// Also called: Lozenge. Not a value the user picked and not an action.
///
/// Hugs its content at the theme's default size. [variant] picks one of the
/// four Figma looks, and [badgeColor] the hue, black, or white. A [label] that
/// does not fit ends in an ellipsis on one line at the unscaled text size and
/// wraps onto more lines once the platform enlarges text; a [maxLines] limit
/// and its ellipsis hold at every text scale.
/// With [onRemove] the badge shows a close button, its one Tab stop, and the
/// app removes the item.
///
/// A filled badge whose `primary-on-color` text has a contrast under 4.5:1
/// against its fill draws the theme's text shadow under the label, the icon,
/// and the close glyph. That is a look, not a pass: on most hues, the filled
/// text and icon fall under 4.5:1, as do the gray label of the outline,
/// subtle, and ghost looks and the close glyph at its resting and pressed
/// opacity. Set [customStyle]'s `labelColor` to a color that passes, and its
/// `iconColor` to one that passes at the close glyph's resting opacity.
///
/// ## Use when
///
/// - Labeling the status of a record in a card, list item, or table row
/// - Marking a category or taxonomy beside content
///
/// ## Don't use when
///
/// - The value is a number; use the counter instead
/// - The label is a value the user picked or typed, such as a multi-select
///   choice; use the tag instead
///
/// ## Accessibility
///
/// - Reads the [label] in full; the [icon] is decorative and hidden from the
///   screen reader
/// - The close button reads "Remove {label}", or [removeLabel] when set;
///   activating it announces "Removed {label}" and then calls [onRemove]
/// - The label carries the meaning, never the color alone; keep one color per
///   meaning across the product
class StratumBadge extends StratumStatelessWidget {
  const new({
    super.key,
    required this.label,
    this.icon,
    this.maxLines,
    this.removeLabel,
    this.variant = StratumBadgeVariant.filled,
    StratumBadgeColor color = StratumBadgeColor.brand,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onRemove,
    this.customStyle,
    this.metrics,
    this.closeButtonMetrics,
  }) : badgeColor = color,
       assert(label != '', 'A StratumBadge needs a label.'),
       assert(
         removeLabel != '',
         'A StratumBadge removeLabel must not be empty.',
       );

  /// The text, one or two words in sentence case, such as "In review".
  final String label;

  /// The look: solid, outlined, tinted, or text only.
  final StratumBadgeVariant variant;

  /// The hue, black, or white; the constructor takes it as `color`. The
  /// inherited `color` holds the hue only, and null for black and white.
  /// White in a look other than filled paints for a dark or colored surface,
  /// white in both themes.
  final StratumBadgeColor badgeColor;

  @override
  ColorEnum? get color => badgeColor.hue;

  /// Shown at the start, before the [label]; sized by the badge and hidden
  /// from the screen reader.
  final Widget? icon;

  /// The label's line limit, with an ellipsis; null follows the text scale.
  final int? maxLines;

  /// Called by the close button, which shows only when this is set.
  final VoidCallback? onRemove;

  /// The close button's name; null reads the built-in "Remove {label}".
  final String? removeLabel;

  /// The lengths this badge draws in place of its step's, such as label
  /// padding or icon side; null draws the step. A custom width or height sets
  /// the box and `metrics` the rest, and [customStyle] wins over both.
  final StratumBadgeMetrics? metrics;

  /// The close button's glyph and box in place of its step's; null draws the
  /// step. The tap area stays 24 px square, or the drawn box when larger.
  final StratumBadgeCloseButtonMetrics? closeButtonMetrics;

  /// The badge's own style over the theme's, field by field.
  final StratumChipStyle? customStyle;

  /// The steps Figma draws for the badge, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
  ];

  @override
  Widget wrapOutside(Widget child) => CloseHitRedirect(child: child);

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumBadgeMetrics.of(step).height,
      steps: _steps,
      bounds: customStyle?.box,
    );
    final size = fit.step;
    final step = metrics ?? StratumBadgeMetrics.of(size);
    final custom = chipStyleOf(context, this, StratumBadge, customStyle);
    final look = _lookOf(theme.color);
    final ghost = variant == StratumBadgeVariant.ghost;
    final customFill = custom?.box?.backgroundColor;
    final shadowFill = variant == StratumBadgeVariant.filled
        ? customFill ?? look.fill
        : null;
    final iconColor = custom?.iconColor ?? look.icon ?? look.foreground;
    final border = look.border;
    return ChipRow(
      size: size,
      label: label,
      labelStyle: labelStyleOf(size),
      labelColor: look.foreground,
      iconColor: look.icon,
      leading: _iconSlot(
        theme,
        side: step.icon,
        color: iconColor,
        fill: shadowFill,
        customColor: customFill != null || custom?.iconColor != null,
      ),
      maxLines: maxLines,
      onRemove: onRemove == null ? null : () => _remove(context),
      removeLabel: removeLabel,
      closeButtonMetrics: closeButtonMetrics,
      shadowFill: shadowFill,
      gap: ghost ? 0 : _gapOf(theme, size),
      labelPaddingStart: ghost
          ? (icon == null ? 0 : step.ghostIconSpace)
          : step.labelPadding,
      labelPaddingEnd: ghost ? 0 : step.labelPadding,
      slotsWidth: icon == null ? 0 : step.icon,
      customWidth: fit.width,
      customHeight: fit.height,
      box: WidgetStyle(
        height: step.height,
        padding: SpaceDirectional.insetSymmetric(
          horizontal: ghost ? 0 : _paddingXOf(theme, size),
          vertical: _paddingYOf(theme, size),
        ),
        backgroundColor: look.fill,
        border: border == null
            ? null
            : Border.all(color: border, width: theme.border.sm),
        borderRadius: BorderRadius.circular(_radiusOf(theme, size)),
      ),
      customStyle: custom,
    );
  }

  /// The side padding of [size]: the theme's `space.5xs` at the small and
  /// medium steps, `space.4xs` at large, and `space.3xs` at huge.
  double _paddingXOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => theme.space.xs5,
    WidgetSize.large => theme.space.xs4,
    WidgetSize.huge || WidgetSize.extraHuge => theme.space.xs3,
  };

  /// The top and bottom padding of [size]: the theme's `space.5xs` at the
  /// medium and huge steps, and `space.zero` at large except on the filled
  /// look, which binds none; none at small.
  double _paddingYOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => 0,
    WidgetSize.medium ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.xs5,
    WidgetSize.large =>
      variant == StratumBadgeVariant.filled ? 0 : theme.space.zero,
  };

  /// The space between the parts of [size]: the theme's `space.5xs` at the
  /// small step, none at the others.
  double _gapOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => theme.space.xs5,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => 0,
  };

  /// The corner radius of [size]: the theme's `radius.xs` at the small and
  /// medium steps, its `radius.sm` at the large and huge steps.
  double _radiusOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => theme.radius.xs,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.radius.sm,
  };

  /// Tells the screen reader the item is gone, then lets the app remove it:
  /// the app may take the badge out in the same frame, so the message goes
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

  /// The text style Figma binds: the 12 px body at the small and medium
  /// steps, 14 px at large, 16 px at huge, medium, and semi-bold on the small
  /// filled badge.
  @internal
  StratumTextStyle labelStyleOf(WidgetSize size) {
    final style = switch (size) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small ||
      WidgetSize.medium => StratumTextStyle.body.s12,
      WidgetSize.large => StratumTextStyle.body.s14,
      WidgetSize.huge || WidgetSize.extraHuge => StratumTextStyle.body.s16,
    };
    final semiBold =
        variant == StratumBadgeVariant.filled && size == WidgetSize.small;
    return semiBold ? style.semiBold : style.medium;
  }

  Widget? _iconSlot(
    StratumTheme theme, {
    required double side,
    required Color color,
    required Color? fill,
    required bool customColor,
  }) {
    final icon = this.icon;
    if (icon == null) return null;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: side,
        child: IconTheme.merge(
          data: IconThemeData(
            color: color,
            size: side,
            shadows: fill == null
                ? null
                : textShadowOn(
                    theme.data,
                    fill: fill,
                    foreground: color,
                    customColor: customColor,
                  ),
          ),
          child: icon,
        ),
      ),
    );
  }

  /// The white look of the light variants: made for a dark or colored
  /// surface, white in both themes.
  _BadgeLook _whiteLook(StratumColorTokens c) => switch (variant) {
    StratumBadgeVariant.subtle => _BadgeLook(
      fill: c.background.subtle.white,
      border: c.border.control.shadedOnColor,
      foreground: c.text.defaults.primaryOnColor,
      icon: c.icon.defaults.primaryOnColor,
    ),
    StratumBadgeVariant.outline => _BadgeLook(
      border: c.border.defaults.onColor,
      foreground: c.text.defaults.primaryOnColor,
      icon: c.icon.defaults.primaryOnColor,
    ),
    _ => _BadgeLook(
      foreground: c.text.defaults.primaryOnColor,
      icon: c.icon.defaults.primaryOnColor,
    ),
  };

  /// The fill, border, and text colors of [variant]: the black or white look
  /// for [StratumBadgeColor.black] or [StratumBadgeColor.white], else the hue
  /// of [badgeColor].
  _BadgeLook _lookOf(StratumColorTokens c) {
    final hue = badgeColor.hue;
    if (hue == null) {
      final black = badgeColor == StratumBadgeColor.black;
      if (!black && variant != StratumBadgeVariant.filled) {
        return _whiteLook(c);
      }
      final primary = c.icon.defaults.primary;
      return switch (variant) {
        StratumBadgeVariant.filled => _BadgeLook(
          fill: black
              ? c.background.defaults.normalInverse
              : c.background.defaults.normal,
          border: c.border.control.solid,
          foreground: black
              ? c.text.defaults.primaryInverse
              : c.text.defaults.primary,
          icon: black ? c.icon.defaults.primaryInverse : primary,
        ),
        StratumBadgeVariant.outline => _BadgeLook(
          fill: c.background.control.input,
          border: c.border.defaults.contrast,
          foreground: c.text.defaults.primary,
          icon: primary,
        ),
        StratumBadgeVariant.subtle => _BadgeLook(
          fill: c.button.shaded.normal,
          border: c.border.control.shaded,
          foreground: c.text.defaults.primary,
          icon: primary,
        ),
        StratumBadgeVariant.ghost => _BadgeLook(
          foreground: c.text.defaults.primary,
          icon: primary,
        ),
      };
    }
    final hueText = hue == ColorEnum.gray
        ? c.text.defaults.secondary
        : c.text.color[hue] ?? c.text.defaults.primary;
    return switch (variant) {
      StratumBadgeVariant.filled => _BadgeLook(
        fill: c.background.color[hue] ?? c.background.color.brand,
        border: c.border.control.solid,
        foreground: c.text.defaults.primaryOnColor,
        icon: c.icon.defaults.primaryOnColor,
      ),
      StratumBadgeVariant.outline => _BadgeLook(
        fill: c.background.control.input,
        border: _subtleBorder(c.border.subtle, hue),
        foreground: hueText,
      ),
      StratumBadgeVariant.subtle => _BadgeLook(
        fill: _subtleFill(c.background.subtle, hue),
        border: c.border.control.shaded,
        foreground: hueText,
      ),
      StratumBadgeVariant.ghost => _BadgeLook(foreground: hueText),
    };
  }
}

/// What one variant and hue paint: [fill] and [border] are null where the
/// look draws none.
class _BadgeLook {
  const new({required this.foreground, this.icon, this.fill, this.border});

  final Color foreground;

  /// The leading icon's color; null paints it in [foreground].
  final Color? icon;
  final Color? fill;
  final Color? border;
}

Color _subtleFill(StratumColorBackgroundSubtleTokens t, ColorEnum hue) =>
    switch (hue) {
      ColorEnum.gray => t.gray,
      ColorEnum.brand => t.brand,
      ColorEnum.blue => t.blue,
      ColorEnum.red => t.negative,
      ColorEnum.green => t.positive,
      ColorEnum.amber => t.warning,
      ColorEnum.violet => t.violet,
      ColorEnum.teal => t.teal,
      ColorEnum.orange => t.orange,
      ColorEnum.yellow => t.yellow,
      ColorEnum.lime => t.lime,
      ColorEnum.emerald => t.emerald,
      ColorEnum.cyan => t.cyan,
      ColorEnum.sky => t.sky,
      ColorEnum.indigo => t.indigo,
      ColorEnum.purple => t.purple,
      ColorEnum.fuchsia => t.fuchsia,
      ColorEnum.pink => t.pink,
      ColorEnum.rose => t.rose,
    };

Color _subtleBorder(StratumColorBorderSubtleTokens t, ColorEnum hue) =>
    switch (hue) {
      ColorEnum.gray => t.gray,
      ColorEnum.brand => t.brand,
      ColorEnum.blue => t.blue,
      ColorEnum.red => t.negative,
      ColorEnum.green => t.positive,
      ColorEnum.amber => t.warning,
      ColorEnum.violet => t.violet,
      ColorEnum.teal => t.teal,
      ColorEnum.orange => t.orange,
      ColorEnum.yellow => t.yellow,
      ColorEnum.lime => t.lime,
      ColorEnum.emerald => t.emerald,
      ColorEnum.cyan => t.cyan,
      ColorEnum.sky => t.sky,
      ColorEnum.indigo => t.indigo,
      ColorEnum.purple => t.purple,
      ColorEnum.fuchsia => t.fuchsia,
      ColorEnum.pink => t.pink,
      ColorEnum.rose => t.rose,
    };
