import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

/// The work the renderer does to dash one path.
///
/// [boundaries] counts the dash boundaries cut, [emitted] the commands the
/// dashed path holds, and [measureUnits] the `computeLength` leaves of every
/// curve measure, one unit per 16 leaves rounded up.
class RendererDashWork {
  const new({
    required this.boundaries,
    required this.emitted,
    required this.measureUnits,
  });

  final int boundaries;
  final int emitted;
  final int measureUnits;
}

/// Replays vector_graphics_compiler 1.3.8's `Path.dashed` on [path] with the
/// dash list [intervals], returning the work it does.
///
/// A test-only port of `_PathDasher` and `CubicToCommand.computeLength`, with
/// the logic unchanged and counters added. [intervals] must not be all zeros.
RendererDashWork rendererDashWork(Path path, List<double> intervals) {
  final dasher = _PathDasher(intervals)..dash(path);
  return RendererDashWork(
    boundaries: dasher.boundaries,
    emitted: dasher.emitted,
    measureUnits: dasher.measureUnits,
  );
}

const int _leavesPerUnit = 16;

class _CircularIntervalList {
  new(this._vals)
    : assert(_vals.isNotEmpty, 'the dash list holds a value'),
      assert(!_vals.every((val) => val == 0), 'the dash list is not all zeros');

  final List<double> _vals;
  int _idx = 0;

  double get next {
    if (_idx >= _vals.length) {
      _idx = 0;
    }
    return _vals[_idx++];
  }
}

class _PathDasher {
  new(List<double> intervals)
    : assert(
        !intervals.every((interval) => interval == 0),
        'the dash list is not all zeros',
      ),
      _intervals = _CircularIntervalList(intervals);

  final _CircularIntervalList _intervals;

  late double length;
  Point currentPoint = Point.zero;
  Point currentSubpathPoint = Point.zero;
  late bool draw;

  int boundaries = 0;
  int emitted = 0;
  int measureUnits = 0;

  void _dashLineTo(Point target) {
    var distance = Point.distance(currentPoint, target);

    if (distance <= 0 || length <= 0) {
      return;
    }

    while (distance >= length) {
      final t = length / distance;
      currentPoint = Point.lerp(currentPoint, target, t);
      length = _intervals.next;

      boundaries++;
      emitted++;

      distance = Point.distance(currentPoint, target);
      draw = !draw;
    }
    if (distance > 0) {
      length -= distance;
      if (draw) {
        emitted++;
      }
    }
    currentPoint = target;
  }

  /// The renderer's `computeLength`, counting the leaves it cuts.
  double _computeLength(CubicToCommand cubic, Point start) {
    const tolerance = 1 / 2 * 3;
    var leaves = 0;

    double compute(Point p1, Point cp1, Point cp2, Point p2, double distance) {
      var total = distance;
      if (Point.distance(cp1, Point.lerp(p1, p2, 1 / 3)) > tolerance ||
          Point.distance(cp2, Point.lerp(p1, p2, 2 / 3)) > tolerance) {
        final points = CubicToCommand.subdivide(p1, cp1, cp2, p2, .5);
        total = compute(points[0], points[1], points[2], points[3], total);
        total = compute(points[3], points[4], points[5], points[6], total);
      } else {
        leaves++;
        total += Point.distance(p1, p2);
      }
      return total;
    }

    final distance = compute(
      start,
      cubic.controlPoint1,
      cubic.controlPoint2,
      cubic.endPoint,
      0,
    );
    measureUnits += (leaves + _leavesPerUnit - 1) ~/ _leavesPerUnit;
    return distance;
  }

  CubicToCommand _cubicFrom(List<Point> points, int first) => CubicToCommand(
    points[first].x,
    points[first].y,
    points[first + 1].x,
    points[first + 1].y,
    points[first + 2].x,
    points[first + 2].y,
  );

  void _dashCubicTo(CubicToCommand command) {
    var cubic = command;
    var distance = _computeLength(cubic, currentPoint);
    while (distance >= length) {
      final t = length / distance;
      final dividedPoints = CubicToCommand.subdivide(
        currentPoint,
        cubic.controlPoint1,
        cubic.controlPoint2,
        cubic.endPoint,
        t,
      );
      currentPoint = dividedPoints[3];
      boundaries++;
      emitted++;
      cubic = _cubicFrom(dividedPoints, 4);
      length = _intervals.next;
      distance = _computeLength(cubic, currentPoint);
      draw = !draw;
    }
    length -= distance;
    currentPoint = cubic.endPoint;
    if (draw) {
      emitted++;
    }
  }

  void dash(Path path) {
    length = _intervals.next;
    draw = true;
    for (final command in path.commands) {
      switch (command.type) {
        case PathCommandType.move:
          final move = command as MoveToCommand;
          currentPoint = Point(move.x, move.y);
          currentSubpathPoint = currentPoint;
          emitted++;
        case PathCommandType.line:
          final line = command as LineToCommand;
          _dashLineTo(Point(line.x, line.y));
        case PathCommandType.cubic:
          _dashCubicTo(command as CubicToCommand);
        case PathCommandType.close:
          _dashLineTo(currentSubpathPoint);
          currentPoint = currentSubpathPoint;
      }
    }
  }
}
