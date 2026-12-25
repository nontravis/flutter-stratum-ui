import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/slider_fractions.freezed.dart';

/// The fractions of the scale the two handles stand at; the start one is
/// 0 on a one-value track.
///
/// Internal: no barrel exports this file.
@internal
@valueModel
class SliderFractions with _$SliderFractions {
  const new({required this.start, required this.end});

  final double start;
  final double end;
}
