import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

final _root = GlobalKey<NavigatorState>();

typedef _Navigators = List<GlobalKey<NavigatorState>>;

_Navigators _keys(int count) => [
  for (var i = 0; i < count; i++) GlobalKey<NavigatorState>(),
];

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(1000, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: _root,
      builder: (context, child) => StratumThemeApplication(
        themes: StratumThemeSet(light: defaultThemeSet.light),
        themeMode: ThemeMode.light,
        child: ModalPageHeaderScope(
          builder: buildModalPageHeader,
          child: child!,
        ),
      ),
      home: const Scaffold(body: Text('home')),
    ),
  );
}

/// A form page named [name] with unsaved changes.
Widget _form(String name) {
  final controller = UnsavedChangesController(hasUnsavedChanges: true);
  addTearDown(controller.dispose);
  return UnsavedChangesGuard(controller: controller, child: Text(name));
}

Route<void> _page(Widget body) =>
    MaterialPageRoute<void>(builder: (_) => Scaffold(body: body));

/// A navigator showing [first], with back routed into it when [handled].
Widget _nested(
  GlobalKey<NavigatorState> key,
  Widget first, {
  bool handled = false,
}) {
  final navigator = SizedBox(
    height: 250,
    child: Navigator(key: key, onGenerateRoute: (_) => _page(first)),
  );
  if (!handled) return navigator;
  return NavigatorPopHandler<Object?>(
    onPopWithResult: (result) => key.currentState!.maybePop(result),
    child: navigator,
  );
}

Future<void> _pushOn(
  WidgetTester tester,
  NavigatorState navigator,
  Widget body,
) async {
  navigator.push(_page(body));
  await tester.pumpAndSettle();
}

