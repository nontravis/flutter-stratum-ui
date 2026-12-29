// ignore_for_file: implementation_imports
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/perf/perf_host.dart';
import '../../integration_test/perf/perf_kit.dart';
import '../../integration_test/perf/budget_scenes.dart';
import '../../integration_test/perf/perf_scenes.dart';
import '../../integration_test/widgets/chart_reading.dart';

/// A kit that fails the test when a scene draws through it.
class _RefusingKit implements PerfKit {
  const new();

  @override
  Widget row({
    WidgetStyle? style,
    VoidCallback? onTap,
    required MainAxisAlignment mainAxisAlignment,
    required List<Widget> children,
  }) => throw StateError('row called');

  @override
  Widget column({
    required MainAxisSize mainAxisSize,
    required CrossAxisAlignment crossAxisAlignment,
    bool crossAxisIntrinsic = false,
    required List<Widget> children,
  }) => throw StateError('column called');

  @override
  Widget container({WidgetStyle? style, Widget? child}) =>
      throw StateError('container called');

  @override
  Widget reorderList({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) => throw StateError('reorderList called');

  @override
  Widget wrap({
    required double gap,
    required int maxRuns,
    required int maxChildren,
    required Widget Function(BuildContext context, int hiddenCount)
    overflowBuilder,
    required List<Widget> children,
  }) => throw StateError('wrap called');

  @override
  Widget extraCountWrap({
    required double gap,
    required int maxRuns,
    required int extraHiddenCount,
    required Widget Function(BuildContext context, int hiddenCount)
    overflowBuilder,
    required List<Widget> children,
  }) => throw StateError('extraCountWrap called');
}

const _frame = Duration(milliseconds: 16);

/// The longest a test waits, on the real clock, for the reads under way.
const _readBudget = Duration(seconds: 10);

/// Frames that end inside one rest of the S14 drive, past the quiet wait, the
/// reads, and the fades.
const _restFrames = 40;

/// Pumps [count] frames, letting each snapshot finish in real time before the
/// next, so the reads take no more of a rest than the frames between them.
///
/// A frame has a length, since a fade holds back the next read until it ends.
Future<void> _pumpFrames(WidgetTester tester, int count) async {
  for (var frame = 0; frame < count; frame++) {
    await tester.pump(_frame);
    final clock = Stopwatch()..start();
    while (_isReading(tester)) {
      if (clock.elapsed > _readBudget) fail('a media ground is still reading');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1)),
      );
      await tester.pump();
    }
  }
}

bool _isReading(WidgetTester tester) => tester
    .widgetList<MediaGroundPicture>(find.byType(MediaGroundPicture))
    .any((picture) => picture.link.isReading);

/// Pumps until [position] has scrolled and stopped.
Future<void> _pumpToRest(WidgetTester tester, ScrollPosition position) async {
  final start = position.pixels;
  for (var left = 200; left > 0; left--) {
    await tester.pump(_frame);
    if (position.pixels != start && !position.isScrollingNotifier.value) return;
  }
  fail('the drive never rests');
}

/// How many snapshots the ground around [caption] started.
int _readsOf(WidgetTester tester, Finder caption) {
  final ground = find.ancestor(of: caption, matching: find.byType(MediaGround));
  return tester
      .widget<MediaGroundPicture>(
        find.descendant(of: ground, matching: find.byType(MediaGroundPicture)),
      )
      .link
      .readCount;
}

