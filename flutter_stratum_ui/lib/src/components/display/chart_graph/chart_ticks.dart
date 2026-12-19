import 'dart:math' as math;
import 'dart:ui';

import 'package:intl/intl.dart';

/// The mantissas of a "nice" step: 1, 2, or 5 times a power of ten.
const List<int> _niceMantissas = [1, 2, 5];

/// Returns the y ticks of a chart whose values run from [min] to [max],
/// lowest first, aiming at [count] ticks.
///
/// Ticks are whole "nice" steps (1, 2, or 5 times a power of ten) that always
/// include zero. Values below zero mirror the range about zero, so the ticks
/// run from the negative of the last tick to it. A range with no length above
/// zero, such as equal values or all zeros, still gets ticks.
///
/// A range whose steps are not finite nonzero doubles, such as one reaching
/// the largest finite double, gets only its ends and zero.
///
/// Internal: no barrel exports this file.
List<num> chartTicks(num min, num max, int count) {
  final mirrored = min < 0;
  final top = mirrored ? math.max(min.abs(), max.abs()) : max;
  final reach = top > 0 ? top.toDouble() : 1.0;
  final sides = mirrored ? 2 : 1;
  final target = math.max(count, 2);
  final raw = reach / math.max(1.0, (target - 1) / sides);
  final power = (math.log(raw) / math.ln10).floor();

  _Step? best;
  var bestGap = double.infinity;
  for (var exponent = power - 1; exponent <= power + 1; exponent++) {
    for (final mantissa in _niceMantissas) {
      final step = _Step(mantissa, exponent);
      if (!step.isUsable) continue;
      final ticks = step.intervalsFor(reach) * sides + 1;
      final gap = (ticks - target).abs().toDouble();
      if (gap < bestGap || (gap == bestGap && step.size < best!.size)) {
        best = step;
        bestGap = gap;
      }
    }
  }
  final ends = [if (mirrored) -reach, 0, reach];
  if (best == null) return ends;
  final intervals = best.intervalsFor(reach);
  final ticks = [
    for (var i = mirrored ? -intervals : 0; i <= intervals; i++) best.at(i),
  ];
  return ticks.every((tick) => tick.isFinite) ? ticks : ends;
}

/// How many steps rounding can leave a run short of its range.
const int _maxFixes = 4;

/// One step of a tick run: [mantissa] times ten to the [exponent].
class _Step {
  const new(this.mantissa, this.exponent);

  final int mantissa;
  final int exponent;

  double get size => at(1);

  /// Whether the step is a finite size above zero, so a run of it can reach a
  /// finite range.
  bool get isUsable => size.isFinite && size > 0;

  /// The tick [index] steps from zero, a whole number of steps over a power
  /// of ten so no run carries a float error such as 0.30000000000000004.
  double at(int index) {
    final whole = index * mantissa;
    return exponent >= 0
        ? whole * math.pow(10.0, exponent).toDouble()
        : whole / math.pow(10.0, -exponent).toDouble();
  }

  /// How many steps reach [reach] from zero.
  int intervalsFor(double reach) {
    var intervals = (reach / size).ceil();
    while (intervals > 1 && at(intervals - 1) >= reach) {
      intervals--;
    }
    for (var fixes = 0; fixes < _maxFixes && at(intervals) < reach; fixes++) {
      intervals++;
    }
    return intervals;
  }
}

/// The largest magnitude below which every whole double is an exact int.
const double _wholeLimit = 9007199254740992;

/// Returns a function that words a value as the text a chart shows and reads:
/// [formatValue]'s text when given, else the decimal pattern of [locale] with
/// thousands separators.
///
/// The number format is built once, so a caller wording many values builds it
/// once. A whole value reaches [formatValue] as an int, so `'$value kg'` reads
/// `2 kg`, never `2.0 kg`.
String Function(num value) chartValueFormatter(
  Locale locale,
  String Function(num value)? formatValue,
) {
  final format = formatValue == null
      ? NumberFormat.decimalPattern(locale.toLanguageTag())
      : null;
  return (value) {
    final whole = value is double && value.abs() < _wholeLimit && value % 1 == 0
        ? value.toInt()
        : value;
    return formatValue != null ? formatValue(whole) : format!.format(whole);
  };
}

/// Returns [value] worded by [chartValueFormatter].
String chartValueText(
  num value,
  Locale locale,
  String Function(num value)? formatValue,
) => chartValueFormatter(locale, formatValue)(value);
