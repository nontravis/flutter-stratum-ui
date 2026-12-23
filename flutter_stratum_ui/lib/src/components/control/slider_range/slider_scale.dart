import 'dart:math' as math;

import 'package:meta/meta.dart';

/// The share of a continuous scale one key step moves.
const double _kKeyShare = 1 / 100;

/// The share of a continuous scale one screen reader action moves.
const double _kActionShare = 1 / 10;

/// The decimals of a continuous value's text.
const int _kTextDecimals = 2;

/// The most decimals `toStringAsFixed` takes.
const int _kMaxDecimals = 20;

/// The rounding error of a sum on a scale, as a share of its larger end: four
/// times the gap between 1 and the next double.
const double _kRoundingError = 8.9e-16;

/// The numbers a slider picks from: [min] to [max], in whole [step]s from
/// [min] when [step] is set, with [max] always a stop.
///
/// Every answer is arithmetic on the three numbers, so a scale of millions of
/// stops costs what a short one does. Internal: no barrel exports this file.
@internal
@immutable
final class SliderScale {
  const new({required this.min, required this.max, this.step});

  // MARK: - Properties

  final double min;
  final double max;

  /// The distance between two stops; null keeps the value continuous.
  final double? step;

  /// Whether the scale has room and real numbers: [min] below [max] by a
  /// finite length, and no [step] or one above zero.
  bool get isUsable {
    final step = this.step;
    return min.isFinite &&
        (max - min).isFinite &&
        min < max &&
        (step == null || (step.isFinite && step > 0));
  }

  // MARK: - Public Methods

  /// The place of [value] from 0 at [min] to 1 at [max]; 0 when the scale is
  /// not usable.
  double fractionOf(double value) =>
      isUsable ? (_onScale(value) - min) / _span : 0;

  /// The value at [fraction] of the scale, snapped to a stop.
  double valueAt(double fraction) {
    if (!isUsable || fraction.isNaN || fraction <= 0) return min;
    return fraction >= 1 ? max : _snap(min + fraction * _span);
  }

  /// The value nearest to [value] that the scale gives from [low] to [high].
  double valueWithin(double value, double low, double high) {
    if (!isUsable) return min;
    final floor = _onScale(low);
    final ceiling = _onScale(high);
    var result = _snap(value);
    final last = _lastStop;
    if (last != null) {
      if (result > ceiling) result = _stop(_indexBelow(ceiling, last), last);
      if (result < floor) result = _stop(_indexAbove(floor, last), last);
    }
    // A bound a rounding error off a stop still holds.
    return math.max(floor, math.min(result, ceiling));
  }

  /// The value [steps] keys away from [value]: whole stops, or hundredths of
  /// a continuous scale. Negative [steps] move toward [min].
  double moved(double value, int steps) {
    if (!isUsable) return min;
    final from = _onScale(value);
    final last = _lastStop;
    if (last == null) return _onScale(from + steps * _span * _kKeyShare);
    final index = steps < 0 ? _indexAbove(from, last) : _indexBelow(from, last);
    return _stop(index + steps, last);
  }

  /// The value one screen reader action away from [value]: one stop, or a
  /// tenth of a continuous scale. [direction] is 1 to raise and -1 to lower.
  double nudged(double value, int direction) {
    if (!isUsable) return min;
    if (_lastStop != null) return moved(value, direction);
    return _onScale(_onScale(value) + direction * _span * _kActionShare);
  }

  /// Every stop from [min] to [max]; null when the value is continuous or the
  /// stops number more than [limit].
  List<double>? stopsUpTo(int limit) {
    final last = _lastStop;
    if (last == null || last >= limit) return null;
    return [for (var i = 0; i <= last.toInt(); i++) _stop(i.toDouble(), last)];
  }

  /// [value] as text: on a scale of stops, the most decimals of [min], [max],
  /// and [step]; on a continuous one, no more than two and no trailing zero.
  String textOf(double value) {
    final isStepped = _lastStop != null;
    final decimals = isStepped
        ? [min, max, step!].map(_shownDecimalsOf).reduce(math.max)
        : _kTextDecimals;
    var text = value.toStringAsFixed(decimals);
    if (!isStepped && text.contains('.') && !text.contains('e')) {
      text = text.replaceFirst(RegExp(r'\.?0+$'), '');
    }
    return double.tryParse(text) == 0 ? text.replaceFirst('-', '') : text;
  }

  // MARK: - Private Methods

