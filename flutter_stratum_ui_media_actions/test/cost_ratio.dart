import 'dart:async' show FutureOr;
import 'dart:math' as math;

/// How many times [work] costs what [baseline] does.
///
/// Give a [baseline] whose cost stays near that of [work] while the protection
/// under test holds. The two take turns and each counts its fastest. Keep one
/// run to a few milliseconds: a busy machine interrupts every long run, while
/// some short ones pass whole.
Future<double> costRatio(
  FutureOr<void> Function() work, {
  required FutureOr<void> Function() baseline,
}) async {
  var workCost = await _cost(work);
  var baselineCost = await _cost(baseline);
  for (var turn = 1; turn < _turns; turn++) {
    workCost = math.min(workCost, await _cost(work));
    baselineCost = math.min(baselineCost, await _cost(baseline));
  }
  return workCost / baselineCost;
}

const int _turns = 40;

Future<int> _cost(FutureOr<void> Function() work) async {
  final watch = Stopwatch()..start();
  await work();
  return watch.elapsedMicroseconds + 1;
}
