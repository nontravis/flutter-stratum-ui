import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart'
    show SvgExpansionCounter, svgEventsPerClockCheck, svgSliceBudget, svgUrlIds;
import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_text.dart'
    show SvgKeyHash, maxSvgTransformLength;
import 'package:xml/xml_events.dart';

/// The smallest positive `stroke-dasharray` value an svg file of an installed
/// zip may hold: 2^-20.
///
/// A smaller step makes the renderer cut a dashed shape into more pieces than
/// it can finish.
const double minSvgDashValue = 1 / 1048576;

/// The renderer's pixels per point, 96 per 72.
const double _pointsToPixels = 96 / 72;

/// The renderer's default font size and x-height, which scale `em`, `rem`, and
/// `ex`.
const double _fontSize = 14;
const double _xHeight = _fontSize / 2;

/// Reads [raw] as a number as the renderer does: the first `rem`, `em`, `ex`,
/// `px`, `pt`, and `%` come off before the parse, then the unit scales it.
///
/// Returns null where the renderer throws: a text that is not a number, or a
/// `%` when [percentageRef] is null or infinite. The renderer's `double.parse`
/// also reads `NaN`, `Infinity`, and `1e400`, so does this.
double? readSvgNumber(String raw, {double? percentageRef}) {
  // A plain number holds no unit text, so the renderer reads it unscaled; this
  // skips the string copies the unit reads make.
  final plain = double.tryParse(raw);
  if (plain != null) return plain;
  if (raw.trim().endsWith('%')) {
    if (percentageRef == null || percentageRef.isInfinite) return null;
    final percent = _parse(raw);
    return percent == null ? null : (percent / 100) * percentageRef;
  }
  final value = _parse(raw);
  return value == null ? null : value * _unitOf(raw).factor;
}

double? _parse(String raw) => double.tryParse(
  raw
      .replaceFirst('rem', '')
      .replaceFirst('em', '')
      .replaceFirst('ex', '')
      .replaceFirst('px', '')
      .replaceFirst('pt', '')
      .replaceFirst('%', '')
      .trim(),
);

/// The unit the renderer scales [raw] by, and whether it is font-relative.
///
/// The renderer reads `pt`, then `rem` or `em`, then `ex`; a `%` is read before
/// any of them and takes no unit.
({double factor, bool isFontRelative}) _unitOf(String raw) {
  if (raw.trim().endsWith('%')) return (factor: 1, isFontRelative: false);
  if (raw.contains('pt')) {
    return (factor: _pointsToPixels, isFontRelative: false);
  }
  if (raw.contains('rem') || raw.contains('em')) {
    return (factor: _fontSize, isFontRelative: true);
  }
  if (raw.contains('ex')) return (factor: _xHeight, isFontRelative: true);
  return (factor: 1, isFontRelative: false);
}

/// Reads a `stroke-dasharray` value as the renderer does.
///
/// Returns null for an empty [raw] or a part the renderer cannot read, and an
/// empty list for `none`. Zeros stay in the list. `isFontRelative` is true when
/// any part is written in `em`, `ex`, or `rem`.
({List<double> values, bool isFontRelative})? readSvgDashValues(String raw) {
  if (raw.isEmpty) return null;
  if (raw == 'none') return (values: const <double>[], isFontRelative: false);
  final values = <double>[];
  var isFontRelative = false;
  for (final part in _dashParts(raw)) {
    final plain = double.tryParse(part);
    if (plain != null) {
      values.add(plain);
      continue;
    }
    final value = readSvgNumber(part);
    if (value == null) return null;
    values.add(value);
    isFontRelative = isFontRelative || _unitOf(part).isFontRelative;
  }
  return (values: values, isFontRelative: isFontRelative);
}

/// Splits a dash list on each run of spaces and commas, as the renderer's
/// `[ ,]+` split does, a leading or trailing run giving an empty part; one
/// pass, where the regular expression costs about 20 ms on 128 KiB.
List<String> _dashParts(String raw) {
  final parts = <String>[];
  var start = 0;
  var at = 0;
  while (at < raw.length) {
    if (!_isDashSeparator(raw.codeUnitAt(at))) {
      at++;
      continue;
    }
    parts.add(raw.substring(start, at));
    while (at < raw.length && _isDashSeparator(raw.codeUnitAt(at))) {
      at++;
    }
    start = at;
  }
  parts.add(raw.substring(start));
  return parts;
}

bool _isDashSeparator(int unit) => unit == _space || unit == _comma;

/// The farthest a shape the renderer dashes may reach from the origin, on
/// either axis after its transforms: 2^24.
///
/// The renderer may never finish dashing a shape that lies farther out.
const double maxSvgDashReach = 16777216;

/// The elements the renderer dashes; never `text`.
const Set<String> _dashedShapes = {
  'circle',
  'ellipse',
  'line',
  'path',
  'polygon',
  'polyline',
  'rect',
};

/// The id the renderer keys an element that holds no id by.
const String _noIdKey = 'null';

/// The value the renderer drops, as if the attribute were absent.
const String _inheritValue = 'inherit';

final RegExp _viewBoxSeparator = RegExp('[ ,]+');

/// A path data number may not start with any other character.
const int _plus = 0x2B;
const int _minus = 0x2D;
const int _period = 0x2E;
const int _comma = 0x2C;
const int _digitZero = 0x30;
const int _digitOne = 0x31;
const int _digitNine = 0x39;
const int _lowerE = 0x65;
const int _upperE = 0x45;
const int _lowerX = 0x78;
const int _lowerM = 0x6D;
const int _space = 0x20;
const int _lineFeed = 0x0A;
const int _tab = 0x09;
const int _carriageReturn = 0x0D;
const int _formFeed = 0x0C;

/// The upper-case path commands; the lower case of each is relative.
const int _moveTo = 0x4D;
const int _lineTo = 0x4C;
const int _horizontalTo = 0x48;
const int _verticalTo = 0x56;
const int _close = 0x5A;
const int _cubicTo = 0x43;
const int _smoothCubicTo = 0x53;
const int _quadraticTo = 0x51;
const int _smoothQuadraticTo = 0x54;
const int _arcTo = 0x41;

/// The bit that turns an upper-case ASCII letter into its lower case.
const int _lowerCaseBit = 0x20;

/// The exponents the renderer's path parser accepts.
const int _minExponent = -37;
const int _maxExponent = 38;

/// How far past the radius of the ellipse an arc lies on, its control points
/// may reach from its end points: the center lies within one radius, and a
/// control point within about 1.15 radii of the center.
const double _arcReachInRadii = 3;

/// The relaxation rounds after which a bound that still grows reads as past.
///
/// The rounds visit nodes in an order where each context comes before what it
/// draws, so a file with no reference cycle settles in one round; only a cycle
/// the renderer cuts keeps a bound growing.
const int _maxRounds = 64;

/// The elements the renderer opens a group for, which draws what they hold;
/// any other element's children draw in the group around it.
const Set<String> _groupElements = {
  'svg',
  'g',
  'a',
  'defs',
  'text',
  'tspan',
  'symbol',
  'mask',
  'pattern',
};

/// The groups the renderer draws only where an id names them, never in place,
/// so they take no list from the group around them.
const Set<String> _unplacedGroups = {'defs', 'symbol', 'mask', 'pattern'};

/// The placed elements that keep their own dash list over the list of a
/// `<use>` naming them, as the renderer's groups do; a `<use>` counts, since
/// the renderer names the group it wraps its target in. A nested `<svg>`,
/// whose shapes the renderer draws neither in place nor where a `<use>` names
/// it, is not one: it takes both readings.
const Set<String> _keepingGroups = {'g', 'a', 'text', 'tspan', 'use'};

/// The elements whose filter offset the renderer applies before their own
/// transform.
const Set<String> _textElements = {'text', 'tspan'};

/// The path commands the renderer reads.
final Set<int> _commands = 'MmLlHhVvZzCcSsQqTtAa'.codeUnits.toSet();

/// The most dash work an svg file of an installed zip may make, in units.
///
/// A unit is one dash boundary the renderer emits, one path command, or one
/// call's share of the pieces it cuts a curve into to measure it; past this
/// count its parse may take seconds.
const int maxSvgDashWork = 65536;

/// The weight that stands for any count past [maxSvgDashWork].
const int _pastWork = maxSvgDashWork + 1;

/// The renderer's control point distance, per radius, for a quarter of an
/// oval.
const double _ovalMagic = 0.551915024494;

/// How far a control point of a curve may lie from its chord before the
/// renderer cuts the curve in half to measure it.
const double _flatness = 1.5;

/// The pieces of a measured curve that count one unit.
const double _piecesPerUnit = 16;

/// The cubics the renderer builds from one arc, at most: each covers at most a
/// quarter turn and a little more.
const int _arcCubics = 4;

/// The fixed units of one arc command: one per cubic it may become.
const int _arcCommandUnits = 4;

/// The fixed units of an oval: a move, four quarter cubics, and a close.
const int _ovalUnits = 6;

/// The fixed units of a rectangle: a move, three lines, and a close; and of a
/// rounded one: a move, four lines, four quarter cubics, and a close.
const int _rectUnits = 5;
const int _roundedRectUnits = 10;

/// The fixed units of a `line`: a move and a line.
const int _lineUnits = 2;

/// The largest radius, and the inverse of the smallest, of an arc the check
/// trusts the renderer to build cubics for: the renderer maps an arc through a
/// float32 matrix, whose radius or inverse past about 1.4e45 rounds to 0 and
/// drops the arc; this keeps both normal float32 values.
const double _arcRadiusRange = 1e30;

/// How far, per unit of an arc's end points' distance from the origin plus
/// its larger corrected radius, the cubics the renderer builds for it may
/// start and end from its end points: 2^-20. Its float32 matrix leaves at most
/// about 2.54 * 2^-24; this sits six times above that.
const double _arcGapInCoordinates = 1 / 1048576;

/// How much the renderer's float32 arc matrix may stretch a length past the
/// larger corrected radius.
const double _arcStretchSlack = 1 + 1 / 1048576;

/// The most an arc cubic the renderer builds turns, in radians: it cuts an
/// arc into cubics of at most a quarter turn plus 0.001.
const double _cubicTurn = math.pi / 2 + 0.001;

/// The shortest chord, per unit of its end points' distance from the origin,
/// of an arc the check trusts the renderer to build cubics for: far above the
/// rounding of a double.
const double _arcChordInCoordinates = 1e-9;

