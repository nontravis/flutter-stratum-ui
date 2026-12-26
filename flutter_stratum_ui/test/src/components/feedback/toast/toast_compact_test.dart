import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_stack.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/toast_surface.dart';

// How the host closes, announces, and focuses a compact notice. A busy one
// draws an arc that never stops, so these tests pump by duration.

const _message = 'Copied';

/// A phone-sized test view, logical pixels, reset after the test.
void _view(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [home] under the theme and the toast host, whose notices [builder] draws
/// when set.
Widget _app(
  Widget home, {
  StratumToastBuilder? builder,
  double? screenRadius,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  builder: (context, child) {
    final app = StratumThemeApplication(
      themes: StratumThemeSet(light: fakeTheme),
      themeMode: ThemeMode.light,
      child: Directionality(
        textDirection: direction,
        child: StratumToastHost(builder: builder, child: child!),
      ),
    );
    if (screenRadius == null) return app;
    final data = MediaQuery.of(context);
    return MediaQuery(
      data: MediaQueryData(
        size: data.size,
        devicePixelRatio: data.devicePixelRatio,
        displayCornerRadii: BorderRadius.circular(screenRadius),
      ),
      child: app,
    );
  },
  home: Scaffold(body: Center(child: home)),
);

/// Holds that every corner of the one notice is half its height.
void _expectHalfCircleEnds(WidgetTester tester) {
  final height = tester.getSize(find.byType(StratumToastPlainLook)).height;
  final corners = toastSurfaceStyle(
    tester,
    _message,
  ).borderRadius!.resolve(TextDirection.ltr);
  for (final corner in [
    corners.topLeft,
    corners.topRight,
    corners.bottomLeft,
    corners.bottomRight,
  ]) {
    expect(corner.x, closeTo(height / 2, 0.5));
  }
}

/// A button labeled [label] whose tap runs [show] with its context.
Widget _button(String label, void Function(BuildContext) show) => Builder(
  builder: (c) => TextButton(onPressed: () => show(c), child: Text(label)),
);

/// Runs long enough for any enter, exit, swipe, and resize motion to end.
Future<void> _runMotion(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Taps the `go` button and lets the notice land.
Future<void> _go(WidgetTester tester) async {
  await tester.tap(find.text('go'));
  await _runMotion(tester);
}

/// Runs the screen reader's dismiss action on the one node that carries it.
void _dismiss(WidgetTester tester) {
  final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;
  final carriers = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().hasAction(SemanticsAction.dismiss)) {
      carriers.add(node);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(owner.rootSemanticsNode!);
  expect(carriers, hasLength(1), reason: 'one dismiss action per notice');
  owner.performAction(carriers.single.id, SemanticsAction.dismiss);
}

/// Shows one notice through [show] on a tap of `go`, and returns its
/// controller and the context it was shown from.
Future<(StratumToastController, BuildContext)> _shown(
  WidgetTester tester,
  StratumToastController Function(BuildContext) show, {
  StratumToastBuilder? builder,
}) async {
  late StratumToastController controller;
  late BuildContext context;
  await tester.pumpWidget(
    _app(
      _button('go', (c) {
        context = c;
        controller = show(c);
      }),
      builder: builder,
    ),
  );
  await _go(tester);
  return (controller, context);
}

/// Shows a compact notice with the given parts.
StratumToastController _compact(
  BuildContext context, {
  String message = _message,
  String? title,
  bool showCloseable = true,
  bool isBusy = false,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  StratumToastLayout layout = StratumToastLayout.compact,
}) => context.showToast(
  message: message,
  title: title,
  kind: FeedbackState.info,
  accent: accent,
  layout: layout,
  showCloseable: showCloseable,
  isBusy: isBusy,
);

Future<void> _fling(WidgetTester tester, String message) async {
  await tester.fling(find.text(message), const Offset(-300, 0), 1000);
  await _runMotion(tester);
}

/// Every semantics label under the node that dismisses the notice.
List<String> _noticeLabels(WidgetTester tester) {
  final labels = <String>[];
  void walk(SemanticsNode node, {required bool isInside}) {
    final inside =
        isInside || node.getSemanticsData().hasAction(SemanticsAction.dismiss);
    if (inside && node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      walk(child, isInside: inside);
      return true;
    });
  }

  walk(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
    isInside: false,
  );
  return labels;
}

/// How far an older large notice shows past the one in front of it.
const double _largePeek = 12;

/// The scale of the first older card behind the newest.
const double _backScale = 0.9;

const StratumToastLayout _card = StratumToastLayout.card;
const StratumToastLayout _row = StratumToastLayout.inline;
const StratumToastLayout _pill = StratumToastLayout.compact;

/// Pumps an app with no notice, and returns a context below its host.
Future<BuildContext> _pumpHost(
  WidgetTester tester, {
  StratumToastBuilder? builder,
  TextDirection direction = TextDirection.ltr,
}) async {
  late BuildContext context;
  await tester.pumpWidget(
    _app(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
      builder: builder,
      direction: direction,
    ),
  );
  return context;
}

/// Shows a float notice named [message] in [layout], with no frame pumped.
StratumToastController _float(
  BuildContext context,
  String message,
  StratumToastLayout layout, {
  StratumToastCorner corner = StratumToastCorner.bottomCenter,
  WidgetSize size = WidgetSize.medium,
}) => context.showToast(
  message: message,
  layout: layout,
  size: size,
  placement: StratumToastPlacement.float(corner),
);

/// Closes what is on screen and lets it leave.
Future<void> _clear(WidgetTester tester, BuildContext context) async {
  context.dismissAllToasts();
  await _runMotion(tester);
}

Finder _slot(String message) => find.ancestor(
  of: find.text(message),
  matching: find.byType(ToastStackSlot),
);

/// The card of the notice holding [message] as drawn.
Rect _drawn(WidgetTester tester, String message) =>
    tester.getRect(_slot(message));

/// The size of that card before its scale.
Size _laidOut(WidgetTester tester, String message) =>
    tester.renderObject<RenderBox>(_slot(message)).size;

/// The one float corner on screen.
Rect _cornerRect(WidgetTester tester) =>
    tester.getRect(find.byType(ToastFloatCorner));

/// Expects the pill holding [message] narrower than half its corner.
void _expectNarrow(WidgetTester tester, String message) => expect(
  _drawn(tester, message).width,
  lessThan(_cornerRect(tester).width / 2),
  reason: '$message is narrow',
);

/// The time of one change of the corner.
Duration _changeTime(BuildContext context) =>
    context.theme.animation.normal.duration!;

/// The radius the surface of the notice holding [message] draws now, read
/// from its border.
double _drawnRadius(WidgetTester tester, String message) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: toastSurface(message),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.position == DecorationPosition.foreground &&
              w.decoration is BoxDecoration,
        ),
      ),
    )
    .map((box) => (box.decoration as BoxDecoration).borderRadius)
    .nonNulls
    .first
    .resolve(TextDirection.ltr)
    .bottomLeft
    .x;

