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

  /// The step of [layout] at [size]: [WidgetSize.small] and below take the
  /// small step, every other size the medium one.
  static StratumToastMetrics of(StratumToastLayout layout, WidgetSize size) {
    final isSmall = isSmallStep(size);
    return switch (layout) {
      StratumToastLayout.card => StratumToastMetrics(
        minWidth: isSmall ? 220 : 280,
        iconSize: isSmall ? 16 : 24,
        textGap: 4,
        ringWidth: _ringWidth,
        barWidth: isSmall ? 2 : 4,
      ),
      StratumToastLayout.inline => StratumToastMetrics(
        minWidth: isSmall ? 220 : 280,
        minHeight: isSmall ? 32 : 48,
        iconSize: isSmall ? 16 : 24,
        textGap: 8,
        ringWidth: _ringWidth,
        barWidth: isSmall ? 2 : 4,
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
    final isSmall = isSmallStep(size);
    return switch (layout) {
      StratumToastLayout.card => isSmall ? radius.md : radius.cardSmall,
      StratumToastLayout.inline => isSmall ? radius.sm : radius.md,
    };
  }

  /// Whether [size] draws Figma's small step: [WidgetSize.small] and below
  /// take it, every other size the medium one.
  static bool isSmallStep(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => true,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => false,
  };
}
