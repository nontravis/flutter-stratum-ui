import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_controls.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/show_alert_modal.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _phone = Size(400, 844);
const _wide = Size(1000, 800);

const _primaryLabel = 'Delete';
const _loadingLabel = 'Deleting';

/// The window and screen corners that pick each look.
const _looks = <(Size, double?, ModalLayoutStyle)>[
  (_wide, null, ModalLayoutStyle.modal),
  (_phone, 40, ModalLayoutStyle.float),
  (_phone, null, ModalLayoutStyle.bottomSheet),
];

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
        child: screenRadius == null
            ? child!
            : MediaQuery(
                data: MediaQuery.of(
                  context,
                ).applyDisplayCornerRadii(BorderRadius.circular(screenRadius)),
                child: child!,
              ),
      ),
      home: home,
    ),
  );
}

BuildContext _homeContext(WidgetTester tester) =>
    tester.element(find.byType(SizedBox).first);

StratumAlertModal _alert({VoidCallback? onPrimary, bool loading = false}) =>
    StratumAlertModal(
      title: 'Delete this file?',
      description: 'You cannot undo this.',
      loading: loading,
      loadingLabel: _loadingLabel,
      primaryButton: StratumButton(
        label: _primaryLabel,
        onPressed: onPrimary ?? () {},
      ),
      secondaryButton: StratumButton(label: 'Cancel', onPressed: () {}),
    );

ModalLayoutStyle _shownLook(WidgetTester tester) =>
    ModalLayoutScope.maybeOf(tester.element(find.text(_primaryLabel)))!.style;

/// The data of the node that names the route.
SemanticsData _routeNode() => find.semantics
    .byPredicate((node) {
      final flags = node.getSemanticsData().flagsCollection;
      return flags.scopesRoute && flags.namesRoute;
    })
    .evaluate()
    .single
    .getSemanticsData();

void main() {
  for (final (size, radius, look) in [
    ..._looks,
    (_phone, 32.0, ModalLayoutStyle.float),
    (_phone, 31.0, ModalLayoutStyle.bottomSheet),
  ]) {
    testWidgets('shows the look the window and the screen corners pick: '
        '${look.name} at ${size.width.toInt()} px with a corner of $radius', (
      tester,
    ) async {
      await _pumpApp(tester, size, screenRadius: radius);
      unawaited(
        showAlertModal<void>(_homeContext(tester), builder: (_) => _alert()),
      );
      await tester.pumpAndSettle();

      expect(_shownLook(tester), look);
    });
  }

  testWidgets('gives the app the value a button pops with', (tester) async {
    await _pumpApp(tester, _wide);
    final result = showAlertModal<bool>(
      _homeContext(tester),
      builder: (context) =>
          _alert(onPrimary: () => Navigator.of(context).pop(true)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(_primaryLabel));
    await tester.pumpAndSettle();

    expect(await result, isTrue);
  });

  for (final useRoot in [null, false]) {
    testWidgets('opens on the root navigator unless told otherwise: '
        'useRootNavigator ${useRoot ?? 'unset'}', (tester) async {
      final nearest = GlobalKey<NavigatorState>();
      await _pumpApp(
        tester,
        _wide,
        home: Navigator(
          key: nearest,
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
      );
      final context = nearest.currentContext!;
      unawaited(
        useRoot == null
            ? showAlertModal<void>(context, builder: (_) => _alert())
            : showAlertModal<void>(
                context,
                useRootNavigator: useRoot,
                builder: (_) => _alert(),
              ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StratumAlertModal), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(nearest),
          matching: find.byType(StratumAlertModal),
        ),
        useRoot == null ? findsNothing : findsOneWidget,
      );
    });
  }

  for (final (size, radius, look) in _looks) {
    testWidgets("keeps the alert's rules as a ${look.name}", (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpApp(tester, size, screenRadius: radius);
      unawaited(
        showAlertModal<void>(_homeContext(tester), builder: (_) => _alert()),
      );
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.byType(StratumAlertModal), findsOneWidget);
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumButton>()
            ?.label,
        _primaryLabel,
      );
      expect(_routeNode().role, SemanticsRole.alertDialog);
      semantics.dispose();
    });
  }

  testWidgets('opened on a nearest navigator inside a modal layout, draws its '
      'own surface, width, and close button', (tester) async {
    final nearest = GlobalKey<NavigatorState>();
    await _pumpApp(tester, _wide);
    unawaited(
      showCenterModal<void>(
        _homeContext(tester),
        builder: (_) => ModalLayout(
          size: ModalLayoutSize.huge,
          scrollBody: false,
          body: SizedBox(
            height: 600,
            child: Navigator(
              key: nearest,
              onGenerateRoute: (_) => PageRouteBuilder<void>(
                pageBuilder: (_, _, _) => const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(
      showAlertModal<void>(
        nearest.currentContext!,
        useRootNavigator: false,
        builder: (_) => _alert(),
      ),
    );
    await tester.pumpAndSettle();

    final own = find.descendant(
      of: find.byType(StratumAlertModal),
      matching: find.byType(ModalLayout),
    );
    expect(own, findsOneWidget);
    expect(tester.getSize(own).width, 400);
    expect(
      find.descendant(of: own, matching: find.byType(ModalLayoutCloseButton)),
      findsOneWidget,
    );
  });

  testWidgets('an empty label asserts with the name of this call', (
    tester,
  ) async {
    await _pumpApp(tester, _wide);

    expect(
      () => showAlertModal<void>(
        _homeContext(tester),
        semanticsLabel: '',
        builder: (_) => _alert(),
      ),
      throwsAssertionNaming('showAlertModal semanticsLabel'),
    );
  });

  testWidgets('names the alert by the passed label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester, _wide);
    unawaited(
      showAlertModal<void>(
        _homeContext(tester),
        semanticsLabel: 'Confirm deletion',
        builder: (_) => _alert(),
      ),
    );
    await tester.pumpAndSettle();

    expect(_routeNode().label, 'Confirm deletion, You cannot undo this.');
    semantics.dispose();
  });

  testWidgets("rebuilds with the app's new values", (tester) async {
    final loading = ValueNotifier(false);
    addTearDown(loading.dispose);
    await _pumpApp(tester, _wide);
    unawaited(
      showAlertModal<void>(
        _homeContext(tester),
        builder: (_) => ValueListenableBuilder(
          valueListenable: loading,
          builder: (_, value, _) => _alert(loading: value),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_loadingLabel), findsNothing);

    // The spinner never settles, so pump fixed frames past the fade.
    loading.value = true;
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text(_loadingLabel), findsOneWidget);

    loading.value = false;
    await tester.pumpAndSettle();
    expect(find.text(_loadingLabel), findsNothing);
  });
}