/// How many lines the text [message] takes.
int _linesOf(WidgetTester tester, String message) => tester
    .renderObject<RenderParagraph>(
      find.descendant(of: find.text(message), matching: find.byType(RichText)),
    )
    .getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: message.length),
    )
    .map((box) => box.top.round())
    .toSet()
    .length;

/// A message of more than one line in every layout.
final String _longMessage = ('long ' * 30).trim();

/// A compact notice drawn outside any host.
StratumToastNotice _stillNotice(String message) => StratumToastNotice(
  message: message,
  kind: null,
  accent: StratumFeedbackAccent.light,
  layout: _pill,
  size: WidgetSize.medium,
  placement: const StratumToastPlacement.float(StratumToastCorner.bottomEnd),
  insets: EdgeInsets.zero,
  pageSnack: null,
  customStyle: null,
  close: () {},
  closeLabel: 'Close',
  kindLabel: null,
);

/// Expects each edge of [actual] at that edge of [expected].
void _expectRect(Rect actual, Rect expected, String reason) {
  for (final (side, a, e) in [
    ('left', actual.left, expected.left),
    ('top', actual.top, expected.top),
    ('right', actual.right, expected.right),
    ('bottom', actual.bottom, expected.bottom),
  ]) {
    expect(a, closeTo(e, 0.01), reason: '$reason $side of $actual');
  }
}

