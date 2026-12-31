import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/layout/show_modal_by_type.dart';

/// A way out, tried on the pumped tree.
typedef _Attempt = Future<void> Function(WidgetTester tester);

/// The ways out that leave the shown page alone.
final _pageExits = <String, _Attempt>{
  'Esc': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
  'system back': (tester) => tester.binding.handlePopRoute(),
  'the Back button': (tester) => tester.tap(find.byType(StratumBackButton)),
};

Future<void> _tapClose(WidgetTester tester) =>
    tester.tap(find.bySemanticsLabel('Close'));

Future<void> _tapOutside(WidgetTester tester) =>
    tester.tapAt(const Offset(5, 5));

Future<void> _dragDown(WidgetTester tester) =>
    tester.fling(find.byType(ModalLayout).first, const Offset(0, 500), 3000);

/// The ways out that close the whole modal of a look.
Map<String, _Attempt> _wholeExits(ModalLayoutStyle type) => {
  'a tap outside': _tapOutside,
  if (type == ModalLayoutStyle.modal)
    'the close button': _tapClose
  else
    'a drag down': _dragDown,
};

UnsavedChangesController _controller({bool unsaved = true}) {
  final controller = UnsavedChangesController(hasUnsavedChanges: unsaved);
  addTearDown(controller.dispose);
  return controller;
}

Widget _guarded(Widget child, {String? title, bool unsaved = true}) =>
    UnsavedChangesGuard(
      controller: _controller(unsaved: unsaved),
      title: title,
      child: child,
    );

const _first = SizedBox(height: 300, child: Text('first'));
const _second = SizedBox(height: 200, child: Text('second'));

Future<void> _pumpApp(
  WidgetTester tester, {
  ModalLayoutStyle type = ModalLayoutStyle.modal,
  Widget home = const Text('home'),
}) async {
  tester.view
    ..physicalSize = type == ModalLayoutStyle.modal
        ? const Size(1000, 800)
        : const Size(400, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => StratumThemeApplication(
        themes: StratumThemeSet(light: defaultThemeSet.light),
        themeMode: ThemeMode.light,
        child: ModalPageHeaderScope(
          builder: buildModalPageHeader,
          child: child!,
        ),
      ),
      home: Scaffold(body: home),
    ),
  );
}

/// Opens a modal of [type] holding [first] and, when set, [second] over it.
/// [around] wraps the whole modal layout.
Future<void> _open(
  WidgetTester tester, {
  ModalLayoutStyle type = ModalLayoutStyle.modal,
  Widget first = _first,
  Widget? second,
  Widget Function(Widget layout)? around,
}) async {
  await _pumpApp(tester, type: type);
  final layout = ModalLayout(body: first);
  unawaited(
    showModalByType<void>(
      tester.element(find.text('home')),
      type,
      builder: (_) => around?.call(layout) ?? layout,
    ),
  );
  await tester.pumpAndSettle();
  if (second != null) await _push(tester, second);
}

ModalPages _pages(WidgetTester tester) =>
    ModalPages.of(tester.element(find.text('first', skipOffstage: false)));

Future<void> _push(WidgetTester tester, Widget body) async {
  unawaited(
    _pages(tester).push<void>(ModalPage(title: 'Second page', body: body)),
  );
  await tester.pumpAndSettle();
  expect(find.text('second'), findsOneWidget);
}

Future<void> _try(WidgetTester tester, _Attempt attempt) async {
  await attempt(tester);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String label) =>
    _try(tester, (tester) => tester.tap(find.text(label)));

void _expectAsked([String shown = 'second']) {
  expect(find.byType(StratumAlertModal), findsOneWidget);
  expect(find.text(shown), findsOneWidget);
}

void _expectOnSecond() {
  expect(find.byType(StratumAlertModal), findsNothing);
  expect(find.text('second'), findsOneWidget);
}

void _expectOnFirst() {
  expect(find.byType(StratumAlertModal), findsNothing);
  expect(find.text('second'), findsNothing);
  expect(find.text('first'), findsOneWidget);
}

void _expectClosed() {
  expect(find.byType(StratumAlertModal), findsNothing);
  expect(find.byType(ModalLayout), findsNothing);
  expect(find.text('home'), findsOneWidget);
}

