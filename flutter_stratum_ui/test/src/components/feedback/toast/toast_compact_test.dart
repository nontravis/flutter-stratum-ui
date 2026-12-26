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
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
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
}) => MaterialApp(
  builder: (context, child) {
    final app = StratumThemeApplication(
      themes: StratumThemeSet(light: fakeTheme),
      themeMode: ThemeMode.light,
      child: StratumToastHost(builder: builder, child: child!),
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
}
