import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/application/app_config.dart';
import 'package:flutter_stratum_ui/src/application/browser_context_menu.dart';
import 'package:flutter_stratum_ui/src/application/stratum_application.dart';
import 'package:flutter_stratum_ui/src/components/common/deep_link/route_link_keeper.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/keyboard_visibility_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/web_zoom.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_scope.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/update_gate/update_checker.dart';
import 'package:flutter_stratum_ui/src/components/feedback/update_gate/update_gate.dart';
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/theme_preloader.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../components/common/deep_link/route_link_test_support.dart';
import '../components/common/fakes/fake_stratum_theme.dart';
import '../components/common/fakes/late_font_face.dart';
import '../components/common/widget_settings/support/counting_setting_store.dart';
import '../themes/theme_runtime_fakes.dart';

Future<StratumThemeController> _controller() =>
    StratumThemeController.preload(bundle: FakeThemeBundle());

/// The brand color of [_brandTheme]'s light set.
const _brandRed = Color(0xFFFF0000);

/// An app theme whose light brand color, and so its Material primary, is
/// [_brandRed].
final String _brandTheme = appTheme('palette:\n  brand:\n    500: "#FF0000"');

/// The no-splash background box of [color].
Finder _backgroundBox(Color color) =>
    find.byWidgetPredicate((w) => w is ColoredBox && w.color == color);

/// A wrapper with no controller whose start theme `x` fails to parse.
Widget _failingStart({Widget Function(BuildContext, Object)? error}) =>
    DefaultAssetBundle(
      bundle: FakeThemeBundle(themes: {'x': brokenTheme()}),
      child: StratumApplication(
        initialThemeId: 'x',
        error: error,
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );

/// An update check whose every ask returns [answer].
class _OneAnswer implements UpdateChecker {
  const new(this.answer);

  final Future<UpdateStatus> answer;

  @override
  Future<UpdateStatus> check() => answer;
}

/// A controller whose active theme holds no dark data; only listening and
/// [themes] work, so its app must not call `stratum.builder`.
class _NoDarkController extends ChangeNotifier
    implements StratumThemeController {
  @override
  final StratumThemeSet themes = StratumThemeSet(light: defaultThemeSet.light);

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A counter whose own [State] would reset if its ancestor remounted
/// (edge case: `StratumApplication.controller` moving null to non-null).
class _Counter extends StatefulWidget {
  const new();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => _count++),
    child: Text('$_count'),
  );
}

/// A `RouteInformationParser` with one route: this file's `MaterialApp.router`
/// test pushes pages directly on its delegate, never through route
/// information.
class _NoOpRouteInformationParser extends RouteInformationParser<Object> {
  @override
  Future<Object> parseRouteInformation(RouteInformation information) async =>
      Object();
}

/// A `RouterDelegate` whose page stack grows with [push], for the
/// `MaterialApp.router` test that pushes a second page.
class _StackRouterDelegate extends RouterDelegate<Object>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Object> {
  List<Page<void>> _pages = const [
    MaterialPage<void>(key: ValueKey('home'), child: Text('home')),
  ];

  @override
  final navigatorKey = GlobalKey<NavigatorState>();

  /// Appends [page] to the stack.
  void push(Page<void> page) {
    _pages = [..._pages, page];
    notifyListeners();
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    pages: _pages,
    onDidRemovePage: (page) => _pages = _pages.where((p) => p != page).toList(),
  );

  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}

