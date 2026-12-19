import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_link_text_metrics.freezed.dart';

/// The lengths of one link text size.
///
/// [StratumLinkTextMetrics.of] gives the Figma size of a widget size; a
/// `copyWith` of it passed as one link's `metrics` retunes that link alone.
/// The gap between the text and the outside-link icon is not here: it
/// follows the theme's space tokens.
@valueModel
abstract class StratumLinkTextMetrics with _$StratumLinkTextMetrics {
  const factory({
    /// The named text size of the link's words.
    required FontSize textSize,

    /// The side of the outside-link icon in logical px.
    required double iconSize,
  }) = _StratumLinkTextMetrics;

  const new _();

  /// The size of [size]; the undrawn sizes take the nearest drawn size, the
  /// smaller on a tie.
  static StratumLinkTextMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _medium,
    WidgetSize.huge => _medium,
    WidgetSize.extraHuge => _medium,
  };

  static const _small = StratumLinkTextMetrics(
    textSize: FontSize.s12,
    iconSize: 12,
  );

  static const _medium = StratumLinkTextMetrics(
    textSize: FontSize.s14,
    iconSize: 16,
  );
}
