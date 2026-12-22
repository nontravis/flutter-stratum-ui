import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/keyboard_visibility_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/screen_radius_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/icon_font_anchors.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart';

import '../components/common/fakes/fake_stratum_theme.dart';
import 'theme_runtime_fakes.dart';

final StratumThemeData _light = fakeTheme;
final StratumThemeData _dark = fakeTheme.copyWith(themeMode: ThemeMode.dark);
final StratumThemeData _contrastLight = fakeTheme.copyWith();
final StratumThemeData _contrastDark = _dark.copyWith();
final StratumThemeSet _set = StratumThemeSet(
  light: _light,
  dark: _dark,
  highContrastLight: _contrastLight,
  highContrastDark: _contrastDark,
);

Map<Type, WidgetStyle> _defaults(StratumTheme theme) => const {};
Map<Type, Object> _parts(StratumTheme theme) => const {};

const _appWide = SystemStyle(appSwitcherLabel: 'App');

/// A dark platform with high contrast on, then the application, then a
/// reader that stores what [StratumThemeApplication.maybeOf] gives.
Widget _host(
  void Function(StratumThemeData? data) found, {
  ThemeMode themeMode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.system,
  StratumThemeSet? themes,
  MediaQueryData media = const MediaQueryData(
    platformBrightness: Brightness.dark,
    highContrast: true,
  ),
}) => MediaQuery(
  data: media,
  child: StratumThemeApplication(
    themes: themes ?? _set,
    themeMode: themeMode,
    highContrast: highContrast,
    child: Builder(
      builder: (context) {
        found(StratumThemeApplication.maybeOf(context));
        return const SizedBox();
      },
    ),
  ),
);

