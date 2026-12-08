import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_spinner_metrics.freezed.dart';

/// The lengths of one spinner step, in logical px.
///
/// [StratumSpinnerMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one spinner's `metrics` retunes that spinner
/// alone.
@valueModel
abstract class StratumSpinnerMetrics with _$StratumSpinnerMetrics {
  const factory({
    /// The side of the square box of the arc, ring, pie, and outcome disc.
    required double side,

    /// The line width of the arc and the progress ring.
    required double stroke,

    /// The space between the box and the arc, ring, or pie; null takes the
    /// theme space token the design binds to the step, and 0 draws none. The
    /// outcome disc ignores it.
    double? inset,

    /// The line width of the pie's outline ring.
    required double pieOutline,

    /// The diameter of the pie's sector circle.
    required double pieSegment,

    /// The side of the outcome glyph.
    required double glyph,

    /// The space between the arc and its label.
    required double labelGap,
  }) = _StratumSpinnerMetrics;

  const new _();

  /// The step of [size], its inset null.
  static StratumSpinnerMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _extraTiny,
    WidgetSize.tiny => _tiny,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _extraHuge,
  };

  static const _extraTiny = StratumSpinnerMetrics(
    side: 8,
    stroke: 1.5,
    pieOutline: 1,
    pieSegment: 6,
    glyph: 8,
    labelGap: 4,
  );

  static const _tiny = StratumSpinnerMetrics(
    side: 16,
    stroke: 2,
    pieOutline: 1,
    pieSegment: 8,
    glyph: 16,
    labelGap: 0,
  );

  static const _small = StratumSpinnerMetrics(
    side: 24,
    stroke: 2,
    pieOutline: 1,
    pieSegment: 12,
    glyph: 24,
    labelGap: 0,
  );

  static const _medium = StratumSpinnerMetrics(
    side: 32,
    stroke: 3,
    pieOutline: 2,
    pieSegment: 16,
    glyph: 20,
    labelGap: 0,
  );

  static const _large = StratumSpinnerMetrics(
    side: 48,
    stroke: 4,
    pieOutline: 2,
    pieSegment: 32,
    glyph: 24,
    labelGap: 2,
  );

  static const _huge = StratumSpinnerMetrics(
    side: 64,
    stroke: 4,
    pieOutline: 2,
    pieSegment: 48,
    glyph: 24,
    labelGap: 2,
  );

  static const _extraHuge = StratumSpinnerMetrics(
    side: 96,
    stroke: 5,
    pieOutline: 3,
    pieSegment: 76,
    glyph: 24,
    labelGap: 4,
  );
}
