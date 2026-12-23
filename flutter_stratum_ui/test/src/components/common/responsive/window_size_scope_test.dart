import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';
import '../fakes/late_font_face.dart';

/// A component given a window size or a theme mode that shows [child].
class _Given extends StratumStatelessWidget {
  const new({super.windowSize, super.themeMode, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

void main() {
  void setWindowSize(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
  }

  testWidgets('of returns the window size class of the window size', (
    tester,
  ) async {
    setWindowSize(tester, const Size(900, 800));
    addTearDown(tester.view.reset);
    late WindowSize windowSize;

    await tester.pumpWidget(
      WindowSizeScope(
        child: Builder(
          builder: (context) {
            windowSize = WindowSizeScope.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(windowSize, WindowSize.tablet);
  });

  testWidgets('of throws a FlutterError without a WindowSizeScope ancestor', (
    tester,
  ) async {
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          WindowSizeScope.of(context);
          return const SizedBox();
        },
      ),
    );

    expect(
      tester.takeException(),
      isA<FlutterError>().having(
        (error) => error.message,
        'message',
        contains('No WindowSizeScope found'),
      ),
    );
  });

  testWidgets('rebuilds dependents only when the size crosses a '
      'breakpoint', (tester) async {
    setWindowSize(tester, const Size(400, 800));
    addTearDown(tester.view.reset);
    var dependentBuilds = 0;
    var independentBuilds = 0;

    await tester.pumpWidget(
      WindowSizeScope(
        child: Column(
          children: [
            Builder(
              builder: (context) {
                WindowSizeScope.of(context);
                dependentBuilds++;
                return const SizedBox();
              },
            ),
            Builder(
              builder: (context) {
                independentBuilds++;
                return const SizedBox();
              },
            ),
          ],
        ),
      ),
    );
    dependentBuilds = 0;
    independentBuilds = 0;

    for (var width = 401.0; width <= 1400; width++) {
      setWindowSize(tester, Size(width, 800));
      await tester.pump();
    }

    // Crosses 600 (shortest side) and 1200 (width).
    expect(dependentBuilds, 2);
    expect(independentBuilds, 0);
  });

  testWidgets('does not rebuild dependents when a phone rotates', (
    tester,
  ) async {
    setWindowSize(tester, const Size(393, 852));
    addTearDown(tester.view.reset);
    var dependentBuilds = 0;

    await tester.pumpWidget(
      WindowSizeScope(
        child: Builder(
          builder: (context) {
            WindowSizeScope.of(context);
            dependentBuilds++;
            return const SizedBox();
          },
        ),
      ),
    );
    dependentBuilds = 0;

    setWindowSize(tester, const Size(852, 393));
    await tester.pump();

    expect(dependentBuilds, 0);
  });

  testWidgets('maybeOf returns null without a WindowSizeScope ancestor', (
    tester,
  ) async {
    final seen = <WindowSize?>[];

    await tester.pumpWidget(
      Builder(
        builder: (context) {
          seen.add(WindowSizeScope.maybeOf(context));
          return const SizedBox();
        },
      ),
    );

    expect(seen, [null]);
  });

  testWidgets('maybeOf rebuilds its caller when a breakpoint is crossed', (
    tester,
  ) async {
    setWindowSize(tester, const Size(400, 800));
    addTearDown(tester.view.reset);
    final seen = <WindowSize?>[];

    await tester.pumpWidget(
      WindowSizeScope(
        child: Builder(
          builder: (context) {
            seen.add(WindowSizeScope.maybeOf(context));
            return const SizedBox();
          },
        ),
      ),
    );
    setWindowSize(tester, const Size(500, 800));
    await tester.pump();
    setWindowSize(tester, const Size(1300, 800));
    await tester.pump();

    expect(seen, [WindowSize.mobile, WindowSize.desktop]);
  });

  group('resolvedIn', () {
    final style = const WidgetStyle(padding: EdgeInsets.all(16))
        .at(desktop: const WidgetStyle(padding: EdgeInsets.all(32)));

    testWidgets('resolves .at() overrides for the scope and '
        'rebuilds its caller when a breakpoint is crossed', (tester) async {
      setWindowSize(tester, const Size(400, 800));
      addTearDown(tester.view.reset);
      final seen = <WidgetStyle>[];

      await tester.pumpWidget(
        WindowSizeScope(
          child: Builder(
            builder: (context) {
              seen.add(style.resolvedIn(context));
              return const SizedBox();
            },
          ),
        ),
      );
      setWindowSize(tester, const Size(1300, 800));
      await tester.pump();

      expect(seen, [
        style.resolve(WindowSize.mobile),
        style.resolve(WindowSize.desktop),
      ]);
      expect(seen.last.padding, const EdgeInsets.all(32));
      expect(seen.last.hasWindowOverrides, isFalse);
    });

    testWidgets('a style with no overrides returns itself '
        'and reads no scope', (tester) async {
      const bare = WidgetStyle(padding: EdgeInsets.all(16));
      late WidgetStyle resolved;

      await tester.pumpWidget(
        Builder(
          builder: (context) {
            resolved = bare.resolvedIn(context);
            return const SizedBox();
          },
        ),
      );

      expect(resolved, same(bare));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a style with overrides and no scope '
        "throws the scope's error", (tester) async {
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            style.resolvedIn(context);
            return const SizedBox();
          },
        ),
      );

      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          contains('No WindowSizeScope found'),
        ),
      );
    });
  });

  group('the Material theme of a given subtree after a Google face '
      'registers', () {
    setUp(fakeGoogleFaces);

    /// The Material themes a reader under [wrap] saw: one before the faces
    /// registered, one after, and one after a rebuild with nothing new.
    Future<List<ThemeData>> themesAcross(
      WidgetTester tester,
      Widget Function(Widget reader) wrap,
    ) async {
      final seen = <ThemeData>[];
      final theme = centeredGoogleTheme('Late');
      Widget host() => themedHost(
        wrap(
          Builder(
            builder: (context) {
              Theme.of(context);
              seen.add(context.findAncestorWidgetOfExactType<Theme>()!.data);
              return const SizedBox();
            },
          ),
        ),
        theme: theme,
      );
      await tester.pumpWidget(host());
      final before = seen.last;
      registerBothFaces('Late');
      await tester.pump();
      final after = seen.last;
      await tester.pumpWidget(host());
      return [before, after, seen.last];
    }

    void expectFaceChange(List<ThemeData> themes) {
      expect(
        [for (final theme in themes) theme.textTheme.bodyMedium!.fontFamily],
        ['Late patched', 'Late plain', 'Late plain'],
      );
      expect(themes[2], same(themes[1]));
    }

    testWidgets('a given mode names the plain face, in one theme instance '
        'until the next registration', (tester) async {
      expectFaceChange(
        await themesAcross(
          tester,
          (reader) => _Given(themeMode: ThemeMode.light, child: reader),
        ),
      );
    });

    testWidgets('a given window size names the plain face, in one theme '
        'instance until the next registration', (tester) async {
      // A theme the app sets itself stays one instance across the change.
      final own = ThemeData();
      expectFaceChange(
        await themesAcross(
          tester,
          (reader) => Theme(
            data: own,
            child: _Given(windowSize: WindowSize.mobile, child: reader),
          ),
        ),
      );
    });
  });
}