/// The shortest chord, per unit of the larger corrected radius, of an arc the
/// check trusts the renderer to build cubics for. Below about 4.4e-16 the
/// renderer's two end angles round to one and it builds no cubic and no line;
/// this sits far above that.
const double _arcChordInRadii = 1e-12;

/// How long each leg of an arc cubic's control polygon may be, per larger
/// radius: a quarter turn's middle leg is about 0.634 of it, its outer legs
/// about 0.552.
const double _arcLegInRadii = 2 / 3;

/// How far an arc cubic's control point may lie from its chord's third point,
/// per larger radius: one leg from its end point, plus a third of a chord no
/// longer than the diameter.
const double _arcDeviationInRadii = _arcLegInRadii + 2 / 3;

/// The renderer moves at most this many times a cubic's longest control leg
/// along it, whatever its speed.
const double _cubicSpeedInLegs = 3;

/// The numbers kept per cubic: its distance, its deviation, and its lag.
const int _cubicFields = 3;

/// The segments of one shape weighed per resolution step.
const int _segmentsPerStep = 64;

double _upper(double value) => value.isNaN ? double.infinity : value;

/// What a node of [SvgDashCounter] is.
enum _Node {
  element,
  use,

  /// The elements one `<use>` or `url(#id)` id names, drawn unchanged.
  reference,
}

/// The phases of [SvgDashCounter.resolveSteps], in order.
enum _Phase { link, indexing, dash, stroke, relevance, order, reach, weigh }

/// How an element takes the dash list a context hands it, as the renderer
/// applies its attributes.
enum _ListRule {
  /// A shape: a `<use>` naming it replaces its own list; any other context's
  /// list applies only when it sets none.
  shape,

  /// A group: it keeps its own list over every context's.
  group,

  /// A group drawn only where an id names it: it keeps its own list, and
  /// takes none from the group around it.
  unplaced,

  /// Any other element: the union of the shape and group readings.
  other,
}

/// What an element sets its `stroke`, `stroke-width`, or `stroke-dasharray`
/// to, each one bit of the set of what may reach a shape: nothing, so it takes
/// its context's; a value the renderer strokes or dashes nothing with, `none`
/// or a width of 0; or any other value, one the renderer may not read
/// included. A dash list of zeros counts as nothing, as the renderer reads it.
const int _unsetBit = 1;
const int _offBit = 2;
const int _onBit = 4;

/// An upper bound on how far an affine transform moves a point: the largest
/// row sum of absolute values of its matrix, and its larger absolute
/// translation; and on how much it stretches a length: [norm].
final class _Stretch {
  const new(this.scale, this.shift, {this.norm = 1});

  static const _Stretch identity = _Stretch(1, 0);
  static const _Stretch unbounded = _Stretch(
    double.infinity,
    double.infinity,
    norm: double.infinity,
  );

  final double scale;
  final double shift;

  /// The product of the largest singular values of the matrices composed, 1
  /// for a matrix that moves only.
  final double norm;

  /// The bound of this transform applied after [inner].
  _Stretch then(_Stretch inner) => _Stretch(
    _product(scale, inner.scale),
    _upper(shift + _product(scale, inner.shift)),
    norm: _product(norm, inner.norm),
  );
}

/// What one shape gives the renderer to dash, as bounds: its reach, its fixed
/// units, and for each line its length, for each cubic how far the renderer
/// moves along it and how far its controls lie from its chord, before any
/// transform.
final class _Geometry {
  double extent = 0;
  int fixed = 0;
  final List<double> _lines = [];
  final List<double> _cubics = [];
  double _lag = 0;
  double _gap = 0;

  int get segmentCount => _lines.length + _cubics.length ~/ _cubicFields;

  /// Adds a line of [length], from a start up to the gap recorded before it
  /// away from where it is read to start.
  void addLine(double length) {
    _lines.add(_upper(length + _gap));
    _gap = 0;
  }

  void addLineBetween(double x0, double y0, double x1, double y1) =>
      addLine(_distance(x0, y0, x1, y1));

  /// Records that the renderer may measure the next cubic from a point up to
  /// [gap] away from its start, under a dash list that holds a 0.
  ///
  /// With nothing left of the current dash, at the start of a list whose
  /// first value is 0 or after a line that ends on a boundary followed by two
  /// zeros, the renderer skips each later line without moving its point.
  void lagBy(double gap) => _lag = gap;

  /// Records that the renderer may start the next segment up to [gap] further
  /// from where it is read to start, under any dash list.
  void gapBy(double gap) => _gap = _upper(_gap + gap);

  /// Drops the gap recorded: the renderer starts a subpath at its move.
  void clearGap() => _gap = 0;

  /// Adds a cubic the renderer moves at most [distance] along, whose controls
  /// lie at most [deviation] from its chord, with the lag recorded before it;
  /// the gap recorded before it lengthens its first leg and moves its chord.
  void addCubic({required double distance, required double deviation}) {
    _cubics
      ..add(_upper(distance + _cubicSpeedInLegs * _gap))
      ..add(_upper(deviation + _gap))
      ..add(_lag);
    _lag = 0;
    _gap = 0;
  }

  /// Adds the cubic from ([x0], [y0]) to ([x3], [y3]) with controls ([x1],
  /// [y1]) and ([x2], [y2]), deviating as the renderer measures it: each
  /// control from the point a third of the chord from its end.
  void addCubicThrough(
    double x0,
    double y0,
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) {
    final leg = math.max(
      math.max(_distance(x0, y0, x1, y1), _distance(x1, y1, x2, y2)),
      _distance(x2, y2, x3, y3),
    );
    final deviation = math.max(
      _distance(x1, y1, (2 * x0 + x3) / 3, (2 * y0 + y3) / 3),
      _distance(x2, y2, (x0 + 2 * x3) / 3, (y0 + 2 * y3) / 3),
    );
    addCubic(distance: _cubicSpeedInLegs * leg, deviation: deviation);
  }

  /// Adds the four quarter cubics the renderer builds for an oval or a
  /// rounded corner of radii [rx] and [ry].
  void addQuarters(double rx, double ry) {
    final leg = math.max(
      _ovalMagic * math.max(rx, ry),
      (1 - _ovalMagic) * _distance(0, 0, rx, ry),
    );
    final deviation = math.max(
      _distance(0, 0, (_ovalMagic - 1 / 3) * rx, ry / 3),
      _distance(0, 0, rx / 3, (_ovalMagic - 1 / 3) * ry),
    );
    for (var quarter = 0; quarter < 4; quarter++) {
      addCubic(distance: _cubicSpeedInLegs * leg, deviation: deviation);
    }
  }

  /// The units segment [index] costs when a transform stretches lengths by at
  /// most [norm] and the dash list has [values] boundaries per [period]: its
  /// boundaries, and for a cubic one unit per 16 pieces per measuring call,
  /// measured from up to its lag before its start when the list [hasZero].
  double workOf(
    int index, {
    required double norm,
    required double period,
    required int values,
    required bool hasZero,
  }) {
    if (index < _lines.length) {
      return values * _periods(_lines[index], norm, period).ceilToDouble();
    }
    // A lag moves the start, so each leg and the deviation grow by at most it.
    final at = _cubicFields * (index - _lines.length);
    final lag = hasZero ? _cubics[at + 2] : 0.0;
    final distance = _upper(_cubics[at] + _cubicSpeedInLegs * lag);
    final periods = _periods(distance, norm, period);
    final boundaries = values * periods.ceilToDouble();
    final calls = values * (periods.floorToDouble() + 1) + 1;
    final deviation = _upper(_cubics[at + 1] + lag);
    return boundaries + calls * _measureUnits(_product(deviation, norm));
  }

  static double _periods(double distance, double norm, double period) {
    // A period that is not a positive finite number moves no boundary.
    final hasPeriod = period > 0 && period.isFinite;
    return hasPeriod ? _product(distance, norm) / period : 0.0;
  }
}

double _distance(double x0, double y0, double x1, double y1) =>
    _hypot(x1 - x0, y1 - y0);

/// `sqrt(a² + b² + c² + d²)`, scaled by the largest part so no square of a
/// nonzero part underflows to 0 or overflows; infinite when not finite.
double _hypot(double a, double b, [double c = 0, double d = 0]) {
  final largest = math.max(
    math.max(a.abs(), b.abs()),
    math.max(c.abs(), d.abs()),
  );
  if (largest == 0) return 0;
  if (!largest.isFinite) return double.infinity;
  double square(double part) => (part / largest) * (part / largest);
  final sum = square(a) + square(b) + square(c) + square(d);
  return _upper(largest * math.sqrt(sum));
}

/// The smallest normal double. A product of two nonzero bounds below it has
/// lost its size, though the renderer, multiplying in another order, may keep
/// it in range.
const double _minNormal = 2.2250738585072014e-308;

/// The product of two bounds [a] and [b]: infinite when it is NaN, or when it
/// falls below [_minNormal] from two nonzero operands both below 1, which
/// only an order of multiplying the renderer may avoid makes; an operand of 1
/// or more shrinks nothing, in any order.
double _product(double a, double b) {
  final value = a * b;
  final isShrinking = a != 0 && b != 0 && a.abs() < 1 && b.abs() < 1;
  if (isShrinking && !(value.abs() >= _minNormal)) return double.infinity;
  return _upper(value);
}

/// The cubics the renderer builds from one arc, as bounds: how many, how far
/// it moves along each, and how far each one's controls lie from its chord.
final class _ArcCubics {
  const new(this.count, this.distance, this.deviation);

  /// Bounds the cubics of an arc of smaller written radius [smaller], larger
  /// corrected radius [larger], and chord [chord], whose float32 points lie
  /// within [gap] of their place: by the turn of a small arc, else as four
  /// quarter turns on the larger radius.
  factory of({
    required double smaller,
    required double larger,
    required double chord,
    required double gap,
    required bool isLarge,
  }) {
    final turn = isLarge ? null : _smallArcTurn(smaller, larger, chord, gap);
    if (turn == null) {
      return _ArcCubics(
        _arcCubics,
        _cubicSpeedInLegs * _arcLegInRadii * larger,
        _arcDeviationInRadii * larger,
      );
    }
    final stretch = _upper(larger * _arcStretchSlack);
    final each = math.min(turn, _cubicTurn);
    return _ArcCubics(
      (turn / _cubicTurn).ceil(),
      _upper(_cubicSpeedInLegs * stretch * _unitLeg(each)),
      _upper(stretch * _unitDeviation(each)),
    );
  }

  final int count;
  final double distance;
  final double deviation;
}

