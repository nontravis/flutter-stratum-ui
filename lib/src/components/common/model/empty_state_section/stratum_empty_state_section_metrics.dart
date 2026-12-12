import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_empty_state_section_metrics.freezed.dart';

/// The lengths of one empty state section step that Figma leaves unbound to
/// a token, in logical px.
///
/// [StratumEmptyStateSectionMetrics.of] gives the Figma step of a size and
/// accent. The spaces Figma binds to a space token follow the theme and are
/// not here.
@valueModel
abstract class StratumEmptyStateSectionMetrics
    with _$StratumEmptyStateSectionMetrics {
  const factory({
    /// The least width of the section.
    required double minWidth,

    /// The height of the whole section with its action row, which a custom
    /// height picks the step by.
    required double height,

    /// The side of the icon container.
    required double iconSide,

    /// The space between the title and the description.
    required double textGap,
  }) = _StratumEmptyStateSectionMetrics;

  const new _();

  /// The step of [accent] at [size]: [WidgetSize.small] and below take the
  /// small step, [WidgetSize.medium] the medium one, and [WidgetSize.large]
  /// and above the large one.
  static StratumEmptyStateSectionMetrics of(
    WidgetSize size, {
    required StratumEmptyStateSectionAccent accent,
  }) {
    final strong = accent == StratumEmptyStateSectionAccent.strong;
    return switch (size) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => const StratumEmptyStateSectionMetrics(
        minWidth: _smallMinWidth,
        height: 114,
        iconSide: 32,
        textGap: 4,
      ),
      WidgetSize.medium => StratumEmptyStateSectionMetrics(
        minWidth: _smallMinWidth,
        height: strong ? 160 : 144,
        iconSide: strong ? 40 : 32,
        textGap: 4,
      ),
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => StratumEmptyStateSectionMetrics(
        minWidth: _largeMinWidth,
        height: strong ? 190 : 182,
        iconSide: 40,
        textGap: 6,
      ),
    };
  }

  static const double _largeMinWidth = 280;
  static const double _smallMinWidth = 216;
}
