import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_asserts.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_scale.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/assertion_matchers.dart';

const _owner = 'StratumSlider';

void _scale({
  double min = 0,
  double max = 100,
  double? step,
  List<double> values = const [50],
}) => assertSliderScale(
  owner: _owner,
  scale: SliderScale(min: min, max: max, step: step),
  values: values,
);

void main() {
  test('a minimum that is not below the maximum stops a debug build', () {
    final names = throwsAssertionNaming('$_owner.minimum');

    expect(() => _scale(min: 100, max: 100), names);
    expect(() => _scale(min: 101, max: 100), names);
  });

  test('a step of zero or below stops a debug build', () {
    final names = throwsAssertionNaming('$_owner.step');

    expect(() => _scale(step: 0), names);
    expect(() => _scale(step: -1), names);
  });

  test('a number that is not finite stops a debug build', () {
    for (final number in [double.nan, double.infinity]) {
      expect(
        () => _scale(min: number),
        throwsAssertionNaming('$_owner.minimum'),
      );
      expect(
        () => _scale(max: number),
        throwsAssertionNaming('$_owner.maximum'),
      );
      expect(() => _scale(step: number), throwsAssertionNaming('$_owner.step'));
      expect(
        () => _scale(values: [1, number]),
        throwsAssertionNaming('$_owner.value'),
      );
    }
  });

  test('a scale too long to hold its length stops a debug build', () {
    expect(
      () => _scale(min: -double.maxFinite, max: double.maxFinite),
      throwsAssertionNaming('$_owner.maximum'),
    );
  });

  test('a usable scale passes', () {
    expect(_scale, returnsNormally);
    expect(() => _scale(step: 30, values: [0, 100]), returnsNormally);
  });

  test('a start value above the end value stops a debug build', () {
    expect(
      () => assertSliderRange(owner: _owner, start: 80, end: 20),
      throwsAssertionNaming('$_owner.startValue'),
    );
  });

  test('equal range values pass', () {
    expect(
      () => assertSliderRange(owner: _owner, start: 20, end: 20),
      returnsNormally,
    );
  });

  test('a slider with no name, or an empty one, stops a debug build', () {
    final names = throwsAssertionNaming('$_owner.semanticLabel');

    expect(() => assertSliderNamed(owner: _owner, semanticLabel: null), names);
    expect(() => assertSliderNamed(owner: _owner, semanticLabel: ''), names);
    expect(
      () => assertSliderNamed(owner: _owner, semanticLabel: null, label: ''),
      names,
    );
    expect(
      () =>
          assertSliderNamed(owner: _owner, semanticLabel: '', label: 'Volume'),
      names,
    );
  });

  test('a label alone or a semantic label alone names the slider', () {
    expect(
      () => assertSliderNamed(
        owner: _owner,
        semanticLabel: null,
        label: 'Volume',
      ),
      returnsNormally,
    );
    expect(
      () => assertSliderNamed(owner: _owner, semanticLabel: 'Volume'),
      returnsNormally,
    );
  });
}
