import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

/// A component that records the mode its own `build` reads, then shows
/// [child].
class _StatelessProbe extends StratumStatelessWidget {
  const new({
    super.themeMode,
    super.windowSize,
    this.ownReads,
    required this.child,
  });

  final List<ThemeMode?>? ownReads;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    ownReads?.add(GivenThemeMode.maybeOf(context));
    return child;
  }
}

/// A component that records the Material theme its own `build` reads, then
/// shows [child].
class _ThemeProbe extends StratumStatelessWidget {
  const new({
    super.themeMode,
    super.windowSize,
    this.ownReads,
    required this.child,
  });

  final List<ThemeData>? ownReads;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    ownReads?.add(Theme.of(context));
    return child;
  }
}

/// A stateful component whose `State.context` records the mode in `build`
/// and in a post-frame callback.
class _StatefulProbe extends StratumStatefulWidget {
  const new({
    super.themeMode,
    this.buildReads,
    this.later,
    required this.child,
  });

  final List<ThemeMode?>? buildReads;
  final List<ThemeMode?>? later;
  final Widget child;

  @override
  State<_StatefulProbe> createState() => _StatefulProbeState();
}

class _StatefulProbeState extends State<_StatefulProbe> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.later?.add(GivenThemeMode.maybeOf(context)),
    );
  }

  @override
  Widget build(BuildContext context) {
    widget.buildReads?.add(GivenThemeMode.maybeOf(context));
    return widget.child;
  }
}

/// Records [read] in the subtree below a component.
class _Reader<T> extends StatelessWidget {
  const new({required this.read, required this.sink});

  final T Function(BuildContext context) read;
  final List<T> sink;

  @override
  Widget build(BuildContext context) {
    sink.add(read(context));
    return const SizedBox();
  }
}

ThemeMode? _modeOf(BuildContext context) => GivenThemeMode.maybeOf(context);

/// A component that records the fill its app-wide default gives it through
/// `resolveStyle`.
class _FillProbe extends StratumStatelessWidget {
  const new({super.themeMode, required this.sink});

  final List<Color?> sink;

  @override
  Widget build(BuildContext context) {
    sink.add(resolveStyle(context, const WidgetStyle(), null).backgroundColor);
    return const SizedBox();
  }
}

/// The type a test registers a parts style under.
class _PartsProbe;

/// A component that records the width its app-wide default gives it.
class _WidthProbe extends StratumStatelessWidget {
  const new({required this.sink});

  final List<double?> sink;

  @override
  Widget build(BuildContext context) {
    sink.add(resolveStyle(context, const WidgetStyle(), null).width);
    return const SizedBox();
  }
}

/// Defaults whose [_WidthProbe] width is the window-varying page space.
Map<Type, WidgetStyle> _pageSpaceDefaults(StratumTheme theme) => {
  _WidthProbe: WidgetStyle(width: theme.space.pageSpace),
};

/// Builders that record the theme data of each call, then give [_defaults]
/// and [_partDefaults].
class _CountingBuilders {
  final List<StratumThemeData> styleCalls = [];
  final List<StratumThemeData> partCalls = [];

  Map<Type, WidgetStyle> styles(StratumTheme theme) {
    styleCalls.add(theme.data);
    return _defaults(theme);
  }

  Map<Type, Object> parts(StratumTheme theme) {
    partCalls.add(theme.data);
    return _partDefaults(theme);
  }
}

int _callsWith(List<StratumThemeData> calls, StratumThemeData data) =>
    calls.where((called) => identical(called, data)).length;

Color? _partsFillOf(BuildContext context) =>
    StratumComponentDefaults.partsOf<WidgetStyle>(
      context,
      _PartsProbe,
    )?.backgroundColor;

/// The fill a [_FillProbe] placed at [context] resolves.
Color? _fillAt(BuildContext context) =>
    StratumComponentDefaults.styleOf(context, _FillProbe)?.backgroundColor;

