import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_scrollbar_metrics.freezed.dart';

/// The scrollbar's own values for one look, as its Figma set draws them.
///
/// Sizes are in logical px, for a vertical bar; a horizontal bar swaps its
/// axes. [StratumScrollbarMetrics.of] gives the values of a look.
@valueModel
abstract class StratumScrollbarMetrics with _$StratumScrollbarMetrics {
  const factory({
    /// The bar's thickness across the scroll axis.
    required double barThickness,

    /// The space between the bar's edge and the thumb across the scroll axis.
    required double crossPadding,

    /// The space between the bar's end and the thumb along the scroll axis.
    required double mainPadding,

    /// The thumb's thickness at rest.
    required double thumbThickness,

    /// The thumb's thickness while the pointer is over the bar or drags it.
    required double hoverThumbThickness,

    /// The thumb's corner radius.
    required double thumbRadius,

    /// The thumb's color at rest; null reads the theme's scrollbar color.
    Color? thumbColor,

    /// The track's fill; null draws none.
    Color? trackColor,

    /// The hairline along the bar's content side; null draws none.
    Color? borderColor,

    /// The length along the scroll axis of an arrow button at each end; 0
    /// draws no buttons.
    @Default(0.0) double buttonLength,

    /// The arrow glyph's size across the scroll axis.
    @Default(0.0) double arrowWidth,

    /// The arrow glyph's size along the scroll axis.
    @Default(0.0) double arrowHeight,

    /// The arrow glyph's color.
    Color? arrowColor,

    /// How far one arrow press scrolls.
    @Default(40.0) double arrowStep,

    /// How long a held arrow waits before it repeats its step.
    @Default(Duration(milliseconds: 400)) Duration arrowRepeatDelay,

    /// The time between repeated steps of a held arrow.
    @Default(Duration(milliseconds: 50)) Duration arrowRepeatInterval,

    /// How far the thumb color moves toward full contrast while hovered.
    @Default(0.25) double hoverEmphasis,

    /// How far the thumb color moves toward full contrast while dragged.
    @Default(0.5) double dragEmphasis,
  }) = _StratumScrollbarMetrics;

  const new _();

  /// The values of [look].
  static StratumScrollbarMetrics of(StratumScrollbarLook look) =>
      switch (look) {
        StratumScrollbarLook.custom => _custom,
        StratumScrollbarLook.macOs => _macOs,
        StratumScrollbarLook.windows => _windows,
      };

  static const _custom = StratumScrollbarMetrics(
    barThickness: 8,
    crossPadding: 2,
    mainPadding: 2,
    thumbThickness: 4,
    hoverThumbThickness: 6,
    thumbRadius: 3,
  );

  static const _macOs = StratumScrollbarMetrics(
    barThickness: 15,
    crossPadding: 2,
    mainPadding: 3,
    thumbThickness: 11,
    hoverThumbThickness: 13,
    thumbRadius: 11,
    thumbColor: Color(0x3D000000),
    borderColor: Color(0xFFDEDEDE),
  );

  static const _windows = StratumScrollbarMetrics(
    barThickness: 16,
    crossPadding: 0,
    mainPadding: 0,
    thumbThickness: 16,
    hoverThumbThickness: 16,
    thumbRadius: 0,
    thumbColor: Color(0xFFC1C1C1),
    trackColor: Color(0xFFF1F1F1),
    buttonLength: 18,
    arrowWidth: 10,
    arrowHeight: 5,
    arrowColor: Color(0xFF505050),
  );
}
