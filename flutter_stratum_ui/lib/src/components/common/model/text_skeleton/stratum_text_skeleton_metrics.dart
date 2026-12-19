import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_text_skeleton_metrics.freezed.dart';

/// The row height of one text skeleton font size, in logical px.
///
/// [StratumTextSkeletonMetrics.of] gives the Figma step of a font size; a
/// `copyWith` of it passed as one skeleton's `metrics` retunes that skeleton
/// alone.
@valueModel
abstract class StratumTextSkeletonMetrics with _$StratumTextSkeletonMetrics {
  const factory({
    /// The height of one line's row at the text scale of 1, which the bar
    /// sits in.
    required double rowHeight,
  }) = _StratumTextSkeletonMetrics;

  const new _();

  /// The step of [size]; `s48`, which Figma does not draw, takes the nearest
  /// drawn step by pixels, `s56`.
  static StratumTextSkeletonMetrics of(FontSize size) => switch (size) {
    FontSize.s10 => _row16,
    FontSize.s12 => _row16,
    FontSize.s14 => _row24,
    FontSize.s16 => _row24,
    FontSize.s18 => _row28,
    FontSize.s20 => _row34,
    FontSize.s24 => _row48,
    FontSize.s36 => _row48,
    FontSize.s48 => _row72,
    FontSize.s56 => _row72,
  };

  static const _row16 = StratumTextSkeletonMetrics(rowHeight: 16);

  static const _row24 = StratumTextSkeletonMetrics(rowHeight: 24);

  static const _row28 = StratumTextSkeletonMetrics(rowHeight: 28);

  static const _row34 = StratumTextSkeletonMetrics(rowHeight: 34);

  static const _row48 = StratumTextSkeletonMetrics(rowHeight: 48);

  static const _row72 = StratumTextSkeletonMetrics(rowHeight: 72);
}
