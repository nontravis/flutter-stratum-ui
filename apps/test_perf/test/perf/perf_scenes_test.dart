// ignore_for_file: implementation_imports
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/perf/perf_host.dart';
import '../../integration_test/perf/perf_kit.dart';
import '../../integration_test/perf/budget_scenes.dart';
import '../../integration_test/perf/perf_scenes.dart';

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
    const budget = [...pageScenes, 'S14-media-ground'];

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

    testWidgets('S14-media-ground scrolls its cards and raises nothing', (
      tester,
    ) async {
      final scene = perfScenesNamed('S14-media-ground').single;
      await tester.pumpWidget(perfHost(scene.build(const CurrentKit())));
      await tester.pump(settleTime);
      expect(find.byType(MediaGround), findsWidgets);
      double offset() => tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;

      var done = false;
      final drive = scene.drive(tester).whenComplete(() => done = true);
      // The first pump starts the scroll's ticker; the second moves it.
      await tester.pump();
      await tester.pump(traceWindow ~/ 4);
      expect(offset(), greaterThan(0));

      for (var left = 0; !done && left < 200; left++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(done, isTrue);
      await drive;

      expect(tester.takeException(), isNull);
      // Unmounts the grounds, whose quiet-wait timers must not outlive the
      // test.
      await tester.pumpWidget(const SizedBox());
    });
  });
}
