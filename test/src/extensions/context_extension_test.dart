import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart'
    show DeviceWindowContextExtension;
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/extensions/reduce_motion_scope.dart'
    show ReduceMotionScope;
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../components/common/fakes/fake_stratum_theme.dart';

/// A component given a theme mode that shows [child].
class _Given extends StratumStatelessWidget {
  const new({super.themeMode, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

void main() {
  group('context.reducesMotion', () {
    void useFeatures(WidgetTester tester, FakeAccessibilityFeatures features) {
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          features;
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }

    /// The result of `context.reducesMotion` below [data], or below no
    /// [MediaQuery] of the test's own when [data] is null.
    Future<bool> read(WidgetTester tester, {MediaQueryData? data}) async {
      late bool result;
      Widget probe = Builder(
        builder: (context) {
          result = context.reducesMotion;
          return const SizedBox();
        },
      );
      if (data != null) probe = MediaQuery(data: data, child: probe);
      await tester.pumpWidget(probe);
      return result;
    }

    testWidgets('is false when neither the app nor the platform asks', (
      tester,
    ) async {
      expect(await read(tester, data: const MediaQueryData()), isFalse);
    });

    testWidgets('is false without a flag and no MediaQuery of its own', (
      tester,
    ) async {
      expect(await read(tester), isFalse);
    });

    testWidgets("is true for the app's MediaQuery disableAnimations", (
      tester,
    ) async {
      expect(
        await read(tester, data: const MediaQueryData(disableAnimations: true)),
        isTrue,
      );
    });

    testWidgets("is true for the app's MediaQuery reduceMotion", (
      tester,
    ) async {
      expect(
        await read(tester, data: const MediaQueryData(reduceMotion: true)),
        isTrue,
      );
    });

    testWidgets('is true for the platform reduceMotion with no MediaQuery', (
      tester,
    ) async {
      useFeatures(tester, const FakeAccessibilityFeatures(reduceMotion: true));

      expect(await read(tester), isTrue);
    });

    testWidgets('counts the platform reduceMotion under a MediaQuery that does '
        'not copy it', (tester) async {
      useFeatures(tester, const FakeAccessibilityFeatures(reduceMotion: true));

      expect(await read(tester, data: const MediaQueryData()), isTrue);
    });

    testWidgets('rebuilds a reader when the platform reduceMotion flips', (
      tester,
    ) async {
      final seen = <bool>[];
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) => Builder(
            builder: (context) {
              seen.add(context.reducesMotion);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(seen.last, isFalse);

      useFeatures(tester, const FakeAccessibilityFeatures(reduceMotion: true));
      await tester.pump();

      expect(seen.last, isTrue);
    });

    testWidgets("lets the app's MediaQuery override the platform "
        'disableAnimations', (tester) async {
      useFeatures(
        tester,
        const FakeAccessibilityFeatures(disableAnimations: true),
      );

      expect(await read(tester, data: const MediaQueryData()), isFalse);
    });

    /// The result of `context.reducesMotion` below a [ReduceMotionScope] set
    /// to [scope], inside a [MediaQuery] of [data] when given.
    Future<bool> readInScope(
      WidgetTester tester, {
      required bool scope,
      MediaQueryData? data,
    }) async {
      late bool result;
      Widget probe = ReduceMotionScope(
        reduceMotion: scope,
        child: Builder(
          builder: (context) {
            result = context.reducesMotion;
            return const SizedBox();
          },
        ),
      );
      if (data != null) probe = MediaQuery(data: data, child: probe);
      await tester.pumpWidget(probe);
      return result;
    }

    testWidgets(
      'is true below a scope that asks for reduced motion on a platform that '
      'does not',
      (tester) async {
        expect(await readInScope(tester, scope: true), isTrue);
      },
    );

    testWidgets(
      'stays true below a scope set to false while the platform asks for '
      'reduced motion',
      (tester) async {
        useFeatures(
          tester,
          const FakeAccessibilityFeatures(reduceMotion: true),
        );

        expect(await readInScope(tester, scope: false), isTrue);
      },
    );

    testWidgets(
      "stays true below a scope set to false when the app's MediaQuery "
      'disables animations',
      (tester) async {
        expect(
          await readInScope(
            tester,
            scope: false,
            data: const MediaQueryData(disableAnimations: true),
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'is false below a scope set to false when neither the app nor the '
      'platform reduces motion',
      (tester) async {
        expect(
          await readInScope(tester, scope: false, data: const MediaQueryData()),
          isFalse,
        );
      },
    );

    testWidgets('follows the platform with no scope above', (tester) async {
      useFeatures(tester, const FakeAccessibilityFeatures(reduceMotion: true));

      expect(await read(tester), isTrue);
    });

    testWidgets('rebuilds a dependent when the scope flips', (tester) async {
      final reads = <bool>[];
      late StateSetter flip;
      var scope = false;
      // One instance, so only the scope's notification can rebuild it.
      final probe = Builder(
        builder: (context) {
          reads.add(context.reducesMotion);
          return const SizedBox();
        },
      );
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            flip = setState;
            return ReduceMotionScope(reduceMotion: scope, child: probe);
          },
        ),
      );

      flip(() => scope = true);
      await tester.pump();

      expect(reads, [false, true]);
    });
  });

  final light = fakeTheme.copyWith(
    defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.small),
  );
  final dark = fakeTheme.copyWith(
    defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.large),
  );

  /// What [read] returns while a probe builds under a theme application
  /// of [light] and [dark] in [mode], or under no application at all.
  Future<T> readAt<T>(
    WidgetTester tester,
    T Function(BuildContext context) read, {
    ThemeMode mode = ThemeMode.light,
    bool themed = true,
  }) async {
    late T result;
    final probe = Builder(
      builder: (context) {
        result = read(context);
        return const SizedBox();
      },
    );
    await tester.pumpWidget(
      themed
          ? StratumThemeApplication(
              themes: StratumThemeSet(light: light, dark: dark),
              themeMode: mode,
              child: probe,
            )
          : probe,
    );
    return result;
  }

  group('context.themeData', () {
    testWidgets('reads the data of the app mode', (tester) async {
      final data = await readAt(tester, (c) => c.themeData());
      expect(data, same(light));
    });

    testWidgets('reads the data of a given mode', (tester) async {
      final data = await readAt(tester, (c) => c.themeData(ThemeMode.dark));
      expect(data, same(dark));
    });

    testWidgets('with no mode under a component given dark reads the dark '
        'data and its default widget size', (tester) async {
      late StratumThemeData data;
      late WidgetSize size;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: StratumThemeSet(light: light, dark: dark),
          themeMode: ThemeMode.light,
          child: _Given(
            themeMode: ThemeMode.dark,
            child: Builder(
              builder: (context) {
                data = context.themeData();
                size = context.defaultWidgetSize();
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(data, same(dark));
      expect(size, WidgetSize.large);
    });

    testWidgets('throws a FlutterError naming the application '
        'with no theme above', (tester) async {
      await readAt(tester, (c) => c, themed: false).then((context) {
        expect(
          () => context.themeData(),
          throwsA(
            isA<FlutterError>().having(
              (e) => e.message,
              'message',
              contains('StratumThemeApplication'),
            ),
          ),
        );
      });
    });
  });

  group('context.defaultWidgetSize', () {
    testWidgets('reads the default widget size of the app mode', (
      tester,
    ) async {
      expect(
        await readAt(tester, (c) => c.defaultWidgetSize()),
        WidgetSize.small,
      );
    });

    testWidgets('reads the dark data size for the dark mode', (tester) async {
      expect(
        await readAt(tester, (c) => c.defaultWidgetSize(ThemeMode.dark)),
        WidgetSize.large,
      );
    });
  });

  group('context.windowSize', () {
    testWidgets('reads tablet from the nearest window size scope', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 1000);
      addTearDown(tester.view.reset);
      late WindowSize size;
      await tester.pumpWidget(
        WindowSizeScope(
          child: Builder(
            builder: (context) {
              size = context.windowSize;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(size, WindowSize.tablet);
    });

    testWidgets('throws the scope error with no scope above', (tester) async {
      final context = await readAt(tester, (c) => c, themed: false);
      expect(() => context.windowSize, throwsA(isA<FlutterError>()));
    });

    for (final (name, read) in <(String, WindowSize Function(BuildContext))>[
      ('context.windowSize', (context) => context.windowSize),
      (
        'context.deviceWindow.windowSize',
        (context) => context.deviceWindow.windowSize,
      ),
    ]) {
      testWidgets("$name returns a component's given size in its build and "
          'subtree', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(400, 800);
        addTearDown(tester.view.reset);
        final own = <WindowSize>[];
        final below = <WindowSize>[];

        await tester.pumpWidget(
          WindowSizeScope(
            child: _GivenSizeProbe(
              windowSize: WindowSize.desktop,
              read: read,
              ownReads: own,
              belowReads: below,
            ),
          ),
        );

        expect(own, [WindowSize.desktop]);
        expect(below, [WindowSize.desktop]);
      });
    }
  });
}

/// A component given a window size that records what [read] returns in its
/// own build and in a descendant.
class _GivenSizeProbe extends StratumStatelessWidget {
  const new({
    super.windowSize,
    required this.read,
    required this.ownReads,
    required this.belowReads,
  });

  final WindowSize Function(BuildContext context) read;
  final List<WindowSize> ownReads;
  final List<WindowSize> belowReads;

  @override
  Widget build(BuildContext context) {
    ownReads.add(read(context));
    return Builder(
      builder: (context) {
        belowReads.add(read(context));
        return const SizedBox();
      },
    );
  }
}
