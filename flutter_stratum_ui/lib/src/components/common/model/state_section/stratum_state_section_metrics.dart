import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_state_section_metrics.freezed.dart';

/// The lengths of one state section step that Figma leaves unbound to a
/// token, in logical px.
///
/// [StratumStateSectionMetrics.of] gives the Figma step of a size, graphic
/// type, and accent. The spaces Figma binds to a space token follow the
/// theme and are not here.
@valueModel
abstract class StratumStateSectionMetrics with _$StratumStateSectionMetrics {
  const factory({
    /// The least width of the section.
    required double minWidth,

    /// The height of the whole section with its action row, which a custom
    /// height picks the step by.
    required double height,

    /// The side of the icon graphic.
    required double iconSide,

    /// The width of the illustration box.
    required double illustrationWidth,

    /// The height of the illustration box.
    required double illustrationHeight,

    /// The space between the title and the description.
    required double textGap,
  }) = _StratumStateSectionMetrics;

  const new _();

  /// The step of [type] and [accent] at [size]: [WidgetSize.small] and
  /// below take the small step, [WidgetSize.medium] the medium one, and
  /// [WidgetSize.large] and above the large one.
  static StratumStateSectionMetrics of(
    WidgetSize size, {
    required StratumStateSectionType type,
    required StratumStateSectionAccent accent,
  }) {
    final strong = accent == StratumStateSectionAccent.strong;
    final icon = type == StratumStateSectionType.icon;
    return switch (size) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => StratumStateSectionMetrics(
        minWidth: _smallMinWidth,
        height: icon ? 146 : (strong ? 173 : 175),
        iconSide: 32,
        illustrationWidth: 80,
        illustrationHeight: 61,
        textGap: 4,
      ),
      WidgetSize.medium => StratumStateSectionMetrics(
        minWidth: _smallMinWidth,
        height: icon ? (strong ? 192 : 176) : (strong ? 233 : 241),
        iconSide: strong ? 40 : 32,
        illustrationWidth: 128,
        illustrationHeight: 97,
        textGap: 4,
      ),
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => StratumStateSectionMetrics(
        minWidth: _largeMinWidth,
        height: icon ? (strong ? 238 : 230) : (strong ? 388 : 384),
        iconSide: 40,
        illustrationWidth: 256,
        illustrationHeight: 194,
        textGap: 6,
      ),
    };
  }

  /// The space between the text and the action row under it, by the step and
  /// accent; null at the small step, where Figma binds it to a space token.
  static double? actionGapOf(WidgetSize size, {required bool isStrong}) =>
      switch (size) {
        WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 24,
        WidgetSize.medium => isStrong ? 12 : 16,
        WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => null,
      };

  static const double _largeMinWidth = 280;
  static const double _smallMinWidth = 216;
}