/// The color the like button's glyph draws with, on the card of [caption].
Color? _glyphColor(WidgetTester tester, Finder caption) {
  final ground = find.ancestor(of: caption, matching: find.byType(MediaGround));
  final button = find.descendant(
    of: ground,
    matching: find.byType(StratumIconButton),
  );
  return tester
      .widget<RichText>(
        find.descendant(of: button, matching: find.byType(RichText)),
      )
      .text
      .style
      ?.color;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadPerfTheme);

  group('perfScenes', () {
    test('lists the scenes in run order, the S2-plain '
        'null control first', () {
      expect(
        [for (final scene in perfScenes) scene.key],
        [
          'S2-plain',
          'S1',
          'S1-fast',
          'S2',
          'S2-box',
          'S3',
          'S4',
          'S5',
          'S6-intrinsic',
          'S7',
          'S8-loading',
          'S9-wrap',
        ],
      );
    });

    for (final kit in const <PerfKit>[CurrentKit(), BaselineKit()]) {
      for (final scene in perfScenes) {
        testWidgets('${scene.key} builds and passes its check with '
            '${kit.runtimeType}', (tester) async {
          await tester.pumpWidget(perfHost(scene.build(kit)));
          await scene.check?.call(tester, kit);
          expect(tester.takeException(), isNull);
          // Unmounts S4, whose periodic timer must not outlive the test.
          await tester.pumpWidget(const SizedBox());
        });
      }
    }

    testWidgets('S2-plain never calls the kit', (tester) async {
      await tester.pumpWidget(
        perfHost(perfScene('S2-plain').build(const _RefusingKit())),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(AnimatedStyledBox), findsNothing);
    });

    testWidgets("S2-plain's check draws S2-box with the current kit on both "
        'sides', (tester) async {
      final scene = perfScene('S2-plain');
      await tester.pumpWidget(perfHost(scene.build(const _RefusingKit())));

      await scene.check!(tester, const _RefusingKit());

      expect(tester.takeException(), isNull);
      expect(find.byType(AnimatedStyledBox), findsNothing);
    });
  });

  group('perfScenesNamed', () {
    List<String> keys(String names) => [
      for (final scene in perfScenesNamed(names)) scene.key,
    ];

    test('gives every scene for an empty list', () {
      expect(keys(''), [for (final scene in perfScenes) scene.key]);
    });

    test('keeps the named scenes in catalog order', () {
      expect(keys('S5,S2-plain,S1'), ['S2-plain', 'S1', 'S5']);
    });

    test('rejects an unknown scene', () {
      expect(() => perfScenesNamed('S2-plain,S9'), throwsArgumentError);
    });

    const pageScenes = [
      'S10-flight',
      'S11-crossfade',
      'S12-container',
      'S13-container-drag',
    ];
    const budget = [...pageScenes, 'S14-media-ground', 'S15-chart-read'];

    test(
      'resolves the budget scenes by name and keeps them out of the catalog',
      () {
        expect(keys(budget.join(',')), budget);
        final catalog = [for (final scene in perfScenes) scene.key];
        for (final name in budget) {
          expect(catalog, isNot(contains(name)));
        }
      },
    );

    test('marks every budget scene current-only and no catalog scene', () {
      expect(budgetScenes.every((scene) => scene.currentOnly), isTrue);
      expect(perfScenes.any((scene) => scene.currentOnly), isFalse);
    });

    for (final name in pageScenes) {
      testWidgets('$name opens its page and closes it again', (tester) async {
        final scene = perfScenesNamed(name).single;
        await tester.pumpWidget(perfHost(scene.build(const CurrentKit())));
        await tester.pump(settleTime);

        await scene.drive(tester);

        expect(tester.takeException(), isNull);
        expect(find.byType(SharedElement), findsWidgets);
      });
    }

    testWidgets('S14-media-ground rests between scrolls and reads the new '
        'cards', (tester) async {
      final scene = perfScenesNamed('S14-media-ground').single;
      await tester.pumpWidget(perfHost(scene.build(const CurrentKit())));
      await tester.pump(settleTime);
      await _pumpFrames(tester, _restFrames);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      // Neither card is built before the drive, so its read is the drive's.
      final bright = find.text('Picture 6');
      final dark = find.text('Picture 7');
      expect(bright, findsNothing);
      expect(dark, findsNothing);

      var done = false;
      final drive = scene.drive(tester).whenComplete(() => done = true);
      await _pumpToRest(tester, position);
      await _pumpFrames(tester, _restFrames);
      await _pumpToRest(tester, position);
      final restOffset = position.pixels;
      await _pumpFrames(tester, _restFrames);

      expect(restOffset, greaterThan(0));
      expect(position.pixels, restOffset);
      expect(_readsOf(tester, bright), greaterThan(0));
      expect(_readsOf(tester, dark), greaterThan(0));
      expect(_glyphColor(tester, bright), const Color(0xFF000000));
      expect(_glyphColor(tester, dark), const Color(0xFFFFFFFF));
      // The drive draws nothing while it rests.
      expect(tester.binding.hasScheduledFrame, isFalse);

      for (var left = 0; !done && left < 200; left++) {
        await tester.pump(_frame);
      }
      expect(done, isTrue);
      await drive;

      expect(position.pixels, 0);
      expect(tester.takeException(), isNull);
      // Unmounts the grounds, whose quiet-wait timers must not outlive the
      // test.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('S15-chart-read reads new days in both directions', (
      tester,
    ) async {
      final days = <DateTime>[];
      var cardsSeen = 0;
      // The card is internal to the package, so it is found by its name.
      final card = find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == 'ChartCard',
      );
      await tester.pumpWidget(
        perfHost(
          ChartReading(
            kit: const CurrentKit(),
            onHighlightChanged: (hit) {
              if (hit?.date case final date?) {
                days.add(date);
                if (card.evaluate().isNotEmpty) cardsSeen++;
              }
            },
          ),
        ),
      );
      await tester.pump(settleTime);

      await perfScenesNamed('S15-chart-read').single.drive(tester);

      expect(tester.takeException(), isNull);
      expect(days.length, greaterThanOrEqualTo(100));
      // The first day is told before its card is built.
      expect(cardsSeen, greaterThanOrEqualTo(days.length - 1));
      final turn = days.indexOf(days.reduce((a, b) => a.isAfter(b) ? a : b));
      final rising = days.sublist(0, turn + 1);
      final falling = days.sublist(turn);
      expect(rising.length, greaterThan(1));
      expect(falling.length, greaterThan(1));
      expect(rising, orderedEquals([...rising]..sort()));
      expect(
        falling,
        orderedEquals([...falling]..sort((a, b) => b.compareTo(a))),
      );
      // Unmounts the chart and its card.
      await tester.pumpWidget(const SizedBox());
    });
  });
}
