import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_test/flutter_test.dart';

const _childKey = Key('child');

class _Harness {
  new({bool isOpen = true}) : isOpen = ValueNotifier<bool>(isOpen);

  final ValueNotifier<bool> isOpen;
  int goneCount = 0;

  Widget build({MediaQueryData data = const MediaQueryData()}) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: data,
        child: OverlayFade(
          isOpen: isOpen,
          onGone: () => goneCount++,
          child: const SizedBox(key: _childKey, width: 10, height: 10),
        ),
      ),
    );
  }
}

double _opacity(WidgetTester tester) {
  final fade = tester.widget<FadeTransition>(find.byType(FadeTransition));
  return fade.opacity.value;
}

Duration _fraction(Duration whole, double part) =>
    Duration(microseconds: (whole.inMicroseconds * part).round());

void main() {
  group('timing', () {
    testWidgets('fades in over the in duration on an ease-in-out sine curve', (
      tester,
    ) async {
      final harness = _Harness();
      await tester.pumpWidget(harness.build());
      expect(_opacity(tester), 0);

      await tester.pump();
      await tester.pump(_fraction(overlayFadeInDuration, 0.25));
      expect(_opacity(tester), closeTo(0.1464, 0.03));

      await tester.pump(_fraction(overlayFadeInDuration, 0.25));
      expect(_opacity(tester), closeTo(0.5, 0.03));

      await tester.pump(overlayFadeInDuration);
      expect(_opacity(tester), 1);
    });

    testWidgets(
      'fades out over the out duration on an ease-in-out sine curve',
      (tester) async {
        final harness = _Harness();
        await tester.pumpWidget(harness.build());
        await tester.pumpAndSettle();
        expect(_opacity(tester), 1);

        harness.isOpen.value = false;
        await tester.pump();
        await tester.pump(_fraction(overlayFadeOutDuration, 0.25));
        expect(_opacity(tester), closeTo(0.8536, 0.03));

        await tester.pump(_fraction(overlayFadeOutDuration, 0.25));
        expect(_opacity(tester), closeTo(0.5, 0.03));

        await tester.pump(overlayFadeOutDuration);
        expect(_opacity(tester), 0);
      },
    );

    testWidgets('tells its owner once after the fade-out', (tester) async {
      final harness = _Harness();
      await tester.pumpWidget(harness.build());
      await tester.pumpAndSettle();
      expect(harness.goneCount, 0);

      harness.isOpen.value = false;
      await tester.pump();
      await tester.pump(_fraction(overlayFadeOutDuration, 0.5));
      expect(harness.goneCount, 0);

      await tester.pumpAndSettle();
      expect(harness.goneCount, 1);
    });

    testWidgets('ignores pointers and drops semantics while closing', (
      tester,
    ) async {
      final harness = _Harness();
      await tester.pumpWidget(harness.build());
      await tester.pumpAndSettle();

      harness.isOpen.value = false;
      await tester.pump();
      await tester.pump(_fraction(overlayFadeOutDuration, 0.5));

      final ignore = tester.widget<IgnorePointer>(
        find.ancestor(
          of: find.byKey(_childKey),
          matching: find.byType(IgnorePointer),
        ),
      );
      final exclude = tester.widget<ExcludeSemantics>(
        find.ancestor(
          of: find.byKey(_childKey),
          matching: find.byType(ExcludeSemantics),
        ),
      );
      expect(ignore.ignoring, isTrue);
      expect(exclude.excluding, isTrue);
    });
  });

  group('reopen during the fade-out', () {
    testWidgets('reverses to fully shown and never tells its owner', (
      tester,
    ) async {
      final harness = _Harness();
      await tester.pumpWidget(harness.build());
      await tester.pumpAndSettle();

      harness.isOpen.value = false;
      await tester.pump();
      await tester.pump(_fraction(overlayFadeOutDuration, 0.5));
      final midway = _opacity(tester);
      expect(midway, lessThan(1));
      expect(midway, greaterThan(0));

      harness.isOpen.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      expect(_opacity(tester), greaterThanOrEqualTo(midway));

      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);
      expect(harness.goneCount, 0);
    });
  });

  group('reduced motion', () {
    for (final entry in <String, void Function(WidgetTester)>{
      'disableAnimations': (_) {},
      'platform reduceMotion': (tester) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      },
    }.entries) {
      testWidgets(
        'reduced motion: shows and hides at once under ${entry.key}',
        (tester) async {
          entry.value(tester);
          final harness = _Harness();
          await tester.pumpWidget(
            harness.build(
              data: MediaQueryData(
                disableAnimations: entry.key == 'disableAnimations',
              ),
            ),
          );
          await tester.pump();
          expect(_opacity(tester), 1);

          harness.isOpen.value = false;
          await tester.pump();
          expect(find.byKey(_childKey), findsNothing);
          expect(harness.goneCount, 1);
        },
      );
    }
  });

  group('tells its owner at most once', () {
    testWidgets('reduced motion: close, open, close in one frame fires once', (
      tester,
    ) async {
      final harness = _Harness();
      await tester.pumpWidget(
        harness.build(data: const MediaQueryData(disableAnimations: true)),
      );
      await tester.pump();

      harness.isOpen.value = false;
      harness.isOpen.value = true;
      harness.isOpen.value = false;
      await tester.pump();
      expect(harness.goneCount, 1);
    });

    testWidgets('built closed, it tells its owner once and shows nothing', (
      tester,
    ) async {
      final harness = _Harness(isOpen: false);
      await tester.pumpWidget(harness.build());
      await tester.pump();
      expect(_opacity(tester), 0);
      expect(harness.goneCount, 1);

      await tester.pumpAndSettle();
      expect(harness.goneCount, 1);
    });
  });

  group('swapping the notifier', () {
    testWidgets('follows the new notifier and ignores the old one', (
      tester,
    ) async {
      final oldOpen = ValueNotifier<bool>(true);
      final newOpen = ValueNotifier<bool>(true);
      var goneCount = 0;
      Widget fade(ValueNotifier<bool> isOpen) => Directionality(
        textDirection: TextDirection.ltr,
        child: OverlayFade(
          isOpen: isOpen,
          onGone: () => goneCount++,
          child: const SizedBox(key: _childKey, width: 10, height: 10),
        ),
      );

      await tester.pumpWidget(fade(oldOpen));
      await tester.pumpAndSettle();
      await tester.pumpWidget(fade(newOpen));
      await tester.pumpAndSettle();

      oldOpen.value = false;
      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);
      expect(goneCount, 0);

      newOpen.value = false;
      await tester.pumpAndSettle();
      expect(_opacity(tester), 0);
      expect(goneCount, 1);
    });
  });

  group('semantics', () {
    testWidgets(
      'screen reader: the open child keeps its node and a closing one drops it',
      (tester) async {
        final handle = tester.ensureSemantics();
        final isOpen = ValueNotifier<bool>(true);
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: OverlayFade(
              isOpen: isOpen,
              onGone: () {},
              child: Semantics(
                label: 'hint',
                child: const SizedBox(width: 10, height: 10),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.semantics.byLabel('hint'), findsOneWidget);

        isOpen.value = false;
        await tester.pump();
        await tester.pump(overlayFadeOutDuration ~/ 2);
        expect(find.semantics.byLabel('hint'), findsNothing);
        handle.dispose();
      },
    );
  });
}
