/// The debug assertions a public slider runs as it builds. A release build
/// skips them, so the track beneath copes with the same states on its own.
library;

import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:meta/meta.dart';

/// Fails a debug assertion that names the number of [owner] that makes [scale]
/// unusable, or a held value of [values] that is not finite.
@internal
void assertSliderScale({
  required String owner,
  required SliderScale scale,
  required List<double> values,
}) {
  final SliderScale(:min, :max, :step) = scale;
  assert(min.isFinite, '$owner.minimum must be finite, but it is $min.');
  assert(max.isFinite, '$owner.maximum must be finite, but it is $max.');
  assert(
    min < max,
    '$owner.minimum must be below the maximum, but it is $min and the maximum '
    'is $max.',
  );
  assert(
    (max - min).isFinite,
    '$owner.maximum is too far from the minimum $min: $max.',
  );
  assert(
    step == null || (step.isFinite && step > 0),
    '$owner.step must be a finite number above 0, but it is $step.',
  );
  assert(
    values.every((value) => value.isFinite),
    '$owner.value and both range values must be finite, but they are $values.',
  );
}

/// Fails a debug assertion that names `keyStep` when a track of [owner] is
/// given one that cannot move a handle.
@internal
void assertSliderKeyStep({required String owner, required double? keyStep}) {
  assert(
    keyStep == null || (keyStep.isFinite && keyStep > 0),
    '$owner.keyStep must be a finite number above 0, but it is $keyStep.',
  );
}

/// Fails a debug assertion that names `startValue` when a range of [owner]
/// starts above its end.
@internal
void assertSliderRange({
  required String owner,
  required double start,
  required double end,
}) {
  assert(
    !(start > end),
    '$owner.startValue must not be above endValue, but they are $start and '
    '$end.',
  );
}

/// Fails a debug assertion that names `semanticLabel` when a slider of [owner]
/// has no name: [semanticLabel] is null or empty.
@internal
void assertSliderNamed({
  required String owner,
  required String? semanticLabel,
}) {
  assert(
    semanticLabel != null && semanticLabel.isNotEmpty,
    '$owner.semanticLabel must name the slider, such as "Volume", but it is '
    '${semanticLabel == null ? 'null' : 'empty'}.',
  );
}