  /// The fewest decimals, up to [_kMaxDecimals], that keep [number] the same
  /// number, so that `0.1 + 0.2` shows one.
  int _shownDecimalsOf(double number) {
    var decimals = 0;
    while (decimals < _kMaxDecimals &&
        !_isSameNumber(
          double.parse(number.toStringAsFixed(decimals)),
          number,
        )) {
      decimals++;
    }
    return decimals;
  }

  double get _span => max - min;

  /// How far rounding can move a number as large as the ends of the scale.
  double get _noise => math.max(min.abs(), max.abs()) * _kRoundingError;

  /// The index of the stop at [max], counting [min] as 0; null when the value
  /// is continuous. It is so too when the step or the span is so close to
  /// [_noise] that two stops could be the same double.
  double? get _lastStop {
    final step = this.step;
    if (step == null || !isUsable) return null;
    if (math.min(step, _span) <= 4 * _noise) return null;
    final steps = _span / step;
    final whole = steps.roundToDouble();
    final isWhole = whole >= 1 && _isSamePlace(_unclamped(whole), max);
    return isWhole ? whole : steps.floorToDouble() + 1;
  }

  /// Whether [a] and [b] differ by no more than rounding, so a value at one
  /// is on a stop at the other.
  bool _isSamePlace(double a, double b) =>
      (a - b).abs() <= math.max(math.min(step!, _span) * 1e-9, _noise);

  /// Whether [a] and [b] differ by no more than rounding, so one prints as the
  /// other.
  // Caps the step at 1: a place may be coarse on a long step, a number not.
  bool _isSameNumber(double a, double b) =>
      (a - b).abs() <=
      math.max(math.min(math.min(step!, _span), 1) * 1e-9, _noise);

  /// The stop at [index], rounded to the decimals of [step] and [min].
  double _stop(double index, double last) {
    if (index <= 0) return min;
    if (index >= last) return max;
    return math.min(_unclamped(index), max);
  }

  /// The number [index] steps from [min], rounded to the decimals of [step]
  /// and [min].
  double _unclamped(double index) {
    final raw = min + index * step!;
    final decimals = math.max(_decimalsOf(step!), _decimalsOf(min));
    if (decimals > _kMaxDecimals) return raw;
    return double.parse(raw.toStringAsFixed(decimals));
  }

  /// The index of the highest stop not above [value], which is on the scale.
  double _indexBelow(double value, double last) {
    if (_isSamePlace(value, max)) return last;
    final index = ((value - min) / step!).floorToDouble().clamp(0.0, last);
    bool isAbove(double stop) => stop > value && !_isSamePlace(stop, value);
    if (!isAbove(_stop(index + 1, last))) return index + 1;
    if (isAbove(_stop(index, last))) return math.max(0, index - 1);
    return index;
  }

  /// The index of the lowest stop not below [value], which is on the scale.
  double _indexAbove(double value, double last) {
    final index = _indexBelow(value, last);
    final stop = _stop(index, last);
    if (stop >= value || _isSamePlace(stop, value)) return index;
    return math.min(index + 1, last);
  }

  /// [value] kept on the scale; [min] for no number.
  double _onScale(double value) {
    if (value.isNaN || value <= min) return min;
    return value >= max ? max : value;
  }

  /// The stop nearest to [value], or [value] on the scale when continuous.
  double _snap(double value) {
    final onScale = _onScale(value);
    final last = _lastStop;
    if (last == null) return onScale;
    final index = _indexBelow(onScale, last);
    final lower = _stop(index, last);
    final upper = _stop(math.min(index + 1, last), last);
    return onScale - lower < upper - onScale ? lower : upper;
  }

  /// The decimals of [number] as its shortest text writes it, an exponent form
  /// included.
  static int _decimalsOf(double number) {
    final parts = number.toString().split('e');
    final mantissa = parts.first;
    final point = mantissa.indexOf('.');
    final written = point < 0 || mantissa.endsWith('.0')
        ? 0
        : mantissa.length - point - 1;
    final exponent = parts.length > 1 ? int.parse(parts.last) : 0;
    return math.max(0, written - exponent);
  }

  // MARK: - Equality

  @override
  bool operator ==(Object other) =>
      other is SliderScale &&
      other.min == min &&
      other.max == max &&
      other.step == step;

  @override
  int get hashCode => Object.hash(min, max, step);

  @override
  String toString() => 'SliderScale(min: $min, max: $max, step: $step)';
}