/// The most a small arc the renderer builds turns, in radians, or null where
/// its radii leave float32 range or float32 rounding may flip its turn to
/// nearly a full one.
double? _smallArcTurn(double smaller, double larger, double chord, double gap) {
  if (!(smaller >= 1 / _arcRadiusRange) || !(larger <= _arcRadiusRange)) {
    return null;
  }
  // The renderer divides the end points by the radii onto a unit circle: half
  // the chord over the larger radius bounds that circle's half chord from
  // below, over the smaller from above, each within the gap so divided.
  final error = 2 * gap / smaller;
  final lowest = chord / (2 * larger) - error;
  if (!(lowest > error)) return null;
  final highest = math.min(1.0, chord / (2 * smaller) + error);
  return 2 * math.asin(highest);
}

/// How far below the true value, per radian of turn, the sums of sines and
/// tangents in [_unitDeviation] may round.
const double _turnRounding = 1e-15;

/// The longest control leg of the cubic the renderer builds for [turn]
/// radians of a unit circle.
double _unitLeg(double turn) {
  final control = 4 / 3 * math.tan(turn / 4);
  final middle = 2 * math.sin(turn / 2) - 2 * control * math.cos(turn / 2);
  return math.max(control, middle.abs());
}

/// How far a control of the cubic the renderer builds for [turn] radians of
/// a unit circle lies from the third point of its chord.
double _unitDeviation(double turn) {
  final control = 4 / 3 * math.tan(turn / 4);
  final halfSine = math.sin(turn / 2);
  // `2 sin²(turn / 2)` is `1 - cos(turn)`, kept exact for a small turn.
  final across = 2 * halfSine * halfSine / 3;
  final along = control - math.sin(turn) / 3;
  return _hypot(across, along) + _turnRounding * turn;
}

/// How far a cubic's second differences may reach, per its deviation: each
/// is at most two control deviations plus the other, `Δ0 = 2e1 - e2`.
const double _secondDifferencesInDeviations = 3;

/// The units one measure of a curve whose controls lie at most [deviation]
/// from its chord costs: the pieces it is cut into, per [_piecesPerUnit].
double _measureUnits(double deviation) {
  // A piece's deviation is at most its largest second difference, which each
  // halving divides by at least 4 and taking the rest of a curve never
  // raises; so the renderer stops by depth `k` once
  // `3 * deviation / 4^k <= 1.5`, cutting at most `2^k` pieces.
  final ratio = _secondDifferencesInDeviations * deviation / _flatness;
  if (ratio.isNaN) return double.infinity;
  if (ratio <= 1) return 1;
  final depth = (math.log(ratio) / (2 * math.ln2)).ceilToDouble();
  final pieces = math.pow(2, depth).toDouble();
  return (pieces / _piecesPerUnit).ceilToDouble();
}

/// Bounds how far each shape the renderer dashes reaches, from the events of
/// one parse, as an upper bound on the renderer's reach.
///
/// [feed] every event, then call [resolveSteps] until it is true; then
/// [reachesPast] tells whether any dashed shape passes [maxSvgDashReach], and
/// [weights] holds each element's dash work.
final class SvgDashCounter {
  new({SvgKeyHash? keyHash}) : _keyHash = keyHash ?? SvgKeyHash();

  // A node is an element in reading order, or one reference node per id and
  // kind. An edge runs from a context to what it draws: the group around an
  // element to it, an element to the reference node of an id it names, and a
  // reference node to each element holding that id. Each node's bound is the
  // largest over every context reaching it, composed with its own transform;
  // its dash period the smallest, and its values per period the most, over
  // its own list and every list reaching it. Every map and set keyed by the
  // file's text hashes with the file check's shared key hash, or one the
  // counter draws when none is given.
  final SvgKeyHash _keyHash;
  final List<_Node> _kinds = [];
  final List<int> _ownList = [];
  final List<_ListRule> _listRules = [];
  final List<bool> _isText = [];
  final List<bool> _isTop = [];
  final List<double> _ownPeriod = [];
  final List<int> _ownValues = [];
  final List<bool> _ownHasZero = [];
  final List<int> _ownPaint = [];
  final List<int> _ownWidth = [];
  final List<_Geometry?> _geometry = [];
  final Map<int, _PathReader> _readers = {};
  final List<int> _elementNodes = [];
  final List<_Stretch> _own = [];
  final List<double> _innerShift = [];
  final List<List<int>?> _next = [];
  final Map<int, Set<int>> _contextEdges = {};
  final Map<int, Set<String>> _filterIds = {};
  late final Map<String, int> _useReferences = _keyHash.map();
  late final Map<String, int> _urlReferences = _keyHash.map();
  late final Map<String, List<int>> _definitions = _keyHash.map();
  late final Map<String, double> _filterShifts = _keyHash.map();
  final List<int> _open = [];
  final List<bool> _openIsFilter = [];
  final List<bool> _openIsGroup = [];
  final List<int> _openGroups = [];
  final List<({List<double> values, bool isFontRelative})> _startReadings = [];
  final List<double> _filterShiftX = [];
  final List<double> _filterShiftY = [];
  final List<Set<String>> _filterKeys = [];
  Set<String> _startKeys = const {};
  Map<String, String> _startAttributes = const {};
  bool _hasViewport = false;
  double? _viewportWidth;
  double? _viewportHeight;

  _Phase _phase = _Phase.link;
  final Map<int, String> _idOf = {};
  List<int> _referenceList = const [];
  List<List<int>?> _previous = const [];
  List<double> _filterShift = const [];
  List<int> _inList = const [];
  List<int> _inUseList = const [];
  Set<int> _useReferenceNodes = const {};
  List<bool> _isRelevant = const [];
  List<bool> _isVisited = const [];
  List<double> _inScale = const [];
  List<double> _inShift = const [];
  List<double> _inInner = const [];
  List<double> _inNorm = const [];
  List<double> _inPeriod = const [];
  List<int> _inValues = const [];
  List<bool> _inHasZero = const [];
  List<int> _inPaint = const [];
  List<int> _inWidth = const [];
  final List<int> _queue = [];
  final List<int> _order = [];
  final List<int> _stackNodes = [];
  final List<int> _stackEdges = [];
  var _cursor = 0;
  var _round = 0;
  var _changed = false;
  var _workChanged = false;
  var _isUnbounded = false;
  var _segment = 0;
  var _work = 0.0;
  var _done = false;
  var _reachesPast = false;
  List<int> _weights = const [];

  /// Whether a dashed shape reaches past [maxSvgDashReach], once
  /// [resolveSteps] has returned true.
  ///
  /// A bound still growing after a fixed number of rounds, which only a
  /// reference cycle makes, reads as past.
  bool get reachesPast => _reachesPast;

  /// The readings of every `stroke-dasharray` the element last fed holds, in
  /// an attribute or a `style` declaration, read once; a value the renderer
  /// cannot read is left out.
  List<({List<double> values, bool isFontRelative})> get startDashReadings =>
      _startReadings;

  /// The attributes of the element last fed, as the renderer maps them: keyed
  /// by local name, each `style` declaration one more attribute, each value
  /// trimmed, `inherit` dropped, the last of a name kept, a blank one too.
  Map<String, String> get startAttributes => _startAttributes;

  /// The dash work of each element in reading order once [resolveSteps] has
  /// returned true, empty when no shape is dashed: a shape a stroke may reach
  /// under a dash list weighs its fixed units, a boundary per value, and each
  /// segment's boundaries and measuring at its largest stretch and shortest
  /// period; past [maxSvgDashWork], or unbounded, `maxSvgDashWork + 1`.
  List<int> get weights => _weights;

  /// Records [event] when it opens or closes an element.
  void feed(XmlEvent event) {
    switch (event) {
      case XmlStartElementEvent():
        _start(event);
      case XmlEndElementEvent():
        _end();
      default:
    }
  }

  /// Does about [steps] units of resolution work; returns true once done.
  bool resolveSteps(int steps) {
    var left = steps;
    while (!_done && left > 0) {
      left -= switch (_phase) {
        _Phase.link => _linkNext(),
        _Phase.indexing => _indexNext(),
        _Phase.dash => _spreadDash(),
        _Phase.stroke => _spreadStroke(),
        _Phase.relevance => _markRelevant(),
        _Phase.order => _orderNext(),
        _Phase.reach => _relaxNext(),
        _Phase.weigh => _weighNext(),
      };
    }
    return _done;
  }

  void _start(XmlStartElementEvent event) {
    final name = event.localName;
    final node = _newNode(name == 'use' ? _Node.use : _Node.element);
    _elementNodes.add(node);
    _isText[node] = _textElements.contains(name);
    _listRules[node] = _listRuleOf(name);
    _linkContexts(node);
    final attributes = _readAttributes(event, node);
    _startAttributes = attributes;
    _own[node] = _ownTransformOf(name, attributes['transform']);
    _readKind(name, node, attributes);
    if (!event.isSelfClosing) _openElement(name, node);
  }

  /// Bounds the element [name]'s own `transform` [raw]. The renderer drops an
  /// `<svg>` element's own transform and applies only its viewBox shift; a
  /// value past the length cap, which the install refuses, is not read.
  static _Stretch _ownTransformOf(String name, String? raw) {
    if (name == 'svg') return _Stretch.identity;
    if (raw != null && raw.length > maxSvgTransformLength) {
      return _Stretch.unbounded;
    }
    return _transformOf(raw);
  }

  static _ListRule _listRuleOf(String name) {
    if (_dashedShapes.contains(name)) return _ListRule.shape;
    if (_unplacedGroups.contains(name)) return _ListRule.unplaced;
    if (_keepingGroups.contains(name)) return _ListRule.group;
    return _ListRule.other;
  }

  /// Links [node] to the group the renderer draws it in, the nearest open
  /// group, and also to the element holding it when that is not the group,
  /// so a group name the set lacks still bounds it from above; a node with
  /// no group around it starts from the identity.
  void _linkContexts(int node) {
    if (_openGroups.isEmpty) {
      _isTop[node] = true;
    } else {
      _addEdge(_openGroups.last, node);
    }
    if (_open.isNotEmpty && !_openIsGroup.last) _addEdge(_open.last, node);
  }