/// Opens a modal on [navigator] and gives the stack of its pages.
Future<ModalPages> _openModal(
  WidgetTester tester,
  NavigatorState navigator,
  Widget body,
) async {
  late ModalPages pages;
  unawaited(
    showCenterModal<void>(
      // Below the navigator, so the nearest one is it.
      navigator.overlay!.context,
      useRootNavigator: false,
      builder: (_) => ModalLayout(
        body: Builder(
          builder: (context) {
            pages = ModalPages.of(context);
            return body;
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return pages;
}

Future<void> _back(WidgetTester tester, NavigatorState navigator) async {
  navigator.maybePop();
  await tester.pumpAndSettle();
}

Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// Presses the close button of the outermost modal, which comes after the
/// modal's body in the tree.
Future<void> _close(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Close').last);
  await tester.pumpAndSettle();
}

/// Answers the one alert that shows; no second one may follow.
Future<void> _answerOnce(WidgetTester tester, String answer) async {
  expect(find.byType(StratumAlertModal), findsOneWidget);
  await tester.tap(find.text(answer));
  await tester.pumpAndSettle();
  expect(find.byType(StratumAlertModal), findsNothing);
}

void _expectOnHome() {
  expect(find.byType(StratumAlertModal), findsNothing);
  expect(find.byType(UnsavedChangesGuard, skipOffstage: false), findsNothing);
  expect(find.byType(ModalLayout), findsNothing);
  expect(find.text('home'), findsOneWidget);
}

void main() {
  for (final handled in [false, true]) {
    group(handled ? 'with back handlers,' : 'with no back handler,', () {
      testWidgets('two modal pages, each with changes in a navigator: the '
          'close button asks once, and Leave closes the modal', (tester) async {
        final keys = _keys(2);
        await _pumpApp(tester);
        final pages = await _openModal(
          tester,
          _root.currentState!,
          _nested(keys[0], _form('one'), handled: handled),
        );
        unawaited(
          pages.push<void>(
            ModalPage(
              title: 'Second',
              body: _nested(keys[1], _form('two'), handled: handled),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await _close(tester);
        await _answerOnce(tester, 'Leave');

        _expectOnHome();
      });

      testWidgets('two navigators side by side in a page: back in one asks '
          'once, and Leave closes the page', (tester) async {
        final keys = _keys(2);
        await _pumpApp(tester);
        await _pushOn(
          tester,
          _root.currentState!,
          Column(
            children: [
              for (final key in keys)
                _nested(key, _form('form'), handled: handled),
            ],
          ),
        );

        await _back(tester, keys[0].currentState!);
        await _answerOnce(tester, 'Leave');

        _expectOnHome();
      });

      testWidgets('two navigators side by side in a page: system back asks '
          'once, and Leave closes the page', (tester) async {
        final keys = _keys(2);
        await _pumpApp(tester);
        await _pushOn(
          tester,
          _root.currentState!,
          Column(
            children: [
              for (final key in keys)
                _nested(key, _form('form'), handled: handled),
            ],
          ),
        );

        await _systemBack(tester);
        await _answerOnce(tester, 'Leave');

        _expectOnHome();
      });

      testWidgets('two navigators side by side on the second page of a modal: '
          'back in one asks once, and Leave leaves that page alone', (
        tester,
      ) async {
        final keys = _keys(2);
        await _pumpApp(tester);
        final pages = await _openModal(
          tester,
          _root.currentState!,
          _form('first'),
        );
        unawaited(
          pages.push<void>(
            ModalPage(
              title: 'Second',
              body: Column(
                children: [
                  for (final key in keys)
                    _nested(key, _form('form'), handled: handled),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await _back(tester, keys[0].currentState!);
        await _answerOnce(tester, 'Leave');

        expect(find.text('first'), findsOneWidget);
        expect(find.text('form'), findsNothing);
      });
    });
  }

  for (final (name, exit) in <(String, Future<void> Function(WidgetTester))>[
    ('the close button', _close),
    ('system back', _systemBack),
  ]) {
    testWidgets('changes in a modal inside a navigator inside a modal: $name '
        'of the outer one asks, and Leave closes both', (tester) async {
      final inner = _keys(1).single;
      await _pumpApp(tester);
      await _openModal(
        tester,
        _root.currentState!,
        _nested(inner, const Text('inner home')),
      );
      await _openModal(tester, inner.currentState!, _form('form'));

      await exit(tester);
      await _answerOnce(tester, 'Stay');
      expect(find.byType(ModalLayout), findsNWidgets(2));

      await exit(tester);
      await _answerOnce(tester, 'Leave');
      _expectOnHome();
    });
  }

  testWidgets('back in a page asks for changes two navigators deeper', (
    tester,
  ) async {
    final keys = _keys(2);
    await _pumpApp(tester);
    await _pushOn(
      tester,
      _root.currentState!,
      _nested(keys[0], _nested(keys[1], _form('form'))),
    );

    await _systemBack(tester);
    await _answerOnce(tester, 'Leave');

    _expectOnHome();
  });

  testWidgets('a pop result of an inner first page is not handed to the page '
      'around, and Leave closes that page', (tester) async {
    final inner = _keys(1).single;
    await _pumpApp(tester);
    // Takes a number, so it would refuse the inner page's text.
    final result = _root.currentState!.push(
      MaterialPageRoute<int>(
        builder: (_) => Scaffold(body: _nested(inner, _form('form'))),
      ),
    );
    await tester.pumpAndSettle();

    inner.currentState!.maybePop('draft');
    await tester.pumpAndSettle();
    await _answerOnce(tester, 'Leave');

    expect(tester.takeException(), isNull);
    _expectOnHome();
    expect(await result, isNull);
  });

  testWidgets('an inner page with changes under another inner page: outer back '
      'asks, and Leave closes the outer page', (tester) async {
    final inner = _keys(1).single;
    await _pumpApp(tester);
    await _pushOn(tester, _root.currentState!, _nested(inner, _form('form')));
    await _pushOn(tester, inner.currentState!, const Text('over'));

    await _systemBack(tester);
    await _answerOnce(tester, 'Leave');

    _expectOnHome();
  });

  testWidgets('an inner page with no changes over one with changes leaves '
      'with no alert', (tester) async {
    final inner = _keys(1).single;
    await _pumpApp(tester);
    await _pushOn(tester, _root.currentState!, _nested(inner, _form('form')));
    await _pushOn(tester, inner.currentState!, const Text('over'));

    await _back(tester, inner.currentState!);

    expect(find.byType(StratumAlertModal), findsNothing);
    expect(find.text('form'), findsOneWidget);
  });

  testWidgets('changes in both tabs of an IndexedStack: outer back asks once, '
      'and Leave closes the page', (tester) async {
    final keys = _keys(2);
    await _pumpApp(tester);
    await _pushOn(
      tester,
      _root.currentState!,
      IndexedStack(
        children: [for (final key in keys) _nested(key, _form('form'))],
      ),
    );

    await _systemBack(tester);
    await _answerOnce(tester, 'Leave');

    _expectOnHome();
  });

  testWidgets('changes in a pushed inner page alone: inner back asks, and '
      'Leave leaves that page alone', (tester) async {
    final inner = _keys(1).single;
    await _pumpApp(tester);
    await _pushOn(
      tester,
      _root.currentState!,
      _nested(inner, const Text('inner home')),
    );
    await _pushOn(tester, inner.currentState!, _form('form'));

    await _back(tester, inner.currentState!);
    await _answerOnce(tester, 'Leave');

    expect(find.text('form'), findsNothing);
    expect(find.text('inner home'), findsOneWidget);
  });

  testWidgets('changes in a page and in a pushed inner page: a second back '
      'right after Leave on the inner one asks for the page', (tester) async {
    final inner = _keys(1).single;
    await _pumpApp(tester);
    await _pushOn(
      tester,
      _root.currentState!,
      Column(
        children: [
          _form('outer form'),
          _nested(inner, const Text('inner home')),
        ],
      ),
    );
    await _pushOn(tester, inner.currentState!, _form('inner form'));
    await _back(tester, inner.currentState!);
    await tester.tap(find.text('Leave'));
    await tester.idle();

    await _systemBack(tester);
    await _answerOnce(tester, 'Stay');

    expect(find.text('outer form'), findsOneWidget);
    expect(find.text('inner home'), findsOneWidget);
  });

  testWidgets('a navigator with changes removed from its page: back closes '
      'the page with no alert', (tester) async {
    final inner = _keys(1).single;
    final isShown = ValueNotifier(true);
    addTearDown(isShown.dispose);
    final nested = _nested(inner, _form('form'));
    await _pumpApp(tester);
    await _pushOn(
      tester,
      _root.currentState!,
      ValueListenableBuilder(
        valueListenable: isShown,
        builder: (_, shown, _) => shown ? nested : const Text('gone'),
      ),
    );

    isShown.value = false;
    await tester.pumpAndSettle();
    await _systemBack(tester);

    _expectOnHome();
  });

  testWidgets('a guard moved out of the inner page while the alert shows: '
      'Leave closes that page and no other', (tester) async {
    final inner = _keys(1).single;
    final moved = GlobalKey();
    final isInside = ValueNotifier(true);
    addTearDown(isInside.dispose);
    final form = KeyedSubtree(key: moved, child: _form('form'));
    Widget formWhen({required bool inside}) => ValueListenableBuilder(
      valueListenable: isInside,
      builder: (_, value, _) => value == inside ? form : const SizedBox(),
    );
    await _pumpApp(tester);
    await _pushOn(
      tester,
      _root.currentState!,
      Column(
        children: [
          _nested(inner, const Text('inner home')),
          formWhen(inside: false),
        ],
      ),
    );
    await _pushOn(
      tester,
      inner.currentState!,
      Column(children: [const Text('asked'), formWhen(inside: true)]),
    );
    await _back(tester, inner.currentState!);

    isInside.value = false;
    await tester.pumpAndSettle();
    await _answerOnce(tester, 'Leave');

    expect(tester.takeException(), isNull);
    expect(find.text('asked'), findsNothing);
    expect(find.text('inner home'), findsOneWidget);
    expect(find.text('form'), findsOneWidget);
  });

  for (final inModal in [false, true]) {
    for (final others in [0, 1]) {
      testWidgets('the asked guard of a ${inModal ? 'modal' : 'page'} gone '
          'while the alert shows, with $others other guard(s) left: Leave '
          'closes it', (tester) async {
        final isShown = ValueNotifier(true);
        addTearDown(isShown.dispose);
        final asked = Padding(padding: EdgeInsets.zero, child: _form('asked'));
        final body = Column(
          children: [
            for (var i = 0; i < others; i++) _form('other'),
            ValueListenableBuilder(
              valueListenable: isShown,
              builder: (_, shown, _) => shown ? asked : const Text('gone'),
            ),
          ],
        );
        await _pumpApp(tester);
        inModal
            ? await _openModal(tester, _root.currentState!, body)
            : await _pushOn(tester, _root.currentState!, body);
        await _systemBack(tester);

        isShown.value = false;
        await tester.pumpAndSettle();
        await _answerOnce(tester, 'Leave');

        _expectOnHome();
      });
    }
  }
}
