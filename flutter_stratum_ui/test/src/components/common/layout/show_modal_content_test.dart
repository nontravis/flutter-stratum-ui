import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_content.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_content_spec.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';
import 'show_modal_by_type.dart';

const _phone = Size(400, 800);
const _wide = Size(1000, 800);

/// The four show calls, the adaptive one at both of its looks.
const _calls = <(String, ModalLayoutType?, Size)>[
  ('auto at 400 px', null, _phone),
  ('auto at 1000 px', null, _wide),
  ('sheet', ModalLayoutType.bottomSheet, _phone),
  ('float', ModalLayoutType.floating, _phone),
  ('center', ModalLayoutType.modal, _wide),
];

const _sheetCalls = <(String, ModalLayoutType)>[
  ('sheet', ModalLayoutType.bottomSheet),
  ('float', ModalLayoutType.floating),
];

/// A modal opened over a page whose one button fills it.
class _Shown {
  int pageTaps = 0;
  int results = 0;
  Object? result = 'open';

  bool get isClosed => results > 0;
}

Widget _alert({
  bool dismissOnTapOutside = false,
  double? contentHeight,
  VoidCallback? onPrimary,
}) => StratumAlertModal(
  title: 'Delete this file?',
  description: 'You cannot undo this.',
  primaryButton: onPrimary == null
      ? null
      : StratumButton(label: 'Delete', onPressed: onPrimary),
  dismissOnTapOutside: dismissOnTapOutside,
  content: contentHeight == null ? null : SizedBox(height: contentHeight),
);

Future<_Shown> _open(
  WidgetTester tester, {
  required ModalLayoutType? type,
  required Size size,
  required WidgetBuilder builder,
  bool dismissOnTapOutside = true,
  bool dismissOnDrag = true,
  String? semanticsLabel,
  bool settle = true,
  StratumThemeSet? themes,
  VoidCallback? beforeOpen,
  FocusNode? opener,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final shown = _Shown();
  late BuildContext home;
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => StratumThemeApplication(
        themes: themes ?? defaultThemeSet,
        themeMode: ThemeMode.light,
        child: ModalPageHeaderScope(
          builder: buildModalPageHeader,
          child: child!,
        ),
      ),
      home: Focus(
        focusNode: opener,
        child: Builder(
          builder: (context) {
            home = context;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => shown.pageTaps++,
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    ),
  );
  if (opener != null) {
    opener.requestFocus();
    await tester.pump();
  }
  beforeOpen?.call();
  unawaited(
    showModalByType<Object?>(
      home,
      type,
      builder: builder,
      dismissOnTapOutside: dismissOnTapOutside,
      dismissOnDrag: dismissOnDrag,
      semanticsLabel: semanticsLabel,
    ).then((value) {
      shown.results++;
      shown.result = value;
    }),
  );
  await (settle ? tester.pumpAndSettle() : tester.pump());
  return shown;
}

Future<void> _tapOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(5, 5));
  await tester.pumpAndSettle();
}

Future<void> _tapHandle(WidgetTester tester) async {
  final layout = tester.getRect(find.byType(ModalLayout));
  await tester.tapAt(Offset(layout.center.dx, layout.top + 12));
  await tester.pumpAndSettle();
}