void main() {
  setUp(ThemeFontLoader.reset);
  tearDown(RouteLinkKeeper.instance.resetForTest);

  test('the no-splash backgrounds equal the default theme page background '
      'in each set', () {
    expect(
      StratumApplication.noSplashLightBackground,
      defaultThemeConfig.color.light['background.default.normal'],
    );
    expect(
      StratumApplication.noSplashDarkBackground,
      defaultThemeConfig.color.dark['background.default.normal'],
    );
  });

  // The wrapper owns no node, so only the screen reader row has a test below
  // ("the wrapper adds no node"). Every other accessibility row has nothing to
  // prove here: the wrapper holds no focusable node, gesture, animation, text,
  // target, state, or look of its own, and its layers draw from theme tokens.
  //
  // A splash in front of the app is not built yet, so no test covers it.

  testWidgets('the app builds its MaterialApp from '
      'the config', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en', 'US');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1000, 800);
    addTearDown(tester.view.reset);
    final controller = await _controller();
    StratumAppConfig? seen;
    await tester.pumpWidget(
      StratumApplication(
        controller: controller,
        themeMode: ThemeMode.light,
        appBuilder: (context, stratum) {
          seen = stratum;
          return MaterialApp(
            theme: stratum.theme,
            darkTheme: stratum.darkTheme,
            themeMode: stratum.themeMode,
            builder: stratum.builder,
            home: const Text('home'),
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(seen!.themeMode, ThemeMode.light);
    expect(find.byType(StratumThemeApplication), findsOneWidget);
    final textScaler = MediaQuery.textScalerOf(
      tester.element(find.byType(StratumApplication)),
    );
    ThemeData material(StratumThemeData data) => data.toThemeData(
      locale: const Locale('en', 'US'),
      windowSize: WindowSize.tablet,
      textScaler: textScaler,
    );
    expect(seen!.theme, material(controller.themes.light));
    expect(seen!.darkTheme, material(controller.themes.dark!));
  });

  testWidgets('a theme with no dark data hands a null '
      'darkTheme', (tester) async {
    final controller = _NoDarkController();
    addTearDown(controller.dispose);
    StratumAppConfig? seen;
    await tester.pumpWidget(
      StratumApplication(
        controller: controller,
        appBuilder: (c, s) {
          seen = s;
          return const SizedBox();
        },
      ),
    );
    expect(seen!.darkTheme, isNull);
    expect(seen!.theme.brightness, Brightness.light);
  });

  testWidgets('with no controller, the preloaded theme reaches '
      'the app under every layer; unmount disposes it', (tester) async {
    StratumThemeController? preloaded;
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: FakeThemeBundle(themes: {'brand': _brandTheme}),
        child: StratumApplication(
          initialThemeId: 'brand',
          appBuilder: (c, s) => MaterialApp(
            builder: s.builder,
            home: Builder(
              builder: (context) {
                preloaded = StratumThemeController.maybeOf(context);
                return const Text('home');
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final host = find.descendant(
      of: find.byType(StratumThemeApplication),
      matching: find.byType(StratumToastHost),
    );
    expect(
      find.descendant(of: host, matching: find.text('home')),
      findsOneWidget,
    );
    expect(preloaded!.activeId, 'brand');
    expect(
      _backgroundBox(StratumApplication.noSplashLightBackground),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
    expect(() => preloaded!.addListener(() {}), throwsFlutterError);
  });

  testWidgets('with no error frame, a start theme that fails '
      'keeps the background and is reported once', (tester) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(_failingStart());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isA<StratumThemeFormatException>());
    expect(
      _backgroundBox(StratumApplication.noSplashLightBackground),
      findsOneWidget,
    );
    expect(find.text('home'), findsNothing);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(
      _backgroundBox(StratumApplication.noSplashDarkBackground),
      findsOneWidget,
    );
  });

  testWidgets('with an error frame, a start theme that fails '
      'shows that frame, unreported', (tester) async {
    await tester.pumpWidget(
      _failingStart(
        error: (context, error) => Text(
          'failed ${error.runtimeType}',
          textDirection: TextDirection.ltr,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('failed StratumThemeFormatException'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(
      _backgroundBox(StratumApplication.noSplashLightBackground),
      findsNothing,
    );
  });

  testWidgets('inner layers in order: theme application, '
      'toast host, web zoom, child', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        webZoom: (child) => StratumWebZoom(child: child),
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    final app = find.byType(StratumThemeApplication);
    final host = find.descendant(
      of: app,
      matching: find.byType(StratumToastHost),
    );
    final zoom = find.descendant(
      of: host,
      matching: find.byType(StratumWebZoom),
    );
    expect(
      find.descendant(of: zoom, matching: find.text('home')),
      findsOneWidget,
    );
    expect(
      find.ancestor(of: app, matching: find.byType(MaterialApp)),
      findsOneWidget,
    );
  });

  testWidgets('a notice from a screen shows with no host of '
      'the app', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) => MaterialApp(
          builder: s.builder,
          home: Scaffold(
            body: Builder(
              builder: (b) => TextButton(
                onPressed: () => b.showToast(message: 'Hello'),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('a Cupertino app gets the same '
      'layers', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) =>
            CupertinoApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StratumToastHost), findsOneWidget);
    expect(find.byType(StratumThemeApplication), findsOneWidget);
  });

  testWidgets('a plain WidgetsApp gets the same layers', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) => WidgetsApp(
          color: const Color(0xFF000000),
          builder: s.builder,
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, animation, secondaryAnimation) =>
                builder(context),
          ),
          home: const Text('home'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StratumToastHost), findsOneWidget);
    expect(find.byType(StratumThemeApplication), findsOneWidget);
  });

  testWidgets('the app wrapper sits inside the '
      'Stratum layers', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) => MaterialApp(
          builder: (context, child) => s.builder(
            context,
            KeyedSubtree(key: const Key('mine'), child: child!),
          ),
          home: const Text('home'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(StratumToastHost),
        matching: find.byKey(const Key('mine')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the app turns the browser menu off once at start', (
    tester,
  ) async {
    final original = disableBrowserContextMenu;
    addTearDown(() => disableBrowserContextMenu = original);
    var calls = 0;
    disableBrowserContextMenu = () async => calls++;
    final controller = await _controller();
    Widget app(String home) => StratumApplication(
      controller: controller,
      appBuilder: (c, s) => MaterialApp(builder: s.builder, home: Text(home)),
    );
    await tester.pumpWidget(app('one'));
    await tester.pumpAndSettle();
    expect(calls, 1);

    // A rebuild does not call it again.
    await tester.pumpWidget(app('two'));
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('an unchanged builder puts the layers '
      'directly around the navigator', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        webZoom: (child) => StratumWebZoom(child: child),
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(StratumWebZoom),
        matching: find.byType(Navigator),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an app builder that skips the config '
      'builder drops the inner layers', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) => MaterialApp(
          builder: (context, child) => child!,
          home: const Text('home'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StratumToastHost), findsNothing);
  });

  testWidgets('no webZoom leaves the layer '
      'out, others keep order', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StratumWebZoom), findsNothing);
    expect(
      find.descendant(
        of: find.byType(StratumToastHost),
        matching: find.text('home'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a component reads the live corner radius, '
      'unaffected by the wrapper', (tester) async {
    const radius = BorderRadius.all(Radius.circular(24));
    BorderRadius? seen;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(displayCornerRadii: radius),
        child: StratumApplication(
          controller: await _controller(),
          appBuilder: (c, s) => MaterialApp(
            builder: s.builder,
            home: Builder(
              builder: (context) {
                seen = context.deviceWindow.radius;
                return const Text('home');
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(seen, radius);
  });

  testWidgets('a StratumApplication screen reads the '
      'keyboard flag with no setup', (tester) async {
    addTearDown(() => KeyboardVisibilityScope.setVisibleForTesting(false));
    bool? seen;
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) => MaterialApp(
          builder: s.builder,
          home: Builder(
            builder: (context) {
              seen = context.deviceWindow.isKeyboardVisible;
              return const Text('home');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    KeyboardVisibilityScope.setVisibleForTesting(true);
    await tester.pump();

    expect(seen, isTrue);
  });

  testWidgets('notices false leaves the host out and '
      'showToast throws', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        notices: false,
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StratumToastHost), findsNothing);
    expect(
      () => tester.element(find.text('home')).showToast(message: 'x'),
      throwsA(isA<FlutterError>()),
    );
  });

  testWidgets('noticeHost replaces the plain notice '
      'host', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        noticeHost: (child) =>
            StratumToastHost(key: const Key('mine'), child: child),
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mine')), findsOneWidget);
  });

  testWidgets('notices false drops the layer whatever '
      'noticeHost holds', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        notices: false,
        noticeHost: (child) => StratumToastHost(child: child),
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StratumToastHost), findsNothing);
  });

  testWidgets('a rebuild with a new noticeHost takes '
      'effect', (tester) async {
    final controller = await _controller();
    Widget app(Key key) => StratumApplication(
      controller: controller,
      noticeHost: (child) => StratumToastHost(key: key, child: child),
      appBuilder: (c, s) =>
          MaterialApp(builder: s.builder, home: const Text('home')),
    );
    await tester.pumpWidget(app(const Key('first')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('first')), findsOneWidget);
    await tester.pumpWidget(app(const Key('second')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('first')), findsNothing);
    expect(find.byKey(const Key('second')), findsOneWidget);
  });

  testWidgets('a mode change runs the app builder '
      'again', (tester) async {
    final modes = <ThemeMode>[];
    final controller = await _controller();
    Widget app(ThemeMode mode) => StratumApplication(
      controller: controller,
      themeMode: mode,
      appBuilder: (c, s) {
        modes.add(s.themeMode);
        return MaterialApp(builder: s.builder, home: const Text('home'));
      },
    );
    await tester.pumpWidget(app(ThemeMode.light));
    await tester.pumpWidget(app(ThemeMode.dark));
    await tester.pumpAndSettle();
    expect(modes.last, ThemeMode.dark);
  });

  testWidgets('an active-theme switch runs the app '
      'builder again with the new theme', (tester) async {
    final controller = await StratumThemeController.preload(
      bundle: FakeThemeBundle(themes: {'brand': _brandTheme}),
    );
    StratumAppConfig? seen;
    await tester.pumpWidget(
      StratumApplication(
        controller: controller,
        appBuilder: (c, s) {
          seen = s;
          return MaterialApp(builder: s.builder, home: const Text('home'));
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(seen!.theme.colorScheme.primary, isNot(_brandRed));
    await controller.switchTo('brand');
    await tester.pump();
    expect(seen!.theme.colorScheme.primary, _brandRed);
  });

  testWidgets('the config theme names the plain face once a Google face '
      'registers', (tester) async {
    fakeGoogleFaces();
    // A phone adds no window scale, so a 14 px text keeps its 14 px.
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = await _controller();
    StratumAppConfig? seen;
    await tester.pumpWidget(
      StratumApplication(
        controller: controller,
        appBuilder: (context, config) {
          seen = config;
          return MaterialApp(builder: config.builder, home: const Text('home'));
        },
      ),
    );
    await tester.pumpAndSettle();
    final before = seen!.theme.textTheme.bodyMedium!.fontFamily;

    registerBothFaces('Inter');
    await tester.pump();

    expect(before, 'Inter patched');
    expect(seen!.theme.textTheme.bodyMedium!.fontFamily, 'Inter plain');
  });

  testWidgets('a resize inside one window size class runs '
      'the app builder no extra time', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1250, 900);
    addTearDown(tester.view.reset);
    var calls = 0;
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) {
          calls++;
          return MaterialApp(builder: s.builder, home: const Text('home'));
        },
      ),
    );
    await tester.pumpAndSettle();
    final before = calls;
    for (final width in [1300.0, 1400.0, 1500.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pump();
    }
    expect(calls, before);
    tester.view.physicalSize = const Size(1700, 900);
    await tester.pump();
    expect(calls, before + 1);
  });

  testWidgets('a platform locale change runs the app '
      'builder again', (tester) async {
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    final controller = await _controller();
    var calls = 0;
    StratumAppConfig? seen;
    await tester.pumpWidget(
      StratumApplication(
        controller: controller,
        appBuilder: (c, s) {
          calls++;
          seen = s;
          return MaterialApp(builder: s.builder, home: const Text('home'));
        },
      ),
    );
    await tester.pumpAndSettle();
    final before = calls;
    tester.platformDispatcher.localeTestValue = const Locale('th');
    await tester.pump();
    expect(calls, before + 1);
    expect(
      seen!.theme,
      controller.themes.light.toThemeData(
        locale: const Locale('th'),
        windowSize: WindowSize.fromSize(
          tester.view.physicalSize / tester.view.devicePixelRatio,
        ),
        textScaler: MediaQuery.textScalerOf(
          tester.element(find.byType(StratumApplication)),
        ),
      ),
    );
  });

  testWidgets('an app-held controller stays usable after the '
      'wrapper unmounts', (tester) async {
    final controller = await _controller();
    await tester.pumpWidget(
      StratumApplication(
        controller: controller,
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    expect(() => controller.addListener(() {}), returnsNormally);
  });

  testWidgets('the app keeps its own locale; the theme '
      'application reads it', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) => MaterialApp(
          locale: const Locale('th'),
          supportedLocales: const [Locale('th')],
          localizationsDelegates: const [
            StratumLabels.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          builder: s.builder,
          home: const Text('home'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      Localizations.localeOf(tester.element(find.text('home'))),
      const Locale('th'),
    );
  });

  testWidgets('systemStyle reaches StratumThemeApplication', (tester) async {
    const style = SystemStyle(barMode: SystemBarMode.topOnly);
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        systemStyle: style,
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    final app = tester.widget<StratumThemeApplication>(
      find.byType(StratumThemeApplication),
    );
    expect(app.systemStyle, style);
  });

  testWidgets('componentPartDefaults reaches '
      'StratumThemeApplication', (tester) async {
    Map<Type, Object> parts(StratumTheme theme) => const {};
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        componentPartDefaults: parts,
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    final app = tester.widget<StratumThemeApplication>(
      find.byType(StratumThemeApplication),
    );
    expect(app.componentPartDefaults, same(parts));
  });

  testWidgets('componentDefaults and highContrast reach '
      'StratumThemeApplication', (tester) async {
    Map<Type, WidgetStyle> defaults(StratumTheme theme) => const {};
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        componentDefaults: defaults,
        highContrast: StratumHighContrastMode.on,
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();
    final app = tester.widget<StratumThemeApplication>(
      find.byType(StratumThemeApplication),
    );
    expect(app.componentDefaults, same(defaults));
    expect(app.highContrast, StratumHighContrastMode.on);
  });

  testWidgets('the preload inputs reach StratumThemePreloader', (tester) async {
    void onThemeChanged(String id) {}
    void onRemoteThemeError(String id, StratumRemoteThemeException error) {}
    Widget errorBuilder(BuildContext context, Object error) =>
        const SizedBox.shrink();
    final remoteThemes = <StratumRemoteTheme>[];
    await tester.pumpWidget(
      StratumApplication(
        initialThemeId: 'brand',
        onThemeChanged: onThemeChanged,
        googleFontsTimeout: const Duration(seconds: 7),
        remoteThemes: remoteThemes,
        onRemoteThemeError: onRemoteThemeError,
        error: errorBuilder,
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    final preloader = tester.widget<StratumThemePreloader>(
      find.byType(StratumThemePreloader),
    );
    expect(preloader.initialThemeId, 'brand');
    expect(preloader.onThemeChanged, same(onThemeChanged));
    expect(preloader.googleFontsTimeout, const Duration(seconds: 7));
    expect(preloader.remoteThemes, same(remoteThemes));
    expect(preloader.onRemoteThemeError, same(onRemoteThemeError));
    expect(preloader.error, same(errorBuilder));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the gate sits first inside '
      'stratum.builder, around the navigator', (tester) async {
    final answer = Completer<UpdateStatus>();
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        updateGate: (child) => StratumUpdateGate(
          checker: _OneAnswer(answer.future),
          builder: (context, gate) => const Text('Required'),
          child: child,
        ),
        appBuilder: (context, stratum) =>
            MaterialApp(builder: stratum.builder, home: const Text('Home')),
      ),
    );
    await tester.pumpAndSettle();
    final app = find.byType(StratumThemeApplication);
    final gate = find.descendant(
      of: app,
      matching: find.byType(StratumUpdateGate),
    );
    expect(gate, findsOneWidget);
    expect(
      find.descendant(of: gate, matching: find.byType(StratumToastHost)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: gate, matching: find.byType(Navigator)),
      findsOneWidget,
    );
    answer.complete(UpdateStatus.required);
    await tester.pump(Duration.zero);
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('a required answer hides a shown notice and '
      'an open dialog', (tester) async {
    final answer = Completer<UpdateStatus>();
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        updateGate: (child) => StratumUpdateGate(
          checker: _OneAnswer(answer.future),
          builder: (context, gate) => const Text('Required'),
          child: child,
        ),
        appBuilder: (context, stratum) => MaterialApp(
          builder: stratum.builder,
          home: Scaffold(
            body: Builder(
              builder: (b) => TextButton(
                onPressed: () {
                  b.showToast(message: 'Notice');
                  showDialog<void>(
                    context: b,
                    builder: (_) => const Text('Dialog'),
                  );
                },
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Notice'), findsOneWidget);
    expect(find.text('Dialog'), findsOneWidget);
    answer.complete(UpdateStatus.required);
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Notice'), findsNothing);
    expect(find.text('Dialog'), findsNothing);
  });

  testWidgets('all four inner layers keep their order, and '
      'notices false keeps the gate over web zoom', (tester) async {
    final controller = await _controller();
    final answer = Completer<UpdateStatus>();
    Widget app({required bool notices}) => StratumApplication(
      controller: controller,
      notices: notices,
      webZoom: (child) => StratumWebZoom(child: child),
      updateGate: (child) => StratumUpdateGate(
        checker: _OneAnswer(answer.future),
        builder: (context, gate) => const Text('Required'),
        child: child,
      ),
      appBuilder: (c, s) =>
          MaterialApp(builder: s.builder, home: const Text('home')),
    );
    Finder under(Finder of, Type type) =>
        find.descendant(of: of, matching: find.byType(type));
    final gate = under(find.byType(StratumThemeApplication), StratumUpdateGate);

    await tester.pumpWidget(app(notices: true));
    await tester.pumpAndSettle();
    final hosted = under(under(gate, StratumToastHost), StratumWebZoom);
    expect(under(hosted, Navigator), findsOneWidget);

    await tester.pumpWidget(app(notices: false));
    await tester.pumpAndSettle();
    expect(find.byType(StratumToastHost), findsNothing);
    expect(under(under(gate, StratumWebZoom), Navigator), findsOneWidget);
  });

  testWidgets('with no splash the default background '
      'shows until the theme is active', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is ColoredBox &&
            w.color == StratumApplication.noSplashLightBackground,
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a dark themeMode with no splash shows '
      'the dark background', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        themeMode: ThemeMode.dark,
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is ColoredBox &&
            w.color == StratumApplication.noSplashDarkBackground,
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a light themeMode with no splash shows '
      'the light background', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        themeMode: ThemeMode.light,
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is ColoredBox &&
            w.color == StratumApplication.noSplashLightBackground,
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('themeMode system with platform brightness '
      'dark shows the dark background', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(platformBrightness: Brightness.dark),
        child: StratumApplication(
          themeMode: ThemeMode.system,
          appBuilder: (c, s) =>
              MaterialApp(builder: s.builder, home: const Text('home')),
        ),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is ColoredBox &&
            w.color == StratumApplication.noSplashDarkBackground,
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('themeMode system with platform brightness '
      'light shows the light background', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(platformBrightness: Brightness.light),
        child: StratumApplication(
          themeMode: ThemeMode.system,
          appBuilder: (c, s) =>
              MaterialApp(builder: s.builder, home: const Text('home')),
        ),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is ColoredBox &&
            w.color == StratumApplication.noSplashLightBackground,
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('loadingBuilder replaces the default '
      'background', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        loadingBuilder: (context) =>
            const Text('loading-mine', textDirection: TextDirection.ltr),
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    expect(find.text('loading-mine'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is ColoredBox), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('the no-splash colors equal the default theme '
      'background', () {
    expect(
      StratumApplication.noSplashLightBackground,
      defaultThemeSet.light.color.background.defaults.normal,
    );
    expect(
      StratumApplication.noSplashDarkBackground,
      defaultThemeSet.dark!.color.background.defaults.normal,
    );
  });

  group('the default glyph look', () {
    Future<void> pumpGlyph(
      WidgetTester tester,
      Widget glyph, {
      TextScaler textScaler = TextScaler.noScaling,
    }) async {
      await tester.pumpWidget(
        StratumApplication(
          controller: await _controller(),
          appBuilder: (c, s) => MaterialApp(
            builder: s.builder,
            home: MediaQuery(
              data: MediaQueryData(textScaler: textScaler),
              child: Center(child: glyph),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    IconThemeData iconTheme(WidgetTester tester) =>
        IconTheme.of(tester.element(find.byType(Icon)));

    Color? paintedColor(WidgetTester tester) => tester
        .widget<RichText>(
          find.descendant(
            of: find.byType(Icon),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style
        ?.color;

    testWidgets('a glyph with no color or size draws at 24 px in '
        'icon.default.primary', (tester) async {
      await pumpGlyph(tester, const Icon(PhosphorIconsRegular.bell));

      expect(tester.getSize(find.byType(Icon)), const Size.square(24));
      expect(
        paintedColor(tester),
        defaultThemeSet.light.color.icon.defaults.primary,
      );
    });

    testWidgets('StratumThemeApplication draws the same default look', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: StratumThemeApplication(
            themes: StratumThemeSet(light: defaultThemeSet.light),
            themeMode: ThemeMode.light,
            child: const Center(child: Icon(PhosphorIconsRegular.bell)),
          ),
        ),
      );

      expect(tester.getSize(find.byType(Icon)), const Size.square(24));
      expect(
        paintedColor(tester),
        defaultThemeSet.light.color.icon.defaults.primary,
      );
    });

    testWidgets('the glyph own color and size win', (tester) async {
      await pumpGlyph(
        tester,
        const Icon(
          PhosphorIconsRegular.bell,
          color: Color(0xFF123456),
          size: 40,
        ),
      );

      expect(tester.getSize(find.byType(Icon)), const Size.square(40));
      final text = tester.widget<RichText>(
        find.descendant(of: find.byType(Icon), matching: find.byType(RichText)),
      );
      expect(text.text.style?.color, const Color(0xFF123456));
    });

    testWidgets('a nearer IconTheme wins', (tester) async {
      await pumpGlyph(
        tester,
        const IconTheme(
          data: IconThemeData(color: Color(0xFF654321), size: 32),
          child: Icon(PhosphorIconsRegular.bell),
        ),
      );

      expect(tester.getSize(find.byType(Icon)), const Size.square(32));
      expect(iconTheme(tester).color, const Color(0xFF654321));
    });

    testWidgets('text scale: the glyph stays 24 px at twice the text scale', (
      tester,
    ) async {
      await pumpGlyph(
        tester,
        const Icon(PhosphorIconsRegular.bell),
        textScaler: const TextScaler.linear(2),
      );

      expect(tester.getSize(find.byType(Icon)), const Size.square(24));
    });
  });

  testWidgets('screen reader: the wrapper adds no node: a child reads '
      'unchanged', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) => MaterialApp(
          builder: s.builder,
          home: TextButton(onPressed: () {}, child: const Text('Act')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Act')),
      matchesSemantics(
        label: 'Act',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a mouse press before the first focus ring mounts hides '
      'the ring', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) =>
            MaterialApp(builder: s.builder, home: const Text('home')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tapAt(Offset.zero, kind: PointerDeviceKind.mouse);

    expect(FocusVisibility.instance.value, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('adding updateGate on a rebuild keeps the '
      'pushed route', (tester) async {
    final controller = await _controller();
    Widget app({required bool gate}) => StratumApplication(
      controller: controller,
      updateGate: gate
          ? (child) => StratumUpdateGate(
              checker: _OneAnswer(Future.syncValue(UpdateStatus.upToDate)),
              builder: (context, g) => const Text('Required'),
              child: child,
            )
          : null,
      appBuilder: (c, s) => MaterialApp(
        builder: s.builder,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const Text('pushed')),
            ),
            child: const Text('home'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(gate: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);
    await tester.pumpWidget(app(gate: true));
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);
  });

  testWidgets('removing webZoom on a rebuild keeps the '
      'pushed route', (tester) async {
    final controller = await _controller();
    Widget app({required bool zoom}) => StratumApplication(
      controller: controller,
      webZoom: zoom ? (child) => StratumWebZoom(child: child) : null,
      appBuilder: (c, s) => MaterialApp(
        builder: s.builder,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const Text('pushed')),
            ),
            child: const Text('home'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(zoom: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);
    await tester.pumpWidget(app(zoom: false));
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);
  });

  testWidgets('controller moving from null to non-null keeps '
      'the app widget mounted', (tester) async {
    final controller = await _controller();
    Widget app(StratumThemeController? c) => DefaultAssetBundle(
      bundle: FakeThemeBundle(),
      child: StratumApplication(
        controller: c,
        appBuilder: (context, s) =>
            MaterialApp(builder: s.builder, home: const _Counter()),
      ),
    );
    await tester.pumpWidget(app(null));
    await tester.pumpAndSettle();
    await tester.tap(find.text('0'));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    await tester.pumpWidget(app(controller));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('a nested wrapper sharing the outer '
      'controller works, with notices false', (tester) async {
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) => MaterialApp(
          builder: s.builder,
          home: Builder(
            builder: (outer) => StratumApplication(
              controller: StratumThemeController.of(outer),
              notices: false,
              appBuilder: (c2, s2) => MaterialApp(
                builder: s2.builder,
                home: Builder(
                  builder: (inner) => TextButton(
                    onPressed: () => inner.showToast(message: 'Hello'),
                    child: const Text('go'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('MaterialApp.router renders a pushed page under '
      "the toast host, with no route of the wrapper's own", (tester) async {
    final provider = PlatformRouteInformationProvider(
      initialRouteInformation: RouteInformation(uri: Uri.parse('/')),
    );
    final delegate = _StackRouterDelegate();
    addTearDown(provider.dispose);
    addTearDown(delegate.dispose);
    await tester.pumpWidget(
      StratumApplication(
        controller: await _controller(),
        appBuilder: (c, s) => MaterialApp.router(
          routerConfig: RouterConfig<Object>(
            routeInformationProvider: provider,
            routeInformationParser: _NoOpRouteInformationParser(),
            routerDelegate: delegate,
          ),
          builder: s.builder,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(Navigator), findsOneWidget);
    delegate.push(
      const MaterialPage<void>(key: ValueKey('pushed'), child: Text('pushed')),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(StratumToastHost),
        matching: find.text('pushed'),
      ),
      findsOneWidget,
    );
    expect(find.text('home'), findsNothing);
    expect(find.byType(Navigator), findsOneWidget);
  });

  testWidgets('adding updateGate on a rebuild keeps the '
      'Router State identity and the pushed page, with MaterialApp.router', (
    tester,
  ) async {
    final controller = await _controller();
    final provider = PlatformRouteInformationProvider(
      initialRouteInformation: RouteInformation(uri: Uri.parse('/')),
    );
    final delegate = _StackRouterDelegate();
    addTearDown(provider.dispose);
    addTearDown(delegate.dispose);
    Widget app({required bool gate}) => StratumApplication(
      controller: controller,
      updateGate: gate
          ? (child) => StratumUpdateGate(
              checker: _OneAnswer(Future.syncValue(UpdateStatus.upToDate)),
              builder: (context, g) => const Text('Required'),
              child: child,
            )
          : null,
      appBuilder: (c, s) => MaterialApp.router(
        routerConfig: RouterConfig<Object>(
          routeInformationProvider: provider,
          routeInformationParser: _NoOpRouteInformationParser(),
          routerDelegate: delegate,
        ),
        builder: s.builder,
      ),
    );
    await tester.pumpWidget(app(gate: false));
    await tester.pumpAndSettle();
    delegate.push(
      const MaterialPage<void>(key: ValueKey('pushed'), child: Text('pushed')),
    );
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);
    final before = tester.state(find.byType(Router<Object>));
    await tester.pumpWidget(app(gate: true));
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(Router<Object>)), same(before));
    expect(find.text('pushed'), findsOneWidget);
  });

  testWidgets('removing webZoom, the notices, then updateGate on a rebuild '
      'keeps the Router State identity, with MaterialApp.router', (
    tester,
  ) async {
    final controller = await _controller();
    final provider = PlatformRouteInformationProvider(
      initialRouteInformation: RouteInformation(uri: Uri.parse('/')),
    );
    final delegate = _StackRouterDelegate();
    addTearDown(provider.dispose);
    addTearDown(delegate.dispose);
    Widget app({
      required bool zoom,
      required bool notices,
      required bool gate,
    }) => StratumApplication(
      controller: controller,
      webZoom: zoom ? (child) => StratumWebZoom(child: child) : null,
      notices: notices,
      updateGate: gate
          ? (child) => StratumUpdateGate(
              checker: _OneAnswer(Future.syncValue(UpdateStatus.upToDate)),
              builder: (context, g) => const Text('Required'),
              child: child,
            )
          : null,
      appBuilder: (c, s) => MaterialApp.router(
        routerConfig: RouterConfig<Object>(
          routeInformationProvider: provider,
          routeInformationParser: _NoOpRouteInformationParser(),
          routerDelegate: delegate,
        ),
        builder: s.builder,
      ),
    );
    await tester.pumpWidget(app(zoom: true, notices: true, gate: true));
    await tester.pumpAndSettle();
    final before = tester.state(find.byType(Router<Object>));

    await tester.pumpWidget(app(zoom: false, notices: true, gate: true));
    await tester.pumpAndSettle();
    expect(
      tester.state(find.byType(Router<Object>)),
      same(before),
      reason: 'webZoom removed',
    );

    await tester.pumpWidget(app(zoom: false, notices: false, gate: true));
    await tester.pumpAndSettle();
    expect(
      tester.state(find.byType(Router<Object>)),
      same(before),
      reason: 'notices removed',
    );

    await tester.pumpWidget(app(zoom: false, notices: false, gate: false));
    await tester.pumpAndSettle();
    expect(
      tester.state(find.byType(Router<Object>)),
      same(before),
      reason: 'updateGate removed',
    );
  });

  group('StratumApplication keeps a pushed route link', () {
    Widget app(
      GoRouter router,
      FakeThemeBundle bundle, {
      StratumThemeController? controller,
    }) => DefaultAssetBundle(
      bundle: bundle,
      child: StratumApplication(
        controller: controller,
        appBuilder: (context, config) =>
            MaterialApp.router(routerConfig: router, builder: config.builder),
      ),
    );

    testWidgets('a link pushed while the wrapper preloads stays off the '
        'routes', (tester) async {
      final router = linkRouter();
      addTearDown(router.dispose);
      final bundle = FakeThemeBundle();
      bundle.hold[packageDefaultKey] = Completer<void>();
      await tester.pumpWidget(app(router, bundle));
      await tester.pump();

      final handled = await pushLink(tester, '/item/7');

      expect(handled, isTrue);
      expect(RouteLinkKeeper.instance.kept?.uri.toString(), '/item/7');
    });

    testWidgets('the wrapper hands a kept link to the routes once the start '
        'theme is active', (tester) async {
      final router = linkRouter();
      addTearDown(router.dispose);
      final bundle = FakeThemeBundle();
      final preload = bundle.hold[packageDefaultKey] = Completer<void>();
      await tester.pumpWidget(app(router, bundle));
      await tester.pump();
      await pushLink(tester, '/item/7');

      preload.complete();
      await tester.pumpAndSettle();
      await settleHandover(tester);

      expect(find.text('item 7'), findsOneWidget);
    });

    testWidgets('a link pushed while the wrapper shows its error frame stays '
        'off the routes', (tester) async {
      final router = linkRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: FakeThemeBundle(themes: {'x': brokenTheme()}),
          child: StratumApplication(
            initialThemeId: 'x',
            error: (context, error) => const SizedBox.shrink(),
            appBuilder: (context, config) => MaterialApp.router(
              routerConfig: router,
              builder: config.builder,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final handled = await pushLink(tester, '/item/7');
      await tester.pumpAndSettle();

      expect(handled, isTrue);
      expect(find.text('item 7'), findsNothing);
    });

    testWidgets('a link pushed while the wrapper preloads again after its '
        'controller is dropped stays off the routes', (tester) async {
      final router = linkRouter();
      addTearDown(router.dispose);
      final bundle = FakeThemeBundle();
      final controller = await _controller();
      await tester.pumpWidget(app(router, bundle, controller: controller));
      await tester.pumpAndSettle();
      bundle.hold[packageDefaultKey] = Completer<void>();
      await tester.pumpWidget(app(router, bundle));
      await tester.pump();

      final handled = await pushLink(tester, '/item/7');

      expect(handled, isTrue);
      expect(RouteLinkKeeper.instance.kept?.uri.toString(), '/item/7');
    });

    testWidgets('the wrapper hands a kept link to the remounted app after its '
        'controller is dropped', (tester) async {
      final router = linkRouter();
      addTearDown(router.dispose);
      final bundle = FakeThemeBundle();
      final controller = await _controller();
      await tester.pumpWidget(app(router, bundle, controller: controller));
      await tester.pumpAndSettle();
      final preload = bundle.hold[packageDefaultKey] = Completer<void>();
      await tester.pumpWidget(app(router, bundle));
      await tester.pump();
      await pushLink(tester, '/item/7');

      preload.complete();
      await tester.pumpAndSettle();
      await settleHandover(tester);

      expect(find.text('item 7'), findsOneWidget);
    });

    testWidgets('a wrapper removed while it preloads drops the kept link', (
      tester,
    ) async {
      final router = linkRouter();
      addTearDown(router.dispose);
      final bundle = FakeThemeBundle();
      bundle.hold[packageDefaultKey] = Completer<void>();
      await tester.pumpWidget(app(router, bundle));
      await tester.pump();
      await pushLink(tester, '/item/7');

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      await settleHandover(tester);

      expect(find.text('home'), findsOneWidget);
      expect(RouteLinkKeeper.instance.kept, isNull);
    });
  });

  group('StratumApplication widget settings', () {
    testWidgets('the app shows its loading frame until the '
        'settings load', (tester) async {
      final store = CountingSettingStore({'stratum/d/acme.probe/g/w': 400.0});
      final hold = store.holdNextRead();
      final settings = StratumWidgetSettingsController(store: store);
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: FakeThemeBundle(),
          child: StratumApplication(
            widgetSettings: settings,
            appBuilder: (c, s) => MaterialApp(
              builder: s.builder,
              home: Builder(
                builder: (context) {
                  final box = StratumWidgetSettings.of(
                    context,
                    namespace: 'acme.probe',
                  );
                  return Text(
                    '${box.global.getDouble('w')}',
                    textDirection: TextDirection.ltr,
                  );
                },
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        _backgroundBox(StratumApplication.noSplashLightBackground),
        findsOneWidget,
      );
      expect(find.text('400.0'), findsNothing);

      hold.complete();
      await tester.pumpAndSettle();

      expect(find.text('400.0'), findsOneWidget);
    });

    testWidgets('with no theme controller and no settings the app '
        'loads its own', (tester) async {
      StratumWidgetSettingsController? found;
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: FakeThemeBundle(),
          child: StratumApplication(
            appBuilder: (c, s) => MaterialApp(
              builder: s.builder,
              home: Builder(
                builder: (context) {
                  found = StratumWidgetSettings.maybeControllerOf(context);
                  return const Text('home', textDirection: TextDirection.ltr);
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
      expect(found, isNotNull);
    });

    testWidgets('with an app-held theme controller the app uses the '
        'scope above and loads nothing', (tester) async {
      final above = StratumWidgetSettingsController();
      addTearDown(above.dispose);
      await above.load();
      StratumWidgetSettingsController? found;
      await tester.pumpWidget(
        StratumWidgetSettings(
          controller: above,
          child: StratumApplication(
            controller: await _controller(),
            appBuilder: (c, s) => MaterialApp(
              builder: s.builder,
              home: Builder(
                builder: (context) {
                  found = StratumWidgetSettings.maybeControllerOf(context);
                  return const Text('home', textDirection: TextDirection.ltr);
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(identical(found, above), isTrue);
    });

    testWidgets('an unloaded controller beside an app-held theme '
        'controller fails an assert', (tester) async {
      final settings = StratumWidgetSettingsController();
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        StratumApplication(
          controller: await _controller(),
          widgetSettings: settings,
          appBuilder: (c, s) =>
              MaterialApp(builder: s.builder, home: const Text('home')),
        ),
      );

      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => '${error.message}',
          'message',
          contains('preload'),
        ),
      );
    });

    testWidgets('an app-held theme controller with no settings '
        'controller in use places no scope and asserts nothing', (
      tester,
    ) async {
      await tester.pumpWidget(
        StratumApplication(
          controller: await _controller(),
          appBuilder: (c, s) => MaterialApp(
            builder: s.builder,
            home: const Text('home', textDirection: TextDirection.ltr),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('home'), findsOneWidget);
      expect(find.byType(StratumWidgetSettings), findsNothing);
    });

    testWidgets('a controller flip from null to non-null mid-load '
        'keeps the loading frame, with no unloaded settings read', (
      tester,
    ) async {
      final store = CountingSettingStore();
      final hold = store.holdNextRead();
      final settings = StratumWidgetSettingsController(store: store);
      addTearDown(settings.dispose);
      final themeController = await _controller();
      Widget app(StratumThemeController? c) => DefaultAssetBundle(
        bundle: FakeThemeBundle(),
        child: StratumApplication(
          controller: c,
          widgetSettings: settings,
          appBuilder: (ctx, s) => MaterialApp(
            builder: s.builder,
            home: const Text('home', textDirection: TextDirection.ltr),
          ),
        ),
      );
      await tester.pumpWidget(app(null));
      await tester.pump();
      expect(find.text('home'), findsNothing);

      await tester.pumpWidget(app(themeController));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('home'), findsNothing);
      expect(
        _backgroundBox(StratumApplication.noSplashLightBackground),
        findsOneWidget,
      );

      hold.complete();
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a controller flip from non-null to null still '
        'shows the app once the fresh theme preload ends', (tester) async {
      final controller = await _controller();
      Widget app(StratumThemeController? c) => DefaultAssetBundle(
        bundle: FakeThemeBundle(),
        child: StratumApplication(
          controller: c,
          appBuilder: (ctx, s) => MaterialApp(
            builder: s.builder,
            home: const Text('home', textDirection: TextDirection.ltr),
          ),
        ),
      );
      await tester.pumpWidget(app(controller));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);

      await tester.pumpWidget(app(null));
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
    });
  });

  testWidgets(
    'the default notice shortcut '
    'reaches a notice through StratumApplication and types nothing into a '
    'focused text field',
    (tester) async {
      final controller = await _controller();
      addTearDown(controller.dispose);
      final field = FocusNode(debugLabel: 'field');
      addTearDown(field.dispose);
      final fieldText = TextEditingController();
      addTearDown(fieldText.dispose);
      await tester.pumpWidget(
        StratumApplication(
          controller: controller,
          themeMode: ThemeMode.light,
          appBuilder: (context, config) => MaterialApp(
            builder: config.builder,
            theme: config.theme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ColumnLayout(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(focusNode: field, controller: fieldText),
                    ContainerLayout(
                      interaction: Interaction(
                        onTap: () =>
                            context.showToast(message: 'From the real app'),
                      ),
                      semantics: const SemanticsProperties(label: 'Notify'),
                      child: const Text('Notify'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Notify'));
      await tester.pumpAndSettle();
      expect(find.text('From the real app'), findsOneWidget);
      field.requestFocus();
      await tester.pump();
      fieldText.text = 'hi';
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, field);

      final appleShortcut =
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS;
      final bool handled;
      if (appleShortcut) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        // Option+T types a dagger on a Mac; the character lets a layer that
        // lets the key through change the field.
        handled = await tester.sendKeyEvent(
          LogicalKeyboardKey.keyT,
          character: '\u2020',
        );
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      } else {
        handled = await tester.sendKeyEvent(LogicalKeyboardKey.f8);
      }
      await tester.pumpAndSettle();

      expect(handled, isTrue, reason: 'the default shortcut claims the key');
      expect(
        fieldText.text,
        'hi',
        reason:
            'the shortcut moves focus to the notice, never a keystroke '
            'into the field it left',
      );
      expect(FocusManager.instance.primaryFocus, isNot(field));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('StratumApplication over a go_router config starts '
      'in its theme, shows a notice from a routed page, and keeps navigation '
      'working', (tester) async {
    final controller = await StratumThemeController.preload(
      bundle: FakeThemeBundle(themes: {'brand': _brandTheme}),
    );
    await controller.switchTo('brand');
    addTearDown(controller.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: ContainerLayout(
              interaction: Interaction(onTap: () => context.go('/second')),
              semantics: const SemanticsProperties(label: 'Go'),
              child: const Text('Home'),
            ),
          ),
        ),
        GoRoute(
          path: '/second',
          builder: (context, state) => Scaffold(
            body: ContainerLayout(
              interaction: Interaction(
                onTap: () => context.showToast(message: 'From the second page'),
              ),
              semantics: const SemanticsProperties(label: 'Notify'),
              child: const Text('Second'),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    StratumAppConfig? handed;
    await tester.pumpWidget(
      StratumApplication(
        controller: controller,
        themeMode: ThemeMode.light,
        appBuilder: (context, config) {
          handed = config;
          return MaterialApp.router(
            routerConfig: router,
            builder: config.builder,
            theme: config.theme,
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(
      handed!.theme.colorScheme.primary,
      _brandRed,
      reason: 'the application hands the app its active theme',
    );
    expect(
      Theme.of(tester.element(find.text('Home'))).colorScheme.primary,
      _brandRed,
      reason: 'the app starts already in the active theme',
    );

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);

    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(find.text('From the second page'), findsOneWidget);
  });
}
