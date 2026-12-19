import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_steps_metrics.freezed.dart';

/// The lengths and title text of one size and style step of a `StratumSteps`.
///
/// [StratumStepsMetrics.of] gives the step Figma draws for a size and style;
/// [StratumStepsMetrics.stylesOf] lists the styles a size draws.
@valueModel
abstract class StratumStepsMetrics with _$StratumStepsMetrics {
  const factory({
    /// The side of the round mark, on both axes.
    required double markSide,

    /// The thickness of the connector across its line.
    required double connectorThickness,

    /// The gap between the subtitle, title, and description rows.
    required double textGap,

    /// The distance from the mark column to the text column when the steps
    /// run down the page.
    required double markGap,

    /// The space above the first text row when the steps run down the page.
    required double textInset,

    /// The distance from the mark row to the text under it when the steps run
    /// across the page.
    required double rowGap,

    /// The font type of the title.
    required FontType titleType,

    /// The font size of the title.
    required FontSize titleSize,

    /// The font type of the description.
    required FontType descriptionType,

    /// The font size of the description.
    required FontSize descriptionSize,
  }) = _StratumStepsMetrics;

  const new _();

  /// The styles Figma draws at [size], the first one being the default.
  static List<StratumStepStyle> stylesOf(WidgetSize size) =>
      _stepsOf(size).keys.toList();

  /// The step of [size] and [style]; an undrawn pair takes the first style of
  /// [stylesOf] for that size, and the undrawn sizes take the nearest drawn
  /// step.
  static StratumStepsMetrics of(WidgetSize size, StratumStepStyle style) {
    final steps = _stepsOf(size);
    return steps[style] ?? steps.values.first;
  }

  /// The steps one size draws by style, the default style first.
  static Map<StratumStepStyle, StratumStepsMetrics> _stepsOf(WidgetSize size) =>
      switch (size) {
        WidgetSize.extraTiny => _small,
        WidgetSize.tiny => _small,
        WidgetSize.small => _small,
        WidgetSize.medium => _medium,
        WidgetSize.large => _large,
        WidgetSize.huge => _large,
        WidgetSize.extraHuge => _large,
      };

  static const Map<StratumStepStyle, StratumStepsMetrics> _large = {
    StratumStepStyle.number: _largeNumber,
    StratumStepStyle.icon: _largeIcon,
  };

  static const Map<StratumStepStyle, StratumStepsMetrics> _medium = {
    StratumStepStyle.icon: _mediumIcon,
    StratumStepStyle.dot: _mediumDot,
  };

  static const Map<StratumStepStyle, StratumStepsMetrics> _small = {
    StratumStepStyle.dot: _smallDot,
    StratumStepStyle.icon: _smallIcon,
  };

  static const _largeNumber = StratumStepsMetrics(
    markSide: 24,
    connectorThickness: 2,
    textGap: 6,
    markGap: 12,
    textInset: 0,
    rowGap: 12,
    titleType: FontType.header,
    titleSize: FontSize.s18,
    descriptionType: FontType.paragraph,
    descriptionSize: FontSize.s14,
  );

  static const _largeIcon = StratumStepsMetrics(
    markSide: 40,
    connectorThickness: 1,
    textGap: 6,
    markGap: 20,
    textInset: 8,
    rowGap: 12,
    titleType: FontType.header,
    titleSize: FontSize.s18,
    descriptionType: FontType.paragraph,
    descriptionSize: FontSize.s14,
  );

  static const _mediumIcon = StratumStepsMetrics(
    markSide: 24,
    connectorThickness: 1,
    textGap: 0,
    markGap: 12,
    textInset: 0,
    rowGap: 12,
    titleType: FontType.body,
    titleSize: FontSize.s14,
    descriptionType: FontType.paragraph,
    descriptionSize: FontSize.s14,
  );

  static const _mediumDot = StratumStepsMetrics(
    markSide: 8,
    connectorThickness: 2,
    textGap: 0,
    markGap: 16,
    textInset: 0,
    rowGap: 12,
    titleType: FontType.body,
    titleSize: FontSize.s14,
    descriptionType: FontType.paragraph,
    descriptionSize: FontSize.s14,
  );

  static const _smallDot = StratumStepsMetrics(
    markSide: 8,
    connectorThickness: 2,
    textGap: 2,
    markGap: 12,
    textInset: 0,
    rowGap: 8,
    titleType: FontType.body,
    titleSize: FontSize.s12,
    descriptionType: FontType.body,
    descriptionSize: FontSize.s12,
  );

  static const _smallIcon = StratumStepsMetrics(
    markSide: 16,
    connectorThickness: 1,
    textGap: 2,
    markGap: 12,
    textInset: 0,
    rowGap: 8,
    titleType: FontType.body,
    titleSize: FontSize.s12,
    descriptionType: FontType.body,
    descriptionSize: FontSize.s12,
  );
}
