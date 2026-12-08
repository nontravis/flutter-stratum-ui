/// [value] held inside [min] and [max]; a null bound leaves that side open.
///
/// Internal: no barrel exports this file.
num clampToBounds(num value, num? min, num? max) {
  var result = value;
  if (min != null && result < min) result = min;
  if (max != null && result > max) result = max;
  return result;
}

/// [value] moved by [count] steps of [step], then held inside [min] and
/// [max]; a negative [count] steps down and a null bound leaves that side
/// open.
///
/// Total over every number: an infinite sum holds at the bound it passes
/// (or stays infinite with none), and a NaN value or step gives NaN, which
/// no bound holds. The sum keeps the decimals of [value] and [step] and no
/// more, so three steps of `0.1` from `0` give `0.3`, never
/// `0.30000000000000004`.
///
/// Internal: no barrel exports this file.
num stepBy(num value, num step, int count, num? min, num? max) {
  final moved = value + step * count;
  final places = _decimalPlaces(value) > _decimalPlaces(step)
      ? _decimalPlaces(value)
      : _decimalPlaces(step);
  final exact = moved is int || !moved.isFinite
      ? moved
      : _roundTo(moved, places);
  return clampToBounds(exact, min, max);
}

/// The most digits `toStringAsFixed` accepts.
const int _maxPlaces = 20;

num _roundTo(num value, int places) {
  if (places == 0) return value.roundToDouble();
  return double.parse(value.toStringAsFixed(places.clamp(0, _maxPlaces)));
}

/// How many digits follow the decimal point of [value] as Dart prints it,
/// reading an exponent form such as `1e-7` too.
int _decimalPlaces(num value) {
  if (value is int) return 0;
  final text = value.toString();
  final exponentAt = text.indexOf('e');
  final mantissa = exponentAt < 0 ? text : text.substring(0, exponentAt);
  final exponent = exponentAt < 0
      ? 0
      : int.parse(text.substring(exponentAt + 1));
  final point = mantissa.indexOf('.');
  final fraction = point < 0 ? 0 : mantissa.length - point - 1;
  final places = fraction - exponent;
  return places < 0 ? 0 : places;
}
