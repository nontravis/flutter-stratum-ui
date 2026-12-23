import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_shadow.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_style_of.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The most characters of the shown text that keep the counter a circle.
const _circleLength = 2;

/// Shows a number as a compact badge, such as unread messages, pending items,
/// or active filters.
///
/// Also called: Count Badge, Notification Badge. A circle at one or two
/// digits; it stretches to a pill for wider text.
///
/// Shows [count], or `"$max+"` once [count] passes [max]; a negative [count]
/// shows as given. [variant] picks one of the three Figma looks, [color] the
/// hue, black, or white through [badgeColor].
///
/// A filled counter whose `primary-on-color` text has a contrast under 4.5:1
/// against its fill draws the theme's text shadow under the number. That is a
/// look, not a pass: on most hues, the filled text falls under 4.5:1, as does
/// the gray text of the outline and subtle looks. Set [customStyle]'s
/// `labelColor` to a color that passes.
///
/// ## Use when
///
/// - Showing an unread count on a navigation item, inbox, or notification bell
///
/// ## Don't use when
///
/// - The value is text, such as a status; use the badge instead
/// - The value is something the user picked and can remove; use the tag
///   instead
/// - Only the presence of something new matters, not how many; use the status
///   dot instead
///
/// ## Accessibility
///
/// - Reads the shown text; [semanticsLabel], such as "3 unread messages",
///   replaces it so the number is announced with what it counts
/// - Takes no focus and no tap; the digits carry the meaning, never the color
class StratumCounter extends StratumStatelessWidget {
  const new({
    super.key,
    required this.count,
    this.max = 99,
    this.semanticsLabel,
    this.variant = StratumCounterVariant.filled,
    StratumBadgeColor color = StratumBadgeColor.brand,
    super.size,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.customStyle,
    this.metrics,
  }) : badgeColor = color,
       assert(max > 0, 'A StratumCounter needs a max above zero.'),
       assert(
         semanticsLabel != '',
         'A StratumCounter semanticsLabel must not be empty.',
       );

  /// The number to show.
  final int count;

  /// The largest number shown in full; a [count] above it reads `"$max+"`.
  final int max;

  /// The look: solid, tinted, or outlined.
  final StratumCounterVariant variant;

  /// The hue, black, or white; the constructor takes it as `color`. The
  /// inherited `color` holds the hue only, and null for black and white.
  /// White in a look other than filled paints for a dark or colored surface,
  /// white in both themes.
  final StratumBadgeColor badgeColor;

  @override
  ColorEnum? get color => badgeColor.hue;

  /// What a screen reader reads in place of the shown text, such as
  /// "3 unread messages"; null reads the shown text.
  final String? semanticsLabel;

  /// The counter's own style over the theme's, field by field.
  final StratumChipStyle? customStyle;

  /// The lengths this counter draws in place of its step's; null draws the
  /// step. A custom width or height sets the box and `metrics` the rest, and
  /// [customStyle] wins over both.
  final StratumCounterMetrics? metrics;