/// A component given a window size that shows [child].
class _GivenSize extends StratumStatelessWidget {
  const new({super.windowSize, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// A component given a theme mode that shows [child].
class _Given extends StratumStatelessWidget {
  const new({super.themeMode, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Records what [StratumThemeApplication.maybeOf] gives on every build and
/// counts how often its state starts.
class _ModeReader extends StatefulWidget {
  const new({required this.reads, required this.onInit});

  final List<StratumThemeData?> reads;
  final VoidCallback onInit;

  @override
  State<_ModeReader> createState() => _ModeReaderState();
}

class _ModeReaderState extends State<_ModeReader> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) {
    widget.reads.add(StratumThemeApplication.maybeOf(context));
    return const SizedBox();
  }
}

/// An application in light mode, then a component given [given], then a
/// reader of [StratumThemeApplication.maybeOf] named [read].
Widget _underGiven(
  ThemeMode? given,
  void Function(StratumThemeData? data) found, {
  ThemeMode? read,
  MediaQueryData media = const MediaQueryData(),
}) => MediaQuery(
  data: media,
  child: StratumThemeApplication(
    themes: _set,
    themeMode: ThemeMode.light,
    child: _Given(
      themeMode: given,
      child: Builder(
        builder: (context) {
          found(StratumThemeApplication.maybeOf(context, themeMode: read));
          return const SizedBox();
        },
      ),
    ),
  ),
);

/// Calls [onInit] once when its state starts, then shows [child].
class _InitCounter extends StatefulWidget {
  const new({required this.onInit, required this.child});

  final VoidCallback onInit;
  final Widget child;

  @override
  State<_InitCounter> createState() => _InitCounterState();
}

class _InitCounterState extends State<_InitCounter> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

void main() {
  group('StratumThemeApplication.maybeOf', () {
    final cases = <(ThemeMode, StratumHighContrastMode, StratumThemeData)>[
      (ThemeMode.light, StratumHighContrastMode.off, _light),
      (ThemeMode.light, StratumHighContrastMode.on, _contrastLight),
      (ThemeMode.light, StratumHighContrastMode.system, _contrastLight),
      (ThemeMode.dark, StratumHighContrastMode.off, _dark),
      (ThemeMode.dark, StratumHighContrastMode.on, _contrastDark),
      (ThemeMode.dark, StratumHighContrastMode.system, _contrastDark),
      (ThemeMode.system, StratumHighContrastMode.off, _dark),
      (ThemeMode.system, StratumHighContrastMode.on, _contrastDark),
      (ThemeMode.system, StratumHighContrastMode.system, _contrastDark),
    ];
    for (final (themeMode, highContrast, expected) in cases) {
      testWidgets('${themeMode.name} with high contrast '
          '${highContrast.name} picks its data', (tester) async {
        StratumThemeData? found;
        await tester.pumpWidget(
          _host(
            (data) => found = data,
            themeMode: themeMode,
            highContrast: highContrast,
          ),
        );

        expect(found, same(expected));
      });
    }

    testWidgets('system and system on a default media query give '
        'light without high contrast', (tester) async {
      StratumThemeData? found;
      await tester.pumpWidget(
        _host(
          (data) => found = data,
          themeMode: ThemeMode.system,
          media: const MediaQueryData(),
        ),
      );

      expect(found, same(_light));
    });

    testWidgets('a themeMode argument overrides the application mode', (
      tester,
    ) async {
      StratumThemeData? found;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: StratumThemeApplication(
            themes: _set,
            themeMode: ThemeMode.light,
            child: Builder(
              builder: (context) {
                found = StratumThemeApplication.maybeOf(
                  context,
                  themeMode: ThemeMode.dark,
                );
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(found, same(_dark));
    });

    testWidgets('a read with no mode under a component given dark returns '
        'the dark data', (tester) async {
      StratumThemeData? found;
      await tester.pumpWidget(
        _underGiven(ThemeMode.dark, (data) => found = data),
      );

      expect(found, same(_dark));
    });

    testWidgets('a read that names light under a component given dark returns '
        'the light data', (tester) async {
      StratumThemeData? found;
      await tester.pumpWidget(
        _underGiven(
          ThemeMode.dark,
          (data) => found = data,
          read: ThemeMode.light,
        ),
      );

      expect(found, same(_light));
    });

    for (final (given, platform, expected) in [
      (ThemeMode.dark, Brightness.light, _light),
      (ThemeMode.light, Brightness.dark, _dark),
    ]) {
      testWidgets('a read that names system under a component given '
          '${given.name} follows the ${platform.name} platform', (
        tester,
      ) async {
        StratumThemeData? found;
        await tester.pumpWidget(
          _underGiven(
            given,
            (data) => found = data,
            read: ThemeMode.system,
            media: MediaQueryData(platformBrightness: platform),
          ),
        );

        expect(found, same(expected));
      });
    }

    testWidgets('a reader under a component given a new mode rebuilds in it '
        'and keeps its state', (tester) async {
      final reads = <StratumThemeData?>[];
      var starts = 0;
      final reader = _ModeReader(reads: reads, onInit: () => starts++);
      Widget tree(ThemeMode? given) => StratumThemeApplication(
        themes: _set,
        themeMode: ThemeMode.light,
        child: _Given(themeMode: given, child: reader),
      );

      for (final given in [null, ThemeMode.dark, ThemeMode.light]) {
        await tester.pumpWidget(tree(given));
      }

      expect(reads, [_light, _dark, _light]);
      expect(starts, 1);
    });

    testWidgets('a reader under a component given light keeps the light data '
        'and Material theme when the app turns dark', (tester) async {
      StratumThemeData? found;
      ThemeData? material;
      Widget tree(ThemeMode appMode) => MediaQuery(
        data: const MediaQueryData(),
        child: StratumThemeApplication(
          themes: _set,
          themeMode: appMode,
          child: _Given(
            themeMode: ThemeMode.light,
            child: Builder(
              builder: (context) {
                found = StratumThemeApplication.maybeOf(context);
                material = Theme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      await tester.pumpWidget(tree(ThemeMode.light));
      await tester.pumpWidget(tree(ThemeMode.dark));

      expect(found, same(_light));
      expect(material?.brightness, Brightness.light);
    });

    testWidgets('an application inside a component given dark gives its body '
        'its own mode', (tester) async {
      StratumThemeData? found;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: StratumThemeApplication(
            themes: _set,
            themeMode: ThemeMode.dark,
            child: _Given(
              themeMode: ThemeMode.dark,
              child: StratumThemeApplication(
                themes: _set,
                themeMode: ThemeMode.light,
                child: Builder(
                  builder: (context) {
                    found = StratumThemeApplication.maybeOf(context);
                    return const SizedBox();
                  },
                ),
              ),
            ),
          ),
        ),
      );

      expect(found, same(_light));
    });

    testWidgets('returns null without an application', (tester) async {
      StratumThemeData? found = _light;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            found = StratumThemeApplication.maybeOf(context);
            return const SizedBox();
          },
        ),
      );

      expect(found, isNull);
    });

    testWidgets('a live platform brightness flip rebuilds a '
        'system-mode reader', (tester) async {
      var builds = 0;
      StratumThemeData? found;
      var brightness = Brightness.light;
      late StateSetter flip;
      final reader = StratumThemeApplication(
        themes: _set,
        themeMode: ThemeMode.system,
        child: Builder(
          builder: (context) {
            builds++;
            found = StratumThemeApplication.maybeOf(context);
            return const SizedBox();
          },
        ),
      );

      // [reader] keeps the same identity across both pumps, so only a real
      // MediaQuery dependency, not the setState rebuild, can grow [builds].
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            flip = setState;
            return MediaQuery(
              data: MediaQueryData(platformBrightness: brightness),
              child: reader,
            );
          },
        ),
      );
      expect(found, same(_light));
      final before = builds;

      flip(() => brightness = Brightness.dark);
      await tester.pump();

      expect(builds, greaterThan(before));
      expect(found, same(_dark));
    });

    testWidgets('a live high-contrast flip rebuilds a system-mode '
        'reader', (tester) async {
      var builds = 0;
      StratumThemeData? found;
      var highContrast = false;
      late StateSetter flip;
      final reader = StratumThemeApplication(
        themes: _set,
        themeMode: ThemeMode.light,
        child: Builder(
          builder: (context) {
            builds++;
            found = StratumThemeApplication.maybeOf(context);
            return const SizedBox();
          },
        ),
      );

      // [reader] keeps the same identity across both pumps, so only a real
      // MediaQuery dependency, not the setState rebuild, can grow [builds].
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            flip = setState;
            return MediaQuery(
              data: MediaQueryData(highContrast: highContrast),
              child: reader,
            );
          },
        ),
      );
      expect(found, same(_light));
      final before = builds;

      flip(() => highContrast = true);
      await tester.pump();

      expect(builds, greaterThan(before));
      expect(found, same(_contrastLight));
    });
  });

  testWidgets('names an anchor glyph of every icon weight', (tester) async {
    await tester.pumpWidget(_host((_) {}));

    final keyed = find.byKey(const ObjectKey(stratumIconFontAnchors));
    expect(keyed, findsOneWidget);
    final anchors =
        (tester.widget(keyed).key! as ObjectKey).value! as List<IconData>;
    expect(
      anchors.map((anchor) => anchor.fontFamily),
      unorderedEquals([
        'PhosphorThin',
        'PhosphorLight',
        'PhosphorRegular',
        'PhosphorBold',
        'PhosphorFill',
        'PhosphorDuotone',
        'PhosphorDuotoneBack',
      ]),
    );
    expect(anchors.map((anchor) => anchor.fontPackage).toSet(), {
      'flutter_stratum_ui',
    });
  });

  testWidgets('of throws a FlutterError naming the application', (
    tester,
  ) async {
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          StratumThemeApplication.of(context);
          return const SizedBox();
        },
      ),
    );

