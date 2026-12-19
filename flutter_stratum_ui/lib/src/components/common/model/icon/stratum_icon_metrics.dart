import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_icon_metrics.freezed.dart';

/// The lengths of one icon tile step, in logical px.
///
/// [StratumIconMetrics.of] gives the Figma step of a widget size; a `copyWith`
/// of it passed as one icon's `metrics` retunes that icon alone. The corner
/// radius is not here: it follows the theme's radius token of the step.
@valueModel
abstract class StratumIconMetrics with _$StratumIconMetrics {
  const factory({
    /// The side of the box, and of a ghost glyph.
    required double side,

    /// The side of a glyph inside a subtle or filled tile.
    required double tileGlyph,

    /// The font size of a ghost emoji.
    required double ghostEmoji,

    /// The font size of an emoji inside a subtle or filled tile.
    required double tileEmoji,

    /// The space between a tile's edge and its content.
    required double padding,
  }) = _StratumIconMetrics;

  const new _();

  /// The steps the icon draws, ascending.
  static const List<WidgetSize> drawnSteps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
  ];

  /// The step of [size]; the undrawn extra tiny and tiny sizes take the small
  /// step and the undrawn extra huge size takes the huge step.
  static StratumIconMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _huge,
  };

  static const _small = StratumIconMetrics(
    side: 16,
    tileGlyph: 12,
    ghostEmoji: 14,
    tileEmoji: 12,
    padding: 2,
  );

  static const _medium = StratumIconMetrics(
    side: 24,
    tileGlyph: 16,
    ghostEmoji: 20,
    tileEmoji: 16,
    padding: 4,
  );

  static const _large = StratumIconMetrics(
    side: 32,
    tileGlyph: 24,
    ghostEmoji: 28,
    tileEmoji: 24,
    padding: 4,
  );

  static const _huge = StratumIconMetrics(
    side: 40,
    tileGlyph: 24,
    ghostEmoji: 32,
    tileEmoji: 24,
    padding: 8,
  );
}
