import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';
import 'show_modal_by_type.dart';

const _phone = Size(390, 844);
const _desktop = Size(1400, 900);

/// The two route types a page pop must work in.
const _types = <ModalLayoutStyle>[
  ModalLayoutStyle.bottomSheet,
  ModalLayoutStyle.modal,
];

Size _sizeOf(ModalLayoutStyle type) =>
    type == ModalLayoutStyle.modal ? _desktop : _phone;

/// The shown route and what its opener and its pages heard, in order.
class _Shown {
  new(this.opener);

  final BuildContext opener;
  final List<String> events = [];
  late ModalPages pages;
  late BuildContext firstPageContext;
  late BuildContext pageContext;
  int guardHeard = 0;

  /// The answer of a deprecated async guard in the first page; null adds none.
  Future<bool> Function()? willPop;
}

/// A first page body that hands out its [ModalPages] and context.
class _First extends StatelessWidget {
  const new({required this.shown, required this.guarded});

  final _Shown shown;
  final bool guarded;

  @override
  Widget build(BuildContext context) {
    shown.pages = ModalPages.of(context);
    shown.firstPageContext = context;
    const body = SizedBox(height: 300, child: Text('first body'));
    final willPop = shown.willPop;
    if (willPop != null) {
      // A dependent app may still guard the pop through this deprecated
      // scope, which answers asynchronously.
      // ignore: deprecated_member_use
      return WillPopScope(onWillPop: willPop, child: body);
    }
    if (!guarded) return body;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shown.guardHeard++;
      },
      child: body,
    );
  }
}

Widget _app() => StratumThemeApplication(
  themes: StratumThemeSet(light: fakeStratumTheme()),
  themeMode: ThemeMode.light,
  child: ModalPageHeaderScope(
    builder: buildModalPageHeader,
    child: WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: const SizedBox.expand(),
    ),
  ),
);

/// Opens a route of [type] and pushes one page over its first page.
Future<_Shown> _open(
  WidgetTester tester,
  ModalLayoutStyle type, {
  bool guarded = false,
  bool dismissOnTapOutside = true,
  bool push = true,
  Future<bool> Function()? willPop,
}) async {
  tester.view
    ..physicalSize = _sizeOf(type)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app());
  final opener = tester.element(find.byType(SizedBox));
  final shown = _Shown(opener)..willPop = willPop;
  unawaited(
    showModalByType<String>(
      opener,
      type,
      dismissOnTapOutside: dismissOnTapOutside,
      builder: (_) => ModalLayout(
        body: _First(shown: shown, guarded: guarded),
      ),
    ).then((value) => shown.events.add('outer:$value')),
  );
  await tester.pumpAndSettle();
  if (push) await _push(tester, shown);
  return shown;
}

Future<void> _push(WidgetTester tester, _Shown shown) async {
  unawaited(
    shown.pages
        .push<Object?>(
          ModalPage(
            title: 'Second',
            body: Builder(
              builder: (context) {
                shown.pageContext = context;
                // Focus inside the page, so Esc reaches the page stack's
                // own key handler before the route's shortcut.
                return Focus(
                  autofocus: true,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context, 'v'),
                    child: const SizedBox(
                      height: 50,
                      child: Text('second body'),
                    ),
                  ),
                );
              },
            ),
          ),
        )
        .then((value) => shown.events.add('push:$value')),
  );
  await tester.pumpAndSettle();
  expect(find.text('second body'), findsOneWidget);
}

void _expectFirstPageShown(_Shown shown) {
  expect(find.text('first body'), findsOneWidget);
  expect(find.text('second body'), findsNothing);
  expect(find.byType(ModalLayout), findsOneWidget);
  expect(shown.events, ['push:null']);
}

void _expectRouteGone(_Shown shown, Object? value) {
  expect(find.byType(ModalLayout), findsNothing);
  expect(shown.events, ['push:null', 'outer:$value']);
}

/// Hands out the [ModalPages] of the layout it sits in.
class _Inner extends StatelessWidget {
  const new({required this.onPages});

  final ValueSetter<ModalPages> onPages;

  @override
  Widget build(BuildContext context) {
    onPages(ModalPages.of(context));
    return const SizedBox(height: 40, child: Text('inner body'));
  }
}