Future<void> _esc(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _dragDown(WidgetTester tester) async {
  await tester.fling(find.byType(ModalLayout), const Offset(0, 600), 3000);
  await tester.pumpAndSettle();
}

void _expectClosedWithNull(_Shown shown) {
  expect(find.byType(ModalLayout), findsNothing);
  expect(shown.results, 1);
  expect(shown.result, isNull);
  expect(shown.pageTaps, 0);
}

void _expectOpen(_Shown shown) {
  expect(find.byType(ModalLayout), findsOneWidget);
  expect(shown.isClosed, isFalse);
  expect(shown.pageTaps, 0);
}

/// Pushes a page whose body is an alert over the plain first page.
Future<void> _pushAlertPage(WidgetTester tester) async {
  unawaited(
    ModalPages.of(tester.element(find.text('First page')))
        .push<void>(ModalPage(title: 'Confirm', body: _alert())),
  );
  await tester.pumpAndSettle();
  expect(find.text('Delete this file?'), findsOneWidget);
}

Widget _firstPage(BuildContext context) =>
    const ModalLayout(body: Text('First page'));

const _alertName = 'Delete this file?, You cannot undo this.';

/// The data of the nodes that scope and name a route, outermost first.
List<SemanticsData> _namedScreens() => [
  for (final node in find.semantics.byPredicate((node) {
    final flags = node.getSemanticsData().flagsCollection;
    return flags.scopesRoute && flags.namesRoute;
  }).evaluate())
    node.getSemanticsData(),
];

void _expectName(SemanticsData node, String label, SemanticsRole role) {
  expect(node.label, label);
  expect(node.role, role);
}

String _builtInLabel(WidgetTester tester, ModalLayoutType? type, Size size) {
  final labels = builtInLabelsOf(tester.element(find.byType(ModalLayout)));
  final isCentered =
      type == ModalLayoutType.modal || (type == null && size == _wide);
  return isCentered ? labels.dialogLabel : labels.sheetLabel;
}

void main() {
  for (final (name, type, size) in _calls) {
    group('$name call', () {
      testWidgets('keeps an alert open on a tap outside', (tester) async {
        final shown = await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _alert(),
        );

        await _tapOutside(tester);

        expect(find.byType(StratumAlertModal), findsOneWidget);
        _expectOpen(shown);
      });

      testWidgets('closes with null on a tap outside only when the alert and '
          'the call both allow it', (tester) async {
        for (final (alert, call) in [
          (false, false),
          (false, true),
          (true, false),
          (true, true),
        ]) {
          final shown = await _open(
            tester,
            type: type,
            size: size,
            builder: (_) => _alert(dismissOnTapOutside: alert),
            dismissOnTapOutside: call,
          );

          await _tapOutside(tester);

          if (alert && call) {
            _expectClosedWithNull(shown);
          } else {
            _expectOpen(shown);
          }
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });

      testWidgets('closes with null on Esc, back, and the close button', (
        tester,
      ) async {
        // Only a centered modal draws the button; a sheet takes Esc instead.
        final isCentered =
            type == ModalLayoutType.modal || (type == null && size == _wide);
        Future<void> close(WidgetTester tester) async {
          if (!isCentered) return _esc(tester);
          expect(find.byIcon(PhosphorIconsRegular.x), findsOneWidget);
          await tester.tap(find.byIcon(PhosphorIconsRegular.x));
          await tester.pumpAndSettle();
        }

        for (final act in [_esc, _back, close]) {
          var primaryPresses = 0;
          final shown = await _open(
            tester,
            type: type,
            size: size,
            builder: (_) => _alert(onPrimary: () => primaryPresses++),
          );

          await act(tester);

          _expectClosedWithNull(shown);
          expect(primaryPresses, 0);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    });
  }

  for (final (name, type) in _sheetCalls) {
    group('$name call', () {
      testWidgets('closes with null on a drag down of the sheet', (
        tester,
      ) async {
        final shown = await _open(
          tester,
          type: type,
          size: _phone,
          builder: (_) => _alert(),
        );

        await _dragDown(tester);

        _expectClosedWithNull(shown);
      });

      testWidgets('closes with null on a tap on the handle while a tap '
          'outside does nothing', (tester) async {
        final shown = await _open(
          tester,
          type: type,
          size: _phone,
          builder: (_) => _alert(),
        );
        await _tapOutside(tester);
        _expectOpen(shown);

        await _tapHandle(tester);

        _expectClosedWithNull(shown);
      });

      testWidgets('stays open at half height when the call turns drag '
          'dismissal off', (tester) async {
        final shown = await _open(
          tester,
          type: type,
          size: _phone,
          builder: (_) => _alert(),
          dismissOnDrag: false,
        );

        await _dragDown(tester);

        final layout = tester.getRect(find.byType(ModalLayout));
        expect(
          layout.top,
          moreOrLessEquals(800 - layout.height / 2, epsilon: 1),
        );
        await _tapHandle(tester);
        _expectOpen(shown);

        await _esc(tester);
        _expectClosedWithNull(shown);
      });
    });
  }

  for (final (name, type, size) in _calls) {
    testWidgets('puts focus back on the opener after each way of closing the '
        '$name call', (tester) async {
      final isCentered =
          type == ModalLayoutType.modal || (type == null && size == _wide);
      Future<void> close(WidgetTester tester) async {
        await tester.tap(find.byIcon(PhosphorIconsRegular.x));
        await tester.pumpAndSettle();
      }

      for (final act in [
        _esc,
        _back,
        _tapOutside,
        if (isCentered) close else ...[_dragDown, _tapHandle],
      ]) {
        final opener = FocusNode();
        addTearDown(opener.dispose);
        await _open(
          tester,
          type: type,
          size: size,
          // A tap on the handle closes only while a tap outside does nothing.
          builder: (_) =>
              _alert(dismissOnTapOutside: act != _tapHandle, onPrimary: () {}),
          opener: opener,
        );
        expect(
          FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<StratumButton>()
              ?.label,
          'Delete',
        );

        await act(tester);

        expect(find.byType(ModalLayout), findsNothing);
        expect(opener.hasPrimaryFocus, isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }

  testWidgets('closes on a tap on the handle once no scrim is left to tap', (
    tester,
  ) async {
    for (final (height, closes) in [(1200.0, true), (48.0, false)]) {
      final shown = await _open(
        tester,
        type: ModalLayoutType.bottomSheet,
        size: _phone,
        builder: (_) =>
            _alert(dismissOnTapOutside: true, contentHeight: height),
      );

      await _tapHandle(tester);

      if (closes) {
        _expectClosedWithNull(shown);
      } else {
        _expectOpen(shown);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  for (final (name, type, size) in _calls) {
    group('$name call', () {
      testWidgets('leaves only its page on Esc and back', (tester) async {
        for (final leave in [_esc, _back]) {
          final shown = await _open(
            tester,
            type: type,
            size: size,
            builder: _firstPage,
          );
          await _pushAlertPage(tester);
          await _tapOutside(tester);
          expect(find.text('Delete this file?'), findsOneWidget);
          _expectOpen(shown);

          await leave(tester);

          expect(find.text('First page'), findsOneWidget);
          expect(find.text('Delete this file?'), findsNothing);
          _expectOpen(shown);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });

      testWidgets('gives the tap outside back once its page is left', (
        tester,
      ) async {
        final shown = await _open(
          tester,
          type: type,
          size: size,
          builder: _firstPage,
        );
        await _pushAlertPage(tester);
        await _esc(tester);

        await _tapOutside(tester);

        _expectClosedWithNull(shown);
      });

      testWidgets('keeps the closing rules of a modal with no alert', (
        tester,
      ) async {
        final plain = await _open(
          tester,
          type: type,
          size: size,
          builder: _firstPage,
        );
        await _tapOutside(tester);
        _expectClosedWithNull(plain);
        await tester.pumpWidget(const SizedBox.shrink());

        final hasAlert = ValueNotifier(true);
        addTearDown(hasAlert.dispose);
        final shown = await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => ModalLayout(
            body: ValueListenableBuilder(
              valueListenable: hasAlert,
              builder: (_, value, _) =>
                  value ? _alert() : const Text('First page'),
            ),
          ),
        );
        await _tapOutside(tester);
        _expectOpen(shown);
        hasAlert.value = false;
        await tester.pumpAndSettle();

        await _tapOutside(tester);

        _expectClosedWithNull(shown);
      });
    });
  }

  testWidgets('keeps the first alert open after a page with a second alert is '
      'left', (tester) async {
    final shown = await _open(
      tester,
      type: ModalLayoutType.bottomSheet,
      size: _phone,
      builder: (_) => const StratumAlertModal(
        title: 'First',
        description: 'You cannot undo this.',
      ),
    );
    unawaited(
      ModalPages.of(tester.element(find.text('First')))
          .push<void>(ModalPage(title: 'Confirm', body: _alert())),
    );
    await tester.pumpAndSettle();
    await _esc(tester);

    await _tapOutside(tester);

    _expectOpen(shown);
  });

  testWidgets("follows the alert's switch while the modal is open", (
    tester,
  ) async {
    final allows = ValueNotifier(false);
    addTearDown(allows.dispose);
    final shown = await _open(
      tester,
      type: ModalLayoutType.modal,
      size: _wide,
      builder: (_) => ValueListenableBuilder(
        valueListenable: allows,
        builder: (_, value, _) => _alert(dismissOnTapOutside: value),
      ),
    );
    await _tapOutside(tester);
    _expectOpen(shown);

    allows.value = true;
    await tester.pumpAndSettle();
    await _tapOutside(tester);

    _expectClosedWithNull(shown);
  });

  testWidgets('takes the dialog role for content that is not an alert', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final content = ModalContentController();
    addTearDown(content.dispose);
    content.attach(content, const ModalContentSpec(name: 'Rename file'));

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ModalRouteSemantics(
          label: null,
          fallbackLabel: 'Dialog',
          content: content,
          child: const SizedBox.expand(),
        ),
      ),
    );

    _expectName(_namedScreens().single, 'Rename file', SemanticsRole.dialog);
    handle.dispose();
  });

  for (final (name, type, size) in _calls) {
    group('$name call', () {
      testWidgets('names the dialog by its title and description in its first '
          'frame', (tester) async {
        final handle = tester.ensureSemantics();
        SemanticsData? first;
        void keepFirst() => first ??= _namedScreens().firstOrNull;
        late SemanticsOwner semantics;
        // With no fade, the first frame already holds the route node, so no
        // later rebuild can name it in time.
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _alert(),
          themes: StratumThemeSet(light: motionTheme(normal: Duration.zero)),
          beforeOpen: () {
            semantics = tester.binding.renderViews.single.owner!.semanticsOwner!
              ..addListener(keepFirst);
          },
          settle: false,
        );
        semantics.removeListener(keepFirst);

        _expectName(first!, _alertName, SemanticsRole.alertDialog);
        await tester.pumpAndSettle();
        handle.dispose();
      });

      testWidgets('reads the label passed to the show call in place of the '
          'title', (tester) async {
        final handle = tester.ensureSemantics();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _alert(),
          semanticsLabel: 'Confirm delete',
        );

        _expectName(
          _namedScreens().single,
          'Confirm delete, You cannot undo this.',
          SemanticsRole.alertDialog,
        );
        handle.dispose();
      });

      testWidgets('names the dialog when passed content hides the title', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _alert(contentHeight: 48),
        );

        expect(find.text('Delete this file?'), findsNothing);
        _expectName(
          _namedScreens().single,
          _alertName,
          SemanticsRole.alertDialog,
        );
        handle.dispose();
      });

      testWidgets("takes the alert's name while its page shows and gives it "
          'back after', (tester) async {
        final handle = tester.ensureSemantics();
        await _open(tester, type: type, size: size, builder: _firstPage);

        await _pushAlertPage(tester);

        final screens = _namedScreens();
        expect(screens, hasLength(2));
        _expectName(screens.first, _alertName, SemanticsRole.alertDialog);
        _expectName(screens.last, 'Confirm', SemanticsRole.none);

        await _esc(tester);

        _expectName(
          _namedScreens().single,
          _builtInLabel(tester, type, size),
          SemanticsRole.none,
        );
        handle.dispose();
      });

      testWidgets('keeps the built-in label and no role with no alert inside', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _open(tester, type: type, size: size, builder: _firstPage);

        _expectName(
          _namedScreens().single,
          _builtInLabel(tester, type, size),
          SemanticsRole.none,
        );
        handle.dispose();
      });
    });
  }
}
