import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_toast_metrics.freezed.dart';

/// The lengths of one toast step that Figma leaves unbound to a token, in
/// logical px.
///
/// [StratumToastMetrics.of] gives the Figma step of a layout and a size, and
/// [StratumToastMetrics.radiusOf] the step's corner radius, which Figma binds
/// to a theme token. The other spaces Figma binds to a token follow the theme
/// and are not here.
@valueModel
abstract class StratumToastMetrics with _$StratumToastMetrics {
  const factory({
    /// The least width of the notice.
    required double minWidth,

    /// The least height of the notice; null sets none.
    double? minHeight,

    /// The side of the kind icon.
    required double iconSize,

    /// The space between the title and the message.
    required double textGap,

    /// The width of the light accent's border.
    required double ringWidth,

    /// The width of the medium accent's bar, on top of a card and at the
    /// start of an inline row.
    required double barWidth,
  }) = _StratumToastMetrics;

  const new _();

  static const double _ringWidth = 0.5;

  /// The step of [layout] at [size]: [WidgetSize.medium] and below take the
  /// medium step, every other size the large one.
  static StratumToastMetrics of(StratumToastLayout layout, WidgetSize size) {
    final isMedium = isMediumStep(size);
    final pillHeight = isMedium ? 40.0 : 48.0;
    return switch (layout) {
      StratumToastLayout.card => StratumToastMetrics(
        minWidth: isMedium ? 220 : 280,
        iconSize: isMedium ? 20 : 24,
        textGap: 4,
        ringWidth: _ringWidth,
        barWidth: isMedium ? 2 : 4,
      ),
      StratumToastLayout.inline => StratumToastMetrics(
        minWidth: isMedium ? 220 : 280,
        minHeight: isMedium ? 40 : 48,
        iconSize: isMedium ? 20 : 24,
        textGap: 8,
        ringWidth: _ringWidth,
        barWidth: isMedium ? 2 : 4,
      ),
      // As wide as it is high at least, so its two ends never overlap.
      StratumToastLayout.compact => StratumToastMetrics(
        minWidth: pillHeight,
        minHeight: pillHeight,
        iconSize: isMedium ? 20 : 24,
        textGap: 8,
        ringWidth: _ringWidth,
        barWidth: 0,
      ),
    };
  }

  /// The corner radius Figma binds for [layout] at [size], read from the
  /// radius tokens of [theme].
  static double radiusOf(
    StratumTheme theme,
    StratumToastLayout layout,
    WidgetSize size,
  ) {
    final radius = theme.radius;
    return switch (layout) {
      StratumToastLayout.card =>
        isMediumStep(size) ? radius.md : radius.cardSmall,
      StratumToastLayout.inline => radius.md,
      StratumToastLayout.compact => math.min(
        radius.full,
        of(layout, size).minHeight! / 2,
      ),
    };
  }

  /// Whether [size] draws Figma's medium step: [WidgetSize.medium] and below
  /// take it, every other size the large one.
  static bool isMediumStep(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => true,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => false,
  };
}
