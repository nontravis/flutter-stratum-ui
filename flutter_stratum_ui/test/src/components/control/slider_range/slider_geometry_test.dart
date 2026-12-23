import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

const _length = 200.0;
const _handle = 20.0;

SliderGeometry _geometry({
  bool isRange = false,
  bool isReversed = false,
  double length = _length,
}) => SliderGeometry(
  length: length,
  handleExtent: _handle,
  isRange: isRange,
  isReversed: isReversed,
);

void main() {
  test('a center maps back to its fraction', () {
    for (final isRange in [false, true]) {
      for (final isReversed in [false, true]) {
        final geometry = _geometry(isRange: isRange, isReversed: isReversed);
        for (final handle in SliderHandle.values) {
          for (final fraction in [0.0, 0.25, 0.5, 1.0]) {
            expect(
              geometry.fractionAt(geometry.centerOf(fraction, handle), handle),
              closeTo(fraction, 1e-9),
              reason: 'range $isRange reversed $isReversed $handle $fraction',
            );
          }
        }
      }
    }
  });

  test('a point off the track gives the nearer end', () {
    expect(_geometry().fractionAt(-50, SliderHandle.end), 0);
    expect(_geometry().fractionAt(500, SliderHandle.end), 1);
    expect(_geometry(isReversed: true).fractionAt(-50, SliderHandle.end), 1);
  });

  test('the minimum is at the far end when reversed', () {
    expect(_geometry().pointOf(0), _handle / 2);
    expect(_geometry(isReversed: true).pointOf(0), _length - _handle / 2);
  });

  test('the handle stays inside the track at both ends', () {
    for (final isRange in [false, true]) {
      for (final isReversed in [false, true]) {
        final geometry = _geometry(isRange: isRange, isReversed: isReversed);
        final handles = isRange ? SliderHandle.values : [SliderHandle.end];
        for (final handle in handles) {
          for (final fraction in [0.0, 1.0]) {
            expect(
              geometry.centerOf(fraction, handle),
              inInclusiveRange(_handle / 2, _length - _handle / 2),
              reason: 'range $isRange reversed $isReversed $handle $fraction',
            );
          }
        }
      }
    }
  });

  test('two handles on one value touch and never overlap', () {
    for (final isReversed in [false, true]) {
      final geometry = _geometry(isRange: true, isReversed: isReversed);
      for (final fraction in [0.0, 0.5, 1.0]) {
        final start = geometry.centerOf(fraction, SliderHandle.start);
        final end = geometry.centerOf(fraction, SliderHandle.end);

        expect(isReversed ? start - end : end - start, _handle);
      }
    }
  });

  test('the nearer handle takes the point', () {
    for (final isReversed in [false, true]) {
      final geometry = _geometry(isRange: true, isReversed: isReversed);
      SliderHandle nearerTo(double fraction) =>
          geometry.nearerTo(geometry.pointOf(fraction), start: 0.2, end: 0.8);

      expect(nearerTo(0), SliderHandle.start);
      expect(nearerTo(0.4), SliderHandle.start);
      expect(nearerTo(0.6), SliderHandle.end);
      expect(nearerTo(1), SliderHandle.end);
    }
  });

  test('the end handle takes a point both handles are as far from', () {
    for (final isReversed in [false, true]) {
      final geometry = _geometry(isRange: true, isReversed: isReversed);

      expect(
        geometry.nearerTo(geometry.pointOf(0.5), start: 0.2, end: 0.8),
        SliderHandle.end,
        reason: 'reversed $isReversed',
      );
    }
  });

  test('two handles on one value give the one on the side of the move', () {
    for (final isReversed in [false, true]) {
      final geometry = _geometry(isRange: true, isReversed: isReversed);
      final shared = geometry.pointOf(0.5);
      // The screen direction that leads to the maximum.
      final up = isReversed ? -1.0 : 1.0;
      SliderHandle nearerTo(double offset, [double direction = 0]) =>
          geometry.nearerTo(offset, start: 0.5, end: 0.5, direction: direction);

      expect(nearerTo(shared, up), SliderHandle.end);
      expect(nearerTo(shared, -up), SliderHandle.start);
      // The move decides over the side the pointer is on.
      expect(nearerTo(shared - 5 * up, up), SliderHandle.end);
      expect(nearerTo(shared + 5 * up, -up), SliderHandle.start);
      // With no move, the side of the point decides.
      expect(nearerTo(shared + 5 * up), SliderHandle.end);
      expect(nearerTo(shared - 5 * up), SliderHandle.start);
      expect(nearerTo(shared), SliderHandle.end);
    }
  });

  test('a one-value slider has only its end handle', () {
    expect(
      _geometry().nearerTo(0, start: 0.5, end: 0.5, direction: -1),
      SliderHandle.end,
    );
  });

  test(
    'a track shorter than its handles gives the lowest value and no NaN',
    () {
      for (final length in [0.0, 10.0, 30.0]) {
        for (final isRange in [false, true]) {
          for (final isReversed in [false, true]) {
            final geometry = _geometry(
              length: length,
              isRange: isRange,
              isReversed: isReversed,
            );
            if (length > (isRange ? _handle * 2 : _handle)) continue;

            for (final handle in SliderHandle.values) {
              expect(geometry.fractionAt(5, handle), 0);
              expect(geometry.centerOf(1, handle).isFinite, isTrue);
            }
            expect(geometry.pointOf(1).isFinite, isTrue);
          }
        }
      }
    },
  );
}