void main() {
  for (final type in _types) {
    group('$type', () {
      testWidgets('a modal layout inside a page draws inline, with pages of '
          'its own', (tester) async {
        for (final onPushedPage in [false, true]) {
          await tester.pumpWidget(const SizedBox());
          final reason = 'on a pushed page: $onPushedPage';
          var builds = 0;
          late ModalPages inner;
          final nested = Builder(
            builder: (_) {
              // A layout that shows its own page in itself never ends.
              if (++builds > 20) return const SizedBox();
              return ModalLayout(
                body: _Inner(onPages: (pages) => inner = pages),
              );
            },
          );
          final shown = await _open(tester, type, push: false);
          final events = <Object?>[];
          if (onPushedPage) {
            unawaited(
              shown.pages
                  .push<Object?>(ModalPage(title: 'Outer', body: nested))
                  .then((value) => events.add('outer:$value')),
            );
          } else {
            Navigator.pop(shown.opener);
            await tester.pumpAndSettle();
            unawaited(
              showModalByType<void>(
                shown.opener,
                type,
                builder: (_) => ModalLayout(body: nested),
              ),
            );
          }
          await tester.pumpAndSettle();
          expect(builds, lessThan(20), reason: reason);
          expect(find.byType(ModalLayout), findsNWidgets(2), reason: reason);
          expect(find.text('inner body'), findsOneWidget, reason: reason);

          unawaited(
            inner
                .push<Object?>(
                  const ModalPage(title: 'Inner', body: Text('inner page')),
                )
                .then((value) => events.add('inner:$value')),
          );
          await tester.pumpAndSettle();
          expect(find.text('inner page'), findsOneWidget, reason: reason);
          expect(
            find.text('Outer'),
            onPushedPage ? findsOneWidget : findsNothing,
            reason: reason,
          );

          inner.pop<Object?>('v');
          await tester.pumpAndSettle();
          expect(events, ['inner:v'], reason: reason);
          expect(find.text('inner body'), findsOneWidget, reason: reason);
          expect(find.byType(ModalLayout), findsNWidgets(2), reason: reason);
        }
      });

      testWidgets('Esc on the first page closes the route with null', (
        tester,
      ) async {
        final shown = await _open(tester, type, push: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(shown.events, ['outer:null']);
      });

      testWidgets('Esc, system back, and the Back button each leave a page '
          'past the first and keep the route', (tester) async {
        final shown = await _open(tester, type);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        _expectFirstPageShown(shown);

        shown.events.clear();
        await _push(tester, shown);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('first body'), findsOneWidget);
        expect(find.text('second body'), findsNothing);
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(shown.events, ['push:null']);

        shown.events.clear();
        await _push(tester, shown);
        await tester.tap(find.byType(StratumBackButton));
        await tester.pumpAndSettle();
        expect(find.text('first body'), findsOneWidget);
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(shown.events, ['push:null']);
      });

      testWidgets('a tap on the scrim closes the whole route from a page past '
          'the first', (tester) async {
        final shown = await _open(tester, type);
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        _expectRouteGone(shown, null);
      });

      testWidgets('a pop with a value from inside a page closes the route '
          'with it', (tester) async {
        final shown = await _open(tester, type);
        await tester.tap(find.text('second body'));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(shown.events, ['push:null', 'outer:v']);
      });

      testWidgets('a pop scope inside the first page keeps a page past the '
          'first on Esc and hears the refused pop', (tester) async {
        final shown = await _open(tester, type, guarded: true);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('second body'), findsOneWidget);
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(shown.events, isEmpty);
        expect(shown.guardHeard, 1);
      });

      testWidgets('a pop scope inside the first page keeps a page past the '
          'first on the Back button and hears the refused pop', (tester) async {
        final shown = await _open(tester, type, guarded: true);
        await tester.tap(find.byType(StratumBackButton));
        await tester.pumpAndSettle();
        expect(find.text('second body'), findsOneWidget);
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(shown.events, isEmpty);
        expect(shown.guardHeard, 1);
      });

      testWidgets('a pop that only removes a local history entry keeps the '
          'pages of the route', (tester) async {
        final shown = await _open(tester, type);
        ModalRoute.of(shown.pageContext)!
            .addLocalHistoryEntry(LocalHistoryEntry());

        Navigator.of(shown.pageContext).pop();
        await tester.pumpAndSettle();

        expect(shown.events, isEmpty);
        expect(shown.pages.canPop, isTrue);
        expect(find.text('second body'), findsOneWidget);
        await tester.tap(find.byType(StratumBackButton));
        await tester.pumpAndSettle();
        _expectFirstPageShown(shown);
      });

      testWidgets('a second show call shows the first page', (tester) async {
        final shown = await _open(tester, type);
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        unawaited(
          showModalByType<String>(
            shown.opener,
            type,
            builder: (_) =>
                ModalLayout(body: _First(shown: shown, guarded: false)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('first body'), findsOneWidget);
        expect(find.text('second body'), findsNothing);
      });

      testWidgets('ModalRoute.of a pushed page is the route of the first '
          'page', (tester) async {
        final shown = await _open(tester, type);
        final route = ModalRoute.of(shown.pageContext);
        expect(route, isNotNull);
        expect(route, same(ModalRoute.of(shown.firstPageContext)));
        expect(route!.isCurrent, isTrue);
      });
    });
  }

  testWidgets('the close button closes the whole modal from a page past the '
      'first', (tester) async {
    final semantics = tester.ensureSemantics();
    final shown = await _open(tester, ModalLayoutStyle.modal);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    _expectRouteGone(shown, null);
    semantics.dispose();
  });

  testWidgets('a tap on the handle with dismissOnTapOutside false closes the '
      'whole sheet from a page past the first', (tester) async {
    final shown = await _open(
      tester,
      ModalLayoutStyle.bottomSheet,
      dismissOnTapOutside: false,
    );
    final top = tester.getTopLeft(find.byType(ModalLayout));
    final width = tester.getSize(find.byType(ModalLayout)).width;
    await tester.tapAt(top + Offset(width / 2, 12));
    await tester.pumpAndSettle();
    _expectRouteGone(shown, null);
  });

  testWidgets('a drag that settles the sheet hidden closes the whole sheet '
      'from a page past the first', (tester) async {
    final shown = await _open(tester, ModalLayoutStyle.bottomSheet);
    await tester.fling(find.byType(ModalLayout), const Offset(0, 400), 3000);
    await tester.pumpAndSettle();
    _expectRouteGone(shown, null);
  });

  testWidgets('a drag to hidden returns the sheet to full when a pop scope '
      'in the first page refuses, with the page still shown', (tester) async {
    final shown = await _open(
      tester,
      ModalLayoutStyle.bottomSheet,
      guarded: true,
    );
    final top = tester.getTopLeft(find.byType(ModalLayout)).dy;
    await tester.fling(find.byType(ModalLayout), const Offset(0, 400), 3000);
    await tester.pumpAndSettle();
    expect(find.text('second body'), findsOneWidget);
    expect(find.byType(ModalLayout), findsOneWidget);
    expect(tester.getTopLeft(find.byType(ModalLayout)).dy, closeTo(top, 1));
    expect(shown.events, isEmpty);
    expect(shown.guardHeard, greaterThanOrEqualTo(1));
  });

  testWidgets('a tap on the scrim keeps a page past the first when a pop scope '
      'in the first page refuses', (tester) async {
    final shown = await _open(
      tester,
      ModalLayoutStyle.bottomSheet,
      guarded: true,
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('second body'), findsOneWidget);
    expect(find.byType(ModalLayout), findsOneWidget);
    expect(shown.events, isEmpty);
    expect(shown.guardHeard, 1);
  });

  testWidgets('two whole closes waiting on an async guard each decide on '
      'their own answer', (tester) async {
    final answers = <Completer<bool>>[];
    final shown = await _open(
      tester,
      ModalLayoutStyle.bottomSheet,
      willPop: () {
        final answer = Completer<bool>();
        answers.add(answer);
        return answer.future;
      },
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.tapAt(const Offset(6, 6));
    await tester.pump();
    expect(answers, hasLength(2));

    answers[0].complete(false);
    await tester.pump();
    expect(find.text('second body'), findsOneWidget);

    answers[1].complete(true);
    await tester.pumpAndSettle();
    _expectRouteGone(shown, null);
  });
}
