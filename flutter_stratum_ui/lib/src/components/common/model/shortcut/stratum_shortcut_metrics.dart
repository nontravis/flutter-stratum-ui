import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_shortcut_metrics.freezed.dart';

/// The lengths of one key cap step, in logical px.
///
/// [StratumShortcutMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one cap's `metrics` retunes that cap alone. The
/// cap's corner radius is not here: it follows the theme's radius tokens.
@valueModel
abstract class StratumShortcutMetrics with _$StratumShortcutMetrics {
  const factory({
    /// The cap's face height, without its depth.
    required double side,

    /// The font size of the cap's glyph.
    required double glyph,

    /// How far a raised cap sinks when pressed.
    required double depth,

    /// The side inset of a cap with more than one character.
    required double inset,
  }) = _StratumShortcutMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumShortcutMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumShortcutMetrics(
    side: 14,
    glyph: 12,
    depth: 2,
    inset: 2,
  );

  static const _medium = StratumShortcutMetrics(
    side: 18,
    glyph: 14,
    depth: 2,
    inset: 3,
  );

  static const _large = StratumShortcutMetrics(
    side: 22,
    glyph: 16,
    depth: 2,
    inset: 4,
  );
}