  /// Records what the element [name] adds by its kind: a viewport, a
  /// position, a filter offset, or a shape.
  void _readKind(String name, int node, Map<String, String> attributes) {
    switch (name) {
      case 'svg':
        _innerShift[node] = _readViewport(attributes);
      case 'use':
        _innerShift[node] = _positionOf(attributes);
      case 'feOffset' when _filterKeys.isNotEmpty:
        _filterShiftX.last = _upper(
          _filterShiftX.last + _offsetOf(attributes['dx']),
        );
        _filterShiftY.last = _upper(
          _filterShiftY.last + _offsetOf(attributes['dy']),
        );
      case _ when _dashedShapes.contains(name):
        _geometry[node] = _shapeOf(node, name, attributes);
    }
  }

  /// Opens the element [name] until its end: a group draws what it holds,
  /// and a filter gathers the offsets of what it holds.
  void _openElement(String name, int node) {
    final isFilter = name == 'filter';
    if (isFilter) {
      _filterShiftX.add(0);
      _filterShiftY.add(0);
      _filterKeys.add(_startKeys);
    }
    final isGroup = _groupElements.contains(name);
    if (isGroup) _openGroups.add(node);
    _open.add(node);
    _openIsFilter.add(isFilter);
    _openIsGroup.add(isGroup);
  }

  void _end() {
    if (_open.isEmpty) return;
    _open.removeLast();
    if (_openIsGroup.removeLast()) _openGroups.removeLast();
    if (_openIsFilter.removeLast()) _closeFilter();
  }

  void _closeFilter() {
    final shift = math.max(
      _filterShiftX.removeLast(),
      _filterShiftY.removeLast(),
    );
    for (final key in _filterKeys.removeLast()) {
      final held = _filterShifts[key];
      if (held == null || shift > held) _filterShifts[key] = shift;
    }
  }

  int _newNode(_Node kind) {
    _kinds.add(kind);
    _ownList.add(_unsetBit);
    _listRules.add(_ListRule.other);
    _isText.add(false);
    _isTop.add(false);
    _ownPeriod.add(double.infinity);
    _ownValues.add(0);
    _ownHasZero.add(false);
    _ownPaint.add(_unsetBit);
    _ownWidth.add(_unsetBit);
    _geometry.add(null);
    _own.add(_Stretch.identity);
    _innerShift.add(0);
    _next.add(null);
    return _kinds.length - 1;
  }

  void _addEdge(int from, int to) => (_next[from] ??= []).add(to);

  int _referenceNode(Map<String, int> references, String id) =>
      references.putIfAbsent(id, () => _newNode(_Node.reference));

  /// Reads the attributes into the map the renderer reads them into: each
  /// value trimmed, `inherit` dropped, each `style` declaration as one more
  /// attribute, the last of a name kept. Records on the way every id, `href`,
  /// and `url(#id)` [node] holds, in any of them, the keys it is named by,
  /// and its dash list, each `stroke-dasharray` read once.
  Map<String, String> _readAttributes(XmlStartElementEvent event, int node) {
    final map = _keyHash.map<String>();
    final ids = _keyHash.set();
    _startReadings.clear();
    var list = _unsetBit;
    ({List<double> values, bool isFontRelative})? dashes;
    _forEachDeclaration(event, (name, value) {
      if (value == _inheritValue) return;
      map[name] = value;
      _recordReference(node, name, value, ids);
      if (name != 'stroke-dasharray') return;
      dashes = readSvgDashValues(value);
      if (dashes != null) _startReadings.add(dashes!);
      list = _dashListOf(value, dashes);
    });
    _nameNode(node, ids);
    _ownList[node] = list;
    if (list == _onBit) _readPeriod(node, dashes);
    _readStroke(node, map);
    return map;
  }

  /// Records what [node] sets its stroke paint and width to, as the renderer
  /// reads them: a `stroke` of `none` and a `stroke-width` of 0 stroke
  /// nothing; any other value may stroke.
  void _readStroke(int node, Map<String, String> attributes) {
    final paint = attributes['stroke'];
    if (paint != null) _ownPaint[node] = paint == 'none' ? _offBit : _onBit;
    final width = attributes['stroke-width'];
    if (width == null) return;
    _ownWidth[node] = readSvgNumber(width) == 0 ? _offBit : _onBit;
  }

  /// Keys [node] by each of its [ids], or by the key of an element with none.
  void _nameNode(int node, Set<String> ids) {
    if (ids.isEmpty) ids.add(_noIdKey);
    for (final id in ids) {
      (_definitions[id] ??= []).add(node);
    }
    _startKeys = ids;
  }

  /// Records a reference in the attribute [name] of [value]: a `<use>` draws
  /// what its `href` names, a `filter` offsets it, and any other `url(#id)`
  /// but a clip, which the renderer never dashes, draws what it names; from a
  /// `<use>`, in the context around it as well, where the renderer resolves a
  /// mask or pattern the use names.
  void _recordReference(int node, String name, String value, Set<String> ids) {
    if (name == 'id') ids.add(value);
    if (name == 'href' && value.startsWith('#')) {
      final references = _kinds[node] == _Node.use
          ? _useReferences
          : _urlReferences;
      final id = value.substring(1);
      for (final key in {id, id.trim()}) {
        _addEdge(node, _referenceNode(references, key));
      }
    }
    if (name == 'clip-path' || !value.contains('url(')) return;
    for (final id in svgUrlIds(value)) {
      if (name == 'filter') {
        (_filterIds[node] ??= _keyHash.set()).add(id);
        continue;
      }
      final reference = _referenceNode(_urlReferences, id);
      _addEdge(node, reference);
      if (_kinds[node] == _Node.use) {
        (_contextEdges[node] ??= {}).add(reference);
      }
    }
  }

  /// Reads the first `<svg>` as the viewport every percentage resolves
  /// against; returns the shift an `<svg>` gives what it holds: its `viewBox`
  /// translation, and for a nested one also its `x` and `y`.
  double _readViewport(Map<String, String> attributes) {
    final viewBox = attributes['viewBox'] ?? '';
    final parts = viewBox.split(_viewBoxSeparator);
    final hasViewBox = viewBox.isNotEmpty && parts.length >= 4;
    final position = _hasViewport ? _positionOf(attributes) : 0.0;
    if (!_hasViewport) {
      _hasViewport = true;
      _viewportWidth = hasViewBox
          ? _parse(parts[2])
          : _rootSize(attributes['width']);
      _viewportHeight = hasViewBox
          ? _parse(parts[3])
          : _rootSize(attributes['height']);
    }
    if (!hasViewBox) return position;
    final translation = math.max(
      _magnitudeOf(_parse(parts[0])),
      _magnitudeOf(_parse(parts[1])),
    );
    return _upper(translation + position);
  }

  /// The larger of the `x` and `y` an element moves its content by.
  double _positionOf(Map<String, String> attributes) => math.max(
    _length(attributes, 'x', _viewportWidth),
    _length(attributes, 'y', _viewportHeight),
  );

  /// The root size the renderer reads from a `width` or `height` [raw];
  /// infinite for a nonzero font-relative size, which the app's font size
  /// scales.
  double _rootSize(String? raw) {
    if (raw == null || raw.isEmpty || raw == '100%') return double.infinity;
    final size = readSvgNumber(raw);
    if (size == null) return double.infinity;
    if (size != 0 && _unitOf(raw).isFontRelative) return double.infinity;
    return size;
  }

  double? get _viewportDiagonal {
    final width = _viewportWidth;
    final height = _viewportHeight;
    if (width == null || height == null) return null;
    return math.sqrt(width * width + height * height) / math.sqrt2;
  }

  /// Records the period of the dash list [reading] of [node], doubled with
  /// its values for an odd count, as the renderer cycles through it. A list
  /// the renderer cannot read keeps no period: it draws nothing.
  void _readPeriod(
    int node,
    ({List<double> values, bool isFontRelative})? reading,
  ) {
    final values = reading?.values;
    if (values == null) return;
    final repeats = values.length.isOdd ? 2 : 1;
    final period =
        repeats * values.fold<double>(0, (sum, value) => sum + value);
    // A NaN period moves no boundary, as an infinite one does, and must never
    // hide a shorter period from another list.
    _ownPeriod[node] = _upper(period);
    _ownValues[node] = repeats * values.length;
    _ownHasZero[node] = values.any((value) => value == 0);
  }

  /// The geometry of the shape [name] of [node] before its transforms, read
  /// as the renderer reads its attributes and builds its path.
  ///
  /// The path data of a `path`, `polygon`, or `polyline` is read later, in
  /// slices, and only for a shape that is dashed.
  _Geometry _shapeOf(int node, String name, Map<String, String> attributes) {
    final data = switch (name) {
      'path' => attributes['d'] ?? '',
      'polygon' || 'polyline' => _pointsData(
        attributes['points'] ?? '',
        isClosed: name == 'polygon',
      ),
      _ => null,
    };
    if (data == null) return _primitiveOf(name, attributes);
    final reader = _PathReader(data);
    _readers[node] = reader;
    return reader.geometry;
  }

  /// The geometry of a `rect`, `circle`, `ellipse`, or `line`, as the path the
  /// renderer builds for it.
  _Geometry _primitiveOf(String name, Map<String, String> attributes) {
    final geometry = _Geometry()..extent = _shapeExtent(name, attributes);
    double length(String key, double? reference) =>
        _length(attributes, key, reference);
    switch (name) {
      case 'rect':
        _addRect(geometry, attributes);
      case 'circle':
        final radius = length('r', _viewportDiagonal);
        _addOval(geometry, radius, radius);
      case 'ellipse':
        _addOval(
          geometry,
          length('rx', _viewportWidth),
          length('ry', _viewportHeight),
        );
      default:
        final dx = length('x1', _viewportWidth) + length('x2', _viewportWidth);
        final dy =
            length('y1', _viewportHeight) + length('y2', _viewportHeight);
        geometry
          ..fixed = _lineUnits
          ..addLineBetween(0, 0, dx, dy);
    }
    return geometry;
  }

  /// Adds the move, four quarter cubics, and close the renderer builds for an
  /// oval of radii [rx] and [ry].
  static void _addOval(_Geometry geometry, double rx, double ry) => geometry
    ..fixed = _ovalUnits
    ..addQuarters(rx, ry);

