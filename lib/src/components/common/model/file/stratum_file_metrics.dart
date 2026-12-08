import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_file_metrics.freezed.dart';

/// The lengths of one file step, in logical px, and the form it draws.
///
/// [StratumFileMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one file's `metrics` retunes that file alone.
/// What Figma binds to a theme token is not here: the gap follows the
/// theme's space tokens and the name its type scale.
@valueModel
abstract class StratumFileMetrics with _$StratumFileMetrics {
  const factory({
    /// The tile's narrowest width at the large step; at the small step, the
    /// kind glyph's width.
    required double markWidth,

    /// The tile's height at the large step; at the small step, the kind
    /// glyph's height. The glyph draws at the shorter of the two.
    required double markHeight,

    /// Whether the mark is the kind's glyph alone, with no tile, and the name
    /// takes the small text.
    required bool isGlyphOnly,
  }) = _StratumFileMetrics;

  const new _();

  /// The step of [size]: the small step for the three smallest sizes, the
  /// large step for the rest.
  static StratumFileMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _large,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumFileMetrics(
    markWidth: 20,
    markHeight: 20,
    isGlyphOnly: true,
  );

  static const _large = StratumFileMetrics(
    markWidth: 32,
    markHeight: 40,
    isGlyphOnly: false,
  );
}