Color _fillOf(StratumTheme theme) => theme.color.background.defaults.normal;

/// App-wide defaults that fill a [_FillProbe] and a [_PartsProbe] with the
/// active theme's background color.
Map<Type, WidgetStyle> _defaults(StratumTheme theme) => {
  _FillProbe: WidgetStyle(backgroundColor: _fillOf(theme)),
};

Map<Type, Object> _partDefaults(StratumTheme theme) => {
  _PartsProbe: WidgetStyle(backgroundColor: _fillOf(theme)),
};

/// A button that opens a dialog of [_Opened]; const, so a change above
/// rebuilds it only through what it reads.
class _DialogOpener extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () =>
        showDialog<void>(context: context, builder: (_) => const _Opened()),
    child: const Text('open'),
  );
}

/// Content a test opens into a route, an overlay, or a toast.
class _Opened extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

/// A stateful descendant that counts `initState` calls and records the mode
/// on every build.
class _Keeper extends StatefulWidget {
  const new({required this.log});

  final _KeeperLog log;

  @override
  State<_Keeper> createState() => _KeeperState();
}

/// What a [_Keeper] observed over its life.
class _KeeperLog {
  int initCount = 0;
  final List<ThemeMode?> reads = [];
  final List<Brightness> brightness = [];
}

class _KeeperState extends State<_Keeper> {
  @override
  void initState() {
    super.initState();
    widget.log.initCount += 1;
  }

  @override
  Widget build(BuildContext context) {
    widget.log.reads.add(_modeOf(context));
    widget.log.brightness.add(Theme.of(context).brightness);
    return const SizedBox();
  }
}

StratumThemeData get _light => defaultThemeSet.light;
StratumThemeData get _dark => defaultThemeSet.dark!;

Color get _lightFill => _light.color.background.defaults.normal;
Color get _darkFill => _dark.color.background.defaults.normal;

/// Places [child] in a light app under one theme set shared by every call, so
/// a repump changes only what the test changes.
Widget _host(
  Widget child, {
  StratumThemeSet? themes,
  StratumComponentDefaultsBuilder componentDefaults = _defaults,
  StratumComponentPartDefaultsBuilder componentPartDefaults = _partDefaults,
}) => StratumThemeApplication(
  themes: themes ?? defaultThemeSet,
  themeMode: ThemeMode.light,
  componentDefaults: componentDefaults,
  componentPartDefaults: componentPartDefaults,
  child: Directionality(textDirection: TextDirection.ltr, child: child),
);

/// [home] in a light `MaterialApp` with the toast host and real Material
/// localizations, the application placed in the app's builder.
Widget _app(
  Widget home, {
  StratumComponentDefaultsBuilder componentDefaults = _defaults,
}) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: const [Locale('en')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    componentDefaults: componentDefaults,
    componentPartDefaults: _partDefaults,
    child: StratumToastHost(child: child!),
  ),
  home: Scaffold(body: home),
);

/// The Material theme [data] gives where [context] sits, as the application
/// builds it for a window of [windowSize].
ThemeData _materialOf(
  StratumThemeData data,
  BuildContext context,
  WindowSize? windowSize,
) => data.toThemeData(
  locale:
      Localizations.maybeLocaleOf(context) ??
      View.of(context).platformDispatcher.locale,
  windowSize: windowSize,
  textScaler: MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
);

/// The data of the nearest `Theme` widget above [context]; unlike `Theme.of`,
/// whose localized copy a bounded Flutter cache keeps, its identity is the
/// one the scope built.
ThemeData _nearestThemeData(BuildContext context) =>
    context.findAncestorWidgetOfExactType<Theme>()!.data;

/// The body text size of [_materialOf]'s text theme; `Theme.of` localizes the
/// text theme, so a test compares one slot's size, not the whole theme.
double? _bodySizeOf(
  StratumThemeData data,
  BuildContext context,
  WindowSize windowSize,
) => _materialOf(data, context, windowSize).textTheme.bodyMedium?.fontSize;