  /// Adds the path the renderer builds for a `rect`: four lines, or with a
  /// corner radius four lines and four quarter cubics, each line bounded by
  /// its side plus both corner radii.
  void _addRect(_Geometry geometry, Map<String, String> attributes) {
    final width = _length(attributes, 'width', _viewportWidth);
    final height = _length(attributes, 'height', _viewportHeight);
    final rxRaw = attributes['rx'] ?? attributes['ry'];
    final ryRaw = attributes['ry'] ?? attributes['rx'];
    final hasCorners = rxRaw != null && rxRaw.isNotEmpty && ryRaw != null;
    final rx = hasCorners ? _magnitude(rxRaw, _viewportWidth) : 0.0;
    final ry = hasCorners ? _magnitude(ryRaw, _viewportHeight) : 0.0;
    if (rx == 0 && ry == 0) {
      geometry
        ..fixed = _rectUnits
        ..addLine(width)
        ..addLine(height)
        ..addLine(width)
        ..addLine(height);
      return;
    }
    geometry
      ..fixed = _roundedRectUnits
      ..lagBy(width + 2 * rx)
      ..addLine(width + 2 * rx)
      ..addLine(height + 2 * ry)
      ..addLine(width + 2 * rx)
      ..addLine(height + 2 * ry)
      ..addQuarters(rx, ry);
  }

  /// The largest absolute coordinate the shape [name], not a path, polygon,
  /// or polyline, reaches before its transforms.
  double _shapeExtent(String name, Map<String, String> attributes) {
    final width = _viewportWidth;
    final height = _viewportHeight;
    double length(String key, double? reference) =>
        _length(attributes, key, reference);
    final extent = switch (name) {
      'rect' =>
        math.max(length('x', width), length('y', height)) +
            math.max(length('width', width), length('height', height)) +
            2 * _cornerRadius(attributes),
      'circle' =>
        math.max(length('cx', width), length('cy', height)) +
            2 * length('r', _viewportDiagonal),
      'ellipse' =>
        math.max(length('cx', width), length('cy', height)) +
            2 * math.max(length('rx', width), length('ry', height)),
      _ => math.max(
        math.max(length('x1', width), length('x2', width)),
        math.max(length('y1', height), length('y2', height)),
      ),
    };
    return _upper(extent);
  }

  /// The larger corner radius of a `rect`, each taking the other when absent.
  double _cornerRadius(Map<String, String> attributes) {
    final rx = attributes['rx'] ?? attributes['ry'];
    final ry = attributes['ry'] ?? attributes['rx'];
    if (rx == null || rx.isEmpty || ry == null) return 0;
    return math.max(
      _magnitude(rx, _viewportWidth),
      _magnitude(ry, _viewportHeight),
    );
  }

  /// Links one reference node at the cursor to each element holding the id it
  /// names; first closes what is still open.
  int _linkNext() {
    if (_cursor == 0 && _referenceList.isEmpty) _beginLink();
    if (_cursor == _referenceList.length) return _beginIndex();
    final reference = _referenceList[_cursor++];
    final elements = _definitions[_idOf[reference]] ?? const <int>[];
    for (final element in elements) {
      _addEdge(reference, element);
    }
    return 1 + elements.length;
  }

  void _beginLink() {
    while (_open.isNotEmpty) {
      _end();
    }
    for (final references in [_useReferences, _urlReferences]) {
      for (final MapEntry(key: id, value: reference) in references.entries) {
        _idOf[reference] = id;
      }
    }
    _referenceList = _idOf.keys.toList();
  }

  int _beginIndex() {
    final count = _kinds.length;
    _previous = List.filled(count, null);
    _filterShift = List.filled(count, 0);
    _inList = List.filled(count, 0);
    _inUseList = List.filled(count, 0);
    _isRelevant = List.filled(count, false);
    _isVisited = List.filled(count, false);
    _inScale = List.filled(count, 0);
    _inShift = List.filled(count, 0);
    _inInner = List.filled(count, 0);
    _inNorm = List.filled(count, 0);
    _inPeriod = List.filled(count, double.infinity);
    _inValues = List.filled(count, 0);
    _inHasZero = List.filled(count, false);
    _inPaint = List.filled(count, 0);
    _inWidth = List.filled(count, 0);
    _cursor = 0;
    _phase = _Phase.indexing;
    return count;
  }

  /// Indexes the node at the cursor: its filter offset, the context bound a
  /// node no group draws starts from, and the edges that lead into it.
  int _indexNext() {
    if (_cursor == _kinds.length) return _beginDash();
    final node = _cursor++;
    _filterShift[node] = _filterShiftOf(node);
    if (_isTop[node]) {
      _inScale[node] = 1;
      _inNorm[node] = 1;
      _inPaint[node] = _unsetBit;
      _inWidth[node] = _unsetBit;
      _inList[node] = _unsetBit;
    }
    final next = _next[node] ?? const <int>[];
    for (final dependent in next) {
      (_previous[dependent] ??= []).add(node);
    }
    return 1 + next.length;
  }

  /// The largest offset a filter that [node] names moves it by, read once
  /// every filter has closed.
  double _filterShiftOf(int node) {
    var shift = 0.0;
    for (final id in _filterIds[node] ?? const <String>{}) {
      shift = math.max(shift, _filterShifts[id] ?? 0);
    }
    return shift;
  }

  int _beginDash() {
    _useReferenceNodes = _useReferences.values.toSet();
    _queue.addAll(Iterable<int>.generate(_kinds.length));
    _phase = _Phase.dash;
    return 1 + _kinds.length;
  }

  /// Spreads, one queued node per call, the dash lists each node may take in
  /// some context that draws it. A reference node hands what it got to the
  /// elements its id names, as a `<use>` list; a mask or pattern reference
  /// hands them no list, as the renderer draws their content alone.
  int _spreadDash() {
    if (_queue.isEmpty) return _beginStroke();
    final node = _queue.removeLast();
    final list = _listOf(node);
    final isReference = _kinds[node] == _Node.reference;
    final next = _next[node] ?? const <int>[];
    for (final dependent in next) {
      final grew = _join(isReference ? _inUseList : _inList, dependent, list);
      if (grew) _queue.add(dependent);
    }
    return 1 + next.length;
  }

  /// The set of dash lists [node] takes over every context that draws it, and
  /// hands what it draws.
  int _listOf(int node) {
    final context = _inList[node];
    final use = _inUseList[node];
    if (_kinds[node] == _Node.reference) {
      final got = context | use;
      if (_useReferenceNodes.contains(node) || got == 0) return got;
      return _unsetBit;
    }
    final own = _ownList[node];
    return switch (_listRules[node]) {
      _ListRule.shape => _kept(own, context) | _replaced(own, use),
      _ListRule.group => _kept(own, context | use),
      _ListRule.unplaced => _kept(own, use),
      _ListRule.other => _kept(own, context | use) | _replaced(own, use),
    };
  }

  /// The lists an element with the own list [own] takes from contexts handing
  /// it [lists], keeping its own where it sets one.
  static int _kept(int own, int lists) =>
      lists == 0 || own == _unsetBit ? lists : own;

  /// The lists a shape with the own list [own] takes from the `<use>` lists
  /// [lists], which replace its own unless they set none.
  static int _replaced(int own, int lists) =>
      (lists & ~_unsetBit) | (lists & _unsetBit == 0 ? 0 : own);

  int _beginStroke() {
    _queue.addAll(Iterable<int>.generate(_kinds.length));
    _phase = _Phase.stroke;
    return 1 + _kinds.length;
  }

  /// Spreads, one queued node per call, the stroke paints and widths that may
  /// reach each node through any context: its own where it sets one, else
  /// its context's, and also its context's set value, which a `<use>`
  /// overrides its target's with.
  int _spreadStroke() {
    if (_queue.isEmpty) return _beginRelevance();
    final node = _queue.removeLast();
    final paint = _reaching(_ownPaint[node], _inPaint[node]);
    final width = _reaching(_ownWidth[node], _inWidth[node]);
    final next = _next[node] ?? const <int>[];
    for (final dependent in next) {
      final grew =
          _join(_inPaint, dependent, paint) | _join(_inWidth, dependent, width);
      if (grew) _queue.add(dependent);
    }
    return 1 + next.length;
  }

  static int _reaching(int own, int context) =>
      own == _unsetBit ? context : (context & ~_unsetBit) | own;

  /// Whether a stroke may reach [node]: a paint other than `none`, with a
  /// width that is unset or not 0, in some context.
  bool _mayStroke(int node) {
    final paint = _reaching(_ownPaint[node], _inPaint[node]);
    final width = _reaching(_ownWidth[node], _inWidth[node]);
    return paint & _onBit != 0 && width & (_unsetBit | _onBit) != 0;
  }

  int _beginRelevance() {
    for (var node = 0; node < _kinds.length; node++) {
      if (_isDashedShape(node)) {
        _isRelevant[node] = true;
        _queue.add(node);
      }
    }
    if (_queue.isEmpty) _done = true;
    _phase = _Phase.relevance;
    return _kinds.length;
  }

  bool _isDashedShape(int node) =>
      _geometry[node] != null &&
      _listOf(node) & _onBit != 0 &&
      _mayStroke(node);

  /// Marks relevant each node that reaches a dashed shape, one queued node
  /// per call; only those take part in the reach.
  int _markRelevant() {
    if (_queue.isEmpty) {
      _cursor = 0;
      _phase = _Phase.order;
      return 1;
    }
    final node = _queue.removeLast();
    final previous = _previous[node] ?? const <int>[];
    for (final context in previous) {
      if (_isRelevant[context]) continue;
      _isRelevant[context] = true;
      _queue.add(context);
    }
    return 1 + previous.length;
  }

  /// Takes one step of a depth-first walk over the relevant nodes, from each
  /// in reading order, and records them as they finish; reversed, that order
  /// puts each context before what it draws wherever no cycle runs.
  int _orderNext() {
    if (_stackNodes.isNotEmpty) return _walkNext();
    if (_cursor == _kinds.length) {
      _order.setAll(0, _order.reversed.toList());
      _cursor = 0;
      _phase = _Phase.reach;
      return 1 + _order.length;
    }
    final node = _cursor++;
    if (_isRelevant[node] && !_isVisited[node]) _visit(node);
    return 1;
  }

  int _walkNext() {
    final node = _stackNodes.last;
    final next = _next[node] ?? const <int>[];
    final edge = _stackEdges.last;
    if (edge == next.length) {
      _stackNodes.removeLast();
      _stackEdges.removeLast();
      _order.add(node);
      return 1;
    }
    _stackEdges.last = edge + 1;
    final dependent = next[edge];
    if (_isRelevant[dependent] && !_isVisited[dependent]) _visit(dependent);
    return 1;
  }

  void _visit(int node) {
    _isVisited[node] = true;
    _stackNodes.add(node);
    _stackEdges.add(0);
  }

