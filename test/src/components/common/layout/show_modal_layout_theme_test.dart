import 'package:flutter/services.dart' show SystemChrome;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../themes/system/system_style_fakes.dart';
import '../fakes/fake_stratum_theme.dart';

/// A page whose theme application sits below the navigator the route lands
/// on, as in an app that places the application inside its home page.
Widget _themeBelowNavigator(
  StratumThemeData theme,
  Widget page, {
  SystemStyle? systemStyle,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: StratumThemeSet(light: theme),
    themeMode: ThemeMode.light,
    systemStyle: systemStyle,
    child: Directionality(textDirection: TextDirection.ltr, child: page),
  ),
);

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  for (final type in [ModalLayoutType.modal, ModalLayoutType.bottomSheet]) {
    testWidgets('a $type opens and builds under the theme of a caller whose '
        'application sits below the root navigator', (tester) async {
      _phone(tester);
      final theme = fakeStratumTheme(hover: const Color(0x33123456));
      StratumThemeData? seen;
      await tester.pumpWidget(
        _themeBelowNavigator(
          theme,
          Builder(
            builder: (context) => StratumInkWell(
              onTap: () => showModalLayout<void>(
                context,
                type: type,
                builder: (context) {
                  seen = StratumThemeApplication.of(context);
                  return const ModalLayout(body: Text('Sheet body'));
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Sheet body'), findsOneWidget);
      expect(seen, same(theme));
    });
  }

  testWidgets('a list sheet opens its rows for a menu whose application sits '
      'below the root navigator', (tester) async {
    _phone(tester);
    final controller = StratumOverlayController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _themeBelowNavigator(
        fakeStratumTheme(),
        Align(
          alignment: Alignment.topLeft,
          child: StratumPopupMenu(
            triggerLabel: 'Edit',
            controller: controller,
            items: const [
              StratumMenuItem.action(label: 'Copy'),
              StratumMenuItem.action(label: 'Paste'),
            ],
            child: StratumInkWell(
              key: const Key('trigger'),
              onTap: () {},
              child: const SizedBox.square(dimension: 48),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('trigger')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Paste'), findsOneWidget);
  });

  testWidgets('a caller whose application sits below another one builds its '
      'route under the nearer application', (tester) async {
    _phone(tester);
    final outer = fakeStratumTheme();
    final inner = fakeStratumTheme(hover: const Color(0x33123456));
    StratumThemeData? seen;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: outer),
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: StratumThemeApplication(
          themes: StratumThemeSet(light: inner),
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) => StratumInkWell(
                onTap: () => showModalLayout<void>(
                  context,
                  type: ModalLayoutType.bottomSheet,
                  builder: (context) {
                    seen = StratumThemeApplication.of(context);
                    return const ModalLayout(body: Text('Sheet body'));
                  },
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(seen, same(inner));
  });

  testWidgets('opening a sheet over a page with system bars keeps the applied '
      'bar style and its strips', (tester) async {
    _phone(tester);
    systemBarsView(tester);
    const bar = Color(0xFF0000CC);
    await tester.pumpWidget(
      _themeBelowNavigator(
        fakeStratumTheme(),
        Builder(
          builder: (context) => StratumInkWell(
            onTap: () => showModalLayout<void>(
              context,
              type: ModalLayoutType.bottomSheet,
              builder: (_) => const ModalLayout(body: Text('Sheet body')),
            ),
            child: const Text('Open'),
          ),
        ),
        systemStyle: const SystemStyle(statusBarColor: bar),
      ),
    );
    await tester.pumpAndSettle();
    const strip = Rect.fromLTWH(0, 0, 390, 72);
    final before = SystemChrome.latestStyle;
    expect(before, isNotNull);
    expect(barStrips(tester), paints..rect(rect: strip, color: bar));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Sheet body'), findsOneWidget);
    expect(SystemChrome.latestStyle, before);
    expect(barStrips(tester), paints..rect(rect: strip, color: bar));
  });

  testWidgets('a sheet follows the theme mode its caller application takes '
      'while it is open', (tester) async {
    _phone(tester);
    final light = fakeStratumTheme();
    final dark = fakeStratumTheme(hover: const Color(0x33123456));
    final mode = ValueNotifier(ThemeMode.light);
    addTearDown(mode.dispose);
    StratumThemeData? seen;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: ValueListenableBuilder(
          valueListenable: mode,
          builder: (context, value, _) => StratumThemeApplication(
            themes: StratumThemeSet(light: light, dark: dark),
            themeMode: value,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Builder(
                builder: (context) => StratumInkWell(
                  onTap: () => showModalLayout<void>(
                    context,
                    type: ModalLayoutType.bottomSheet,
                    builder: (context) {
                      seen = StratumThemeApplication.of(context);
                      return const ModalLayout(body: Text('Sheet body'));
                    },
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(seen, same(light));

    mode.value = ThemeMode.dark;
    await tester.pumpAndSettle();

    expect(seen, same(dark));
  });

  testWidgets('an equal application rebuilt while a sheet is open leaves the '
      'sheet copy alone', (tester) async {
    _phone(tester);
    final theme = fakeStratumTheme();
    final themes = StratumThemeSet(light: theme);
    final rebuild = ValueNotifier(0);
    addTearDown(rebuild.dispose);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: ValueListenableBuilder(
          valueListenable: rebuild,
          builder: (context, _, _) => StratumThemeApplication(
            themes: themes,
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Builder(
                builder: (context) => StratumInkWell(
                  onTap: () => showModalLayout<void>(
                    context,
                    type: ModalLayoutType.bottomSheet,
                    builder: (_) => const ModalLayout(body: Text('Sheet body')),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    StratumThemeApplication copy() => tester.widget<StratumThemeApplication>(
      find.ancestor(
        of: find.text('Sheet body'),
        matching: find.byType(StratumThemeApplication),
      ),
    );
    final before = copy();

    for (var i = 1; i <= 3; i++) {
      rebuild.value = i;
      await tester.pump();
      await tester.pump();
    }

    expect(copy(), same(before));
  });

  testWidgets('a sheet follows a component defaults builder its caller '
      'application swaps while it is open', (tester) async {
    _phone(tester);
    final themes = StratumThemeSet(light: fakeStratumTheme());
    Map<Type, WidgetStyle> first(StratumTheme theme) => const {};
    Map<Type, WidgetStyle> second(StratumTheme theme) => const {};
    final builder = ValueNotifier<StratumComponentDefaultsBuilder>(first);
    addTearDown(builder.dispose);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: ValueListenableBuilder(
          valueListenable: builder,
          builder: (context, defaults, _) => StratumThemeApplication(
            themes: themes,
            themeMode: ThemeMode.light,
            componentDefaults: defaults,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Builder(
                builder: (context) => StratumInkWell(
                  onTap: () => showModalLayout<void>(
                    context,
                    type: ModalLayoutType.bottomSheet,
                    builder: (_) => const ModalLayout(body: Text('Sheet body')),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    StratumComponentDefaultsBuilder? inSheet() => tester
        .widget<StratumThemeApplication>(
          find.ancestor(
            of: find.text('Sheet body'),
            matching: find.byType(StratumThemeApplication),
          ),
        )
        .componentDefaults;
    expect(inSheet(), same(first));

    builder.value = second;
    await tester.pumpAndSettle();

    expect(inSheet(), same(second));
  });
}