    expect(
      tester.takeException(),
      isA<FlutterError>().having(
        (error) => error.message,
        'message',
        contains('StratumThemeApplication.of() called'),
      ),
    );
  });

  group('StratumThemeApplication.updateShouldNotify', () {
    Future<int> rebuilds(
      WidgetTester tester,
      StratumThemeApplication Function(Widget child) second,
    ) async {
      var builds = 0;
      final reader = Builder(
        builder: (context) {
          builds++;
          StratumThemeApplication.maybeOf(context);
          return const SizedBox();
        },
      );
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: _set,
          themeMode: ThemeMode.light,
          child: reader,
        ),
      );
      await tester.pumpWidget(second(reader));
      return builds - 1;
    }

    testWidgets('the same set and modes rebuild nothing', (tester) async {
      expect(
        await rebuilds(
          tester,
          (child) => StratumThemeApplication(
            themes: StratumThemeSet(
              light: _light,
              dark: _dark,
              highContrastLight: _contrastLight,
              highContrastDark: _contrastDark,
            ),
            themeMode: ThemeMode.light,
            child: child,
          ),
        ),
        0,
      );
    });

    testWidgets('a new theme mode rebuilds', (tester) async {
      expect(
        await rebuilds(
          tester,
          (child) => StratumThemeApplication(
            themes: _set,
            themeMode: ThemeMode.dark,
            child: child,
          ),
        ),
        1,
      );
    });

    testWidgets('a new high-contrast mode rebuilds', (tester) async {
      expect(
        await rebuilds(
          tester,
          (child) => StratumThemeApplication(
            themes: _set,
            themeMode: ThemeMode.light,
            highContrast: StratumHighContrastMode.on,
            child: child,
          ),
        ),
        1,
      );
    });

    final members = <String, StratumThemeSet Function(StratumThemeData)>{
      'light': (data) => StratumThemeSet(
        light: data,
        dark: _dark,
        highContrastLight: _contrastLight,
        highContrastDark: _contrastDark,
      ),
      'dark': (data) => StratumThemeSet(
        light: _light,
        dark: data,
        highContrastLight: _contrastLight,
        highContrastDark: _contrastDark,
      ),
      'highContrastLight': (data) => StratumThemeSet(
        light: _light,
        dark: _dark,
        highContrastLight: data,
        highContrastDark: _contrastDark,
      ),
      'highContrastDark': (data) => StratumThemeSet(
        light: _light,
        dark: _dark,
        highContrastLight: _contrastLight,
        highContrastDark: data,
      ),
    };
    testWidgets('a new app-wide system style rebuilds', (tester) async {
      expect(
        await rebuilds(
          tester,
          (child) => StratumThemeApplication(
            themes: _set,
            themeMode: ThemeMode.light,
            systemStyle: _appWide,
            child: child,
          ),
        ),
        1,
      );
    });

    for (final MapEntry(key: name, value: build) in members.entries) {
      testWidgets('a new $name data rebuilds', (tester) async {
        expect(
          await rebuilds(
            tester,
            (child) => StratumThemeApplication(
              themes: build(
                fakeTheme.copyWith(physics: const BouncingScrollPhysics()),
              ),
              themeMode: ThemeMode.light,
              child: child,
            ),
          ),
          1,
        );
      });
    }

    testWidgets('a set rebuilt over equal data rebuilds '
        'nothing', (tester) async {
      expect(
        await rebuilds(
          tester,
          (child) => StratumThemeApplication(
            themes: StratumThemeSet(
              light: _light.copyWith(),
              dark: _dark,
              highContrastLight: _contrastLight,
              highContrastDark: _contrastDark,
            ),
            themeMode: ThemeMode.light,
            child: child,
          ),
        ),
        0,
      );
    });
  });

  group('StratumThemeApplication.wrap', () {
    testWidgets('copies the theme set, both modes, the component defaults, '
        'and the app-wide system style', (tester) async {
      late Widget wrapped;
      const child = SizedBox();
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: _set,
          themeMode: ThemeMode.dark,
          highContrast: StratumHighContrastMode.on,
          componentDefaults: _defaults,
          componentPartDefaults: _parts,
          systemStyle: _appWide,
          child: Builder(
            builder: (context) {
              wrapped = StratumThemeApplication.wrap(context, child: child);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(
        wrapped,
        isA<StratumThemeApplication>()
            .having((app) => app.themes, 'themes', same(_set))
            .having((app) => app.themeMode, 'themeMode', ThemeMode.dark)
            .having(
              (app) => app.highContrast,
              'highContrast',
              StratumHighContrastMode.on,
            )
            .having(
              (app) => app.componentDefaults,
              'componentDefaults',
              same(_defaults),
            )
            .having(
              (app) => app.componentPartDefaults,
              'componentPartDefaults',
              same(_parts),
            )
            .having((app) => app.systemStyle, 'systemStyle', _appWide),
      );
    });

    testWidgets('returns the child with no application above', (tester) async {
      late Widget wrapped;
      const child = SizedBox();
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            wrapped = StratumThemeApplication.wrap(context, child: child);
            return const SizedBox();
          },
        ),
      );

      expect(wrapped, same(child));
    });
  });

  testWidgets('ThemeMode.theme reads the data of that mode', (tester) async {
    StratumThemeData? found;
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: _set,
        themeMode: ThemeMode.light,
        highContrast: StratumHighContrastMode.off,
        child: Builder(
          builder: (context) {
            found = ThemeMode.dark.theme(context).data;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(found, same(_dark));
  });

  group('the body', () {
    Widget app(Widget child) => StratumThemeApplication(
      themes: _set,
      themeMode: ThemeMode.light,
      child: child,
    );

    testWidgets('publishes a window size when no scope is above', (
      tester,
    ) async {
      WindowSize? found;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) {
              found = WindowSizeScope.maybeOf(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(found, isNotNull);
    });

    testWidgets('republishes the size of the scope above, inserting no second '
        'WindowSizeScope', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1300, 800);
      addTearDown(tester.view.reset);
      WindowSize? found;

      await tester.pumpWidget(
        WindowSizeScope(
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: app(
              app(
                Builder(
                  builder: (context) {
                    found = WindowSizeScope.maybeOf(context);
                    return const SizedBox();
                  },
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(WindowSizeScope), findsOneWidget);
      expect(found, WindowSize.desktop);
    });

    testWidgets('keeps its subtree when a component above it is given a '
        'window size, then none', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1300, 800);
      addTearDown(tester.view.reset);
      var inits = 0;
      final seen = <WindowSize>[];
      Widget tree(WindowSize? windowSize) => _GivenSize(
        windowSize: windowSize,
        child: app(
          _InitCounter(
            onInit: () => inits += 1,
            child: Builder(
              builder: (context) {
                seen.add(WindowSizeScope.of(context));
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      await tester.pumpWidget(tree(null));
      await tester.pumpWidget(tree(WindowSize.mobile));
      await tester.pumpWidget(tree(null));

      expect(tester.takeException(), isNull);
      expect(inits, 1);
      expect(seen, [WindowSize.desktop, WindowSize.mobile, WindowSize.desktop]);
    });

    testWidgets('inserts a KeyboardVisibilityScope when '
        'none is above', (tester) async {
      bool? seen;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) {
              seen = KeyboardVisibilityScope.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(seen, isNotNull);
      expect(tester.takeException(), isNull);
      expect(find.byType(KeyboardVisibilityScope), findsOneWidget);
    });

    testWidgets('inserts no KeyboardVisibilityScope '
        'under a scope or a second application', (tester) async {
      await tester.pumpWidget(
        KeyboardVisibilityScope(child: app(app(const SizedBox()))),
      );

      expect(find.byType(KeyboardVisibilityScope), findsOneWidget);
    });

    testWidgets('the inserted scope publishes a forced '
        'value', (tester) async {
      addTearDown(() => KeyboardVisibilityScope.setVisibleForTesting(false));
      bool? seen;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) {
              seen = KeyboardVisibilityScope.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      KeyboardVisibilityScope.setVisibleForTesting(true);
      await tester.pump();

      expect(seen, isTrue);
    });

    testWidgets('an application remounted in one frame '
        'keeps the inserted scope live', (tester) async {
      addTearDown(() => KeyboardVisibilityScope.setVisibleForTesting(false));
      bool? seen;
      final reader = Builder(
        builder: (context) {
          seen = KeyboardVisibilityScope.of(context);
          return const SizedBox();
        },
      );
      await tester.pumpWidget(app(reader));
      await tester.pump();

      await tester.pumpWidget(
        KeyedSubtree(key: UniqueKey(), child: app(reader)),
      );
      await tester.pump();

      KeyboardVisibilityScope.setVisibleForTesting(true);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(KeyboardVisibilityScope), findsOneWidget);
      expect(seen, isTrue);
    });

    testWidgets('two nested applications with no outer '
        'scope yield one KeyboardVisibilityScope', (tester) async {
      await tester.pumpWidget(app(app(const SizedBox())));

      expect(find.byType(KeyboardVisibilityScope), findsOneWidget);
    });
  });

  group('StratumThemeApplication.controlled', () {
    setUp(ThemeFontLoader.reset);

    testWidgets('a switch rebuilds each dependent once, with the '
        'new data', (tester) async {
      final controller = await StratumThemeController.preload(
        bundle: FakeThemeBundle(themes: {'brand': markTheme('brand-mark')}),
      );
      final marks = <bool>[];
      await tester.pumpWidget(
        StratumThemeApplication.controlled(
          controller: controller,
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) {
              marks.add(
                StratumThemeApplication.of(context).typography.fonts
                    .containsKey('brand-mark'),
              );
              return const SizedBox();
            },
          ),
        ),
      );

      await controller.switchTo('brand');
      await tester.pump();

      expect(marks, [false, true]);
    });

    testWidgets('a switch reaches a reader under a component given dark as '
        "the new theme's dark data and Material theme", (tester) async {
      final controller = await StratumThemeController.preload(
        bundle: FakeThemeBundle(themes: {'brand': markTheme('brand-mark')}),
      );
      StratumThemeData? found;
      ThemeData? material;
      await tester.pumpWidget(
        StratumThemeApplication.controlled(
          controller: controller,
          themeMode: ThemeMode.light,
          child: _Given(
            themeMode: ThemeMode.dark,
            child: Builder(
              builder: (context) {
                found = StratumThemeApplication.maybeOf(context);
                material = Theme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      await controller.switchTo('brand');
      await tester.pump();

      final dark = controller.themes.dark;
      expect(found, same(dark));
      expect(found?.typography.fonts, contains('brand-mark'));
      expect(material?.brightness, Brightness.dark);
      expect(
        material?.colorScheme,
        dark
            ?.toThemeData(
              locale: const Locale('en'),
              windowSize: null,
              textScaler: TextScaler.noScaling,
            )
            .colorScheme,
      );
    });

    testWidgets('the same controller and modes rebuild nothing; a new '
        'controller rebuilds', (tester) async {
      final bundle = FakeThemeBundle();
      final first = await StratumThemeController.preload(bundle: bundle);
      final second = await StratumThemeController.preload(bundle: bundle);
      var builds = 0;
      final reader = Builder(
        builder: (context) {
          builds++;
          StratumThemeApplication.maybeOf(context);
          return const SizedBox();
        },
      );
      Widget host(StratumThemeController controller) =>
          StratumThemeApplication.controlled(
            controller: controller,
            themeMode: ThemeMode.light,
            child: reader,
          );

      await tester.pumpWidget(host(first));
      await tester.pumpWidget(host(first));
      expect(builds, 1);
      await tester.pumpWidget(host(second));
      expect(builds, 2);
    });

    testWidgets('StratumThemeController.of and maybeOf find the '
        'controller', (tester) async {
      final controller = await StratumThemeController.preload(
        bundle: FakeThemeBundle(),
      );
      StratumThemeController? found;
      StratumThemeController? maybe;
      await tester.pumpWidget(
        StratumThemeApplication.controlled(
          controller: controller,
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) {
              found = StratumThemeController.of(context);
              maybe = StratumThemeController.maybeOf(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(found, same(controller));
      expect(maybe, same(controller));
    });

    testWidgets('under StratumThemeApplication(themes:), maybeOf is null and '
        'of throws a FlutterError naming the controlled constructor', (
      tester,
    ) async {
      StratumThemeController? maybe;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: _set,
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) {
              maybe = StratumThemeController.maybeOf(context);
              StratumThemeController.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(maybe, isNull);
      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          contains('StratumThemeApplication.controlled'),
        ),
      );
    });

    testWidgets('a plain application nested below a controlled one still '
        'forwards the controller to of and maybeOf', (tester) async {
      final controller = await StratumThemeController.preload(
        bundle: FakeThemeBundle(),
      );
      StratumThemeController? found;
      StratumThemeController? maybe;
      await tester.pumpWidget(
        StratumThemeApplication.controlled(
          controller: controller,
          themeMode: ThemeMode.light,
          child: StratumThemeApplication(
            themes: _set,
            themeMode: ThemeMode.dark,
            child: Builder(
              builder: (context) {
                found = StratumThemeController.of(context);
                maybe = StratumThemeController.maybeOf(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(found, same(controller));
      expect(maybe, same(controller));
    });

    testWidgets('a reused reader under a plain application that becomes '
        '.controlled in place rebuilds and sees the controller', (
      tester,
    ) async {
      final controller = await StratumThemeController.preload(
        bundle: FakeThemeBundle(),
      );
      final found = <StratumThemeController?>[];
      final reader = Builder(
        builder: (context) {
          found.add(StratumThemeController.maybeOf(context));
          return const SizedBox();
        },
      );

      await tester.pumpWidget(
        StratumThemeApplication(
          themes: _set,
          themeMode: ThemeMode.light,
          child: reader,
        ),
      );
      await tester.pumpWidget(
        StratumThemeApplication.controlled(
          controller: controller,
          themeMode: ThemeMode.light,
          child: reader,
        ),
      );

      expect(found, [null, same(controller)]);
    });

    testWidgets('wrap keeps the controller and both modes', (tester) async {
      final controller = await StratumThemeController.preload(
        bundle: FakeThemeBundle(),
      );
      late Widget wrapped;
      await tester.pumpWidget(
        StratumThemeApplication.controlled(
          controller: controller,
          themeMode: ThemeMode.dark,
          highContrast: StratumHighContrastMode.on,
          componentDefaults: _defaults,
          componentPartDefaults: _parts,
          systemStyle: _appWide,
          child: Builder(
            builder: (context) {
              wrapped = StratumThemeApplication.wrap(
                context,
                child: const SizedBox(),
              );
              return const SizedBox();
            },
          ),
        ),
      );

      expect(
        wrapped,
        isA<StratumThemeApplication>()
            .having((app) => app.controller, 'controller', same(controller))
            .having((app) => app.themes, 'themes', same(controller.themes))
            .having((app) => app.themeMode, 'themeMode', ThemeMode.dark)
            .having(
              (app) => app.highContrast,
              'highContrast',
              StratumHighContrastMode.on,
            )
            .having(
              (app) => app.componentDefaults,
              'componentDefaults',
              same(_defaults),
            )
            .having(
              (app) => app.componentPartDefaults,
              'componentPartDefaults',
              same(_parts),
            )
            .having((app) => app.systemStyle, 'systemStyle', _appWide),
      );
    });
  });

  group('a Google font face choice that changes after text resolved', () {
    const patchedInter = FontVerticalMetrics(
      ascender: 1891,
      descender: -587,
      unitsPerEm: 2048,
    );
    const yaml = '''
fonts:
  inter: { family: "Google/Inter", opticalCenter: true }
families:
  default:
    header: inter
    paragraph: inter
    number: inter
    code: inter
    body: inter
    table: inter
types:
  header: { weight: 400, sizes: { s16: { spaceHeight: 8 } } }
  paragraph: { weight: 400, sizes: { s16: { spaceHeight: 8 } } }
  number: { weight: 400, sizes: { s16: { spaceHeight: 8 } } }
  code: { weight: 400, sizes: { s16: { spaceHeight: 8 } } }
  body: { weight: 400, sizes: { s14: { spaceHeight: 10 } } }
''';

    setUp(() {
      PatchedFontMetrics.clear();
      final savedExists = GoogleFontsLookup.exists;
      final savedFamily = GoogleFontsLookup.family;
      addTearDown(() {
        GoogleFontsLookup.exists = savedExists;
        GoogleFontsLookup.family = savedFamily;
        PatchedFontMetrics.clear();
      });
      GoogleFontsLookup.exists = (name) => true;
      GoogleFontsLookup.family = (
        name, {
        required weight,
        required style,
        required opticalCenter,
      }) => '$name ${opticalCenter ? 'patched' : 'plain'}';
    });

    testWidgets('StratumThemeApplication(themes:) rebuilds text resolved '
        'before the patched metrics and the plain face arrived', (
      tester,
    ) async {
      final data = fakeStratumTheme(
        typography: StratumTypography.fromYaml(loadYaml(yaml) as YamlMap),
      );
      String? family;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: StratumThemeSet(
            light: data,
            dark: data,
            highContrastLight: data,
            highContrastDark: data,
          ),
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) {
              family = StratumTextStyle.body.s14.build(context).fontFamily;
              return const SizedBox();
            },
          ),
        ),
      );
      final before = family;

      PatchedFontMetrics.record('Inter patched', patchedInter);
      PatchedFontMetrics.recordPlain('Inter plain');
      await tester.pump();

      expect(before, 'Inter patched');
      expect(family, 'Inter plain');
    });
  });

  group('a theme with no wait', () {
    setUp(ThemeFontLoader.reset);

    testWidgets('StratumThemeApplication(themes:) draws the weights a '
        'preloaded StratumThemeApplication.controlled draws', (tester) async {
      final controller = await StratumThemeController.preload(
        bundle: FakeThemeBundle(),
      );
      final styles = <TextStyle>[];
      Widget probe() => Builder(
        builder: (context) {
          styles.add(StratumTextStyle.body.medium.build(context));
          return const SizedBox();
        },
      );

      await tester.pumpWidget(
        StratumThemeApplication.controlled(
          controller: controller,
          themeMode: ThemeMode.light,
          child: probe(),
        ),
      );
      final waited = styles.last;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: probe(),
        ),
      );
      final unwaited = styles.last;

      expect(styles.length, greaterThanOrEqualTo(2));
      expect(unwaited.fontFamily, waited.fontFamily);
      expect(
        [waited.fontWeight, unwaited.fontWeight],
        [FontWeight.w600, FontWeight.w600],
      );
    });
  });

  group('the screen radius scope', () {
    const channel = EventChannel('stratum_ui/screen_radius');
    BorderRadius all(double r) => BorderRadius.all(Radius.circular(r));
    Map<String, double> corners(double r) => {
      'topLeft': r,
      'topRight': r,
      'bottomLeft': r,
      'bottomRight': r,
    };

    late MockStreamHandlerEventSink sink;
    var listens = 0;

    /// Mocks the native probe: each listen counts and sends 46.
    void mockProbe(WidgetTester tester) {
      listens = 0;
      tester.binding.defaultBinaryMessenger.setMockStreamHandler(
        channel,
        MockStreamHandler.inline(
          onListen: (_, s) {
            listens++;
            sink = s..success(corners(46));
          },
        ),
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockStreamHandler(
          channel,
          null,
        ),
      );
    }

    Widget application(Widget child) => StratumThemeApplication(
      themes: _set,
      themeMode: ThemeMode.light,
      child: child,
    );

    testWidgets('with no application above the reader nothing publishes the '
        'probe radius; under the application it does', (tester) async {
      mockProbe(tester);
      BorderRadius? radius = BorderRadius.zero;
      final reader = Builder(
        builder: (context) {
          radius = context.deviceWindow.radius;
          return const SizedBox();
        },
      );

      await tester.pumpWidget(reader);
      await tester.pump();
      final bare = radius;
      await tester.pumpWidget(application(reader));
      await tester.pump();

      expect(bare, isNull);
      expect(find.byType(ScreenRadiusScope), findsOneWidget);
      expect(radius, all(46));
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('nested applications keep one scope, and the radius follows '
        'every change event, after the inner application leaves too', (
      tester,
    ) async {
      mockProbe(tester);
      BorderRadius? radius;
      var radiusBuilds = 0;
      final reader = Builder(
        builder: (context) {
          radius = context.deviceWindow.radius;
          radiusBuilds++;
          return const SizedBox();
        },
      );
      await tester.pumpWidget(application(application(reader)));
      await tester.pump();
      expect(find.byType(ScreenRadiusScope), findsOneWidget);
      expect(radius, all(46));

      radiusBuilds = 0;
      sink.success(corners(12));
      await tester.pump();
      await tester.pump();
      final changed = radius;
      final changedBuilds = radiusBuilds;
      await tester.pumpWidget(application(reader));
      sink.success(corners(20));
      await tester.pump();
      await tester.pump();

      expect(changed, all(12));
      expect(changedBuilds, 1);
      expect(radius, all(20));
      expect(listens, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('an application remounted in one frame keeps following change '
        'events', (tester) async {
      mockProbe(tester);
      BorderRadius? radius;
      final reader = Builder(
        builder: (context) {
          radius = context.deviceWindow.radius;
          return const SizedBox();
        },
      );
      await tester.pumpWidget(application(reader));
      await tester.pump();

      await tester.pumpWidget(
        KeyedSubtree(key: UniqueKey(), child: application(reader)),
      );
      await tester.pump();
      sink.success(corners(20));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(radius, all(20));
      expect(listens, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('when one of two sibling applications leaves, the other keeps '
        'following change events', (tester) async {
      mockProbe(tester);
      BorderRadius? first;
      BorderRadius? second;
      Widget reader(void Function(BorderRadius?) onRadius) => Builder(
        builder: (context) {
          onRadius(context.deviceWindow.radius);
          return const SizedBox();
        },
      );
      final firstApp = application(reader((r) => first = r));
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [firstApp, application(reader((r) => second = r))],
          ),
        ),
      );
      await tester.pump();
      expect([first, second], [all(46), all(46)]);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(children: [firstApp]),
        ),
      );
      sink.success(corners(20));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(first, all(20));
      expect(listens, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets("a remounted application reads the probe's last "
        'radius before its own first event', (tester) async {
      mockProbe(tester);
      final seen = <BorderRadius?>[];
      final reader = Builder(
        builder: (context) {
          seen.add(context.deviceWindow.radius);
          return const SizedBox();
        },
      );
      await tester.pumpWidget(application(reader));
      await tester.pump();
      sink.success(corners(20));
      await tester.pump();
      await tester.pump();
      seen.clear();

      await tester.pumpWidget(
        KeyedSubtree(key: UniqueKey(), child: application(reader)),
      );

      expect(seen, isNotEmpty);
      expect(
        seen.first,
        all(20),
        reason:
            'the remounted scope seeds from the last event, not from the '
            'first listen answer (46) and not from null',
      );
      expect(listens, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('after every scope has left, a mounted application '
        "reads no radius until the plugin's next event", (tester) async {
      mockProbe(tester);
      final seen = <BorderRadius?>[];
      final reader = Builder(
        builder: (context) {
          seen.add(context.deviceWindow.radius);
          return const SizedBox();
        },
      );
      await tester.pumpWidget(application(reader));
      await tester.pump();
      sink.success(corners(20));
      await tester.pump();
      await tester.pump();
      expect(seen.last, all(20));

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      seen.clear();

      await tester.pumpWidget(application(reader));

      expect(seen, isNotEmpty);
      expect(
        seen.first,
        isNull,
        reason:
            'the last scope out cleared the last radius, so the next '
            "mount's first build has none to seed from",
      );
      expect(listens, 2);

      sink.success(corners(12));
      await tester.pump();
      await tester.pump();

      expect(seen.last, all(12));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });
}
