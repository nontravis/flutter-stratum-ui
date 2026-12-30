import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';
import '../fakes/scroll_keys.dart';
import 'show_modal_by_type.dart';

const _phone = Size(390, 844);
const _tablet = Size(834, 1112);

Future<void> _pumpApp(
  WidgetTester tester,
  Size size, {
  double? screenRadius,
  Widget home = const SizedBox.expand(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: screenRadius == null
              ? child!
              : MediaQuery(
                  data: MediaQuery.of(context).applyDisplayCornerRadii(
                    BorderRadius.circular(screenRadius),
                  ),
                  child: child!,
                ),
        ),
      ),
      home: home,
    ),
  );
}

Future<T?> _show<T>(WidgetTester tester) => showAutoModal<T>(
  tester.element(find.byType(SizedBox)),
  builder: (_) => const ModalLayout(body: Text('Body')),
);

Widget _body(BuildContext context) => const ModalLayout(body: Text('Body'));

ModalLayoutStyle _shown(WidgetTester tester) =>
    ModalLayoutScope.maybeOf(tester.element(find.text('Body')))!.style;

void main() {
  testWidgets('showAutoModal shows a bottom sheet on a phone window', (
    tester,
  ) async {
    await _pumpApp(tester, _phone);
    unawaited(_show<void>(tester));
    await tester.pumpAndSettle();

    expect(_shown(tester), ModalLayoutStyle.bottomSheet);
  });

  testWidgets('showAutoModal shows a centered modal on a tablet window', (
    tester,
  ) async {
    await _pumpApp(tester, _tablet);
    unawaited(_show<void>(tester));
    await tester.pumpAndSettle();

    expect(_shown(tester), ModalLayoutStyle.modal);
  });

  testWidgets('showAutoModal completes with the value the layout pops with', (
    tester,
  ) async {
    await _pumpApp(tester, _phone);
    final future = _show<String>(tester);
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.text('Body'))).pop('a');
    await tester.pumpAndSettle();

    expect(await future, 'a');
  });

  testWidgets('showAutoModal completes with null on Esc', (tester) async {
    await _pumpApp(tester, _phone);
    final future = _show<String>(tester);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(await future, isNull);
  });

  testWidgets('showSheetModal shows a bottom sheet on a tablet window', (
    tester,
  ) async {
    await _pumpApp(tester, _tablet);
    unawaited(
      showSheetModal<void>(
        tester.element(find.byType(SizedBox)),
        builder: (_) => const ModalLayout(body: Text('Body')),
      ),
    );
    await tester.pumpAndSettle();

    expect(_shown(tester), ModalLayoutStyle.bottomSheet);
  });

  for (final (name, size) in [('phone', _phone), ('tablet', _tablet)]) {
    testWidgets('showFloatModal shows a floating sheet on a $name window', (
      tester,
    ) async {
      await _pumpApp(tester, size);
      unawaited(
        showFloatModal<void>(
          tester.element(find.byType(SizedBox)),
          builder: (_) => const ModalLayout(body: Text('Body')),
        ),
      );
      await tester.pumpAndSettle();

      expect(_shown(tester), ModalLayoutStyle.float);
    });
  }

  testWidgets('showCenterModal shows a centered modal on a phone window', (
    tester,
  ) async {
    await _pumpApp(tester, _phone);
    unawaited(
      showCenterModal<void>(
        tester.element(find.byType(SizedBox)),
        builder: (_) => const ModalLayout(body: Text('Body')),
      ),
    );
    await tester.pumpAndSettle();

    expect(_shown(tester), ModalLayoutStyle.modal);
  });

  final tapOutside = <(String, Size, Future<void> Function(BuildContext))>[
    (
      'showAutoModal',
      _phone,
      (c) => showAutoModal<void>(c, dismissOnTapOutside: false, builder: _body),
    ),
    (
      'showSheetModal',
      _phone,
      (c) =>
          showSheetModal<void>(c, dismissOnTapOutside: false, builder: _body),
    ),
    (
      'showFloatModal',
      _phone,
      (c) =>
          showFloatModal<void>(c, dismissOnTapOutside: false, builder: _body),
    ),
    (
      'showCenterModal',
      _tablet,
      (c) =>
          showCenterModal<void>(c, dismissOnTapOutside: false, builder: _body),
    ),
  ];
  for (final (name, size, show) in tapOutside) {
    testWidgets('$name with dismissOnTapOutside false keeps the layout open '
        'on a tap outside', (tester) async {
      await _pumpApp(tester, size);
      unawaited(show(tester.element(find.byType(SizedBox))));
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsOneWidget);
    });
  }

  final dragDown = <(String, Future<void> Function(BuildContext))>[
    (
      'showAutoModal',
      (c) => showAutoModal<void>(c, dismissOnDrag: false, builder: _body),
    ),
    (
      'showSheetModal',
      (c) => showSheetModal<void>(c, dismissOnDrag: false, builder: _body),
    ),
    (
      'showFloatModal',
      (c) => showFloatModal<void>(c, dismissOnDrag: false, builder: _body),
    ),
  ];
  for (final (name, show) in dragDown) {
    testWidgets('$name with dismissOnDrag false keeps the sheet open after a '
        'drag down', (tester) async {
      await _pumpApp(tester, _phone);
      unawaited(show(tester.element(find.byType(SizedBox))));
      await tester.pumpAndSettle();

      final gesture = await tester.startGesture(
        tester.getTopLeft(find.byType(ModalLayout)) + const Offset(40, 10),
      );
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 60));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsOneWidget);
    });
  }

  for (final (radius, look) in [
    (32.0, ModalLayoutStyle.float),
    (31.0, ModalLayoutStyle.bottomSheet),
  ]) {
    testWidgets('showAutoModal on a phone window with a ${radius.toInt()} px '
        'screen corner radius shows a ${look.name}', (tester) async {
      await _pumpApp(tester, _phone, screenRadius: radius);
      unawaited(_show<void>(tester));
      await tester.pumpAndSettle();

      expect(_shown(tester), look);
    });
  }

  final byType = <(ModalLayoutStyle?, Size, ModalLayoutStyle)>[
    (null, _phone, ModalLayoutStyle.bottomSheet),
    (null, _tablet, ModalLayoutStyle.modal),
    (ModalLayoutStyle.bottomSheet, _phone, ModalLayoutStyle.bottomSheet),
    (ModalLayoutStyle.float, _phone, ModalLayoutStyle.float),
    (ModalLayoutStyle.modal, _phone, ModalLayoutStyle.modal),
  ];
  for (final (type, size, look) in byType) {
    testWidgets('showModalByType opens the look of the function it maps to '
        'for ${type ?? 'a null type'} at ${size.width.toInt()} px', (
      tester,
    ) async {
      await _pumpApp(tester, size);
      unawaited(
        showModalByType<void>(
          tester.element(find.byType(SizedBox)),
          type,
          builder: _body,
        ),
      );
      await tester.pumpAndSettle();

      expect(_shown(tester), look);
    });
  }

  final rootNavigator = <(String, Future<void> Function(BuildContext, bool))>[
    (
      'showSheetModal',
      (c, root) =>
          showSheetModal<void>(c, useRootNavigator: root, builder: _body),
    ),
    (
      'showFloatModal',
      (c, root) =>
          showFloatModal<void>(c, useRootNavigator: root, builder: _body),
    ),
  ];
  for (final (name, show) in rootNavigator) {
    for (final root in [true, false]) {
      testWidgets('$name with useRootNavigator $root pushes on the '
          '${root ? 'root' : 'nearest'} navigator', (tester) async {
        final nearest = GlobalKey<NavigatorState>();
        await _pumpApp(
          tester,
          _phone,
          home: Navigator(
            key: nearest,
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => const SizedBox.expand(),
            ),
          ),
        );
        unawaited(show(nearest.currentContext!, root));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byWidget(nearest.currentWidget!),
            matching: find.byType(ModalLayout),
          ),
          root ? findsNothing : findsOneWidget,
        );
      });
    }
  }

  group('a modal and a scrolling page', () {
    for (final (layer, size) in [
      ('a centered modal', _tablet),
      ('a sheet', _phone),
    ]) {
      testWidgets(
        'keyboard and focus: scroll keys in $layer opened inside a scrolling '
        'page leave it still',
        (tester) async {
          final page = pageController();
          final nearest = GlobalKey<NavigatorState>();
          await _pumpApp(
            tester,
            size,
            home: scrollingPage(
              page,
              Navigator(
                key: nearest,
                onGenerateRoute: (_) => PageRouteBuilder<void>(
                  pageBuilder: (_, _, _) => const SizedBox.expand(),
                ),
              ),
            ),
          );
          unawaited(
            showAutoModal<void>(
              nearest.currentContext!,
              useRootNavigator: false,
              builder: _body,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Body'), findsOneWidget);

          await expectPageStill(tester, page);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  });
}
