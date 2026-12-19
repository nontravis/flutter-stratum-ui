import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

const double _mobilePageSpace = 16;
const double _tabletPageSpace = 24;
const double _desktopPageSpace = 32;
const String _pageSpaceLayer =
    'space:\n  page-space: { mobile: 16, tablet: 24, desktop: 32 }\n';

/// A component that records the page space token its own `build` reads, then
/// shows [child].
class _StatelessProbe extends StratumStatelessWidget {
  const new({super.windowSize, this.ownReads, required this.child});

  final List<double>? ownReads;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    ownReads?.add(context.theme.space.pageSpace);
    return child;
  }
}

/// A stateful component whose `State.context` records the page space token in
/// `build` and in a post-frame callback.
class _StatefulProbe extends StratumStatefulWidget {
  const new({super.windowSize, required this.buildReads, required this.later});

  final List<double> buildReads;
  final List<double> later;

  @override
  State<_StatefulProbe> createState() => _StatefulProbeState();
}

class _StatefulProbeState extends State<_StatefulProbe> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.later.add(context.theme.space.pageSpace),
    );
  }

  @override
  Widget build(BuildContext context) {
    widget.buildReads.add(context.theme.space.pageSpace);
    return const SizedBox();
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

/// A component with a wrapper above its inner boxes, as a badge or a tag has.
class _OutsideProbe extends StratumStatelessWidget {
  const new({super.windowSize, required this.child});

  final Widget child;

  @override
  Widget wrapOutside(Widget child) => Align(child: child);

  @override
  Widget build(BuildContext context) => child;
}

/// A component that records the Material text theme slot its own `build`
/// reads, then shows [child].
class _TextProbe extends StratumStatelessWidget {
  const new({super.windowSize, required this.ownReads, required this.child});

  final List<double?> ownReads;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    ownReads.add(Theme.of(context).textTheme.bodyMedium?.fontSize);
    return child;
  }
}

/// A component that records the window size its own `build` reads, then shows
/// [child].
class _SizeProbe extends StratumStatelessWidget {
  const new({super.windowSize, required this.ownReads, required this.child});

  final List<WindowSize> ownReads;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    ownReads.add(context.windowSize);
    return child;
  }
}

StratumThemeSet _themeSet(String layer) => StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: const StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: defaultThemeSource,
    ),
    layers: [
      StratumThemeSource(
        id: 'app',
        folder: 'themes/app',
        yaml: '\$schema: stratum-theme/v2.0.0\n$layer',
      ),
    ],
  ),
);

StratumThemeData _themed(String layer) => _themeSet(layer).light;

Widget _host(Widget child) => StratumThemeApplication(
  themes: StratumThemeSet(light: _themed(_pageSpaceLayer)),
  themeMode: ThemeMode.light,
  child: child,
);

/// What a [_Keeper] observed over its life.
class _KeeperLog {
  int initCount = 0;
  final List<double> reads = [];
  late TextEditingController controller;
}

/// A stateful descendant that counts `initState` calls, holds a text
/// controller, and records the page space token on every build.
class _Keeper extends StatefulWidget {
  const new({required this.log});

  final _KeeperLog log;

  @override
  State<_Keeper> createState() => _KeeperState();
}

class _KeeperState extends State<_Keeper> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.log
      ..initCount += 1
      ..controller = _controller;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.log.reads.add(context.theme.space.pageSpace);
    return const SizedBox();
  }
}

final StratumThemeSet _stableThemes = _themeSet(_pageSpaceLayer);

/// Like [_host], with the same theme set on every call so a repump changes
/// only what the test changes.
Widget _stableHost(Widget child) => StratumThemeApplication(
  themes: _stableThemes,
  themeMode: ThemeMode.light,
  child: child,
);

void _setMobileView(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 800);
  addTearDown(tester.view.reset);
}