void main() {
  for (final showCloseable in [true, false]) {
    testWidgets('a compact notice that is not busy cannot be swiped or closed '
        'by a button: show closeable $showCloseable', (tester) async {
      _view(tester);
      await _shown(tester, (c) => _compact(c, showCloseable: showCloseable));

      expect(find.byType(StratumModalCloseButton), findsNothing);
      await _fling(tester, _message);
      expect(find.text(_message), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await _runMotion(tester);
    });
  }

  for (final (path, close)
      in <
        (
          String,
          Future<void> Function(
            WidgetTester,
            StratumToastController,
            BuildContext,
          ),
        )
      >[
        (
          'its 4 s timer',
          (tester, _, _) => tester.pump(const Duration(seconds: 4)),
        ),
        ('the dismiss action', (tester, _, _) async => _dismiss(tester)),
        (
          'dismissAllToasts',
          (tester, _, context) async => context.dismissAllToasts(),
        ),
        (
          'the controller close',
          (tester, controller, _) async {
            controller.close();
          },
        ),
      ]) {
    testWidgets('a compact notice closes by $path', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      final (controller, context) = await _shown(tester, _compact);

      await close(tester, controller, context);
      await _runMotion(tester);

      expect(find.text(_message), findsNothing);
      handle.dispose();
    });
  }

  for (final hold in const ['hover', 'a finger down', 'an expanded stack']) {
    testWidgets('$hold pauses the close time of a compact notice', (
      tester,
    ) async {
      _view(tester);
      await _shown(tester, (c) {
        final controller = _compact(c);
        if (hold == 'an expanded stack') {
          _compact(c, message: 'Other', isBusy: true);
        }
        return controller;
      });

      final center = tester.getCenter(find.byType(StratumToastPlainLook).first);
      late Future<void> Function() release;
      switch (hold) {
        case 'hover':
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(
            location: tester.getCenter(find.text(_message)),
          );
          release = () => mouse.moveTo(Offset.zero);
        case 'a finger down':
          final finger = await tester.startGesture(
            tester.getCenter(find.text(_message)),
          );
          release = finger.up;
        default:
          final older = tester.getRect(
            find.ancestor(
              of: find.text(_message),
              matching: find.byType(StratumToastPlainLook),
            ),
          );
          await tester.tapAt(Offset(center.dx, older.bottom - 2));
          release = () => tester.tapAt(const Offset(10, 100));
      }
      await tester.pump(const Duration(seconds: 20));
      expect(find.text(_message), findsOneWidget);

      await release();
      await tester.pump(const Duration(seconds: 4));
      await _runMotion(tester);
      expect(find.text(_message), findsNothing);
    });
  }

  for (final screen in const [55.0, 24.0]) {
    testWidgets('a compact notice in a corner of a screen with radius $screen '
        'keeps its half circle ends', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          _button(
            'go',
            (c) => c.showToast(
              message: _message,
              layout: StratumToastLayout.compact,
              placement: const StratumToastPlacement.float(
                StratumToastCorner.bottomStart,
              ),
            ),
          ),
          screenRadius: screen,
        ),
      );
      await _go(tester);

      _expectHalfCircleEnds(tester);
      await tester.pump(const Duration(seconds: 4));
      await _runMotion(tester);
    });
  }

  testWidgets('the ends of a compact notice with its own padding are half '
      'circles', (tester) async {
    _view(tester);
    await _shown(
      tester,
      (c) => c.showToast(
        message: _message,
        layout: StratumToastLayout.compact,
        customStyle: const WidgetStyle(padding: EdgeInsets.all(16)),
      ),
    );

    _expectHalfCircleEnds(tester);
    await tester.pump(const Duration(seconds: 4));
    await _runMotion(tester);
  });

  for (final path in const ['its close button', 'a swipe']) {
    testWidgets('a busy compact notice can be closed by $path, with show '
        'closeable off', (tester) async {
      _view(tester);
      await _shown(
        tester,
        (c) => _compact(c, showCloseable: false, isBusy: true),
      );
      await tester.pump(const Duration(seconds: 60));
      expect(find.text(_message), findsOneWidget, reason: 'no close timer');

      if (path == 'a swipe') {
        await _fling(tester, _message);
      } else {
        await tester.tap(find.byType(StratumModalCloseButton));
        await _runMotion(tester);
      }

      expect(find.text(_message), findsNothing);
    });
  }

  for (final showCloseable in [true, false]) {
    testWidgets('a compact notice with a title follows show closeable: '
        '$showCloseable', (tester) async {
      _view(tester);
      await _shown(
        tester,
        (c) => _compact(c, title: 'Link', showCloseable: showCloseable),
      );

      expect(
        find.byType(StratumModalCloseButton),
        showCloseable ? findsOneWidget : findsNothing,
      );
      await _fling(tester, _message);
      expect(
        find.text(_message),
        showCloseable ? findsNothing : findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
      await _runMotion(tester);
    });
  }

  testWidgets('screen reader: a compact notice is announced as the kind name, '
      'then the message', (tester) async {
    _view(tester);
    final announced = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final map = message! as Map;
        if (map['type'] == 'announce') {
          announced.add((map['data'] as Map)['message'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    final handle = tester.ensureSemantics();
    await _shown(tester, _compact);
    expect(announced, ['Information, $_message']);
    final labels = _noticeLabels(tester);
    _dismiss(tester);
    await _runMotion(tester);

    await _shown(
      tester,
      (c) =>
          _compact(c, layout: StratumToastLayout.inline, showCloseable: false),
    );
    expect(labels, _noticeLabels(tester));
    _dismiss(tester);
    await _runMotion(tester);
    handle.dispose();
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('keyboard and focus: Tab and the shortcut pass a compact notice '
      'that is not busy', (tester) async {
    _view(tester);
    await _shown(tester, _compact);
    final look = find.byType(StratumToastPlainLook);
    bool isInside() {
      final focused = FocusManager.instance.primaryFocus?.context;
      return focused != null &&
          find
              .descendant(
                of: look,
                matching: find.byElementPredicate((e) => e == focused),
              )
              .evaluate()
              .isNotEmpty;
    }

    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pump();
    expect(isInside(), isFalse);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(isInside(), isFalse);
    }
    await tester.pump(const Duration(seconds: 4));
    await _runMotion(tester);
  });

  testWidgets('keyboard and focus: the shortcut reaches the close button of a '
      'busy compact notice', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    await _shown(tester, (c) => _compact(c, isBusy: true));

    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pump();

    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Close'))
          .flagsCollection
          .isFocused,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets('keyboard and focus: Tab reaches the close button of a busy '
      'compact notice', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    await _shown(tester, (c) => _compact(c, isBusy: true));
    bool isOnClose() =>
        tester
            .getSemantics(find.bySemanticsLabel('Close'))
            .flagsCollection
            .isFocused ==
        Tristate.isTrue;

    for (var i = 0; i < 6 && !isOnClose(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }

    expect(isOnClose(), isTrue);
    handle.dispose();
  });

  testWidgets('target size: the close button of a busy compact notice meets '
      "the platform's size", (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    await _shown(tester, (c) => _compact(c, isBusy: true));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });

  for (final (title, showCloseable, isBusy, closes) in const [
    (null, true, false, false),
    (null, false, true, true),
    ('Link', true, false, true),
    ('Link', false, false, false),
  ]) {
    testWidgets("an app's own look receives the compact layout: title $title, "
        'show closeable $showCloseable, busy $isBusy', (tester) async {
      _view(tester);
      late StratumToastNotice received;
      final widths = <StratumToastLayout, double>{};
      Widget look(BuildContext context, StratumToastNotice notice) {
        received = notice;
        return LayoutBuilder(
          builder: (context, constraints) {
            widths[notice.layout] = constraints.maxWidth;
            return SizedBox(height: 40, child: Text(notice.message));
          },
        );
      }

      await _shown(tester, (c) {
        _compact(c, message: 'Row', layout: StratumToastLayout.inline);
        return _compact(
          c,
          title: title,
          showCloseable: showCloseable,
          isBusy: isBusy,
          accent: StratumFeedbackAccent.medium,
        );
      }, builder: look);
      await tester.pump(const Duration(milliseconds: 100));

      expect(widths[StratumToastLayout.compact], isNotNull);
      expect(
        widths[StratumToastLayout.compact],
        widths[StratumToastLayout.inline],
      );
      expect(received.layout, StratumToastLayout.compact);
      expect(received.accent, StratumFeedbackAccent.medium);
      expect(received.showCloseable, showCloseable || isBusy);
      await _fling(tester, _message);
      expect(find.text(_message), closes ? findsNothing : findsOneWidget);
      await tester.pump(const Duration(seconds: 8));
      await _runMotion(tester);
    });
  }

  for (final direction in TextDirection.values) {
    for (final corner in StratumToastCorner.values) {
      testWidgets('a compact notice sits at the side of its corner: '
          '${corner.name}, ${direction.name}', (tester) async {
        _view(tester);
        final context = await _pumpHost(tester, direction: direction);
        _float(context, _message, _pill, corner: corner);
        await _runMotion(tester);

        final whole = _cornerRect(tester);
        final pill = _drawn(tester, _message);
        final isLtr = direction == TextDirection.ltr;
        final (actual, expected) = switch (corner) {
          StratumToastCorner.topCenter ||
          StratumToastCorner.bottomCenter => (pill.center.dx, whole.center.dx),
          StratumToastCorner.topStart || StratumToastCorner.bottomStart =>
            isLtr ? (pill.left, whole.left) : (pill.right, whole.right),
          StratumToastCorner.topEnd || StratumToastCorner.bottomEnd =>
            isLtr ? (pill.right, whole.right) : (pill.left, whole.left),
        };
        expect(actual, closeTo(expected, 0.01));
        expect(pill.width, lessThan(whole.width / 2));
        expect(tester.getRect(toastSurface(_message)), pill);
        await _clear(tester, context);
      });
    }
  }

  for (final window in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('a compact notice is never wider than a float notice: window '
        '${window.width}', (tester) async {
      _view(tester);
      tester.view.physicalSize = window;
      final context = await _pumpHost(tester);
      _float(context, 'card', _card);
      await _runMotion(tester);
      final card = _drawn(tester, 'card');
      await _clear(tester, context);
      _float(context, _message, _pill);
      await _runMotion(tester);
      _expectNarrow(tester, _message);
      await _clear(tester, context);

      _float(context, _longMessage, _pill);
      await _runMotion(tester);

      final pill = _drawn(tester, _longMessage);
      expect(pill.left, closeTo(card.left, 0.01));
      expect(pill.right, closeTo(card.right, 0.01));
      await _clear(tester, context);
    });
  }

  for (final (older, front) in const [
    (_card, _pill),
    (_row, _pill),
    (_pill, _pill),
    (_pill, _card),
    (_pill, _row),
  ]) {
    testWidgets('an older ${older.name} behind a ${front.name} takes its '
        'width', (tester) async {
      _view(tester);
      final context = await _pumpHost(tester);
      _float(context, 'older', older, size: WidgetSize.large);
      await _runMotion(tester);
      if (older == _pill) _expectNarrow(tester, 'older');
      _float(context, 'front', front);
      await _runMotion(tester);

      final back = _drawn(tester, 'older');
      final whole = _drawn(tester, 'front');
      expect(
        whole.width < _cornerRect(tester).width / 2,
        front == _pill,
        reason: 'only a pill is narrow',
      );
      expect(back.center.dx, closeTo(whole.center.dx, 0.01));
      expect(back.width, closeTo(whole.width * _backScale, 0.01));
      expect(whole.top - back.top, closeTo(_largePeek, 0.01));
      expect(back.left, greaterThan(whole.left));
      expect(back.right, lessThan(whole.right));
      await _clear(tester, context);
    });
  }

  for (final (older, front) in const [
    (_card, _pill),
    (_row, _pill),
    (_pill, _row),
  ]) {
    testWidgets('an older notice behind a pill shows no square corner: '
        '${older.name} behind ${front.name}', (tester) async {
      _view(tester);
      final context = await _pumpHost(tester);
      _float(context, 'older', older);
      await _runMotion(tester);
      _float(context, 'front', front);
      await _runMotion(tester);

      expect(
        _drawnRadius(tester, 'older'),
        closeTo(_drawnRadius(tester, 'front'), 0.01),
      );
      await _clear(tester, context);
    });
  }

  for (final (corner, sideOf) in <(StratumToastCorner, double Function(Rect))>[
    (StratumToastCorner.bottomStart, (rect) => rect.left),
    (StratumToastCorner.bottomCenter, (rect) => rect.center.dx),
    (StratumToastCorner.bottomEnd, (rect) => rect.right),
  ]) {
    testWidgets('an expanded corner shows each notice at its own width: '
        '${corner.name}', (tester) async {
      _view(tester);
      final context = await _pumpHost(tester);
      for (final (message, layout) in const [
        ('card', _card),
        ('row', _row),
        ('pill', _pill),
      ]) {
        _float(context, message, layout, corner: corner);
      }
      await _runMotion(tester);
      final alone = _drawn(tester, 'pill');
      await tester.tapAt(_drawn(tester, 'row').topCenter + const Offset(0, 2));
      await _runMotion(tester);

      final whole = _cornerRect(tester);
      final [card, row, pill] = [
        for (final message in ['card', 'row', 'pill']) _drawn(tester, message),
      ];
      expect(card.width, closeTo(whole.width, 0.01));
      expect(pill.width, lessThan(whole.width / 2));
      expect(row.width, closeTo(whole.width, 0.01));
      expect(pill, alone);
      for (final rect in [card, row, pill]) {
        expect(sideOf(rect), closeTo(sideOf(whole), 0.01));
      }
      expect(pill.top - row.bottom, closeTo(8, 0.01));
      expect(row.top - card.bottom, closeTo(8, 0.01));
      await _clear(tester, context);
    });
  }

  testWidgets('the width of an older notice moves with its height', (
    tester,
  ) async {
    _view(tester);
    final context = await _pumpHost(tester);
    final time = _changeTime(context);
    _float(context, _longMessage, _card);
    await _runMotion(tester);
    final own = _laidOut(tester, _longMessage);

    Future<void> expectShares(Size from, Size to) async {
      await tester.pump();
      for (final fraction in const [0.25, 0.5]) {
        await tester.pump(time * 0.25);
        final share = Curves.easeInOutSine.transform(fraction);
        final size = _laidOut(tester, _longMessage);
        expect(
          size.width,
          closeTo(from.width + (to.width - from.width) * share, 1),
          reason: 'width at $fraction',
        );
        expect(
          size.height,
          closeTo(from.height + (to.height - from.height) * share, 1),
          reason: 'height at $fraction',
        );
      }
      await tester.pump(time * 0.5 + const Duration(milliseconds: 1));
      expect(_laidOut(tester, _longMessage), to);
    }

    final front = _float(context, _message, _pill);
    await tester.pump();
    final pill = _laidOut(tester, _message);
    expect(pill.width, lessThan(own.width / 2));
    await expectShares(own, pill);
    front.close();
    await expectShares(pill, own);
    await _clear(tester, context);
  });

  testWidgets('the radius of an older notice moves with its width', (
    tester,
  ) async {
    _view(tester);
    final context = await _pumpHost(tester);
    final time = _changeTime(context);
    _float(context, 'row', _row);
    await _runMotion(tester);
    final own = _drawnRadius(tester, 'row');

    Future<void> expectShares(double from, double to) async {
      await tester.pump();
      for (final fraction in const [0.25, 0.5]) {
        await tester.pump(time * 0.25);
        final share = Curves.easeInOutSine.transform(fraction);
        expect(
          _drawnRadius(tester, 'row'),
          closeTo(from + (to - from) * share, 0.5),
          reason: 'at $fraction',
        );
      }
      await tester.pump(time);
      expect(_drawnRadius(tester, 'row'), closeTo(to, 0.01));
    }

    final front = _float(context, _message, _pill);
    await tester.pump();
    final round = _drawnRadius(tester, _message);
    expect(round, greaterThan(own + 4));
    await expectShares(own, round);
    front.close();
    await expectShares(round, own);
    await _clear(tester, context);
  });

  testWidgets('a notice that closes behind a pill keeps its round corners as '
      'it leaves', (tester) async {
    _view(tester);
    final context = await _pumpHost(tester);
    final time = _changeTime(context);
    final row = _float(context, 'row', _row);
    await _runMotion(tester);
    _float(context, _message, _pill);
    await tester.pump();
    await tester.pump(time * 0.5);
    row.close();
    await tester.pump();
    await tester.pump(time * 0.75);
    await tester.pump();

    expect(
      _drawnRadius(tester, 'row'),
      closeTo(_drawnRadius(tester, _message), 0.01),
    );
    await _clear(tester, context);
  });

  /// The width [message]'s card draws at in each frame until it is gone.
  Future<List<double>> widthsUntilGone(
    WidgetTester tester,
    String message,
  ) async {
    final widths = <double>[];
    await tester.pump();
    while (find.text(message).evaluate().isNotEmpty) {
      widths.add(_drawn(tester, message).width);
      await tester.pump(const Duration(milliseconds: 16));
    }
    return widths;
  }

  for (final (way, older) in const [
    ('at once', ['card']),
    ('at once', ['card', 'row']),
    ('one after the other', ['card']),
  ]) {
    testWidgets('an older notice that closes with the pill in front of it, '
        '$way, grows no wider: ${older.join(' and ')}', (tester) async {
      _view(tester);
      final context = await _pumpHost(tester);
      final time = _changeTime(context);
      final controllers = [
        for (final message in older)
          _float(context, message, message == 'row' ? _row : _card),
      ];
      final front = _float(context, _message, _pill);
      await _runMotion(tester);
      _expectNarrow(tester, _message);
      final before = _drawn(tester, 'card').width;

      if (way == 'at once') {
        context.dismissAllToasts();
      } else {
        controllers.single.close();
        await tester.pump();
        await tester.pump(time * 0.5);
        front.close();
      }
      final widths = await widthsUntilGone(tester, 'card');

      expect(widths, isNotEmpty);
      for (final width in widths) {
        expect(width, lessThanOrEqualTo(before + 0.01));
      }
      await _clear(tester, context);
    });
  }

  testWidgets('cards that close together with no pill keep their motion', (
    tester,
  ) async {
    _view(tester);
    final context = await _pumpHost(tester);
    final time = _changeTime(context);
    _float(context, 'a', _card);
    _float(context, 'b', _card);
    await _runMotion(tester);
    context.dismissAllToasts();
    await tester.pump();
    await tester.pump(time * 0.5);
    _expectRect(
      _drawn(tester, 'a'),
      const Rect.fromLTRB(28.701, 744.022, 361.299, 816.243),
      'a',
    );
    _expectRect(
      _drawn(tester, 'b'),
      const Rect.fromLTRB(20, 786.212, 370, 862.212),
      'b',
    );
    await _runMotion(tester);
  });

  /// Pumps to the end of a change, and expects the card and the radius of
  /// [message] to reach their last value in the same frame.
  Future<void> expectLandsTogether(WidgetTester tester, String message) async {
    final widths = <double>[];
    final radii = <double>[];
    for (var frame = 0; frame < 80; frame++) {
      widths.add(_laidOut(tester, message).width);
      radii.add(_drawnRadius(tester, message));
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(widths.first, isNot(widths.last), reason: 'the width moves');
    expect(radii.first, isNot(radii.last), reason: 'the radius moves');
    expect(radii.indexOf(radii.last), widths.indexOf(widths.last));
  }

  testWidgets('a second pill in the middle of a change lands the radius of an '
      'older notice with its width', (tester) async {
    _view(tester);
    final context = await _pumpHost(tester);
    final time = _changeTime(context);
    _float(context, 'row', _row);
    await _runMotion(tester);
    _float(context, _message, _pill);
    await tester.pump();
    await tester.pump(time * 0.5);
    _float(context, 'Copied too', _pill);
    await tester.pump();

    await expectLandsTogether(tester, 'row');
    await _clear(tester, context);
  });

  for (final share in const [0.5, 0.9]) {
    testWidgets('an update of the front pill at $share of a change lands the '
        'radius of an older notice with its width', (tester) async {
      _view(tester);
      final context = await _pumpHost(tester);
      final time = _changeTime(context);
      _float(context, 'row', _row);
      await _runMotion(tester);
      final front = _float(context, _message, _pill);
      await tester.pump();
      await tester.pump(time * share);
      front.update(message: _message, title: 'Link');
      await tester.pump();

      await expectLandsTogether(tester, 'row');
      await _clear(tester, context);
    });
  }

  for (final (front, name) in const [
    (_card, 'cards alone'),
    (_pill, 'a pill'),
  ]) {
    for (final change in const ['a push', 'a close']) {
      testWidgets('a window that narrows in the middle of $change keeps every '
          'card in its corner: $name', (tester) async {
        _view(tester);
        final context = await _pumpHost(tester);
        final time = _changeTime(context);
        _float(context, 'older', _card);
        await _runMotion(tester);
        final newest = _float(context, 'front', front);
        if (change == 'a close') {
          await _runMotion(tester);
          newest.close();
        }
        await tester.pump();
        await tester.pump(time * 0.5);
        if (front == _pill) _expectNarrow(tester, 'front');
        tester.view.physicalSize = const Size(300, 844);

        for (var frame = 0; frame < 5; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          final corner = _cornerRect(tester);
          for (final message in const ['older', 'front']) {
            final card = _drawn(tester, message);
            expect(card.left, greaterThanOrEqualTo(corner.left - 0.01));
            expect(card.right, lessThanOrEqualTo(corner.right + 0.01));
            if (front == _card) {
              expect(
                _laidOut(tester, message).width,
                closeTo(corner.width, 0.01),
                reason: message,
              );
            }
          }
        }
        await _clear(tester, context);
      });
    }
  }

  for (final direction in TextDirection.values) {
    testWidgets('text of a notice moving back keeps its line breaks: '
        '${direction.name}', (tester) async {
      _view(tester);
      final context = await _pumpHost(tester, direction: direction);
      _float(context, _longMessage, _card);
      await _runMotion(tester);
      final lines = _linesOf(tester, _longMessage);
      expect(lines, greaterThan(1));
      final card = _drawn(tester, _longMessage);
      final text = tester.getRect(find.text(_longMessage));

      _float(context, _message, _pill);
      await tester.pump();
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(_linesOf(tester, _longMessage), lines, reason: 'frame $frame');
      }

      _expectNarrow(tester, _message);
      // The text keeps to the start edge of the narrower card.
      final back = _drawn(tester, _longMessage);
      final moved = tester.getRect(find.text(_longMessage));
      expect(
        direction == TextDirection.ltr
            ? moved.left - back.left
            : back.right - moved.right,
        closeTo(
          _backScale *
              (direction == TextDirection.ltr
                  ? text.left - card.left
                  : card.right - text.right),
          0.01,
        ),
      );
      await _clear(tester, context);
    });
  }

  testWidgets('reduced motion: a corner of mixed widths settles in one pump', (
    tester,
  ) async {
    _view(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final context = await _pumpHost(tester);
    _float(context, 'card', _card);
    await _runMotion(tester);
    _float(context, _message, _pill);
    await tester.pump();

    _expectNarrow(tester, _message);
    final landed = _drawn(tester, 'card');
    final front = _drawn(tester, _message);
    expect(landed.width, closeTo(front.width * _backScale, 0.01));
    expect(
      _drawnRadius(tester, 'card'),
      closeTo(_drawnRadius(tester, _message), 0.01),
    );
    await _runMotion(tester);
    expect(_drawn(tester, 'card'), landed);
    expect(_drawn(tester, _message), front);
    await _clear(tester, context);
  });

  for (final way in const ['hover', 'a tap', 'focus']) {
    testWidgets('$way reaches an older notice behind a pill', (tester) async {
      _view(tester);
      final context = await _pumpHost(tester);
      _float(context, 'card', _card, size: WidgetSize.large);
      _float(context, _message, _pill);
      await _runMotion(tester);
      _expectNarrow(tester, _message);
      final back = _drawn(tester, 'card');
      final front = _drawn(tester, _message);
      bool isExpanded() =>
          _drawn(tester, 'card').width > _cornerRect(tester).width - 1;

      switch (way) {
        case 'hover':
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset(back.left - 3, back.top + 2));
          await _runMotion(tester);
          expect(isExpanded(), isFalse, reason: 'beside the drawn card');
          await mouse.moveTo(back.topCenter + const Offset(0, 2));
        case 'a tap':
          // The band runs 24 px out from the front card, over the drawn
          // width of the older one.
          final y = front.top - 24 + 0.5;
          for (final x in [back.left - 3, back.right + 3]) {
            await tester.tapAt(Offset(x, y));
            await _runMotion(tester);
            expect(isExpanded(), isFalse, reason: 'beside the drawn card');
          }
          await tester.tapAt(Offset(back.left + 1, y));
        default:
          await tester.sendKeyEvent(LogicalKeyboardKey.f8);
      }
      await _runMotion(tester);

      expect(isExpanded(), isTrue);
      await _clear(tester, context);
    });
  }

  testWidgets('a still mouse beside the pill an open stack uncovers keeps the '
      'stack open', (tester) async {
    _view(tester);
    final context = await _pumpHost(tester);
    _float(context, _message, _pill);
    _float(context, 'card', _card);
    await _runMotion(tester);
    final stack = tester.widget<ToastStackSlot>(_slot('card')).stack;
    var collapses = 0;
    var wasExpanded = false;
    void record() {
      if (wasExpanded && !stack.expanded) collapses++;
      wasExpanded = stack.expanded;
    }

    stack.addListener(record);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(
      location: _drawn(tester, _message).topLeft + const Offset(20, 2),
    );
    await _runMotion(tester);
    await _runMotion(tester);

    expect(stack.expanded, isTrue);
    expect(collapses, 0);
    stack.removeListener(record);
    await mouse.removePointer();
    await _clear(tester, context);
  });

  testWidgets('a corner with no compact notice draws every card at the full '
      'width', (tester) async {
    _view(tester);
    final context = await _pumpHost(tester);
    final time = _changeTime(context);
    void expectRects(String when, Map<String, Rect> rects) {
      for (final MapEntry(key: message, value: rect) in rects.entries) {
        _expectRect(_drawn(tester, message), rect, '$message $when');
      }
    }

    _float(context, 'a', _card);
    _float(context, _longMessage, _card);
    _float(context, 'c', _row);
    await _runMotion(tester);
    expectRects('at rest', {
      'a': const Rect.fromLTRB(55, 752, 335, 796.8),
      _longMessage: const Rect.fromLTRB(37.5, 760, 352.5, 810.4),
      'c': const Rect.fromLTRB(20, 768, 370, 824),
    });

    await tester.tapAt(
      _drawn(tester, _longMessage).topCenter + const Offset(0, 2),
    );
    await tester.pump();
    await tester.pump(time * 0.5);
    expectRects('in an expand', {
      'a': const Rect.fromLTRB(37.403, 579.043, 352.597, 638.529),
      _longMessage: const Rect.fromLTRB(28.701, 625.254, 361.299, 779.760),
      'c': const Rect.fromLTRB(20, 768, 370, 824),
    });
    await _runMotion(tester);
    await tester.tapAt(const Offset(10, 100));
    await _runMotion(tester);

    _float(context, 'd', _card);
    await tester.pump();
    await tester.pump(time * 0.5);
    expectRects('in an eviction', {
      'a': const Rect.fromLTRB(63.799, 741.944, 326.201, 791.468),
      _longMessage: const Rect.fromLTRB(46.299, 745.922, 343.701, 802.051),
      'c': const Rect.fromLTRB(28.799, 753.922, 361.201, 816.657),
      'd': const Rect.fromLTRB(20, 785.788, 370, 861.788),
    });
    await _runMotion(tester);
    await _clear(tester, context);
  });

  testWidgets("an app's own look keeps the full width in every place", (
    tester,
  ) async {
    _view(tester);
    final context = await _pumpHost(
      tester,
      builder: (context, notice) =>
          SizedBox(height: 40, child: Text(notice.message)),
    );
    _float(context, 'a', _pill);
    _float(context, 'b', _card);
    _float(context, 'c', _pill);
    await _runMotion(tester);
    final width = _cornerRect(tester).width;
    expect(_drawn(tester, 'c').width, closeTo(width, 0.01));
    expect(_drawn(tester, 'b').width, closeTo(width * _backScale, 0.01));

    await tester.tapAt(_drawn(tester, 'b').topCenter + const Offset(0, 2));
    await _runMotion(tester);

    for (final message in ['a', 'b', 'c']) {
      expect(_drawn(tester, message).width, closeTo(width, 0.01));
    }
    await _clear(tester, context);
  });

  for (final (side, edgeOf) in <(double, double Function(Rect))>[
    (-1, (rect) => rect.left),
    (0, (rect) => rect.center.dx),
    (1, (rect) => rect.right),
  ]) {
    testWidgets('a still stack of pills is as wide as its newest, at side '
        '$side', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 320,
            child: ToastStackPreview(
              size: WidgetSize.medium,
              side: side,
              looks: [
                for (final message in ['the older notice', 'new'])
                  StratumToastPlainLook(notice: _stillNotice(message)),
              ],
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(ToastStackPreview));
      final front = tester.getRect(toastSurface('new'));
      final back = tester.getRect(toastSurface('the older notice'));

      expect(front.width, lessThan(box.width / 2));
      expect(edgeOf(front), closeTo(edgeOf(box), 0.01));
      expect(back.width, closeTo(front.width * _backScale, 0.01));
      expect(back.center.dx, closeTo(front.center.dx, 0.01));
    });
  }
}