  /// Relaxes the edges of the node at the cursor, in context order, round
  /// after round until no bound grows.
  int _relaxNext() {
    if (_cursor == _order.length) return _endRound();
    final node = _order[_cursor++];
    final out = _outOf(node);
    final context = _contextOf(node);
    final passed = _passedOf(node);
    final period = _periodOf(node);
    final values = _valuesOf(node);
    final hasZero = _hasZeroOf(node);
    final inContext = _contextEdges[node] ?? const <int>{};
    final next = _next[node] ?? const <int>[];
    for (final dependent in next) {
      if (!_isRelevant[dependent]) continue;
      _relaxEdge(dependent, out, passed, period, values, hasZero: hasZero);
      if (inContext.contains(dependent)) {
        _relaxEdge(
          dependent,
          context,
          passed,
          period,
          values,
          hasZero: hasZero,
        );
      }
    }
    return 1 + next.length;
  }

  /// Raises the bounds of [dependent] to those [bound] and [passed] give, and
  /// lowers its period to [period]; marks it reached by a list holding a 0
  /// when [hasZero].
  void _relaxEdge(
    int dependent,
    _Stretch bound,
    double passed,
    double period,
    int values, {
    required bool hasZero,
  }) {
    _changed = _raise(_inScale, dependent, bound.scale) | _changed;
    _changed = _raise(_inShift, dependent, bound.shift) | _changed;
    _changed = _raise(_inInner, dependent, passed) | _changed;
    _workChanged =
        _raise(_inNorm, dependent, bound.norm) |
        _lower(_inPeriod, dependent, period) |
        _raiseCount(_inValues, dependent, values) |
        _mark(_inHasZero, dependent, hasZero) |
        _workChanged;
  }

  /// The filter offset [node] passes to what it draws, applied there: a
  /// `<use>` hands its filter to its target, and a reference node hands on
  /// what it got.
  double _passedOf(int node) => switch (_kinds[node]) {
    _Node.reference => _inInner[node],
    _Node.use => _upper(_filterShift[node] + _inInner[node]),
    _Node.element => 0.0,
  };

  _Stretch _contextOf(int node) =>
      _Stretch(_inScale[node], _inShift[node], norm: _inNorm[node]);

  /// The bound of where [node] draws what it holds: its context's, then its
  /// own transform, then the shift its position, `<use>`, or filter adds. A
  /// `text` or `tspan` takes its filter offset, and the one a `<use>` passes,
  /// before its own transform, as the renderer does.
  _Stretch _outOf(int node) {
    final context = _contextOf(node);
    final own = _own[node];
    switch (_kinds[node]) {
      case _Node.reference:
        return context;
      case _Node.use:
        final inner = _innerShift[node] + _inInner[node];
        return context.then(own).then(_Stretch(1, _upper(inner)));
      case _Node.element:
        final filter = _upper(_inInner[node] + _filterShift[node]);
        final shift = _Stretch(1, _innerShift[node]);
        if (_isText[node]) {
          return context.then(_Stretch(1, filter)).then(own).then(shift);
        }
        return context.then(own).then(shift).then(_Stretch(1, filter));
    }
  }

  /// The smallest period [node] dashes with, or passes on: over its own list
  /// and every list reaching it, a NaN one read as infinite.
  double _periodOf(int node) =>
      math.min(_upper(_ownPeriod[node]), _upper(_inPeriod[node]));

  /// The most values per period [node] dashes with, or passes on.
  int _valuesOf(int node) => math.max(_ownValues[node], _inValues[node]);

  /// Whether a list [node] dashes with, or passes on, holds a 0.
  bool _hasZeroOf(int node) => _ownHasZero[node] || _inHasZero[node];

  int _endRound() {
    if (!_changed && !_workChanged) return _beginWeigh();
    if (++_round == _maxRounds) {
      _reachesPast = _changed;
      _isUnbounded = true;
      return _beginWeigh();
    }
    _changed = false;
    _workChanged = false;
    _cursor = 0;
    return 1;
  }

  int _beginWeigh() {
    _weights = List.filled(_elementNodes.length, 0);
    _cursor = 0;
    _phase = _Phase.weigh;
    return 1;
  }

  /// Reads, checks the reach of, and weighs the element at the cursor, a
  /// slice per call; an element that is no dashed shape weighs 0.
  int _weighNext() {
    if (_cursor == _elementNodes.length) {
      _done = true;
      return 1;
    }
    final node = _elementNodes[_cursor];
    final geometry = _geometry[node];
    if (geometry == null || !_isDashedShape(node)) {
      _cursor++;
      return 1;
    }
    if (!_readNext(node)) return 1 + _segmentsPerStep;
    return _weighShape(node, geometry);
  }

  /// Reads up to [_segmentsPerStep] more segments of the path data of [node],
  /// if it has any left; true once all of it is read.
  bool _readNext(int node) {
    final reader = _readers[node];
    if (reader == null) return true;
    if (!reader.readSome(_segmentsPerStep)) return false;
    _readers.remove(node);
    return true;
  }

  /// Checks the reach of [node] on its first slice, weighs up to
  /// [_segmentsPerStep] of its segments, and records its weight on its last.
  int _weighShape(int node, _Geometry geometry) {
    final out = _outOf(node);
    if (_segment == 0) _startShape(node, geometry, out);
    final index = _weighSegments(node, geometry, out.norm);
    final cost = 1 + index - _segment;
    final isPast = _isUnbounded || !(_work <= maxSvgDashWork);
    if (index < geometry.segmentCount && !isPast) {
      _segment = index;
      return cost;
    }
    _weights[_cursor++] = isPast ? _pastWork : _work.toInt();
    _segment = 0;
    return cost;
  }

  /// Checks the reach of the dashed shape [node] drawn under [out], and
  /// starts its work at its fixed units plus one boundary per value.
  void _startShape(int node, _Geometry geometry, _Stretch out) {
    final reach = _upper(out.shift + _product(out.scale, geometry.extent));
    if (!(reach <= maxSvgDashReach)) _reachesPast = true;
    _work = (geometry.fixed + _valuesOf(node)).toDouble();
  }

  /// Adds the work of up to [_segmentsPerStep] segments of [node] from the
  /// current one, stopping past the cap; returns the next segment's index.
  int _weighSegments(int node, _Geometry geometry, double norm) {
    final period = _periodOf(node);
    final values = _valuesOf(node);
    final hasZero = _hasZeroOf(node);
    final end = math.min(geometry.segmentCount, _segment + _segmentsPerStep);
    var index = _segment;
    while (index < end && _work <= maxSvgDashWork && !_isUnbounded) {
      _work += geometry.workOf(
        index++,
        norm: norm,
        period: period,
        values: values,
        hasZero: hasZero,
      );
    }
    return index;
  }

  static bool _raise(List<double> values, int node, double value) {
    if (!(value > values[node])) return false;
    values[node] = value;
    return true;
  }

  static bool _lower(List<double> values, int node, double value) {
    if (!(value < values[node])) return false;
    values[node] = value;
    return true;
  }

  /// Adds the bits [bits] to [node]'s set; true when it grew.
  static bool _join(List<int> sets, int node, int bits) {
    final joined = sets[node] | bits;
    if (joined == sets[node]) return false;
    sets[node] = joined;
    return true;
  }

  static bool _mark(List<bool> flags, int node, bool flag) {
    if (!flag || flags[node]) return false;
    flags[node] = true;
    return true;
  }

  static bool _raiseCount(List<int> values, int node, int value) {
    if (value <= values[node]) return false;
    values[node] = value;
    return true;
  }
}

/// Resolves the reach of [counter], whose events are all fed, and returns
/// whether a dashed shape reaches past [maxSvgDashReach].
///
/// Gives the event loop back after each [sliceBudget]. [slice] is the running
/// clock of the caller's slice, so the resolution ends that slice instead of
/// starting a fresh one; null starts one.
Future<bool> resolveSvgDashReach(
  SvgDashCounter counter, {
  Duration sliceBudget = svgSliceBudget,
  Stopwatch? slice,
}) async {
  final clock = slice ?? (Stopwatch()..start());
  while (!counter.resolveSteps(svgEventsPerClockCheck)) {
    if (clock.elapsed >= sliceBudget) {
      await Future<void>.delayed(Duration.zero);
      clock.reset();
    }
  }
  return counter.reachesPast;
}

/// Returns whether a shape the renderer dashes in the svg file [text] reaches
/// past [maxSvgDashReach]; reads and resolves it in one synchronous call.
bool svgDashReachesPast(String text) {
  final counter = SvgDashCounter();
  parseEvents(text).forEach(counter.feed);
  while (!counter.resolveSteps(svgEventsPerClockCheck)) {}
  return counter.reachesPast;
}

/// Returns the dash work of the svg file [text], each dashed shape counted
/// once per time the expansion counts it, or `cap + 1` once it passes [cap];
/// reads and resolves it in one synchronous call.
///
/// It applies no install rule, so it counts a file the check refuses. A
/// shape's weight past [maxSvgDashWork] counts as `maxSvgDashWork + 1`.
int svgDashWork(String text, {int cap = maxSvgDashWork}) {
  final expansion = SvgExpansionCounter();
  final dash = SvgDashCounter();
  for (final event in parseEvents(text)) {
    expansion.feed(event);
    dash.feed(event);
  }
  while (!dash.resolveSteps(svgEventsPerClockCheck)) {}
  final weights = dash.weights;
  while (!expansion.resolveSteps(
    svgEventsPerClockCheck,
    cap: cap,
    weights: weights,
  )) {}
  return expansion.total;
}

/// Calls [record] with each attribute of [event], value trimmed, in reading
/// order, a `style` attribute giving one call per declaration by its second
/// `:` part, as the renderer reads them.
void _forEachDeclaration(
  XmlStartElementEvent event,
  void Function(String name, String value) record,
) {
  for (final attribute in event.attributes) {
    final value = attribute.value.trim();
    if (attribute.localName != 'style') {
      record(attribute.localName, value);
      continue;
    }
    for (final declaration in value.split(';')) {
      final parts = declaration.split(':');
      if (parts.length >= 2) record(parts[0].trim(), parts[1].trim());
    }
  }
}

/// The size of the length attribute [name], 0 when absent.
double _length(Map<String, String> attributes, String name, double? ref) {
  final raw = attributes[name];
  return raw == null ? 0 : _magnitude(raw, ref);
}

