import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/loading_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_content.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert_modal/stratum_alert_modal_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_content_spec.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Navigator, ThemeMode;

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
  Widget Function(Widget app)? aboveApp,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final shown = _Shown();
  late BuildContext home;
  final wrap = aboveApp ?? (app) => app;
  await tester.pumpWidget(
    wrap(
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

const _loadingCalls = <(String, ModalLayoutType, Size)>[
  ('sheet', ModalLayoutType.bottomSheet, _phone),
  ('float', ModalLayoutType.floating, _phone),
  ('center', ModalLayoutType.modal, _wide),
];

/// An alert with a button in each slot, loading while [loading] holds; the
/// secondary button shows while [hasSecondary] holds.
Widget _busyAlert(
  ValueNotifier<bool> loading, {
  VoidCallback? onPress,
  ValueNotifier<bool>? hasSecondary,
  bool dismissOnTapOutside = false,
}) => ListenableBuilder(
  listenable: Listenable.merge([loading, ?hasSecondary]),
  builder: (_, _) => StratumAlertModal(
    title: 'Delete this file?',
    description: 'You cannot undo this.',
    primaryButton: StratumButton(label: 'Delete', onPressed: onPress ?? () {}),
    secondaryButton: hasSecondary?.value ?? true
        ? StratumButton(label: 'Cancel', onPressed: onPress ?? () {})
        : null,
    dismissOnTapOutside: dismissOnTapOutside,
    loading: loading.value,
  ),
);

ValueNotifier<bool> _flag({bool value = false}) {
  final flag = ValueNotifier(value);
  addTearDown(flag.dispose);
  return flag;
}

/// Pumps through the loading layer's fade, since its spinner never settles.
Future<void> _pumpLoading(WidgetTester tester) async {
  for (var frame = 0; frame < 4; frame++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> _setLoading(
  WidgetTester tester,
  ValueNotifier<bool> loading,
) async {
  loading.value = true;
  await _pumpLoading(tester);
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await _pumpLoading(tester);
}

Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _pumpLoading(tester);
}

Future<void> _tapAt(WidgetTester tester, Offset point) async {
  await tester.tapAt(point);
  await _pumpLoading(tester);
}

/// The label of the button that holds the focus; null off a button.
String? _focusedButton() => FocusManager.instance.primaryFocus?.context
    ?.findAncestorWidgetOfExactType<StratumButton>()
    ?.label;

StratumButton _button(
  String label, {
  VoidCallback? onPressed,
  bool isDestructive = false,
}) => StratumButton(
  label: label,
  style: isDestructive ? StratumButtonStyle.destructive : null,
  onPressed: onPressed ?? () {},
);

/// Tabs to the button labelled [label].
Future<void> _tabTo(WidgetTester tester, String label) async {
  for (var stop = 0; stop < 10 && _focusedButton() != label; stop++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }
  expect(_focusedButton(), label);
}

/// Opens a dialog with one button over the open modal.
Future<void> _openDialog(WidgetTester tester) => showModalByType<void>(
  tester.element(find.byType(ModalLayout)),
  ModalLayoutType.modal,
  builder: (_) => StratumAlertModal(
    title: 'Could not delete the file',
    description: 'Try again.',
    primaryButton: _button('OK'),
  ),
);

Future<void> _closeDialog(WidgetTester tester) async {
  Navigator.of(tester.element(find.text('OK'))).pop();
  await tester.pumpAndSettle();
}

/// The page stack of the open modal layout.
ModalPages _pages(WidgetTester tester) => ModalPages.of(
  find
      .descendant(
        of: find.byType(ModalLayout),
        matching: find.byType(StratumButton, skipOffstage: false),
        skipOffstage: false,
      )
      .evaluate()
      .first,
);

/// The loading layer's elements, from the slot the route gives it down.
Set<Element> _loadingSlot(WidgetTester tester) {
  final layer = find.byType(LoadingLayer).evaluate().firstOrNull;
  if (layer == null) return const {};
  final slot = {layer};
  layer.visitAncestorElements((element) {
    if (element is MultiChildRenderObjectElement) return false;
    slot.add(element);
    return true;
  });
  void addAll(Element element) {
    slot.add(element);
    element.visitChildren(addAll);
  }

  layer.visitChildren(addAll);
  return slot;
}

/// The labels of every node a screen reader can read or act on.
List<String> _readable() => [
  for (final node in find.semantics.byPredicate((node) {
    final data = node.getSemanticsData();
    return data.label.isNotEmpty || data.actions != 0;
  }).evaluate())
    node.getSemanticsData().label,
];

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

      testWidgets('pointer and drag: a tap on the handle closes the sheet as '
          'a drag down does, while a tap outside does nothing', (tester) async {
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

  for (final (name, type, size) in _loadingCalls) {
    group('$name call while loading', () {
      testWidgets('runs nothing for a finger already down on a button when '
          'loading starts', (tester) async {
        final loading = _flag();
        var presses = 0;
        final shown = await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading, onPress: () => presses++),
        );
        final finger = await tester.startGesture(
          tester.getCenter(find.text('Cancel')),
        );

        await _setLoading(tester, loading);
        await finger.up();
        await _pumpLoading(tester);

        expect(presses, 0);
        _expectOpen(shown);
      });

      testWidgets('asks no will-pop callback while loading', (tester) async {
        final loading = _flag();
        var asked = 0;
        final shown = await _open(
          tester,
          type: type,
          size: size,
          // The deprecated guard the route still honors.
          // ignore: deprecated_member_use
          builder: (_) => WillPopScope(
            onWillPop: () async {
              asked++;
              return true;
            },
            child: _busyAlert(loading),
          ),
        );
        await _setLoading(tester, loading);

        await _key(tester, LogicalKeyboardKey.escape);
        await _systemBack(tester);

        expect(asked, 0);
        _expectOpen(shown);
      });

      testWidgets('leaves a volume key to the device while loading', (
        tester,
      ) async {
        final loading = _flag();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading),
        );
        await _setLoading(tester, loading);

        expect(
          await tester.sendKeyEvent(LogicalKeyboardKey.audioVolumeUp),
          isFalse,
        );
        expect(await tester.sendKeyEvent(LogicalKeyboardKey.keyA), isTrue);
      });

      testWidgets('covers the whole window, scrim included', (tester) async {
        final loading = _flag();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading),
        );

        await _setLoading(tester, loading);

        expect(tester.getRect(find.byType(LoadingLayer)), Offset.zero & size);
      });

      testWidgets('ignores a tap, a drag, Esc, back, and the close button '
          'while loading', (tester) async {
        final loading = _flag();
        var presses = 0;
        final shown = await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(
            loading,
            onPress: () => presses++,
            dismissOnTapOutside: true,
          ),
        );
        final layout = tester.getRect(find.byType(ModalLayout));
        final button = tester.getCenter(find.text('Delete'));
        final close = type == ModalLayoutType.modal
            ? tester.getCenter(find.byIcon(PhosphorIconsRegular.x))
            : null;
        await _setLoading(tester, loading);

        await _tapAt(tester, button);
        await _tapAt(tester, const Offset(5, 5));
        await tester.dragFrom(layout.center, const Offset(0, 600));
        await _pumpLoading(tester);
        await _key(tester, LogicalKeyboardKey.escape);
        await _systemBack(tester);
        if (close != null) await _tapAt(tester, close);

        expect(presses, 0);
        _expectOpen(shown);
        expect(tester.getRect(find.byType(ModalLayout)), layout);
      });

      testWidgets('offers a screen reader nothing but the loading label', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final loading = _flag();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading, dismissOnTapOutside: true),
        );

        await _setLoading(tester, loading);

        final labels = builtInLabelsOf(
          tester.element(find.byType(ModalLayout)),
        );
        expect(_readable(), unorderedEquals([_alertName, labels.loadingLabel]));
        expect(find.semantics.byAction(SemanticsAction.dismiss), findsNothing);
        handle.dispose();
      });

      testWidgets('keeps a pushed page while loading', (tester) async {
        final loading = _flag();
        final shown = await _open(
          tester,
          type: type,
          size: size,
          builder: _firstPage,
        );
        unawaited(
          ModalPages.of(
            tester.element(find.text('First page')),
          ).push<void>(ModalPage(title: 'Confirm', body: _busyAlert(loading))),
        );
        await tester.pumpAndSettle();
        final back = tester.getCenter(find.byType(StratumBackButton));
        await _setLoading(tester, loading);

        await _key(tester, LogicalKeyboardKey.escape);
        await _systemBack(tester);
        await _tapAt(tester, back);

        expect(find.text('Delete this file?'), findsOneWidget);
        _expectOpen(shown);

        loading.value = false;
        await tester.pumpAndSettle();
        await _esc(tester);

        expect(find.text('First page'), findsOneWidget);
        expect(find.text('Delete this file?'), findsNothing);
        _expectOpen(shown);
      });

      testWidgets('closes when the app pops it while loading', (tester) async {
        final loading = _flag();
        late BuildContext inside;
        final shown = await _open(
          tester,
          type: type,
          size: size,
          builder: (context) {
            inside = context;
            return _busyAlert(loading);
          },
        );
        await _setLoading(tester, loading);

        Navigator.of(inside).pop('done');
        await tester.pumpAndSettle();

        expect(find.byType(ModalLayout), findsNothing);
        expect(shown.result, 'done');
      });

      testWidgets('runs no shortcut while loading', (tester) async {
        final loading = _flag();
        var presses = 0;
        var ran = 0;
        Widget scoped(String character, Widget child) => StratumShortcutScope(
          shortcuts: [
            StratumKeyboardShortcut(
              id: character,
              keys: [StratumKey.character(character)],
              onInvoked: () => ran++,
            ),
          ],
          child: child,
        );
        final shown = await _open(
          tester,
          type: type,
          size: size,
          aboveApp: (app) => scoped('p', app),
          builder: (_) =>
              scoped('k', _busyAlert(loading, onPress: () => presses++)),
        );
        expect(_focusedButton(), 'Delete');
        await _setLoading(tester, loading);

        await _key(tester, LogicalKeyboardKey.keyP);
        await _key(tester, LogicalKeyboardKey.keyK);
        await _key(tester, LogicalKeyboardKey.space);

        expect(ran, 0);
        expect(presses, 0);
        _expectOpen(shown);

        loading.value = false;
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        expect(ran, 2);
      });

      testWidgets('gives focus back to the control that held it', (
        tester,
      ) async {
        final loading = _flag();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading),
        );
        while (_focusedButton() != 'Cancel') {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }

        await _setLoading(tester, loading);
        expect(_focusedButton(), isNull);
        loading.value = false;
        await tester.pumpAndSettle();

        expect(_focusedButton(), 'Cancel');
      });

      testWidgets('focuses inside the alert when that control is gone', (
        tester,
      ) async {
        final loading = _flag();
        final hasSecondary = _flag(value: true);
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading, hasSecondary: hasSecondary),
        );
        while (_focusedButton() != 'Cancel') {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        await _setLoading(tester, loading);

        hasSecondary.value = false;
        await _pumpLoading(tester);
        loading.value = false;
        await tester.pumpAndSettle();

        expect(_focusedButton(), 'Delete');
      });

      testWidgets('places first focus once loading ends when it was on from '
          'the start', (tester) async {
        final loading = _flag(value: true);
        var presses = 0;
        final shown = await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading, onPress: () => presses++),
          settle: false,
        );
        await _pumpLoading(tester);
        expect(_focusedButton(), isNull);
        await _tapAt(tester, tester.getCenter(find.text('Delete')));
        await _key(tester, LogicalKeyboardKey.escape);
        expect(presses, 0);
        _expectOpen(shown);

        loading.value = false;
        await tester.pumpAndSettle();

        expect(_focusedButton(), 'Delete');
      });

      testWidgets('tells no pop scope about a press while loading', (
        tester,
      ) async {
        final loading = _flag();
        var told = 0;
        final shown = await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => PopScope<Object?>(
            onPopInvokedWithResult: (_, _) => told++,
            child: _busyAlert(loading, dismissOnTapOutside: true),
          ),
        );
        final layout = tester.getRect(find.byType(ModalLayout));
        final way = type == ModalLayoutType.modal
            ? tester.getCenter(find.byIcon(PhosphorIconsRegular.x))
            : Offset(layout.center.dx, layout.top + 12);
        await _setLoading(tester, loading);

        await _key(tester, LogicalKeyboardKey.escape);
        await _systemBack(tester);
        await _tapAt(tester, way);
        await _tapAt(tester, const Offset(5, 5));

        expect(told, 0);
        _expectOpen(shown);
      });
    });
  }

  for (final (name, type, size) in _loadingCalls) {
    testWidgets('builds, lays out, and paints no loading layer in the $name '
        'call while nothing loads', (tester) async {
      final loading = _flag();
      var builds = 0;
      debugOnRebuildDirtyWidget = (element, _) {
        if (_loadingSlot(tester).contains(element)) builds++;
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      Future<void> pumpFrames() async {
        for (var frame = 0; frame < 5; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
      }

      await _open(
        tester,
        type: type,
        size: size,
        builder: (_) => _busyAlert(loading),
        settle: false,
      );
      await tester.pump();
      builds = 0;
      await pumpFrames();
      final opening = builds;
      await tester.pumpAndSettle();
      final slot = _loadingSlot(tester).whereType<RenderObjectElement>();
      final drawn = [for (final element in slot) element.renderObject];
      builds = 0;
      Navigator.of(tester.element(find.byType(ModalLayout))).pop();
      await tester.pump();
      await pumpFrames();
      final closing = builds;
      debugOnRebuildDirtyWidget = null;

      expect((opening, closing), (0, 0));
      expect(drawn, [isA<RenderConstrainedBox>()]);
    });
  }

  for (final (name, type, size) in _loadingCalls) {
    group('$name call: focus around loading', () {
      for (final (position, isDestructive, expected) in [
        (StratumAlertModalActionsPosition.start, true, 'Keep'),
        (StratumAlertModalActionsPosition.fullWidth, false, 'Remove'),
      ]) {
        testWidgets('starts a new alert that replaces a loading one on '
            '$expected', (tester) async {
          final loading = _flag();
          final isNew = _flag();
          await _open(
            tester,
            type: type,
            size: size,
            builder: (_) => ValueListenableBuilder(
              valueListenable: isNew,
              builder: (_, value, _) => value
                  ? StratumAlertModal(
                      key: const ValueKey('new'),
                      title: 'Delete the copy too?',
                      description: 'You cannot undo this.',
                      actionsPosition: position,
                      primaryButton: _button(
                        'Remove',
                        isDestructive: isDestructive,
                      ),
                      secondaryButton: _button('Keep'),
                    )
                  : _busyAlert(loading),
            ),
          );
          await _setLoading(tester, loading);
          expect(_focusedButton(), isNull);

          isNew.value = true;
          await tester.pumpAndSettle();

          expect(_focusedButton(), expected);
        });
      }

      for (final ends in [true, false]) {
        testWidgets('starts an alert page pushed over a loading alert by rank '
            'when loading ${ends ? 'ends with it' : 'stays on'}', (
          tester,
        ) async {
          final loading = _flag();
          await _open(
            tester,
            type: type,
            size: size,
            builder: (_) => _busyAlert(loading),
          );
          await _setLoading(tester, loading);

          if (ends) loading.value = false;
          unawaited(
            _pages(tester).push<void>(
              ModalPage(
                title: 'Confirm',
                body: StratumAlertModal(
                  title: 'Delete the copy too?',
                  description: 'You cannot undo this.',
                  primaryButton: _button('Remove'),
                  secondaryButton: _button('Keep'),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(_focusedButton(), 'Remove');
        });
      }

      testWidgets('starts a result page pushed as loading ends on its first '
          'stop, and gives the focus back to the pusher after it', (
        tester,
      ) async {
        final loading = _flag();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading),
        );
        expect(_focusedButton(), 'Delete');
        await _setLoading(tester, loading);

        loading.value = false;
        unawaited(
          _pages(tester)
              .push<void>(ModalPage(title: 'Done', body: _button('Result'))),
        );
        await tester.pumpAndSettle();
        expect(_focusedButton(), 'Result');

        _pages(tester).pop<void>();
        await tester.pumpAndSettle();

        expect(_focusedButton(), 'Delete');
      });

      for (final ends in [false, true]) {
        testWidgets('gives the focus back to the pusher when the app pops an '
            'alert page ${ends ? 'as loading ends' : 'while loading'}', (
          tester,
        ) async {
          final loading = _flag();
          await _open(
            tester,
            type: type,
            size: size,
            builder: (_) => ModalLayout(
              body: RowLayout(children: [_button('One'), _button('Two')]),
            ),
          );
          await _tabTo(tester, 'Two');
          unawaited(
            _pages(tester).push<void>(
              ModalPage(title: 'Confirm', body: _busyAlert(loading)),
            ),
          );
          await tester.pumpAndSettle();
          expect(_focusedButton(), 'Delete');
          await _setLoading(tester, loading);

          if (ends) loading.value = false;
          _pages(tester).pop<void>();
          await tester.pumpAndSettle();

          expect(_focusedButton(), 'Two');
        });
      }

      for (final removes in [false, true]) {
        testWidgets('gives focus back to a button the app '
            '${removes ? 'removes' : 'disables'} only while loading', (
          tester,
        ) async {
          final loading = _flag();
          await _open(
            tester,
            type: type,
            size: size,
            builder: (_) => ValueListenableBuilder(
              valueListenable: loading,
              builder: (_, value, _) => StratumAlertModal(
                title: 'Save this file?',
                description: 'It replaces the last copy.',
                primaryButton: _button('Save'),
                secondaryButton: _button('Cancel'),
                tertiaryButton: removes && value
                    ? null
                    : StratumButton(
                        label: 'Save a copy',
                        onPressed: value ? null : () {},
                      ),
                loading: value,
              ),
            ),
          );
          await _tabTo(tester, 'Save a copy');

          await _setLoading(tester, loading);
          loading.value = false;
          await tester.pumpAndSettle();

          expect(_focusedButton(), 'Save a copy');
        });
      }

      testWidgets('gives focus back to a control the app moved it to in the '
          'turn loading starts', (tester) async {
        final loading = _flag();
        final hasPanel = _flag(value: true);
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => ListenableBuilder(
            listenable: Listenable.merge([loading, hasPanel]),
            builder: (_, _) => StratumAlertModal(
              title: 'Move this file?',
              description: 'It leaves this folder.',
              content: RowLayout(
                children: [
                  StratumButton(label: 'Folder', onPressed: () {}),
                  if (hasPanel.value) _button('Inbox'),
                ],
              ),
              primaryButton: _button('Move'),
              loading: loading.value,
            ),
          ),
        );
        await _tabTo(tester, 'Inbox');

        hasPanel.value = false;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => Focus.of(tester.element(find.text('Folder'))).requestFocus(),
        );
        await _setLoading(tester, loading);
        loading.value = false;
        await tester.pumpAndSettle();

        expect(_focusedButton(), 'Folder');
      });

      testWidgets('takes a safe button when the last one left as loading '
          'started, though the destructive one held the focus before it', (
        tester,
      ) async {
        var hasTertiary = true;
        final loading = _flag();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => ValueListenableBuilder(
            valueListenable: loading,
            builder: (_, value, _) => StratumAlertModal(
              title: 'Delete this file?',
              description: 'You cannot undo this.',
              primaryButton: _button('Remove', isDestructive: true),
              secondaryButton: _button('Keep'),
              tertiaryButton: hasTertiary ? _button('Archive') : null,
              loading: value,
            ),
          ),
        );
        for (final label in ['Remove', 'Archive']) {
          Focus.of(tester.element(find.text(label))).requestFocus();
          await tester.pump();
          expect(_focusedButton(), label);
        }

        hasTertiary = false;
        await _setLoading(tester, loading);
        loading.value = false;
        await tester.pumpAndSettle();

        expect(_focusedButton(), 'Keep');
      });

      for (final opensFirst in [false, true]) {
        testWidgets('gives focus back once a dialog opened '
            '${opensFirst ? 'while loading' : 'as loading ends'} closes', (
          tester,
        ) async {
          final loading = _flag();
          await _open(
            tester,
            type: type,
            size: size,
            builder: (_) => _busyAlert(loading),
          );
          await _tabTo(tester, 'Cancel');
          await _setLoading(tester, loading);

          if (opensFirst) {
            unawaited(_openDialog(tester));
            await _pumpLoading(tester);
            loading.value = false;
          } else {
            loading.value = false;
            unawaited(_openDialog(tester));
          }
          await tester.pumpAndSettle();
          expect(_focusedButton(), 'OK');

          await _closeDialog(tester);

          expect(_focusedButton(), 'Cancel');
        });
      }

      testWidgets('gives focus back when the app awaits a dialog and ends '
          'loading as the user closes it', (tester) async {
        final loading = _flag();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading),
        );
        await _tabTo(tester, 'Cancel');
        await _setLoading(tester, loading);
        final closed = _openDialog(tester);
        unawaited(closed.then((_) => loading.value = false));
        await _pumpLoading(tester);
        expect(_focusedButton(), 'OK');

        await _closeDialog(tester);

        expect(loading.value, isFalse);
        expect(_focusedButton(), 'Cancel');
      });

      testWidgets('places first focus when loading ends right after the first '
          'frame', (tester) async {
        final loading = _flag(value: true);
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading),
          settle: false,
        );

        loading.value = false;
        await tester.pumpAndSettle();

        expect(_focusedButton(), 'Delete');
      });

      // Negative: loading ends that many frames before the dialog closes.
      for (final lag in [-2, -1, 0, 1, 2]) {
        testWidgets('gives focus back when loading ends $lag frames after a '
            'dialog on top closes', (tester) async {
          final loading = _flag();
          await _open(
            tester,
            type: type,
            size: size,
            builder: (_) => _busyAlert(loading),
          );
          await _tabTo(tester, 'Cancel');
          await _setLoading(tester, loading);
          unawaited(_openDialog(tester));
          await _pumpLoading(tester);
          expect(_focusedButton(), 'OK');

          void close() => Navigator.of(tester.element(find.text('OK'))).pop();
          void endLoading() => loading.value = false;
          final (first, last) = lag < 0
              ? (endLoading, close)
              : (close, endLoading);
          first();
          for (var frame = 0; frame < lag.abs(); frame++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
          last();
          await tester.pumpAndSettle();

          expect(_focusedButton(), 'Cancel');
        });
      }

      testWidgets('gives focus back to the pusher of a page popped under a '
          'dialog', (tester) async {
        final loading = _flag();
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => ModalLayout(
            body: RowLayout(children: [_button('One'), _button('Two')]),
          ),
        );
        await _tabTo(tester, 'Two');
        final pages = _pages(tester);
        unawaited(
          pages.push<void>(
            ModalPage(title: 'Confirm', body: _busyAlert(loading)),
          ),
        );
        await tester.pumpAndSettle();
        await _setLoading(tester, loading);

        loading.value = false;
        pages.pop<void>();
        unawaited(_openDialog(tester));
        await tester.pumpAndSettle();
        expect(_focusedButton(), 'OK');

        await _closeDialog(tester);

        expect(_focusedButton(), 'Two');
      });

      testWidgets('leaves the opener its focus when the modal goes away under '
          'a dialog', (tester) async {
        final loading = _flag();
        final opener = FocusNode();
        addTearDown(opener.dispose);
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => _busyAlert(loading),
          opener: opener,
        );
        await _setLoading(tester, loading);
        final context = tester.element(find.byType(StratumAlertModal));
        final route = ModalRoute.of(context)!;
        final navigator = Navigator.of(context);
        loading.value = false;
        unawaited(_openDialog(tester));
        await tester.pumpAndSettle();

        navigator.removeRoute(route);
        await tester.pumpAndSettle();
        expect(_focusedButton(), 'OK');
        await _closeDialog(tester);

        expect(opener.hasPrimaryFocus, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('takes a safe button, not the destructive one, when the '
          'button that held the focus left while loading', (tester) async {
        final loading = _flag();
        final hasTertiary = _flag(value: true);
        await _open(
          tester,
          type: type,
          size: size,
          builder: (_) => ListenableBuilder(
            listenable: Listenable.merge([loading, hasTertiary]),
            builder: (_, _) => StratumAlertModal(
              title: 'Delete this file?',
              description: 'You cannot undo this.',
              actionsPosition:
                  StratumAlertModalActionsPosition.fullWidthStacked,
              primaryButton: _button('Delete forever', isDestructive: true),
              secondaryButton: _button('Keep it'),
              tertiaryButton: hasTertiary.value ? _button('Archive') : null,
              loading: loading.value,
            ),
          ),
        );
        await _tabTo(tester, 'Archive');

        await _setLoading(tester, loading);
        hasTertiary.value = false;
        await _pumpLoading(tester);
        loading.value = false;
        await tester.pumpAndSettle();

        expect(_focusedButton(), 'Keep it');
      });
    });
  }

  for (final (name, type) in _sheetCalls) {
    group('$name call while loading', () {
      testWidgets('keeps a sheet in view when loading starts under a finger', (
        tester,
      ) async {
        final loading = _flag();
        final shown = await _open(
          tester,
          type: type,
          size: _phone,
          builder: (_) => _busyAlert(loading),
        );
        final layout = tester.getRect(find.byType(ModalLayout));
        final finger = await tester.startGesture(
          tester.getCenter(find.text('You cannot undo this.')),
        );
        await finger.moveBy(const Offset(0, 40));
        await finger.moveBy(const Offset(0, 60));
        await tester.pump();
        expect(
          tester.getRect(find.byType(ModalLayout)).top,
          greaterThan(layout.top),
        );

        await _setLoading(tester, loading);
        final rest = tester.getRect(find.byType(ModalLayout)).top;
        await finger.moveBy(const Offset(0, 500));
        await tester.pump();
        expect(tester.getRect(find.byType(ModalLayout)).top, rest);
        await finger.up();
        await _pumpLoading(tester);

        _expectOpen(shown);
        expect(
          tester.getRect(find.byType(ModalLayout)).top,
          anyOf(
            moreOrLessEquals(layout.top, epsilon: 1),
            moreOrLessEquals(800 - layout.height / 2, epsilon: 1),
          ),
        );
      });

      for (final (frame, starts) in [
        (16, 'mid way'),
        (250, 'in the frame the settle ends in'),
      ]) {
        testWidgets('brings a sheet flung down back to full height when '
            'loading starts $starts', (tester) async {
          final loading = _flag();
          final shown = await _open(
            tester,
            type: type,
            size: _phone,
            builder: (_) => _busyAlert(loading),
          );
          final layout = tester.getRect(find.byType(ModalLayout));
          await tester.fling(
            find.byType(ModalLayout),
            const Offset(0, 200),
            3000,
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 16));
          final falling = tester.getRect(find.byType(ModalLayout)).top;
          expect(falling, greaterThan(layout.top));
          expect(falling, lessThan(_phone.height));

          loading.value = true;
          var lowest = falling;
          for (var elapsed = 0; elapsed < 500; elapsed += frame) {
            await tester.pump(Duration(milliseconds: frame));
            final top = tester.getRect(find.byType(ModalLayout)).top;
            if (top > lowest) lowest = top;
          }
          await _pumpLoading(tester);

          _expectOpen(shown);
          // A settle that ended in one long frame had already left the window.
          if (frame == 16) expect(lowest, lessThan(_phone.height));
          expect(
            tester.getRect(find.byType(ModalLayout)).top,
            moreOrLessEquals(layout.top, epsilon: 1),
          );
        });
      }

      testWidgets('leaves a half-height sheet where it rests while loading', (
        tester,
      ) async {
        final loading = _flag();
        final shown = await _open(
          tester,
          type: type,
          size: _phone,
          builder: (_) => _busyAlert(loading),
          dismissOnDrag: false,
        );
        await _dragDown(tester);
        final half = tester.getRect(find.byType(ModalLayout));
        expect(half.top, moreOrLessEquals(800 - half.height / 2, epsilon: 1));
        await _setLoading(tester, loading);

        await tester.dragFrom(
          Offset(half.center.dx, half.top + 60),
          const Offset(0, -300),
        );
        await _pumpLoading(tester);
        await _tapAt(tester, Offset(half.center.dx, half.top + 12));

        expect(tester.getRect(find.byType(ModalLayout)), half);
        _expectOpen(shown);
      });
    });
  }
}