void _setView(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('a given window size resolves tokens read in the '
      "component's own build", (tester) async {
    _setMobileView(tester);
    final ownReads = <double>[];

    await tester.pumpWidget(
      _host(
        _StatelessProbe(
          windowSize: WindowSize.desktop,
          ownReads: ownReads,
          child: const SizedBox(),
        ),
      ),
    );

    expect(ownReads, [_desktopPageSpace]);
  });

  testWidgets('a given window size resolves tokens read in a descendant', (
    tester,
  ) async {
    _setMobileView(tester);
    final below = <double>[];

    await tester.pumpWidget(
      _host(
        _StatelessProbe(
          windowSize: WindowSize.desktop,
          child: _Reader<double>(
            read: (context) => context.theme.space.pageSpace,
            sink: below,
          ),
        ),
      ),
    );

    expect(below, [_desktopPageSpace]);
  });

  testWidgets("a stateful component's State.context reads the given window "
      'size', (tester) async {
    _setMobileView(tester);
    final buildReads = <double>[];
    final later = <double>[];

    await tester.pumpWidget(
      _host(
        _StatefulProbe(
          windowSize: WindowSize.desktop,
          buildReads: buildReads,
          later: later,
        ),
      ),
    );

    expect(buildReads, [_desktopPageSpace]);
    expect(later, [_desktopPageSpace]);
  });

  testWidgets('a WidgetStyle with window overrides resolves for the given '
      'size in the subtree', (tester) async {
    _setMobileView(tester);
    final style = const WidgetStyle(width: 10)
        .at(desktop: const WidgetStyle(width: 20));
    final widths = <double?>[];

    await tester.pumpWidget(
      _host(
        _StatelessProbe(
          windowSize: WindowSize.desktop,
          child: _Reader<double?>(
            read: (context) => style.resolvedIn(context).width,
            sink: widths,
          ),
        ),
      ),
    );

    expect(widths, [20]);
  });

  testWidgets('the Material text theme in the subtree follows the given '
      'window size', (tester) async {
    _setMobileView(tester);
    final data = _themed(_pageSpaceLayer);
    TextStyle? slot(ThemeData theme) => theme.textTheme.bodyMedium;
    final mobile = slot(
      data.toThemeData(
        locale: const Locale('en'),
        windowSize: WindowSize.mobile,
        textScaler: TextScaler.noScaling,
      ),
    );
    final desktop = slot(
      data.toThemeData(
        locale: const Locale('en'),
        windowSize: WindowSize.desktop,
        textScaler: TextScaler.noScaling,
      ),
    );
    final seen = <TextStyle?>[];

    await tester.pumpWidget(
      _host(
        _StatelessProbe(
          windowSize: WindowSize.desktop,
          child: _Reader<TextStyle?>(
            read: (context) => slot(Theme.of(context)),
            sink: seen,
          ),
        ),
      ),
    );

    expect(desktop?.fontSize, isNot(mobile?.fontSize));
    expect(seen.single?.fontSize, desktop?.fontSize);
  });

  group('the Material text theme in a given-size subtree', () {
    Widget expectedFor(
      StratumThemeData data,
      WindowSize windowSize,
      List<TextTheme> sink,
    ) => Builder(
      builder: (context) => Theme(
        data: data.toThemeData(
          locale: View.of(context).platformDispatcher.locale,
          windowSize: windowSize,
          textScaler: MediaQuery.textScalerOf(context),
        ),
        child: _Reader<TextTheme>(
          read: (c) => Theme.of(c).textTheme,
          sink: sink,
        ),
      ),
    );

    for (final (name, given, viewSize) in <(String, WindowSize, Size)>[
      (
        'equals the app text theme when the given size is the app size',
        WindowSize.mobile,
        const Size(400, 800),
      ),
      (
        'equals the text theme built for the given size under a larger app',
        WindowSize.desktop,
        const Size(400, 800),
      ),
      (
        'equals the text theme built for the given size under a smaller app',
        WindowSize.mobile,
        const Size(1300, 800),
      ),
    ]) {
      testWidgets(name, (tester) async {
        _setView(tester, viewSize);
        final data = _themed(_pageSpaceLayer);
        final seen = <TextTheme>[];
        final expected = <TextTheme>[];

        await tester.pumpWidget(
          _host(
            Column(
              children: [
                _StatelessProbe(
                  windowSize: given,
                  child: _Reader<TextTheme>(
                    read: (c) => Theme.of(c).textTheme,
                    sink: seen,
                  ),
                ),
                expectedFor(data, given, expected),
              ],
            ),
          ),
        );

        expect(seen.single, expected.single);
      });
    }

    testWidgets("in the component's own build is the app window's, and the "
        'subtree below it takes the given size', (tester) async {
      _setMobileView(tester);
      final data = _themed(_pageSpaceLayer);
      double? fontSizeFor(WindowSize windowSize) => data
          .toThemeData(
            locale: const Locale('en'),
            windowSize: windowSize,
            textScaler: TextScaler.noScaling,
          )
          .textTheme
          .bodyMedium
          ?.fontSize;
      final own = <double?>[];
      final below = <TextStyle?>[];

      await tester.pumpWidget(
        _host(
          _TextProbe(
            windowSize: WindowSize.desktop,
            ownReads: own,
            child: _Reader<TextStyle?>(
              read: (c) => Theme.of(c).textTheme.bodyMedium,
              sink: below,
            ),
          ),
        ),
      );

      expect(own, [fontSizeFor(WindowSize.mobile)]);
      expect(below.single?.fontSize, fontSizeFor(WindowSize.desktop));
    });
  });

  testWidgets('a given window size keeps the dark Material theme of the app '
      'and takes its text theme', (tester) async {
    _setMobileView(tester);
    final above = <ThemeData>[];
    final below = <ThemeData>[];

    await tester.pumpWidget(
      StratumThemeApplication(
        themes: _stableThemes,
        themeMode: ThemeMode.dark,
        child: Column(
          children: [
            _Reader<ThemeData>(read: Theme.of, sink: above),
            _StatelessProbe(
              windowSize: WindowSize.desktop,
              child: _Reader<ThemeData>(read: Theme.of, sink: below),
            ),
          ],
        ),
      ),
    );

    expect(above.single.brightness, Brightness.dark);
    expect(below.single.brightness, Brightness.dark);
    expect(below.single.colorScheme, above.single.colorScheme);
    expect(
      below.single.textTheme.bodyMedium?.fontSize,
      isNot(above.single.textTheme.bodyMedium?.fontSize),
    );
  });

  group('an IconTheme set above a component', () {
    const icon = IconThemeData(size: 77, color: Color(0xFF123456));
    const cursor = Color(0xFF654321);

    for (final windowSize in <WindowSize?>[null, WindowSize.desktop]) {
      testWidgets('reaches its subtree unchanged '
          'with window size $windowSize', (tester) async {
        _setMobileView(tester);
        final icons = <IconThemeData>[];
        final cursors = <Color?>[];

        await tester.pumpWidget(
          _host(
            IconTheme(
              data: icon,
              child: DefaultSelectionStyle(
                cursorColor: cursor,
                child: _StatelessProbe(
                  windowSize: windowSize,
                  child: Column(
                    children: [
                      _Reader<IconThemeData>(read: IconTheme.of, sink: icons),
                      _Reader<Color?>(
                        read: (context) =>
                            DefaultSelectionStyle.of(context).cursorColor,
                        sink: cursors,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        expect(icons.single.size, 77);
        expect(icons.single.color, const Color(0xFF123456));
        expect(cursors.single, cursor);
      });
    }
  });

  group('changing windowSize at runtime', () {
    testWidgets('changing windowSize from null to a value and back keeps '
        'descendant state', (tester) async {
      _setMobileView(tester);
      final log = _KeeperLog();
      Widget tree(WindowSize? windowSize) => _stableHost(
        _StatelessProbe(
          windowSize: windowSize,
          child: _Keeper(log: log),
        ),
      );

      await tester.pumpWidget(tree(null));
      log.controller.text = 'typed';
      expect(log.reads.last, _mobilePageSpace);

      await tester.pumpWidget(tree(WindowSize.desktop));
      expect(log.reads.last, _desktopPageSpace);

      await tester.pumpWidget(tree(null));
      expect(log.reads.last, _mobilePageSpace);
      expect(log.initCount, 1);
      expect(log.controller.text, 'typed');
    });

    testWidgets('changing windowSize between two values keeps descendant '
        'state', (tester) async {
      _setMobileView(tester);
      final log = _KeeperLog();
      Widget tree(WindowSize windowSize) => _stableHost(
        _StatelessProbe(
          windowSize: windowSize,
          child: _Keeper(log: log),
        ),
      );

      await tester.pumpWidget(tree(WindowSize.desktop));
      log.controller.text = 'typed';
      await tester.pumpWidget(tree(WindowSize.tablet));

      expect(log.initCount, 1);
      expect(log.controller.text, 'typed');
      expect(log.reads.last, _tabletPageSpace);
    });
  });

  group('changing windowSize at runtime, further cases', () {
    testWidgets('keeps the focus of a focused field below', (tester) async {
      _setMobileView(tester);
      final node = FocusNode();
      addTearDown(node.dispose);
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      Widget tree(WindowSize? windowSize) => _stableHost(
        _StatelessProbe(
          windowSize: windowSize,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: EditableText(
              controller: controller,
              focusNode: node,
              style: const TextStyle(),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF000000),
            ),
          ),
        ),
      );

      await tester.pumpWidget(tree(null));
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);

      await tester.pumpWidget(tree(WindowSize.desktop));
      expect(node.hasFocus, isTrue);

      await tester.pumpWidget(tree(null));
      expect(node.hasFocus, isTrue);
    });

    testWidgets('keeps descendant state of a component that wraps its boxes '
        'outside', (tester) async {
      _setMobileView(tester);
      final log = _KeeperLog();
      Widget tree(WindowSize? windowSize) => _stableHost(
        _OutsideProbe(
          windowSize: windowSize,
          child: _Keeper(log: log),
        ),
      );

      await tester.pumpWidget(tree(null));
      log.controller.text = 'typed';
      await tester.pumpWidget(tree(WindowSize.desktop));
      expect(log.reads.last, _desktopPageSpace);
      await tester.pumpWidget(tree(null));

      expect(log.initCount, 1);
      expect(log.controller.text, 'typed');
      expect(log.reads.last, _mobilePageSpace);
    });

    testWidgets('from null to a value stops the component rebuilding on a '
        'breakpoint crossing', (tester) async {
      _setView(tester, const Size(1300, 800));
      final own = <WindowSize>[];
      Widget tree(WindowSize? windowSize) => WindowSizeScope(
        child: _SizeProbe(
          windowSize: windowSize,
          ownReads: own,
          child: const SizedBox(),
        ),
      );

      await tester.pumpWidget(tree(null));
      await tester.pumpWidget(tree(WindowSize.tablet));
      final builds = own.length;
      tester.view.physicalSize = const Size(1700, 800);
      await tester.pump();

      expect(own, hasLength(builds));
      expect(own.last, WindowSize.tablet);
    });
  });

  group('a given window size and breakpoint crossings', () {
    const narrow = Size(1300, 800);
    const wide = Size(1700, 800);

    testWidgets('a component given a window size builds with no '
        'WindowSizeScope above', (tester) async {
      final own = <WindowSize>[];
      final below = <WindowSize>[];
      final widths = <double?>[];
      final style = const WidgetStyle(width: 10)
          .at(desktop: const WidgetStyle(width: 20));

      await tester.pumpWidget(
        _SizeProbe(
          windowSize: WindowSize.desktop,
          ownReads: own,
          child: Column(
            children: [
              _Reader<WindowSize>(read: (c) => c.windowSize, sink: below),
              _Reader<double?>(
                read: (c) => style.resolvedIn(c).width,
                sink: widths,
              ),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(own, [WindowSize.desktop]);
      expect(below, [WindowSize.desktop]);
      expect(widths, [20]);
    });

    for (final (name, given) in [
      (
        'a breakpoint crossing rebuilds nothing inside a given-size subtree',
        WindowSize.tablet,
      ),
      (
        'a given size equal to the window class still ignores crossings',
        WindowSize.desktop,
      ),
    ]) {
      testWidgets(name, (tester) async {
        _setView(tester, narrow);
        final own = <WindowSize>[];
        final below = <WindowSize>[];

        await tester.pumpWidget(
          WindowSizeScope(
            child: _SizeProbe(
              windowSize: given,
              ownReads: own,
              child: _Reader<WindowSize>(
                read: (c) => c.windowSize,
                sink: below,
              ),
            ),
          ),
        );
        expect(own, [given]);
        expect(below, [given]);

        tester.view.physicalSize = wide;
        await tester.pump();

        expect(own, [given]);
        expect(below, [given]);
      });
    }
  });

  testWidgets('a Theme.of reader in a given-size subtree does not rebuild on '
      'a breakpoint crossing', (tester) async {
    _setMobileView(tester);
    final seen = <ThemeData>[];

    await tester.pumpWidget(
      _stableHost(
        _StatelessProbe(
          windowSize: WindowSize.tablet,
          child: _Reader<ThemeData>(read: Theme.of, sink: seen),
        ),
      ),
    );
    expect(seen, hasLength(1));
    tester.view.physicalSize = const Size(1300, 800);
    await tester.pump();

    expect(seen, hasLength(1));
  });

  testWidgets('reading the window size from an unmounted context raises the '
      "framework's lookup error, not a null check", (tester) async {
    late BuildContext kept;
    await tester.pumpWidget(
      WindowSizeScope(
        child: Builder(
          builder: (context) {
            kept = context;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpWidget(const SizedBox());

    expect(() => WindowSizeScope.maybeOf(kept), throwsA(isA<FlutterError>()));
  });

  group('nested components with a window size', () {
    const desktopView = Size(1280, 800);

    testWidgets('a descendant given its own window size reads its own '
        'size', (tester) async {
      _setView(tester, desktopView);
      final outerOwn = <WindowSize>[];
      final innerOwn = <WindowSize>[];
      final innerBelow = <WindowSize>[];
      final outerOther = <WindowSize>[];

      await tester.pumpWidget(
        WindowSizeScope(
          child: _SizeProbe(
            windowSize: WindowSize.mobile,
            ownReads: outerOwn,
            child: Column(
              children: [
                _SizeProbe(
                  windowSize: WindowSize.tablet,
                  ownReads: innerOwn,
                  child: _Reader<WindowSize>(
                    read: (c) => c.windowSize,
                    sink: innerBelow,
                  ),
                ),
                _Reader<WindowSize>(
                  read: (c) => c.windowSize,
                  sink: outerOther,
                ),
              ],
            ),
          ),
        ),
      );

      expect(outerOwn, [WindowSize.mobile]);
      expect(innerOwn, [WindowSize.tablet]);
      expect(innerBelow, [WindowSize.tablet]);
      expect(outerOther, [WindowSize.mobile]);
    });

    testWidgets('a descendant given no window size reads the nearest given '
        'ancestor', (tester) async {
      _setView(tester, desktopView);
      final innerOwn = <WindowSize>[];
      final outerOwn = <WindowSize>[];
      final resolved = <WindowSize>[];

      await tester.pumpWidget(
        WindowSizeScope(
          child: _SizeProbe(
            windowSize: WindowSize.mobile,
            ownReads: outerOwn,
            child: _SizeProbe(
              ownReads: innerOwn,
              child: _Reader<WindowSize>(
                read: const _StatelessProbe(child: SizedBox())
                    .resolveWindowSize,
                sink: resolved,
              ),
            ),
          ),
        ),
      );

      expect(outerOwn, [WindowSize.mobile]);
      expect(innerOwn, [WindowSize.mobile]);
      expect(resolved, [WindowSize.mobile]);
    });
  });

  group('a component with no window size', () {
    testWidgets('rebuilds only on a breakpoint crossing', (tester) async {
      _setView(tester, const Size(1300, 800));
      final own = <WindowSize>[];
      final below = <WindowSize>[];

      await tester.pumpWidget(
        WindowSizeScope(
          child: _SizeProbe(
            ownReads: own,
            child: _Reader<WindowSize>(read: (c) => c.windowSize, sink: below),
          ),
        ),
      );
      expect(own, [WindowSize.desktop]);
      expect(below, [WindowSize.desktop]);

      tester.view.physicalSize = const Size(1400, 800);
      await tester.pump();
      expect(own, hasLength(1));
      expect(below, hasLength(1));

      tester.view.physicalSize = const Size(1700, 800);
      await tester.pump();
      expect(own, [WindowSize.desktop, WindowSize.bigDesktop]);
      expect(below, [WindowSize.desktop, WindowSize.bigDesktop]);
    });

    for (final (place, tree) in <(String, Widget Function(List<WindowSize>))>[
      (
        'own build',
        (sink) => _SizeProbe(ownReads: sink, child: const SizedBox()),
      ),
      (
        'descendant',
        (sink) => _StatelessProbe(
          child: _Reader<WindowSize>(read: (c) => c.windowSize, sink: sink),
        ),
      ),
    ]) {
      testWidgets("with no scope above raises the scope's error in its "
          '$place', (tester) async {
        await tester.pumpWidget(tree(<WindowSize>[]));

        expect(
          tester.takeException(),
          isA<FlutterError>().having(
            (error) => error.message,
            'message',
            contains('WindowSizeScope'),
          ),
        );
      });
    }

    testWidgets('forwards the Material theme unchanged', (tester) async {
      _setMobileView(tester);
      final above = <ThemeData>[];
      final below = <ThemeData>[];

      await tester.pumpWidget(
        _host(
          Column(
            children: [
              _Reader<ThemeData>(read: Theme.of, sink: above),
              _StatelessProbe(
                child: _Reader<ThemeData>(read: Theme.of, sink: below),
              ),
            ],
          ),
        ),
      );

      expect(below.single, above.single);
    });

    testWidgets('a component with no window size adds no Material Theme to '
        'its subtree', (tester) async {
      _setMobileView(tester);
      final above = <ThemeData>[];
      final below = <ThemeData>[];

      await tester.pumpWidget(
        _stableHost(
          Column(
            children: [
              _Reader<ThemeData>(read: Theme.of, sink: above),
              _StatelessProbe(
                child: _StatelessProbe(
                  child: _StatelessProbe(
                    child: _StatelessProbe(
                      child: _Reader<ThemeData>(read: Theme.of, sink: below),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      expect(below.single, same(above.single));
    });
  });

  testWidgets('a given window size publishes the same Material theme '
      'instance across rebuilds', (tester) async {
    _setMobileView(tester);
    final seen = <ThemeData>[];
    late StateSetter rebuild;

    await tester.pumpWidget(
      _stableHost(
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return _StatelessProbe(
              windowSize: WindowSize.desktop,
              child: _Reader<ThemeData>(read: Theme.of, sink: seen),
            );
          },
        ),
      ),
    );
    rebuild(() {});
    await tester.pump();

    expect(seen, hasLength(2));
    expect(seen.last, same(seen.first));
  });

  group('content opened from a component with a given window size', () {
    Widget app(Widget home, {ValueListenable<ThemeMode>? mode}) => MaterialApp(
      locale: const Locale('en'),
      supportedLocales: const [Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => ValueListenableBuilder<ThemeMode>(
        valueListenable: mode ?? ValueNotifier(ThemeMode.light),
        builder: (context, themeMode, navigator) => StratumThemeApplication(
          themes: _stableThemes,
          themeMode: themeMode,
          child: StratumToastHost(child: navigator!),
        ),
        child: child,
      ),
      home: Scaffold(body: home),
    );

    Widget opener(void Function(BuildContext context) open) => _StatelessProbe(
      windowSize: WindowSize.desktop,
      child: Builder(
        builder: (context) => TextButton(
          onPressed: () => open(context),
          child: const Text('open'),
        ),
      ),
    );

    testWidgets('a dialog opened from a given-size component reads the '
        'window size where it mounts', (tester) async {
      _setMobileView(tester);
      final reads = <WindowSize>[];

      await tester.pumpWidget(
        app(
          opener(
            (context) => showDialog<void>(
              context: context,
              builder: (_) =>
                  _Reader<WindowSize>(read: (c) => c.windowSize, sink: reads),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(reads, isNotEmpty);
      expect(reads.last, WindowSize.mobile);
      expect(
        Theme.of(tester.element(find.byType(_Reader<WindowSize>))).textTheme,
        Theme.of(tester.element(find.byType(Scaffold))).textTheme,
      );
    });

    testWidgets('a dialog opened from nested given-size components reads the '
        'Material theme where it mounts', (tester) async {
      _setMobileView(tester);
      final reads = <WindowSize>[];

      await tester.pumpWidget(
        app(
          _StatelessProbe(
            windowSize: WindowSize.tablet,
            child: opener(
              (context) => showDialog<void>(
                context: context,
                builder: (_) =>
                    _Reader<WindowSize>(read: (c) => c.windowSize, sink: reads),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(reads.last, WindowSize.mobile);
      expect(
        Theme.of(tester.element(find.byType(_Reader<WindowSize>))).textTheme,
        Theme.of(tester.element(find.byType(Scaffold))).textTheme,
      );
    });

    testWidgets('a bottom sheet opened from a given-size component reads the '
        'window size and Material theme where it mounts', (tester) async {
      _setMobileView(tester);
      final reads = <WindowSize>[];

      await tester.pumpWidget(
        app(
          opener(
            (context) => showModalBottomSheet<void>(
              context: context,
              builder: (_) =>
                  _Reader<WindowSize>(read: (c) => c.windowSize, sink: reads),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(reads, isNotEmpty);
      expect(reads.last, WindowSize.mobile);
      expect(
        Theme.of(tester.element(find.byType(_Reader<WindowSize>))).textTheme,
        Theme.of(tester.element(find.byType(Scaffold))).textTheme,
      );
    });

    testWidgets('a dialog opened from a given-size component follows an app '
        'theme-mode change made while it is open', (tester) async {
      _setMobileView(tester);
      final mode = ValueNotifier(ThemeMode.light);
      addTearDown(mode.dispose);
      final reads = <ThemeData>[];

      await tester.pumpWidget(
        app(
          opener(
            (context) => showDialog<void>(
              context: context,
              builder: (_) => _Reader<ThemeData>(read: Theme.of, sink: reads),
            ),
          ),
          mode: mode,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(reads.last.brightness, Brightness.light);

      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      final scaffold = Theme.of(tester.element(find.byType(Scaffold)));
      expect(scaffold.brightness, Brightness.dark);
      expect(reads.last.brightness, Brightness.dark);
      expect(reads.last.colorScheme, scaffold.colorScheme);
    });

    testWidgets('a dialog opened from a given-size component follows a '
        'breakpoint crossing made while it is open', (tester) async {
      _setMobileView(tester);
      final reads = <TextTheme>[];

      await tester.pumpWidget(
        app(
          _StatelessProbe(
            windowSize: WindowSize.tablet,
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => _Reader<TextTheme>(
                    read: (c) => Theme.of(c).textTheme,
                    sink: reads,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final before = reads.last;

      tester.view.physicalSize = const Size(1300, 800);
      await tester.pumpAndSettle();

      final scaffold = Theme.of(tester.element(find.byType(Scaffold)));
      expect(scaffold.textTheme, isNot(before));
      expect(reads.last, scaffold.textTheme);
    });

    testWidgets('a dialog opened below a Theme set above the given-size '
        'component reads that Theme', (tester) async {
      _setMobileView(tester);
      const marker = Color(0xFF123456);
      final reads = <Color>[];

      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Theme(
              data: Theme.of(context).copyWith(primaryColor: marker),
              child: opener(
                (context) => showDialog<void>(
                  context: context,
                  builder: (_) => _Reader<Color>(
                    read: (c) => Theme.of(c).primaryColor,
                    sink: reads,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(reads.last, marker);
    });

    testWidgets('a pushed route opened from a given-size component reads '
        'the window size where it mounts', (tester) async {
      _setMobileView(tester);
      final reads = <WindowSize>[];

      await tester.pumpWidget(
        app(
          opener(
            (context) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    _Reader<WindowSize>(read: (c) => c.windowSize, sink: reads),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(reads, isNotEmpty);
      expect(reads.last, WindowSize.mobile);
    });

    testWidgets('a toast shown from a given-size component reads the '
        'window size where it mounts', (tester) async {
      _setMobileView(tester);

      await tester.pumpWidget(
        app(opener((context) => context.showToast(message: 'Saved'))),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final toast = tester.element(find.text('Saved'));
      expect(WindowSizeScope.of(toast), WindowSize.mobile);
    });
  });
}