/// The absolute value of the length [raw], infinite where the check cannot
/// bound it: a text that is no number, a `%` with no finite [ref], or a
/// nonzero font-relative value, which the app's font size scales.
double _magnitude(String raw, double? ref) {
  final value = readSvgNumber(raw, percentageRef: ref);
  if (value == null) return double.infinity;
  if (value != 0 && _unitOf(raw).isFontRelative) return double.infinity;
  return _upper(value.abs());
}

double _magnitudeOf(double? value) =>
    value == null ? double.infinity : _upper(value.abs());

/// The absolute value of an `feOffset` `dx` or `dy` [raw], read as the
/// renderer reads it: 0 when absent or not a number.
double _offsetOf(String? raw) =>
    raw == null ? 0 : _upper((_parse(raw) ?? 0).abs());

/// The dash list bit of the `stroke-dasharray` [raw], read as [reading]: no
/// list when empty or all zeros, as the renderer reads both; `none`; else a
/// list, one the renderer throws on included.
int _dashListOf(
  String raw,
  ({List<double> values, bool isFontRelative})? reading,
) {
  if (raw.isEmpty) return _unsetBit;
  if (reading == null) return _onBit;
  if (raw == 'none') return _offBit;
  return reading.values.any((value) => value != 0) ? _onBit : _unsetBit;
}

/// Bounds the `transform` [raw] as the renderer reads it: a list of
/// `name(params)` items, applied left to right. A list the renderer refuses
/// reads as unbounded.
_Stretch _transformOf(String? raw) {
  if (raw == null || raw.isEmpty) return _Stretch.identity;
  var bound = _Stretch.identity;
  var at = 0;
  while (at < raw.length) {
    while (at < raw.length && raw.codeUnitAt(at) == _space) {
      at++;
    }
    if (at < raw.length && raw.codeUnitAt(at) == _comma) at++;
    final open = raw.indexOf('(', at);
    final close = open < 0 ? -1 : raw.indexOf(')', open);
    if (open <= at || close < 0) return _Stretch.unbounded;
    final params = _transformParams(raw.substring(open + 1, close).trim());
    final item = params == null
        ? null
        : _transformItem(raw.substring(at, open).trim(), params);
    if (item == null) return _Stretch.unbounded;
    bound = bound.then(item);
    at = close + 1;
  }
  return bound;
}

/// Splits transform parameters as the renderer does: on a space, a comma, or
/// a minus sign that starts a number, and before a second period. Null where
/// the renderer throws. Each number is the text from `start` to the split, so
/// the read stays linear in [params].
List<double>? _transformParams(String params) {
  final values = <double>[];
  var start = 0;
  var hasPeriod = false;
  bool flush(int end) {
    if (end == start) return true;
    final value = _parse(params.substring(start, end));
    if (value == null) return false;
    values.add(value);
    return true;
  }

  for (var i = 0; i < params.length; i++) {
    final char = params[i];
    final isSeparator = char == ' ' || char == '-' || char == ',';
    final isExponent = i > 0 && params[i - 1].toLowerCase() == 'e';
    if (isSeparator && !isExponent) {
      if (!flush(i)) return null;
      start = char == '-' ? i : i + 1;
      hasPeriod = false;
    } else if (char == '.') {
      if (hasPeriod) {
        if (!flush(i)) return null;
        start = i;
      }
      hasPeriod = true;
    }
  }
  return flush(params.length) ? values : null;
}

/// Bounds one transform item; null where the renderer throws.
_Stretch? _transformItem(String name, List<double> params) {
  if (params.isEmpty) return null;
  final first = params.first;
  final second = params.length > 1 ? params[1] : null;
  return switch (name) {
    'matrix' when params.length >= 6 => _Stretch(
      _upper(
        math.max(
          params[0].abs() + params[2].abs(),
          params[1].abs() + params[3].abs(),
        ),
      ),
      _upper(math.max(params[4].abs(), params[5].abs())),
      norm: _norm(params[0], params[1], params[2], params[3]),
    ),
    'translate' => _Stretch(
      1,
      _upper(math.max(first.abs(), (second ?? 0).abs())),
    ),
    'scale' => _Stretch(
      _upper(math.max(first.abs(), (second ?? first).abs())),
      0,
      norm: _norm(first, 0, 0, second ?? first),
    ),
    'rotate' => _rotation(first, second, params.length > 2 ? params[2] : null),
    'skewX' || 'skewY' => _Stretch(
      _upper(1 + math.tan(first).abs()),
      0,
      norm: _norm(1, 0, math.tan(first), 1),
    ),
    _ => null,
  };
}

/// How much the matrix part [a], [b], [c], [d] stretches a length at most:
/// its largest singular value, exact for a scale or a rotation; 1 for the
/// identity, which stretches none.
double _norm(double a, double b, double c, double d) {
  if (a == 1 && b == 0 && c == 0 && d == 1) return 1;
  // The closed form of the largest singular value of a 2 by 2 matrix.
  return _upper((_hypot(a + d, b - c) + _hypot(a - d, b + c)) / 2);
}

/// Bounds a rotation by [degrees] about the point [x], [y] (y taking x).
_Stretch _rotation(double degrees, double? x, double? y) {
  final radians = degrees * math.pi / 180;
  final cos = math.cos(radians);
  final sin = math.sin(radians);
  final turn = _Stretch(
    _upper(cos.abs() + sin.abs()),
    0,
    norm: _norm(cos, sin, -sin, cos),
  );
  if (x == null) return turn;
  final pivot = _upper(math.max(x.abs(), (y ?? x).abs()));
  return _Stretch(1, pivot).then(turn).then(_Stretch(1, pivot));
}

/// The path data the renderer builds from a `polyline` or `polygon`
/// [points]; empty when [points] is, as the renderer draws none.
String _pointsData(String points, {required bool isClosed}) {
  if (points.isEmpty) return '';
  return 'M$points${isClosed ? 'z' : ''}';
}

/// Thrown where the renderer's path parser throws, which draws nothing.
final class _MalformedPath implements Exception {
  const new();
}

/// Reads path data as the renderer's path parser does, keeping the largest
/// absolute coordinate it reaches, control points included, an arc counting
/// the ellipse it lies on after the renderer scales its radii, infinite when
/// not finite; and the segments the renderer dashes.
final class _PathReader {
  new(this._data);

  final String _data;
  final _Geometry _geometry = _Geometry();
  var _at = 0;
  var _reach = 0.0;
  var _x = 0.0;
  var _y = 0.0;
  var _startX = 0.0;
  var _startY = 0.0;
  var _controlX = 0.0;
  var _controlY = 0.0;
  var _firstX = 0.0;
  var _firstY = 0.0;

  /// How far the renderer's dash point may lag behind the current point: the
  /// lines it may have skipped since its point last moved for sure.
  var _skipped = 0.0;

  /// Whether the last segment was a cubic, so the next line is walked: a cubic
  /// always leaves something of the current dash.
  var _isAfterCurve = false;

  /// Whether the last arc read surely became cubics.
  var _isArcCurved = false;

  /// How far the cubics of the segment read last may end from its target:
  /// the float32 gap of an arc, 0 for any other segment.
  var _arcGap = 0.0;
  var _baseX = 0.0;
  var _baseY = 0.0;
  var _toX = 0.0;
  var _toY = 0.0;
  var _unit = -1;
  var _previous = 0;
  var _last = 0;

  var _isDone = false;

  /// What the segments read so far give; complete once [readSome] is true.
  _Geometry get geometry => _geometry;

  /// Reads up to [segments] more segments; returns true once every segment
  /// is read. The renderer draws nothing past a malformed one.
  bool readSome(int segments) {
    if (_isDone) return true;
    if (_at == 0) _skipSpaces();
    try {
      for (var left = segments; left > 0 && _at < _data.length; left--) {
        _segment();
      }
      if (_at < _data.length) return false;
    } on _MalformedPath {
      // The segments read so far stand.
    }
    _geometry.extent = _reach;
    return _isDone = true;
  }

  void _segment() {
    final lookahead = _data.codeUnitAt(_at);
    var command = _isCommand(lookahead) ? lookahead : 0;
    if (_previous == 0) {
      if (_upperOf(command) != _moveTo) throw const _MalformedPath();
      _at++;
    } else if (command == 0) {
      if (!_isNumberStart(lookahead) || _upperOf(_previous) == _close) {
        throw const _MalformedPath();
      }
      command = _upperOf(_previous) == _moveTo
          ? _lineTo | (_previous & _lowerCaseBit)
          : _previous;
    } else {
      _at++;
    }
    _previous = command;
    _move(command);
    _last = command;
  }

  /// Reads the parameters of [command] and adds the points it builds.
  void _move(int command) {
    final upper = _upperOf(command);
    final isRelative = command & _lowerCaseBit != 0;
    _baseX = isRelative ? _x : 0.0;
    _baseY = isRelative ? _y : 0.0;
    _toX = _x;
    _toY = _y;
    _arcGap = 0;
    if (_isCurve(upper) || upper == _arcTo) {
      _geometry.lagBy(_skipped);
      _readCurve(upper);
    } else {
      _readLine(upper);
    }
    _finishSegment(upper);
  }

  /// Reads the target of a move, a line, or a close.
  void _readLine(int upper) {
    switch (upper) {
      case _moveTo || _lineTo:
        _readTarget();
      case _horizontalTo:
        _toX = _baseX + _number();
      case _verticalTo:
        _toY = _baseY + _number();
      case _close:
        _skipSpaces();
        _toX = _startX;
        _toY = _startY;
      default:
        throw const _MalformedPath();
    }
  }

  /// Reads a cubic, a quadratic, or an arc, and adds what it becomes.
  void _readCurve(int upper) {
    switch (upper) {
      case _cubicTo:
        _firstX = _baseX + _number();
        _firstY = _baseY + _number();
        _add(_firstX, _firstY);
        _readControl();
        _readTarget();
        _addCubic(_toX, _toY);
      case _smoothCubicTo:
        _addReflected(isCubic: true);
        _readControl();
        _readTarget();
        _addCubic(_toX, _toY);
      case _quadraticTo:
        _readControl();
        _readTarget();
        _addQuadratic(_toX, _toY);
      case _smoothQuadraticTo:
        _addReflected(isCubic: false);
        _readTarget();
        _addQuadratic(_toX, _toY);
      default:
        _readArc();
    }
  }

  void _readArc() {
    final rx = _number();
    final ry = _number();
    _number();
    final isLarge = _flag();
    _flag();
    _readTarget();
    _addArc(rx, ry, _toX, _toY, isLarge: isLarge);
  }

  void _readTarget() {
    _toX = _baseX + _number();
    _toY = _baseY + _number();
  }

