import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_tabs_metrics.freezed.dart';

/// The lengths of one tab bar step in one style, in logical px.
///
/// [StratumTabsMetrics.of] gives the Figma step of a widget size, style, and
/// icon position; a
/// `copyWith` of it passed as one bar's `metrics` retunes that bar alone.
/// What Figma binds to a theme token is not here: the corner radius, the
/// padding, the fills, the borders, and the text follow the theme's tokens;
/// a gap the design binds to a space token is read from the theme and holds
/// its small-step value or 0 here.
///
/// A `metrics:` override ignores a slot that a style reads from a theme token:
/// `tabGap` of a filled or shaded bar, and `closeGap` of an underline tab at
/// medium or large. A vertical bar reads `verticalTabHeight` in place of
/// `height` and `verticalTabGap` in place of `tabGap`, and takes its column
/// from `verticalColumnWidth`; for each of the three that a row leaves null it
/// reads the row [of] gives, and for the gap the theme's space token when that
/// row is null too. [of] leaves all three null for an underline row, which a
/// vertical bar never draws.
@valueModel
abstract class StratumTabsMetrics with _$StratumTabsMetrics {
  const factory({
    /// The height of a tab at the text scale of 1.
    required double height,

    /// The least width of a tab, 0 for none; [of] gives one only to an
    /// underline tab whose icon position is `start`.
    required double minWidth,

    /// The space between two tabs of an underline or outline bar; a filled or
    /// shaded bar reads its gap from the theme's space tokens instead.
    required double tabGap,

    /// The space between a tab's label and its close glyph: 2 at small and 0
    /// at medium and large in every style, except that an underline tab at
    /// medium or large reads its gap from the theme's space tokens instead.
    required double closeGap,

    /// The side of the box of a tab's icon.
    required double icon,

    /// The side of the box of a tab's close glyph, padding included.
    required double closeBox,

    /// The thickness of the line under the selected underline tab.
    required double underlineThickness,

    /// The width of a vertical bar's column, bar padding included.
    double? verticalColumnWidth,

    /// The height of a tab of a vertical bar at the text scale of 1, which
    /// replaces `height` there.
    double? verticalTabHeight,

    /// The space between two tabs of a vertical bar, which replaces `tabGap`
    /// there; null reads the theme's space tokens.
    double? verticalTabGap,
  }) = _StratumTabsMetrics;

  const new _();

  /// The step of [size] in [style] for tabs with their icon at [iconPosition];
  /// the undrawn sizes take the nearest drawn step.
  static StratumTabsMetrics of(
    WidgetSize size,
    StratumTabsStyle style,
    StratumTabIconPosition iconPosition,
  ) {
    final step = _drawnStep(size);
    final metrics = switch (style) {
      StratumTabsStyle.filled => _filled(step),
      StratumTabsStyle.underline => _underline(step),
      StratumTabsStyle.outline => _outline(step),
      StratumTabsStyle.shaded => _shaded(step),
    };
    if (iconPosition != StratumTabIconPosition.top) return metrics;
    final height = _iconTopHeight(step, style);
    final vertical = style != StratumTabsStyle.underline;
    return StratumTabsMetrics(
      height: height,
      minWidth: 0,
      tabGap: metrics.tabGap,
      closeGap: metrics.closeGap,
      icon: metrics.icon,
      closeBox: metrics.closeBox,
      underlineThickness: metrics.underlineThickness,
      verticalColumnWidth: vertical ? _iconColumnWidth : null,
      verticalTabHeight: vertical ? height : null,
      verticalTabGap: metrics.verticalTabGap,
    );
  }

  static WidgetSize _drawnStep(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => WidgetSize.small,
    WidgetSize.medium => WidgetSize.medium,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => WidgetSize.large,
  };

  static StratumTabsMetrics _filled(WidgetSize step) => StratumTabsMetrics(
    height: switch (step) {
      WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => 24,
      WidgetSize.medium => 32,
      WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 40,
    },
    minWidth: 0,
    tabGap: 0,
    closeGap: _closeGapOf(step),
    icon: _iconOf(step),
    closeBox: _closeBoxOf(step),
    underlineThickness: _underlineThickness,
    verticalColumnWidth: _columnWidth,
    verticalTabHeight: switch (step) {
      WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => 32,
      WidgetSize.medium => 44,
      WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 48,
    },
  );

  static StratumTabsMetrics _underline(WidgetSize step) => StratumTabsMetrics(
    height: _barHeight(step),
    minWidth: step == WidgetSize.small ? 60 : 80,
    tabGap: switch (step) {
      WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => 16,
      WidgetSize.medium => 20,
      WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 24,
    },
    closeGap: _closeGapOf(step),
    icon: _iconOf(step),
    closeBox: _closeBoxOf(step),
    underlineThickness: _underlineThickness,
  );

  static StratumTabsMetrics _outline(WidgetSize step) => StratumTabsMetrics(
    height: _barHeight(step),
    minWidth: 0,
    tabGap: 1,
    closeGap: _closeGapOf(step),
    icon: _iconOf(step),
    closeBox: _closeBoxOf(step),
    underlineThickness: _underlineThickness,
    verticalColumnWidth: _columnWidth,
    verticalTabHeight: _barHeight(step),
    verticalTabGap: 1,
  );

  static StratumTabsMetrics _shaded(WidgetSize step) => StratumTabsMetrics(
    height: _barHeight(step),
    minWidth: 0,
    tabGap: 0,
    closeGap: _closeGapOf(step),
    icon: _iconOf(step),
    closeBox: _closeBoxOf(step),
    underlineThickness: _underlineThickness,
    verticalColumnWidth: _columnWidth,
    verticalTabHeight: _barHeight(step),
    verticalTabGap: 0,
  );

  static double _barHeight(WidgetSize step) => switch (step) {
    WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => 32,
    WidgetSize.medium => 40,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 48,
  };

  static double _iconTopHeight(WidgetSize step, StratumTabsStyle style) =>
      switch (style) {
        StratumTabsStyle.underline => switch (step) {
          WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => 48,
          WidgetSize.medium => 56,
          WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 64,
        },
        _ => switch (step) {
          WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => 50,
          WidgetSize.medium => 60,
          WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 68,
        },
      };

  static double _iconOf(WidgetSize step) => switch (step) {
    WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => 16,
    WidgetSize.medium => 20,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 24,
  };

  static const _columnWidth = 128.0;

  static const _iconColumnWidth = 88.0;

  static double _closeBoxOf(WidgetSize step) => switch (step) {
    WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => 16,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => 24,
  };

  static double _closeGapOf(WidgetSize step) => switch (step) {
    WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => 2,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => 0,
  };

  static const _underlineThickness = 1.5;
}
