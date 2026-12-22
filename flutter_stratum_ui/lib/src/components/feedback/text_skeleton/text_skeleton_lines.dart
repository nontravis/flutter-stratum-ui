import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';

const _modulus = 2147483647; // 2^31 - 1
const _multiplier = 48271;
const List<StratumTextSkeletonLength> _steps = [
  StratumTextSkeletonLength.oneFifth,
  StratumTextSkeletonLength.twoFifths,
  StratumTextSkeletonLength.half,
  StratumTextSkeletonLength.threeFifths,
  StratumTextSkeletonLength.fourFifths,
  StratumTextSkeletonLength.full,
];
const _longestStep = 5;
const _shortestParagraphStep = 3;

/// Lists the length step of each of [lines] lines; none is `random`.
///
/// A fixed [length] gives full lines and a last line of [length]; `random`
/// walks a paragraph from [seed], the same on every platform. A [lines] below
/// 1 fails an assertion in debug and counts as 1 in release.
List<StratumTextSkeletonLength> textSkeletonLineLengths({
  required int lines,
  required StratumTextSkeletonLength length,
  required int seed,
}) {
  assert(lines >= 1, 'lines must be at least 1');
  // A release build has no assert: count below 1 reads as one line.
  final count = lines < 1 ? 1 : lines;
  if (length != StratumTextSkeletonLength.random) {
    return [...List.filled(count - 1, StratumTextSkeletonLength.full), length];
  }
  final generator = _Generator(seed);
  if (count == 1) return [_steps[generator.pick(_steps.length)]];
  var previous = generator.pickFrom(const [3, 4, 5]);
  final indices = [previous];
  for (var line = 1; line < count; line++) {
    final isLast = line == count - 1;
    final candidates = isLast
        ? [previous - 2, previous - 1]
        : [
            for (final step in [
              previous - 2,
              previous - 1,
              previous + 1,
              previous + 2,
            ])
              if (step >= _shortestParagraphStep && step <= _longestStep) step,
          ];
    previous = generator.pickFrom(candidates);
    indices.add(previous);
  }
  return [for (final index in indices) _steps[index]];
}

/// A Park–Miller generator: every product stays below 2^53, so it is exact on
/// the VM and in JavaScript, which `dart:math` `Random(seed)` does not promise.
class _Generator {
  new(int seed) : _state = _mix(seed);

  int _state;

  static int _start(int seed) => seed % (_modulus - 1) + 1;

  static int _next(int state) => state * _multiplier % _modulus;

  /// Scrambles [seed], so neighbouring seeds do not pick neighbouring steps.
  static int _mix(int seed) {
    var state = _start(seed);
    for (var round = 0; round < 3; round++) {
      state = _next(state);
      state = (state ^ (state >> 15)) % (_modulus - 1) + 1;
    }
    return state;
  }

  int pick(int count) {
    _state = _next(_state);
    return _state % count;
  }

  int pickFrom(List<int> candidates) => candidates[pick(candidates.length)];
}