  void _readControl() => _control(_baseX + _number(), _baseY + _number());

  /// Counts the segment's units and moves the current point to its target.
  void _finishSegment(int upper) {
    _geometry.fixed += upper == _arcTo ? _arcCommandUnits : 1;
    if (_isLine(upper)) _geometry.addLineBetween(_x, _y, _toX, _toY);
    if (upper == _moveTo) {
      _startX = _toX;
      _startY = _toY;
      _geometry.clearGap();
    }
    _trackDashPoint(upper);
    _add(_toX, _toY);
    _x = _toX;
    _y = _toY;
    if (!_isCurve(upper)) _control(_toX, _toY, isAdded: false);
  }

  /// Tracks how far the renderer's dash point may lag once segment [upper]
  /// ends: a move or close sets it; a cubic or a quadratic ends at its
  /// target, and an arc the renderer surely builds cubics for within its gap
  /// of it; any line but the first after a curve may be skipped, and so may
  /// any other arc, which the renderer draws as a line, cubics, or nothing.
  void _trackDashPoint(int upper) {
    switch (upper) {
      case _moveTo || _close:
        _skipped = 0;
        _isAfterCurve = false;
      case _arcTo when _isArcCurved:
        _skipped = _arcGap;
        _isAfterCurve = true;
      case _lineTo || _horizontalTo || _verticalTo || _arcTo:
        final isWalked = _isAfterCurve && upper != _arcTo;
        _isAfterCurve = false;
        if (isWalked) return;
        final step = _distance(_x, _y, _toX, _toY) + _arcGap;
        _skipped = _upper(_skipped + step);
      default:
        _skipped = 0;
        _isAfterCurve = true;
    }
  }

  void _control(double x, double y, {bool isAdded = true}) {
    _controlX = x;
    _controlY = y;
    if (isAdded) _add(x, y);
  }

  /// Adds the control point a smooth segment reflects from the last one, or
  /// the current point after a segment of another kind.
  void _addReflected({required bool isCubic}) {
    final follows = isCubic ? _isCubic(_last) : _isQuadratic(_last);
    _firstX = follows ? 2 * _x - _controlX : _x;
    _firstY = follows ? 2 * _y - _controlY : _y;
    if (!follows) {
      _control(_x, _y, isAdded: !isCubic);
      return;
    }
    if (isCubic) {
      _add(_firstX, _firstY);
    } else {
      _control(_firstX, _firstY);
    }
  }

  /// Adds the segments of the cubic from the current point to ([toX], [toY])
  /// through the first control and the control last set.
  void _addCubic(double toX, double toY) => _geometry.addCubicThrough(
    _x,
    _y,
    _firstX,
    _firstY,
    _controlX,
    _controlY,
    toX,
    toY,
  );

  /// Adds the cubic the renderer builds from the quadratic from the current
  /// point to ([toX], [toY]) through the control last set: each cubic control
  /// two thirds of the way from an end point to it.
  void _addQuadratic(double toX, double toY) => _geometry.addCubicThrough(
    _x,
    _y,
    _x + 2 / 3 * (_controlX - _x),
    _y + 2 / 3 * (_controlY - _y),
    toX + 2 / 3 * (_controlX - toX),
    toY + 2 / 3 * (_controlY - toY),
    toX,
    toY,
  );

  /// Adds the reach of an arc to ([toX], [toY]): its end points plus the
  /// ellipse it lies on, with both radii scaled up where they cannot span the
  /// end points, as the renderer scales them; and the segments it becomes: a
  /// line where the renderer draws one, else the cubics [_ArcCubics] bounds,
  /// within the arc's float32 gap of its end points.
  void _addArc(
    double rx,
    double ry,
    double toX,
    double toY, {
    required bool isLarge,
  }) {
    final radiusX = rx.abs();
    final radiusY = ry.abs();
    _isArcCurved = false;
    if (radiusX == 0 || radiusY == 0 || (toX == _x && toY == _y)) {
      _geometry.addLineBetween(_x, _y, toX, toY);
      return;
    }
    final halfX = (_x - toX) / 2;
    final halfY = (_y - toY) / 2;
    final smaller = math.min(radiusX, radiusY);
    final spread = (halfX * halfX + halfY * halfY) / (smaller * smaller);
    final radius = _upper(
      math.max(radiusX, radiusY) * math.max(1, math.sqrt(spread)),
    );
    final ends = math.max(_coordinate(_x, _y), _coordinate(toX, toY));
    final chord = _distance(_x, _y, toX, toY);
    _raise(ends + _arcReachInRadii * radius);
    _isArcCurved = _isSurelyCurved(smaller, radius, chord, ends);
    _arcGap = _upper(_arcGapInCoordinates * (ends + radius));
    final cubics = _ArcCubics.of(
      smaller: smaller,
      larger: radius,
      chord: chord,
      gap: _arcGap,
      isLarge: isLarge,
    );
    _geometry.gapBy(_arcGap);
    for (var cubic = 0; cubic < cubics.count; cubic++) {
      _geometry.addCubic(
        distance: cubics.distance,
        deviation: cubics.deviation,
      );
    }
    _geometry.gapBy(_arcGap);
  }

  /// Whether the renderer surely builds a cubic for an arc of smaller written
  /// radius [smaller], larger corrected radius [larger], and chord [chord],
  /// between end points within [ends] of the origin: radii within
  /// [_arcRadiusRange], a chord above [_arcChordInCoordinates] of the
  /// coordinates and above [_arcChordInRadii] of the radius.
  static bool _isSurelyCurved(
    double smaller,
    double larger,
    double chord,
    double ends,
  ) =>
      // Past these the radii's float32 inverse, the end points divided by the
      // radii, or the two end angles round so the renderer builds no cubic.
      smaller >= 1 / _arcRadiusRange &&
      larger <= _arcRadiusRange &&
      chord > _arcChordInCoordinates * math.max(1, ends) &&
      chord > _arcChordInRadii * larger;

  void _add(double x, double y) => _raise(_coordinate(x, y));

  double _coordinate(double x, double y) => math.max(x.abs(), y.abs());

  void _raise(double reach) {
    final value = _upper(reach);
    if (value > _reach) _reach = value;
  }

  double _number() {
    _skipSpaces();
    _unit = _read();
    final sign = _readSign();
    if (!_isDigit(_unit) && _unit != _period) throw const _MalformedPath();
    final integer = _readDigits();
    if (!_isFinite(integer)) throw const _MalformedPath();
    var number = (integer + _readFraction()) * sign;
    if (_isExponentStart(_unit)) number *= _readExponent();
    if (!_isFinite(number)) throw const _MalformedPath();
    if (_unit != -1) {
      _at--;
      _skipSpacesOrComma();
    }
    return number;
  }

  /// Reads an optional `+` or `-`; returns 1 or -1.
  double _readSign() {
    if (_unit == _plus) {
      _unit = _read();
    } else if (_unit == _minus) {
      _unit = _read();
      return -1;
    }
    return 1;
  }

  double _readDigits() {
    var value = 0.0;
    while (_isDigit(_unit)) {
      value = value * 10 + (_unit - _digitZero);
      _unit = _read();
    }
    return value;
  }

  /// Reads the digits after a period, which needs at least one; 0 with none.
  double _readFraction() {
    if (_unit != _period) return 0;
    _unit = _read();
    if (!_isDigit(_unit)) throw const _MalformedPath();
    var fraction = 1.0;
    var decimal = 0.0;
    while (_isDigit(_unit)) {
      fraction *= 0.1;
      decimal += (_unit - _digitZero) * fraction;
      _unit = _read();
    }
    return decimal;
  }

  /// Reads an exponent the renderer accepts; returns the power of ten it
  /// scales by.
  double _readExponent() {
    _unit = _read();
    final sign = _readSign();
    if (!_isDigit(_unit)) throw const _MalformedPath();
    final exponent = _readDigits() * sign;
    if (exponent < _minExponent || exponent > _maxExponent) {
      throw const _MalformedPath();
    }
    return exponent == 0 ? 1 : math.pow(10.0, exponent).toDouble();
  }

  /// Whether [unit], just read, starts an exponent: an `e` or `E` that is not
  /// the start of `ex` or `em`, with more data after it.
  bool _isExponentStart(int unit) {
    if (unit != _lowerE && unit != _upperE) return false;
    if (_at >= _data.length) return false;
    final next = _data.codeUnitAt(_at);
    return next != _lowerX && next != _lowerM;
  }

  /// Reads an arc flag; returns whether it is set.
  bool _flag() {
    if (_at >= _data.length) throw const _MalformedPath();
    final unit = _data.codeUnitAt(_at++);
    _skipSpacesOrComma();
    if (unit != _digitZero && unit != _digitOne) throw const _MalformedPath();
    return unit == _digitOne;
  }

  int _read() => _at < _data.length ? _data.codeUnitAt(_at++) : -1;

  void _skipSpaces() {
    while (_at < _data.length && _isSpace(_data.codeUnitAt(_at))) {
      _at++;
    }
  }

  void _skipSpacesOrComma() {
    _skipSpaces();
    if (_at < _data.length && _data.codeUnitAt(_at) == _comma) {
      _at++;
      _skipSpaces();
    }
  }

  static bool _isSpace(int unit) =>
      unit == _space ||
      unit == _lineFeed ||
      unit == _tab ||
      unit == _carriageReturn ||
      unit == _formFeed;

  static bool _isDigit(int unit) => unit >= _digitZero && unit <= _digitNine;

  static bool _isFinite(double value) =>
      -double.maxFinite <= value && value <= double.maxFinite;

  static bool _isNumberStart(int unit) =>
      _isDigit(unit) || unit == _plus || unit == _minus || unit == _period;

  static bool _isCommand(int unit) => _commands.contains(unit);

  static int _upperOf(int command) => command & ~_lowerCaseBit;

  static bool _isCubic(int command) {
    final upper = _upperOf(command);
    return upper == _cubicTo || upper == _smoothCubicTo;
  }

  static bool _isQuadratic(int command) {
    final upper = _upperOf(command);
    return upper == _quadraticTo || upper == _smoothQuadraticTo;
  }

  static bool _isCurve(int command) =>
      _isCubic(command) || _isQuadratic(command);

  /// Whether the upper-case [command] draws a line, `z` back to the subpath
  /// start included.
  static bool _isLine(int command) =>
      command == _lineTo ||
      command == _horizontalTo ||
      command == _verticalTo ||
      command == _close;
}