void _setView(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

void main() {
  group('a given theme mode reaches the subtree', () {
    testWidgets('below a stateless component', (tester) async {
      final seen = <ThemeMode?>[];

      await tester.pumpWidget(
        _host(
          _StatelessProbe(
            themeMode: ThemeMode.dark,
            child: _Reader<ThemeMode?>(read: _modeOf, sink: seen),
          ),
        ),
      );

      expect(seen, [ThemeMode.dark]);
    });

    testWidgets('below a stateful component', (tester) async {
      final seen = <ThemeMode?>[];

      await tester.pumpWidget(
        _host(
          _StatefulProbe(
            themeMode: ThemeMode.dark,
            child: _Reader<ThemeMode?>(read: _modeOf, sink: seen),
          ),
        ),
      );

      expect(seen, [ThemeMode.dark]);
    });

    testWidgets('as the platform brightness for system inside a component '
        'given light', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final data = <StratumThemeData?>[];
      final themes = <ThemeData>[];

      await tester.pumpWidget(
        _host(
          _StatelessProbe(
            themeMode: ThemeMode.light,
            child: _StatelessProbe(
              themeMode: ThemeMode.system,
              child: Column(
                children: [
                  _Reader<StratumThemeData?>(
                    read: StratumThemeApplication.maybeOf,
                    sink: data,
                  ),
                  _Reader<ThemeData>(read: Theme.of, sink: themes),
                ],
              ),
            ),
          ),
        ),
      );

      expect(data.last, same(_dark));
      expect(themes.last.brightness, Brightness.dark);
    });

    testWidgets('as light inside a component given dark', (tester) async {
      final seen = <ThemeMode?>[];

      await tester.pumpWidget(
        _host(
          _StatelessProbe(
            themeMode: ThemeMode.dark,
            child: _StatelessProbe(
              themeMode: ThemeMode.light,
              child: _Reader<ThemeMode?>(read: _modeOf, sink: seen),
            ),
          ),
        ),
      );

      expect(seen, [ThemeMode.light]);
    });
  });

  group("a component's own context sits above the scope it inserts", () {
    testWidgets('reads null with no component above', (tester) async {
      final statelessReads = <ThemeMode?>[];
      final buildReads = <ThemeMode?>[];
      final later = <ThemeMode?>[];

      await tester.pumpWidget(
        _host(
          Column(
            children: [
              _StatelessProbe(
                themeMode: ThemeMode.dark,
                ownReads: statelessReads,
                child: const SizedBox(),
              ),
              _StatefulProbe(
                themeMode: ThemeMode.dark,
                buildReads: buildReads,
                later: later,
                child: const SizedBox(),
              ),
            ],
          ),
        ),
      );

      expect(statelessReads, [null]);
      expect(buildReads, [null]);
      expect(later, [null]);
    });

    testWidgets('reads the mode of the component above', (tester) async {
      final statelessReads = <ThemeMode?>[];
      final buildReads = <ThemeMode?>[];
      final later = <ThemeMode?>[];

      await tester.pumpWidget(
        _host(
          _StatelessProbe(
            themeMode: ThemeMode.dark,
            child: Column(
              children: [
                _StatelessProbe(
                  themeMode: ThemeMode.light,
                  ownReads: statelessReads,
                  child: const SizedBox(),
                ),
                _StatefulProbe(
                  themeMode: ThemeMode.light,
                  buildReads: buildReads,
                  later: later,
                  child: const SizedBox(),
                ),
              ],
            ),
          ),
        ),
      );

      expect(statelessReads, [ThemeMode.dark]);
      expect(buildReads, [ThemeMode.dark]);
      expect(later, [ThemeMode.dark]);
    });
  });

  testWidgets(
    "a component given no mode adds no scope beyond the application's",
    (tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            children: [
              _StatelessProbe(child: SizedBox()),
              _StatefulProbe(child: SizedBox()),
            ],
          ),
        ),
      );

      expect(find.byType(GivenThemeMode), findsOneWidget);
    },
  );

  for (final stateful in [false, true]) {
    final base = stateful ? 'stateful' : 'stateless';
    testWidgets('changing the given mode of a $base component keeps '
        'descendant state and focus', (tester) async {
      final log = _KeeperLog();
      final seen = <ThemeMode?>[];
      final node = FocusNode();
      addTearDown(node.dispose);
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      Widget tree(ThemeMode? mode) {
        final content = Column(
          children: [
            _Keeper(log: log),
            _Reader<ThemeMode?>(read: _modeOf, sink: seen),
            EditableText(
              controller: controller,
              focusNode: node,
              style: const TextStyle(),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF000000),
            ),
          ],
        );
        return _host(
          stateful
              ? _StatefulProbe(themeMode: mode, child: content)
              : _StatelessProbe(themeMode: mode, child: content),
        );
      }

      await tester.pumpWidget(tree(null));
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);

      for (final (mode, brightness) in [
        (ThemeMode.dark, Brightness.dark),
        (ThemeMode.light, Brightness.light),
        (null, Brightness.light),
      ]) {
        await tester.pumpWidget(tree(mode));

        expect(seen.last, mode);
        expect(log.reads.last, mode);
        expect(log.brightness.last, brightness);
        expect(log.initCount, 1);
        expect(node.hasFocus, isTrue);
      }
    });
  }

  testWidgets('a given mode and a given window size both reach the subtree', (
    tester,
  ) async {
    _setView(tester, const Size(400, 800));
    final modes = <ThemeMode?>[];
    final sizes = <WindowSize>[];

    await tester.pumpWidget(
      _host(
        _StatelessProbe(
          themeMode: ThemeMode.dark,
          windowSize: WindowSize.desktop,
          child: Column(
            children: [
              _Reader<ThemeMode?>(read: _modeOf, sink: modes),
              _Reader<WindowSize>(
                read: (context) => context.windowSize,
                sink: sizes,
              ),
            ],
          ),
        ),
      ),
    );

    expect(modes, [ThemeMode.dark]);
    expect(sizes, [WindowSize.desktop]);
  });
  group('the Material theme of a given-mode subtree', () {
    testWidgets("a descendant reads the mode's Material theme, while the "
        "component's own build keeps the app's", (tester) async {
      final own = <ThemeData>[];
      final seen = <ThemeData>[];

      await tester.pumpWidget(
        _host(
          _ThemeProbe(
            themeMode: ThemeMode.dark,
            ownReads: own,
            child: _Reader<ThemeData>(read: Theme.of, sink: seen),
          ),
        ),
      );

      final reader = tester.element(find.byType(_Reader<ThemeData>));
      expect(own.last.brightness, Brightness.light);
      expect(seen.last.brightness, Brightness.dark);
      final dark = _materialOf(_dark, reader, WindowSize.mobile);
      expect(seen.last.colorScheme, dark.colorScheme);
      expect(IconTheme.of(reader).color, dark.iconTheme.color);
      expect(
        dark.iconTheme.color,
        isNot(_materialOf(_light, reader, WindowSize.mobile).iconTheme.color),
      );
    });

    testWidgets('a rebuild with the same inputs keeps the same Material theme, '
        'while a long run of text scales keeps no old one', (tester) async {
      final seen = <ThemeData>[];
      Widget tree(double scale) => _host(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _ThemeProbe(
            themeMode: ThemeMode.dark,
            child: _Reader<ThemeData>(read: _nearestThemeData, sink: seen),
          ),
        ),
      );

      await tester.pumpWidget(tree(1));
      final first = seen.last;
      await tester.pumpWidget(tree(1));
      expect(seen.last, same(first));

      for (var step = 1; step <= 200; step++) {
        await tester.pumpWidget(tree(1 + step / 1000));
      }
      await tester.pumpWidget(tree(1));

      expect(seen.last, isNot(same(first)));
      expect(seen.last.brightness, Brightness.dark);
    });

    testWidgets('with a window size given too, the text theme follows that '
        'size in the given mode', (tester) async {
      _setView(tester, const Size(400, 800));
      final seen = <ThemeData>[];

      await tester.pumpWidget(
        _host(
          _ThemeProbe(
            themeMode: ThemeMode.dark,
            windowSize: WindowSize.desktop,
            child: _Reader<ThemeData>(read: Theme.of, sink: seen),
          ),
        ),
      );

      final reader = tester.element(find.byType(_Reader<ThemeData>));
      final desktop = _bodySizeOf(_dark, reader, WindowSize.desktop);
      expect(seen.last.brightness, Brightness.dark);
      expect(seen.last.textTheme.bodyMedium?.fontSize, desktop);
      expect(desktop, isNot(_bodySizeOf(_dark, reader, WindowSize.mobile)));
    });

    testWidgets('a mode-only component inside a size-given one keeps the '
        'outer given size', (tester) async {
      _setView(tester, const Size(400, 800));
      final sizes = <WindowSize>[];
      final themes = <ThemeData>[];

      await tester.pumpWidget(
        _host(
          _ThemeProbe(
            windowSize: WindowSize.desktop,
            child: _ThemeProbe(
              themeMode: ThemeMode.dark,
              child: Column(
                children: [
                  _Reader<WindowSize>(
                    read: (context) => context.windowSize,
                    sink: sizes,
                  ),
                  _Reader<ThemeData>(read: Theme.of, sink: themes),
                ],
              ),
            ),
          ),
        ),
      );

      final reader = tester.element(find.byType(_Reader<ThemeData>));
      expect(sizes.last, WindowSize.desktop);
      expect(themes.last.brightness, Brightness.dark);
      expect(
        themes.last.textTheme.bodyMedium?.fontSize,
        _bodySizeOf(_dark, reader, WindowSize.desktop),
      );
    });

    testWidgets('a component given a mode with no theme application above '
        'builds', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: _ThemeProbe(themeMode: ThemeMode.dark, child: SizedBox()),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(SizedBox), findsOneWidget);
    });
  });

  group('content opened from a component given a theme mode', () {
    final openers = <String, void Function(BuildContext context)>{
      'a dialog': (context) =>
          showDialog<void>(context: context, builder: (_) => const _Opened()),
      'a modal bottom sheet': (context) => showModalBottomSheet<void>(
        context: context,
        builder: (_) => const _Opened(),
      ),
      'a pushed route': (context) =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const _Opened())),
    };

    Widget button(void Function(BuildContext context) open) => Builder(
      builder: (context) =>
          TextButton(onPressed: () => open(context), child: const Text('open')),
    );

    for (final MapEntry(key: name, value: open) in openers.entries) {
      for (final sizeInside in [false, true]) {
        final where = sizeInside
            ? 'a given size nested inside a given dark mode'
            : 'a component given a dark mode';
        testWidgets('$name opened from $where reads the app mode', (
          tester,
        ) async {
          await tester.pumpWidget(
            _app(
              _ThemeProbe(
                themeMode: ThemeMode.dark,
                child: sizeInside
                    ? _ThemeProbe(
                        windowSize: WindowSize.desktop,
                        child: button(open),
                      )
                    : button(open),
              ),
            ),
          );
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          final opened = tester.element(find.byType(_Opened));
          expect(Theme.of(opened).brightness, Brightness.light);
          expect(opened.themeData(), same(_light));
          expect(_fillAt(opened), _lightFill);
        });
      }
    }

    testWidgets('a dialog opened after a Theme above the component changes '
        'reads the new Theme', (tester) async {
      const before = Color(0xFF111111);
      const after = Color(0xFF222222);
      final marker = ValueNotifier(before);
      addTearDown(marker.dispose);

      await tester.pumpWidget(
        _app(
          ValueListenableBuilder<Color>(
            valueListenable: marker,
            builder: (context, color, child) => Theme(
              data: Theme.of(context).copyWith(primaryColor: color),
              child: child!,
            ),
            child: const _ThemeProbe(
              themeMode: ThemeMode.dark,
              child: _DialogOpener(),
            ),
          ),
        ),
      );
      marker.value = after;
      await tester.pump();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final opened = tester.element(find.byType(_Opened));
      expect(Theme.of(opened).primaryColor, after);
      expect(Theme.of(opened).brightness, Brightness.light);
    });

    testWidgets('a component given a dark mode inside a dialog gives its own '
        'subtree dark reads', (tester) async {
      await tester.pumpWidget(
        _app(
          _ThemeProbe(
            themeMode: ThemeMode.dark,
            child: button(
              (context) => showDialog<void>(
                context: context,
                builder: (_) => const _ThemeProbe(
                  themeMode: ThemeMode.dark,
                  child: _Opened(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final opened = tester.element(find.byType(_Opened));
      expect(Theme.of(opened).brightness, Brightness.dark);
      expect(opened.themeData(), same(_dark));
    });

    testWidgets('a toast shown from a component given a dark mode reads the '
        'app mode', (tester) async {
      await tester.pumpWidget(
        _app(
          _ThemeProbe(
            themeMode: ThemeMode.dark,
            child: button((context) => context.showToast(message: 'Saved')),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final toast = tester.element(find.text('Saved'));
      expect(toast.themeData(), same(_light));
      expect(Theme.of(toast).brightness, Brightness.light);
      expect(_fillAt(toast), _lightFill);
    });
  });

  group('the app-wide component defaults of a given-mode subtree', () {
    testWidgets('a component below a component given dark resolves its '
        "default from the dark theme, one outside it from the app's", (
      tester,
    ) async {
      final inside = <Color?>[];
      final outside = <Color?>[];

      await tester.pumpWidget(
        _host(
          Column(
            children: [
              _ThemeProbe(
                themeMode: ThemeMode.dark,
                child: _FillProbe(sink: inside),
              ),
              _FillProbe(sink: outside),
            ],
          ),
        ),
      );

      expect(_darkFill, isNot(_lightFill));
      expect(inside.last, _darkFill);
      expect(outside.last, _lightFill);
    });

    testWidgets('a component given dark resolves its own default from the '
        'mode above it', (tester) async {
      final own = <Color?>[];

      await tester.pumpWidget(
        _host(_FillProbe(themeMode: ThemeMode.dark, sink: own)),
      );

      expect(own.last, _lightFill);
    });

    testWidgets('a parts style read below a component given dark comes from '
        "the dark theme, one outside it from the app's", (tester) async {
      final inside = <Color?>[];
      final outside = <Color?>[];

      await tester.pumpWidget(
        _host(
          Column(
            children: [
              _ThemeProbe(
                themeMode: ThemeMode.dark,
                child: _Reader<Color?>(read: _partsFillOf, sink: inside),
              ),
              _Reader<Color?>(read: _partsFillOf, sink: outside),
            ],
          ),
        ),
      );

      expect(inside.last, _darkFill);
      expect(outside.last, _lightFill);
    });

    for (final parts in [false, true]) {
      final builder = parts ? 'parts builder' : 'styles builder';
      testWidgets('a new $builder reaches a const subtree given dark', (
        tester,
      ) async {
        const marked = Color(0xFF123456);
        final seen = <Color?>[];
        final subtree = _ThemeProbe(
          themeMode: ThemeMode.dark,
          child: parts
              ? _Reader<Color?>(read: _partsFillOf, sink: seen)
              : _FillProbe(sink: seen),
        );
        WidgetStyle markedIn(StratumTheme theme) => WidgetStyle(
          backgroundColor: identical(theme.data, _dark) ? marked : null,
        );

        await tester.pumpWidget(_host(subtree));
        await tester.pumpWidget(
          parts
              ? _host(
                  subtree,
                  componentPartDefaults: (theme) => {
                    _PartsProbe: markedIn(theme),
                  },
                )
              : _host(
                  subtree,
                  componentDefaults: (theme) => {_FillProbe: markedIn(theme)},
                ),
        );

        expect(seen.last, marked);
      });
    }

    testWidgets('content an anchored overlay opens from a component given '
        'dark resolves its default from the dark theme', (tester) async {
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      final seen = <Color?>[];

      await tester.pumpWidget(
        _app(
          _ThemeProbe(
            themeMode: ThemeMode.dark,
            child: AnchoredOverlay(
              controller: controller,
              side: StratumOverlaySide.bottom,
              overlayBuilder: (context, side, arrowOffset) =>
                  _FillProbe(sink: seen),
              child: const SizedBox(width: 20, height: 20),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(seen.last, _darkFill);
    });

    for (final sizeOutside in [false, true]) {
      final where = sizeOutside
          ? 'a component given dark inside one given a desktop size'
          : 'a component given dark and a desktop size';
      testWidgets('content an anchored overlay opens from $where resolves '
          "its default for the overlay's window size", (tester) async {
        _setView(tester, const Size(400, 800));
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        final seen = <double?>[];
        final overlay = AnchoredOverlay(
          controller: controller,
          side: StratumOverlaySide.bottom,
          overlayBuilder: (context, side, arrowOffset) =>
              _WidthProbe(sink: seen),
          child: const SizedBox(width: 20, height: 20),
        );

        await tester.pumpWidget(
          _app(
            sizeOutside
                ? _ThemeProbe(
                    windowSize: WindowSize.desktop,
                    child: _ThemeProbe(
                      themeMode: ThemeMode.dark,
                      child: overlay,
                    ),
                  )
                : _ThemeProbe(
                    themeMode: ThemeMode.dark,
                    windowSize: WindowSize.desktop,
                    child: overlay,
                  ),
            componentDefaults: _pageSpaceDefaults,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();

        expect(seen.last, 16);
      });
    }

    testWidgets('a component given only a window size adds no defaults '
        "beyond the application's", (tester) async {
      await tester.pumpWidget(
        _host(
          const _ThemeProbe(windowSize: WindowSize.desktop, child: SizedBox()),
        ),
      );

      expect(find.byType(StratumComponentDefaults), findsOneWidget);
    });
  });

  group('when the app-wide component defaults are built again', () {
    testWidgets("a default read from a window-varying token follows the app's "
        'window across a breakpoint', (tester) async {
      _setView(tester, const Size(400, 800));
      final seen = <double?>[];
      final tree = _host(
        _WidthProbe(sink: seen),
        componentDefaults: _pageSpaceDefaults,
      );

      await tester.pumpWidget(tree);
      final mobile = seen.last;
      _setView(tester, const Size(1400, 900));
      await tester.pumpWidget(tree);

      expect(mobile, 16);
      expect(seen.last, 32);
    });

    testWidgets('a default and the Material text theme below a component '
        "given only a mode follow the app's window across a breakpoint", (
      tester,
    ) async {
      _setView(tester, const Size(400, 800));
      final widths = <double?>[];
      final themes = <ThemeData>[];
      final tree = _host(
        _ThemeProbe(
          themeMode: ThemeMode.dark,
          child: Column(
            children: [
              _WidthProbe(sink: widths),
              _Reader<ThemeData>(read: Theme.of, sink: themes),
            ],
          ),
        ),
        componentDefaults: _pageSpaceDefaults,
      );

      await tester.pumpWidget(tree);
      final reader = tester.element(find.byType(_Reader<ThemeData>));
      final mobileBody = themes.last.textTheme.bodyMedium?.fontSize;
      expect(widths.last, 16);
      expect(mobileBody, _bodySizeOf(_dark, reader, WindowSize.mobile));

      _setView(tester, const Size(1400, 900));
      await tester.pumpWidget(tree);

      expect(widths.last, 32);
      expect(
        themes.last.textTheme.bodyMedium?.fontSize,
        _bodySizeOf(_dark, reader, WindowSize.desktop),
      );
      expect(themes.last.brightness, Brightness.dark);
    });

    testWidgets('two components given the same mode at different window '
        'sizes each get defaults resolved for their own size', (tester) async {
      _setView(tester, const Size(400, 800));
      final desktop = <double?>[];
      final mobile = <double?>[];

      await tester.pumpWidget(
        _host(
          Column(
            children: [
              _ThemeProbe(
                themeMode: ThemeMode.dark,
                windowSize: WindowSize.desktop,
                child: _WidthProbe(sink: desktop),
              ),
              _ThemeProbe(
                themeMode: ThemeMode.dark,
                child: _WidthProbe(sink: mobile),
              ),
            ],
          ),
          componentDefaults: _pageSpaceDefaults,
        ),
      );

      expect(desktop.last, 32);
      expect(mobile.last, 16);
    });

    testWidgets('a component given dark rebuilt with the same inputs calls no '
        'builder again, while a mode or theme change calls each once', (
      tester,
    ) async {
      final builders = _CountingBuilders();
      final fills = <Color?>[];
      final styles = builders.styles;
      final parts = builders.parts;
      final other = StratumThemeSet(light: _light, dark: fakeStratumTheme());
      Widget tree(ThemeMode mode, StratumThemeSet themes) => _host(
        _ThemeProbe(
          themeMode: mode,
          child: _FillProbe(sink: fills),
        ),
        themes: themes,
        componentDefaults: styles,
        componentPartDefaults: parts,
      );

      await tester.pumpWidget(tree(ThemeMode.dark, defaultThemeSet));
      await tester.pumpWidget(tree(ThemeMode.dark, defaultThemeSet));
      expect(_callsWith(builders.styleCalls, _dark), 1);
      expect(_callsWith(builders.partCalls, _dark), 1);

      await tester.pumpWidget(tree(ThemeMode.light, defaultThemeSet));
      expect(_callsWith(builders.styleCalls, _light), 2);
      expect(_callsWith(builders.partCalls, _light), 2);

      await tester.pumpWidget(tree(ThemeMode.dark, other));
      expect(_callsWith(builders.styleCalls, other.dark!), 1);
      expect(_callsWith(builders.partCalls, other.dark!), 1);
    });

    testWidgets('a tear-off of the same builder on a rebuilt app calls no '
        'builder of a component given dark again', (tester) async {
      final builders = _CountingBuilders();
      final fills = <Color?>[];
      Widget tree() => _host(
        _ThemeProbe(
          themeMode: ThemeMode.dark,
          child: _FillProbe(sink: fills),
        ),
        componentDefaults: builders.styles,
        componentPartDefaults: builders.parts,
      );

      await tester.pumpWidget(tree());
      await tester.pumpWidget(tree());

      expect(_callsWith(builders.styleCalls, _dark), 1);
      expect(_callsWith(builders.partCalls, _dark), 1);
    });

    testWidgets('a hot reload builds the defaults again', (tester) async {
      final builders = _CountingBuilders();
      final fills = <Color?>[];
      final styles = builders.styles;

      await tester.pumpWidget(
        _host(
          _ThemeProbe(
            themeMode: ThemeMode.dark,
            child: _FillProbe(sink: fills),
          ),
          componentDefaults: styles,
        ),
      );
      // The returned future waits on a real frame; the pump below gives it.
      unawaited(tester.binding.reassembleApplication());
      await tester.pump();

      expect(_callsWith(builders.styleCalls, _dark), 2);
    });
  });
}
