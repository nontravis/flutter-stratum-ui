import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

/// A component that opts out of the dimming and draws its own look.
class _OwnLook extends StratumStatelessWidget {
  const new({super.disabled});

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    final drawsOwnLook = disabled && !StratumDisabled.fadesOf(context);
    return SizedBox(
      key: drawsOwnLook ? _ownLookKey : _plainKey,
      width: 40,
      height: 20,
    );
  }
}

const _ownLookKey = ValueKey<String>('ownLook');
const _plainKey = ValueKey<String>('plain');

double _effectiveOpacity(Finder of) {
  var product = 1.0;
  for (final element
      in find
          .ancestor(of: of, matching: find.byType(AnimatedOpacity))
          .evaluate()) {
    product *= (element.widget as AnimatedOpacity).opacity;
  }
  return product;
}

void main() {
  group('StratumDisabled.fadesOf', () {
    testWidgets('a disabled component with no fading ancestor draws its own '
        'look and no fade', (tester) async {
      await tester.pumpWidget(themedHost(const _OwnLook(disabled: true)));
      expect(find.byKey(_ownLookKey), findsOneWidget);
      expect(_effectiveOpacity(find.byKey(_ownLookKey)), 1);
    });

    testWidgets('under a disabled StratumDisabled ancestor exactly one look '
        'shows: the ancestor fade, not the own look', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumDisabled(
            disabled: true,
            child: _OwnLook(disabled: true),
          ),
        ),
      );
      final dim = StratumThemeApplication.of(
        tester.element(find.byType(_OwnLook)),
      ).opacity.disabled;
      expect(find.byKey(_plainKey), findsOneWidget);
      expect(find.byKey(_ownLookKey), findsNothing);
      expect(_effectiveOpacity(find.byKey(_plainKey)), closeTo(dim, 0.001));
    });

    testWidgets('toggling the ancestor flips the own look with the fade', (
      tester,
    ) async {
      Widget host({required bool fading}) => themedHost(
        StratumDisabled(
          disabled: fading,
          child: const _OwnLook(disabled: true),
        ),
      );
      await tester.pumpWidget(host(fading: true));
      expect(find.byKey(_plainKey), findsOneWidget);
      await tester.pumpWidget(host(fading: false));
      expect(find.byKey(_ownLookKey), findsOneWidget);
      await tester.pumpWidget(host(fading: true));
      expect(find.byKey(_plainKey), findsOneWidget);
    });

    testWidgets('an enabled StratumDisabled ancestor does not fade, so the '
        'own look draws', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumDisabled(
            disabled: false,
            child: _OwnLook(disabled: true),
          ),
        ),
      );
      expect(find.byKey(_ownLookKey), findsOneWidget);
    });
  });

  group('StratumDisabled opacity', () {
    const subject = ValueKey<String>('subject');
    Widget host({double? opacity, bool dims = true}) => themedHost(
      StratumDisabled(
        disabled: true,
        opacity: opacity,
        dims: dims,
        child: const SizedBox(key: subject, width: 40, height: 20),
      ),
    );

    testWidgets('a custom opacity paints the subtree at that value', (
      tester,
    ) async {
      await tester.pumpWidget(host(opacity: 0.2));
      await tester.pumpAndSettle();
      expect(_effectiveOpacity(find.byKey(subject)), closeTo(0.2, 0.001));
    });

    testWidgets('a null opacity paints the theme disabled opacity', (
      tester,
    ) async {
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      final dim = StratumThemeApplication.of(
        tester.element(find.byKey(subject)),
      ).opacity.disabled;
      expect(_effectiveOpacity(find.byKey(subject)), closeTo(dim, 0.001));
    });

    testWidgets('dims false keeps full opacity whatever opacity holds', (
      tester,
    ) async {
      await tester.pumpWidget(host(opacity: 0.2, dims: false));
      await tester.pumpAndSettle();
      expect(_effectiveOpacity(find.byKey(subject)), 1);
    });

    for (final value in [-0.1, 1.1]) {
      test('an opacity of $value fails a debug assertion', () {
        expect(
          () => StratumDisabled(
            disabled: true,
            opacity: value,
            child: const SizedBox(),
          ),
          throwsAssertionError,
        );
      });
    }

    testWidgets('an ancestor with opacity 1 fades nothing, so a component own '
        'look still shows', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumDisabled(
            disabled: true,
            opacity: 1,
            child: _OwnLook(disabled: true),
          ),
        ),
      );
      expect(find.byKey(_ownLookKey), findsOneWidget);
    });

    testWidgets('an ancestor with a custom opacity below 1 fades, so the own '
        'look is skipped', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumDisabled(
            disabled: true,
            opacity: 0.8,
            child: _OwnLook(disabled: true),
          ),
        ),
      );
      expect(find.byKey(_plainKey), findsOneWidget);
    });

    for (final (name, nested) in <(String, StratumDisabled)>[
      (
        'an opacity of 1',
        const StratumDisabled(
          disabled: true,
          opacity: 1,
          child: _OwnLook(disabled: true),
        ),
      ),
      (
        'disabled false',
        const StratumDisabled(disabled: false, child: _OwnLook(disabled: true)),
      ),
    ]) {
      testWidgets('a nested StratumDisabled with $name under a fading one '
          'keeps the fade, so the own look is skipped', (tester) async {
        await tester.pumpWidget(
          themedHost(StratumDisabled(disabled: true, child: nested)),
        );
        expect(find.byKey(_plainKey), findsOneWidget);
        expect(find.byKey(_ownLookKey), findsNothing);
      });
    }

    testWidgets('a theme disabled opacity of 1 fades nothing, so the own look '
        'shows', (tester) async {
      final theme = fakeTheme.copyWith(
        opacity: StratumOpacityTokens.fromMap(const {
          'disabled': 1.0,
          'scrim': 0.5,
          'media-plate': 0.6,
        }),
      );
      await tester.pumpWidget(
        themedHost(
          theme: theme,
          const StratumDisabled(
            disabled: true,
            child: _OwnLook(disabled: true),
          ),
        ),
      );
      expect(find.byKey(_ownLookKey), findsOneWidget);
    });

    testWidgets('changing opacity while disabled animates over the theme '
        'duration and settles at the new value', (tester) async {
      double shown() => tester
          .widget<FadeTransition>(
            find
                .descendant(
                  of: find.byType(AnimatedOpacity),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;
      Widget at(double opacity) => themedHost(
        theme: motionTheme(fast: const Duration(milliseconds: 200)),
        StratumDisabled(
          disabled: true,
          opacity: opacity,
          child: const SizedBox(key: subject, width: 40, height: 20),
        ),
      );
      await tester.pumpWidget(at(0.2));
      await tester.pumpAndSettle();
      expect(shown(), closeTo(0.2, 0.001));
      await tester.pumpWidget(at(0.8));
      await tester.pump(const Duration(milliseconds: 100));
      expect(shown(), allOf(greaterThan(0.25), lessThan(0.75)));
      await tester.pumpAndSettle();
      expect(shown(), closeTo(0.8, 0.001));
    });
  });
}
