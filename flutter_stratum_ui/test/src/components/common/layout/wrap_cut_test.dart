import 'package:flutter_stratum_ui/src/components/common/layout/wrap_cut.dart';
import 'package:flutter_test/flutter_test.dart';

/// Twelve 40 px children.
final _twelve = List<double>.filled(12, 40);

void main() {
  group('cutWrap', () {
    test("runs follow Flutter's run rule", () {
      final cut = cutWrap(
        extents: List<double>.filled(5, 40),
        limit: 100,
        spacing: 10,
      );

      expect(cut.runOf, [0, 0, 1, 1, 2]);
      expect(cut.overflowRun, isNull);
      expect(cut.runCount, 3);
    });

    test('a child within precisionErrorTolerance of the limit '
        'stays in its run', () {
      final cut = cutWrap(extents: [50, 50], limit: 100 - 1e-11, spacing: 0);

      expect(cut.runOf, [0, 0]);
    });

    test('an oversize child takes a run of its own', () {
      final cut = cutWrap(extents: [300, 40], limit: 190, spacing: 10);

      expect(cut.runOf, [0, 1]);
    });

    test('two runs hold 8 children and the '
        'overflow child, which counts 4', () {
      final counts = <int>[];
      final cut = cutWrap(
        extents: _twelve,
        limit: 230,
        spacing: 10,
        maxRuns: 2,
        overflowExtent: (count) {
          counts.add(count);
          return 30;
        },
      );

      expect(cut.runOf, [0, 0, 0, 0, 1, 1, 1, 1]);
      expect(cut.overflowRun, 1);
      expect(counts, [4]);
    });

    test('the limit that hides more wins', () {
      final counts = <int>[];
      double more(int count) {
        counts.add(count);
        return 30;
      }

      final byChildren = cutWrap(
        extents: _twelve,
        limit: 230,
        spacing: 10,
        maxRuns: 2,
        maxChildren: 5,
        overflowExtent: more,
      );
      final byRuns = cutWrap(
        extents: _twelve,
        limit: 230,
        spacing: 10,
        maxRuns: 2,
        maxChildren: 10,
        overflowExtent: more,
      );

      expect(byChildren.runOf, [0, 0, 0, 0, 1]);
      expect(byChildren.overflowRun, 1);
      expect(byRuns.shown, 8);
      expect(counts, [7, 4]);
    });

    test('with nothing hidden no overflow child is '
        'asked for', () {
      var asked = false;
      final cut = cutWrap(
        extents: List<double>.filled(4, 40),
        limit: 230,
        spacing: 10,
        maxRuns: 2,
        overflowExtent: (_) {
          asked = true;
          return 30;
        },
      );

      expect(cut.runOf, [0, 0, 0, 0]);
      expect(cut.overflowRun, isNull);
      expect(asked, isFalse);
    });

    test('an overflow child with both limits null shows every '
        'child and is never asked for', () {
      var asked = false;
      final cut = cutWrap(
        extents: _twelve,
        limit: 230,
        spacing: 10,
        overflowExtent: (_) {
          asked = true;
          return 30;
        },
      );

      expect(cut.shown, 12);
      expect(cut.overflowRun, isNull);
      expect(asked, isFalse);
    });

    test('with no overflow extent the cut hides with no '
        'overflow child', () {
      final cut = cutWrap(
        extents: _twelve,
        limit: 230,
        spacing: 10,
        maxRuns: 2,
      );

      expect(cut.shown, 8);
      expect(cut.overflowRun, isNull);
      expect(cut.runCount, 2);
    });

    test('below maxRuns an overflow child that does not fit '
        'opens a new run', () {
      for (final maxRuns in [null, 3]) {
        final cut = cutWrap(
          extents: _twelve,
          limit: 190,
          spacing: 10,
          maxRuns: maxRuns,
          maxChildren: 4,
          overflowExtent: (_) => 30,
        );

        expect(cut.runOf, [0, 0, 0, 0], reason: 'maxRuns $maxRuns');
        expect(cut.overflowRun, 1, reason: 'maxRuns $maxRuns');
      }
    });

    test('at the maxRuns cap shown children hide '
        'from the end, one at a time, and the count grows with each', () {
      final counts = <int>[];
      final cut = cutWrap(
        extents: _twelve,
        limit: 190,
        spacing: 10,
        maxRuns: 2,
        overflowExtent: (count) {
          counts.add(count);
          return 90;
        },
      );

      expect(cut.runOf, [0, 0, 0, 0, 1, 1]);
      expect(cut.overflowRun, 1);
      expect(counts, [4, 5, 6]);
    });

    test('under maxRuns 1 an oversize first child hides for '
        'an overflow child that fits alone, which counts it', () {
      final counts = <int>[];
      final cut = cutWrap(
        extents: [400, 40, 40],
        limit: 230,
        spacing: 10,
        maxRuns: 1,
        overflowExtent: (count) {
          counts.add(count);
          return 30;
        },
      );

      expect(cut.runOf, isEmpty);
      expect(cut.overflowRun, 0);
      expect(counts, [2, 3]);
    });

    test('an overflow child wider than a run sits alone in the '
        'last allowed run', () {
      final counts = <int>[];
      double wide(int count) {
        counts.add(count);
        return 300;
      }

      final two = cutWrap(
        extents: _twelve,
        limit: 190,
        spacing: 10,
        maxRuns: 2,
        overflowExtent: wide,
      );
      expect(two.runOf, [0, 0, 0, 0]);
      expect(two.overflowRun, 1);
      expect(counts, [4, 5, 6, 7, 8]);

      counts.clear();
      final one = cutWrap(
        extents: _twelve,
        limit: 190,
        spacing: 10,
        maxRuns: 1,
        overflowExtent: wide,
      );
      expect(one.runOf, isEmpty);
      expect(one.overflowRun, 0);
      expect(counts, [8, 9, 10, 11, 12]);
    });

    test('maxChildren 0 shows the overflow child '
        'alone with every child counted', () {
      final counts = <int>[];
      final counted = cutWrap(
        extents: List<double>.filled(5, 40),
        limit: 230,
        spacing: 10,
        maxChildren: 0,
        overflowExtent: (count) {
          counts.add(count);
          return 30;
        },
      );
      final bare = cutWrap(
        extents: List<double>.filled(5, 40),
        limit: 230,
        spacing: 10,
        maxChildren: 0,
      );

      expect(counted.runOf, isEmpty);
      expect(counted.overflowRun, 0);
      expect(counted.runCount, 1);
      expect(counts, [5]);
      expect(bare.runOf, isEmpty);
      expect(bare.overflowRun, isNull);
      expect(bare.runCount, 0);
    });

    test('no children cut to nothing', () {
      final cut = cutWrap(
        extents: const [],
        limit: 230,
        spacing: 10,
        maxRuns: 2,
        overflowExtent: (_) => 30,
      );

      expect(cut.runOf, isEmpty);
      expect(cut.overflowRun, isNull);
      expect(cut.runCount, 0);
    });

    test('an extra hidden count builds the overflow child when every '
        'child fits', () {
      final counts = <int>[];
      final cut = cutWrap(
        extents: List<double>.filled(3, 40),
        limit: 230,
        spacing: 10,
        maxRuns: 1,
        extraHiddenCount: 4,
        overflowExtent: (count) {
          counts.add(count);
          return 30;
        },
      );

      expect(cut.shown, 3);
      expect(cut.overflowRun, 0);
      expect(counts, [4]);
    });

    test('an extra hidden count adds to the count the cut hides', () {
      final counts = <int>[];
      cutWrap(
        extents: List<double>.filled(6, 40),
        limit: 230,
        spacing: 10,
        maxChildren: 2,
        extraHiddenCount: 5,
        overflowExtent: (count) {
          counts.add(count);
          return 30;
        },
      );

      expect(counts.last, 9);
    });

    test('a negative spacing cuts by the overlapped extent', () {
      final cut = cutWrap(
        extents: List<double>.filled(6, 24),
        limit: 72,
        spacing: -8,
        maxRuns: 1,
      );

      expect(cut.shown, 4);
    });
  });
}