  /// The steps Figma draws for the counter, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumCounterMetrics.of(step).height,
      steps: _steps,
      bounds: customStyle?.box,
    );
    final size = fit.step;
    final step = metrics ?? StratumCounterMetrics.of(size);
    final look = _lookOf(theme.color);
    final custom = chipStyleOf(context, this, StratumCounter, customStyle);
    final styleBox = custom?.box?.resolvedIn(context);
    final width = styleBox?.width == null ? fit.width : null;
    final shown = count > max ? '$max+' : '$count';
    final circle = shown.length <= _circleLength;
    final height = fit.height ?? step.height;
    final customFill = custom?.box?.backgroundColor;
    final shadowFill = variant == StratumCounterVariant.filled
        ? customFill ?? look.fill
        : null;
    final labelColor = custom?.labelColor ?? look.foreground;
    var textStyle = _labelStyleOf(size).color(labelColor);
    if (shadowFill != null) {
      textStyle = textStyle.shadows(
        textShadowOn(
          theme.data,
          fill: shadowFill,
          foreground: labelColor,
          customColor: customFill != null || custom?.labelColor != null,
        ),
      );
    }
    final side = circle
        ? _circleSide(
            context,
            textStyle.build(context),
            shown,
            height: height,
            inset: _paddingXOf(theme, size),
          )
        : height;
    final box = WidgetStyle(
      minWidth: side,
      minHeight: styleBox?.height == null ? side : null,
      padding: circle
          ? null
          : SpaceDirectional.insetSymmetric(
              horizontal: _paddingXOf(theme, size),
              vertical: _paddingYOf(theme, size),
            ),
      backgroundColor: look.fill,
      border: Border.all(color: look.border, width: theme.border.sm),
      borderRadius: BorderRadius.circular(theme.radius.full),
    );
    final counter = ContainerLayout(
      style: _withCustomSize(
        box.merge(custom?.box).resolvedIn(context),
        width: width == null ? null : math.max(width, side),
        height: fit.height == null || styleBox?.height != null ? null : side,
      ),
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [Text(shown, style: textStyle.build(context), maxLines: 1)],
      ),
    );
    final label = semanticsLabel;
    if (label == null) return counter;
    return Semantics(label: label, excludeSemantics: true, child: counter);
  }

  /// [box], the merged style, with [width] and [height] as its least size on
  /// each axis set, and that axis's min and max dropped: the instance bounds
  /// already clamp a custom size, so they never replace it.
  WidgetStyle _withCustomSize(
    WidgetStyle box, {
    required double? width,
    required double? height,
  }) => box.copyWith(
    minWidth: width ?? box.minWidth,
    maxWidth: width == null ? box.maxWidth : null,
    minHeight: height ?? box.minHeight,
    maxHeight: height == null ? box.maxHeight : null,
  );

  /// The side of the circle that holds [shown]: the step [height], or, once
  /// enlarged text is taller than that, the text's height, widened to keep
  /// [inset] each side of the text so the box stays a circle.
  double _circleSide(
    BuildContext context,
    TextStyle style,
    String shown, {
    required double height,
    required double inset,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: shown, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
      maxLines: 1,
    )..layout();
    final textHeight = painter.height;
    final textWidth = painter.width;
    painter.dispose();
    return textHeight <= height
        ? height
        : math.max(textHeight, textWidth + 2 * inset);
  }

  /// The side padding of [size]: the theme's `space.4xs` at the small step,
  /// `space.3xs` at medium, and `space.2xs` at large.
  double _paddingXOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => theme.space.xs4,
    WidgetSize.medium => theme.space.xs3,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.xs2,
  };

  /// The top and bottom padding of [size]: the theme's `space.5xs` at the
  /// medium step, `space.zero` at large, and none at small.
  double _paddingYOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => 0,
    WidgetSize.medium => theme.space.xs5,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.zero,
  };

  /// The text style Figma binds: the 12 px body at the small and medium steps
  /// and 14 px at large, medium, and semi-bold on the small filled counter.
  StratumTextStyle _labelStyleOf(WidgetSize size) {
    final style = switch (size) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small ||
      WidgetSize.medium => StratumTextStyle.body.s12,
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => StratumTextStyle.body.s14,
    };
    final semiBold =
        variant == StratumCounterVariant.filled && size == WidgetSize.small;
    return semiBold ? style.semiBold : style.medium;
  }

  /// The white look of the light variants: made for a dark or colored
  /// surface, white in both themes.
  _CounterLook _whiteLook(StratumColorTokens c) => switch (variant) {
    StratumCounterVariant.subtle => _CounterLook(
      fill: c.background.subtle.white,
      border: c.border.control.shadedOnColor,
      foreground: c.text.defaults.primaryOnColor,
    ),
    _ => _CounterLook(
      border: c.border.defaults.onColor,
      foreground: c.text.defaults.primaryOnColor,
    ),
  };

  /// The fill, border, and text colors of [variant]: the black or white look
  /// for [StratumBadgeColor.black] or [StratumBadgeColor.white], else the hue
  /// of [badgeColor].
  _CounterLook _lookOf(StratumColorTokens c) {
    final hue = badgeColor.hue;
    if (hue == null) {
      final black = badgeColor == StratumBadgeColor.black;
      if (!black && variant != StratumCounterVariant.filled) {
        return _whiteLook(c);
      }
      return switch (variant) {
        StratumCounterVariant.filled => _CounterLook(
          fill: black
              ? c.background.defaults.normalInverse
              : c.background.defaults.normal,
          border: c.border.control.solid,
          foreground: black
              ? c.text.defaults.primaryInverse
              : c.text.defaults.primary,
        ),
        StratumCounterVariant.outline => _CounterLook(
          fill: c.background.control.input,
          border: c.border.defaults.contrast,
          foreground: c.text.defaults.primary,
        ),
        StratumCounterVariant.subtle => _CounterLook(
          fill: c.button.shaded.normal,
          border: c.border.control.shaded,
          foreground: c.text.defaults.primary,
        ),
      };
    }
    final hueText = hue == ColorEnum.gray
        ? c.text.defaults.secondary
        : c.text.color[hue] ?? c.text.defaults.primary;
    return switch (variant) {
      StratumCounterVariant.filled => _CounterLook(
        fill: c.background.color[hue] ?? c.background.color.brand,
        border: c.border.control.solid,
        foreground: c.text.defaults.primaryOnColor,
      ),
      StratumCounterVariant.outline => _CounterLook(
        fill: c.background.control.input,
        border: _subtleBorder(c.border.subtle, hue),
        foreground: hueText,
      ),
      StratumCounterVariant.subtle => _CounterLook(
        fill: _subtleFill(c.background.subtle, hue),
        border: c.border.control.shaded,
        foreground: hueText,
      ),
    };
  }
}

/// What one variant and hue paint; [fill] is null where the look draws none.
class _CounterLook {
  const new({required this.foreground, required this.border, this.fill});

  final Color foreground;
  final Color? fill;
  final Color border;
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