/// A navigator whose first page is [page], with the system back routed into
/// it when [handled].
Widget _nested(
  GlobalKey<NavigatorState> key,
  Widget page, {
  bool handled = false,
}) {
  final navigator = SizedBox(
    height: 300,
    child: Navigator(
      key: key,
      onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => page),
    ),
  );
  if (!handled) return navigator;
  return NavigatorPopHandler<Object?>(
    onPopWithResult: (result) => key.currentState!.maybePop(result),
    child: navigator,
  );
}

void main() {
  for (final type in ModalLayoutStyle.values) {
    group('in a ${type.name}', () {
      for (final MapEntry(key: name, value: attempt) in _pageExits.entries) {
        testWidgets('with changes on the first page, $name leaves the second '
            'page with no alert', (tester) async {
          await _open(
            tester,
            type: type,
            first: _guarded(_first),
            second: _second,
          );

          await _try(tester, attempt);

          _expectOnFirst();
        });
      }

      testWidgets('with changes on the second page, Esc asks, and Leave '
          'leaves that page alone', (tester) async {
        await _open(tester, type: type, second: _guarded(_second));

        await _try(tester, _pageExits['Esc']!);
        _expectAsked();
        await _choose(tester, 'Leave');

        _expectOnFirst();
      });

      for (final MapEntry(key: name, value: attempt) in _wholeExits(
        type,
      ).entries) {
        for (final onFirst in [true, false]) {
          testWidgets('with changes on the ${onFirst ? 'first' : 'second'} '
              'page and the second shown, $name asks, and Leave closes the '
              'whole modal', (tester) async {
            await _open(
              tester,
              type: type,
              first: onFirst ? _guarded(_first) : _first,
              second: onFirst ? _second : _guarded(_second),
            );

            await _try(tester, attempt);
            _expectAsked();
            await _choose(tester, 'Leave');

            _expectClosed();
          });
        }

        testWidgets('after $name, Stay keeps the modal in place, its page, '
            'and the text', (tester) async {
          await _open(
            tester,
            type: type,
            second: _guarded(
              const SizedBox(
                height: 200,
                child: Column(children: [Text('second'), TextField()]),
              ),
            ),
          );
          await tester.enterText(find.byType(TextField), 'typed');
          await tester.pumpAndSettle();
          final place = tester.getTopLeft(find.text('second'));

          await _try(tester, attempt);
          await _choose(tester, 'Stay');

          _expectOnSecond();
          expect(find.text('typed'), findsOneWidget);
          expect(tester.getTopLeft(find.text('second')), place);
        });
      }
    });
  }

  testWidgets("the app's own ModalPages.pop leaves a page with changes with "
      'no alert', (tester) async {
    await _open(tester, second: _guarded(_second));

    _pages(tester).pop<void>();
    await tester.pumpAndSettle();

    _expectOnFirst();
  });

  testWidgets('changes saved in the same turn leave the page with no alert', (
    tester,
  ) async {
    final controller = _controller();
    await _open(
      tester,
      second: UnsavedChangesGuard(controller: controller, child: _second),
    );

    controller.hasUnsavedChanges = false;
    await _try(tester, _pageExits['the Back button']!);

    _expectOnFirst();
  });

  testWidgets('with changes on both pages, the close button opens one alert '
      'with the text of the shown page, and one Leave covers both', (
    tester,
  ) async {
    await _open(
      tester,
      first: _guarded(_guarded(_first), title: 'about the first'),
      second: _guarded(
        _guarded(_second, title: 'deepest'),
        title: 'about the second',
      ),
    );

    await _try(tester, _tapClose);
    _expectAsked();
    expect(find.text('deepest'), findsOneWidget);
    await _choose(tester, 'Leave');

    _expectClosed();
  });

  testWidgets('two ways out in one turn open one alert, and Leave leaves one '
      'page', (tester) async {
    await _open(tester, first: _guarded(_first), second: _guarded(_second));

    Navigator.of(tester.element(find.text('second')))
      ..maybePop()
      ..maybePop();
    await tester.pumpAndSettle();
    _expectAsked();
    await _choose(tester, 'Leave');

    _expectOnFirst();
  });

  testWidgets('with changes on both pages, a second back right after Leave '
      'asks for the first page', (tester) async {
    await _open(tester, first: _guarded(_first), second: _guarded(_second));
    await _try(tester, _pageExits['system back']!);
    await tester.tap(find.text('Leave'));
    await tester.idle();

    await _try(tester, _pageExits['system back']!);

    _expectAsked('first');
  });

  for (final MapEntry(key: name, value: attempt) in {
    'back': _pageExits['system back']!,
    'the close button': _tapClose,
  }.entries) {
    testWidgets('after $name and Leave, app code that asks for a page as it '
        'closes gets leave with no second alert', (tester) async {
      final outer = _controller();
      await _open(tester);
      bool? leave;
      unawaited(
        _pages(tester)
            .push<void>(
              ModalPage(
                title: 'Second page',
                body: UnsavedChangesGuard(
                  controller: outer,
                  child: _guarded(_second),
                ),
              ),
            )
            .then((_) => outer.confirmLeave())
            .then((answer) => leave = answer),
      );
      await tester.pumpAndSettle();

      await _try(tester, attempt);
      _expectAsked();
      await _choose(tester, 'Leave');

      expect(find.byType(StratumAlertModal), findsNothing);
      expect(leave, isTrue);
    });
  }

  for (final MapEntry(key: name, value: attempt) in {
    'back': _pageExits['system back']!,
    'the close button': _tapClose,
  }.entries) {
    testWidgets('after $name and Leave, a pop callback of the app that asks '
        'gets leave with no second alert', (tester) async {
      final changes = _controller();
      bool? leave;
      await _open(
        tester,
        first: UnsavedChangesGuard(
          controller: changes,
          child: PopScope<Object?>(
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) return;
              unawaited(
                changes.confirmLeave().then((answer) => leave = answer),
              );
            },
            child: _first,
          ),
        ),
      );

      await _try(tester, attempt);
      _expectAsked('first');
      await _choose(tester, 'Leave');

      _expectClosed();
      expect(leave, isTrue);
    });
  }

  testWidgets('the page left by the app while the alert shows: Leave leaves '
      'no other page', (tester) async {
    await _open(tester, second: _guarded(_second));
    await _try(tester, _pageExits['Esc']!);

    _pages(tester).pop<void>();
    await tester.pump();
    await _choose(tester, 'Leave');

    _expectOnFirst();
  });

  testWidgets('a page pushed by the app while the alert shows: Leave leaves '
      'no page', (tester) async {
    await _open(tester, second: _guarded(_second));
    await _try(tester, _pageExits['Esc']!);

    unawaited(
      _pages(
        tester,
      ).push<void>(const ModalPage(title: 'Third page', body: Text('third'))),
    );
    await tester.pumpAndSettle();
    await _choose(tester, 'Leave');

    expect(find.byType(StratumAlertModal), findsNothing);
    expect(find.text('third'), findsOneWidget);
  });

  testWidgets('Leave on the first page hands on the pop result', (
    tester,
  ) async {
    await _pumpApp(tester);
    final result = showModalByType<String>(
      tester.element(find.text('home')),
      ModalLayoutStyle.modal,
      builder: (_) => ModalLayout(body: _guarded(_first)),
    );
    await tester.pumpAndSettle();
    final navigator = Navigator.of(tester.element(find.text('first')));

    await navigator.maybePop('draft');
    await tester.pumpAndSettle();
    await _choose(tester, 'Leave');

    _expectClosed();
    expect(await result, 'draft');
  });

  testWidgets('back closes an open local history entry of the first page with '
      'no alert, and the next back asks', (tester) async {
    await _open(tester, first: _guarded(_first));
    var isEntryOpen = true;
    ModalRoute.of(tester.element(find.text('first')))!.addLocalHistoryEntry(
      LocalHistoryEntry(onRemove: () => isEntryOpen = false),
    );

    await _try(tester, _pageExits['system back']!);
    expect(isEntryOpen, isFalse);
    _expectOnFirst();

    await _try(tester, _pageExits['system back']!);
    _expectAsked('first');
  });

  testWidgets('a guard around the whole modal layout asks for the close '
      'button, and not for Esc on the second page', (tester) async {
    await _open(tester, second: _second, around: _guarded);
    await _try(tester, _pageExits['Esc']!);
    _expectOnFirst();

    await _push(tester, _second);
    await _try(tester, _tapClose);
    _expectAsked();
    await _choose(tester, 'Leave');

    _expectClosed();
  });

  testWidgets('in a modal layout drawn in a page, the Back button of a page '
      'with changes asks, and Leave leaves that page alone', (tester) async {
    await _pumpApp(tester, home: const ModalLayout(body: _first));
    await _push(tester, _guarded(_second));

    await _try(tester, _pageExits['the Back button']!);
    _expectAsked();
    await _choose(tester, 'Leave');

    _expectOnFirst();
  });

  testWidgets('in a modal layout drawn in a page, changes on its first page '
      'ask when the page around closes, not when its second page does', (
    tester,
  ) async {
    await _pumpApp(tester);
    Navigator.of(tester.element(find.text('home'))).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(body: ModalLayout(body: _guarded(_first))),
      ),
    );
    await tester.pumpAndSettle();
    await _push(tester, _second);

    await _try(tester, _pageExits['system back']!);
    _expectAsked();
    await _choose(tester, 'Stay');
    await _try(tester, _pageExits['the Back button']!);

    _expectOnFirst();
  });

  for (final handled in [false, true]) {
    group('a guard in a navigator nested in a modal'
        '${handled ? ', under a NavigatorPopHandler' : ''}:', () {
      final nested = GlobalKey<NavigatorState>();

      testWidgets("the modal's close button asks, and Leave closes the whole "
          'modal from its second page', (tester) async {
        await _open(
          tester,
          first: _guarded(_first),
          second: _nested(nested, _guarded(_second), handled: handled),
        );

        await _try(tester, _tapClose);
        _expectAsked();
        await _choose(tester, 'Leave');

        _expectClosed();
      });

      testWidgets('Esc on the second page asks once, and Leave leaves that '
          'page alone', (tester) async {
        await _open(
          tester,
          first: _guarded(_first),
          second: _guarded(
            _nested(nested, _guarded(_second), handled: handled),
          ),
        );

        await _try(tester, _pageExits['Esc']!);
        _expectAsked();
        await _choose(tester, 'Leave');

        _expectOnFirst();
      });

      testWidgets('back inside it asks once, and Leave leaves the page of the '
          'modal alone', (tester) async {
        await _open(
          tester,
          first: _guarded(_first),
          second: _guarded(
            _nested(nested, _guarded(_second), handled: handled),
          ),
        );

        await nested.currentState!.maybePop();
        await tester.pumpAndSettle();
        _expectAsked();
        await _choose(tester, 'Leave');

        _expectOnFirst();
      });

      testWidgets('with its page covered by the second, Esc leaves the second '
          'with no alert, and the close button asks', (tester) async {
        await _open(
          tester,
          first: _nested(nested, _guarded(_first), handled: handled),
          second: _second,
        );
        await _try(tester, _pageExits['Esc']!);
        _expectOnFirst();

        await _push(tester, _second);
        await _try(tester, _tapClose);
        _expectAsked();
        await _choose(tester, 'Leave');

        _expectClosed();
      });
    });
  }

  for (final MapEntry(key: name, value: attempt) in {
    'Esc': _pageExits['Esc']!,
    'the close button': _tapClose,
  }.entries) {
    for (final onSecond in [false, true]) {
      testWidgets('a pop guard of the app beside changes on the '
          '${onSecond ? 'second' : 'first'} page refuses $name first, and no '
          'alert opens', (tester) async {
        var refusals = 0;
        Widget refused(Widget child) => PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) => didPop ? null : refusals++,
          child: _guarded(child),
        );
        await _open(
          tester,
          first: onSecond ? _first : refused(_first),
          second: onSecond ? refused(_second) : null,
        );

        await _try(tester, attempt);

        onSecond ? _expectOnSecond() : _expectOnFirst();
        expect(refusals, 1);
      });
    }
  }

  testWidgets('back closes an open popover on the second page with no alert, '
      'and the next back asks', (tester) async {
    final popover = StratumOverlayController();
    addTearDown(popover.dispose);
    await _open(
      tester,
      second: _guarded(
        Column(
          children: [
            const Text('second'),
            StratumPopoverContainer(
              triggerLabel: 'More',
              controller: popover,
              popover: const StratumPopover(
                type: StratumPopoverType.compact,
                content: Text('popover'),
              ),
              child: const SizedBox.square(dimension: 48),
            ),
          ],
        ),
      ),
    );
    popover.open();
    await tester.pumpAndSettle();
    expect(find.text('popover'), findsOneWidget);

    await _try(tester, _pageExits['system back']!);
    expect(find.text('popover'), findsNothing);
    _expectOnSecond();

    await _try(tester, _pageExits['system back']!);
    _expectAsked();
  });
}
