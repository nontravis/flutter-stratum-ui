import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

// The plain look drawn alone: the toast symbols come through the public barrel
// only, so a missing export fails to compile.

StratumToastNotice _notice({
  FeedbackState kind = FeedbackState.negative,
  VoidCallback? close,
  StratumToastAction? action,
}) => StratumToastNotice(
  message: 'Could not save',
  kind: kind,
  placement: const StratumToastPlacement.float(StratumToastCorner.bottomEnd),
  insets: EdgeInsets.zero,
  pageSnack: null,
  customStyle: null,
  close: close ?? () {},
  closeLabel: 'Close it',
  kindLabel: 'Error',
  action: action,
);

/// Records every `announce` message of [SystemChannels.accessibility].
List<String> _announceRecorder(WidgetTester tester) {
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
  return announced;
}

Widget _app(Widget Function(BuildContext context) home) => MaterialApp(
  builder: (context, child) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: Scaffold(body: Builder(builder: home)),
);

const _thaiAction = 'โทรหาไรเดอร์';

/// The notice of the layout cases: a long message with an action [label].
StratumToastNotice _longNotice(String label) => StratumToastNotice(
  message: 'Could not save ${'more ' * 10}',
  kind: FeedbackState.negative,
  placement: const StratumToastPlacement.float(StratumToastCorner.bottomEnd),
  insets: EdgeInsets.zero,
  pageSnack: null,
  customStyle: null,
  close: () {},
  closeLabel: 'Close it',
  kindLabel: 'Error',
  action: StratumToastAction(label: label, onPressed: () {}),
);

/// Draws [notice] at [scale]x the text size in a 390 px window.
Future<void> _pumpLook(
  WidgetTester tester,
  StratumToastNotice notice, {
  double scale = 1,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(
      (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: StratumToastPlainLook(notice: notice),
      ),
    ),
  );
  await tester.pump();
}

/// Draws a notice with a long message and the Thai action at twice the text
/// size in a 390 px window, where the action stacks under the message.
Future<void> _pumpStacked(WidgetTester tester) =>
    _pumpLook(tester, _longNotice(_thaiAction), scale: 2);

/// Draws a notice with a long message and a short action at 1x the text size
/// in a 390 px window, where the action shares the line of the message.
Future<void> _pumpInline(WidgetTester tester) =>
    _pumpLook(tester, _longNotice('Undo'));

/// Whether the action [label] sits under the message, not beside it.
bool _isStacked(WidgetTester tester, String label) {
  final message = tester.getRect(find.textContaining('Could not save'));
  final action = tester.getRect(find.text(label));
  return action.top >= message.bottom;
}

Finder _inkWellOf(Finder inner) =>
    find.ancestor(of: inner, matching: find.byType(StratumInkWell));

/// Whether the primary focus sits on [inkWell] or inside it.
bool _focusIsIn(WidgetTester tester, Finder inkWell) {
  final target = tester.element(inkWell);
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  if (focused == target) return true;
  var inside = false;
  focused.visitAncestorElements((element) {
    inside = element == target;
    return !inside;
  });
  return inside;
}

/// Every semantics label in the order a screen reader walks the tree.
List<String> _readingOrderLabels(WidgetTester tester) {
  final labels = <String>[];
  void walk(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(walk);
  }

  walk(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}

void main() {
  testWidgets('contrast and labels: drawn alone, '
      'outside any host, it keeps the kind name and the close label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final announced = _announceRecorder(tester);
    var closed = 0;
    await tester.pumpWidget(
      _app(
        (_) => Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 360,
            child: StratumToastPlainLook(
              notice: _notice(close: () => closed++),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Could not save'), findsOneWidget);
    expect(find.bySemanticsLabel('Error'), findsOneWidget);
    expect(find.bySemanticsLabel('Close it'), findsOneWidget);
    // No timer runs: the notice stays and no frame is left scheduled.
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Could not save'), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(closed, 0);

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.bySemanticsLabel('Close it'));
    await tester.pump();
    expect(closed, 1);
    // Drawn alone, it makes no announcement: the host owns that.
    expect(announced, isEmpty);
    handle.dispose();
  });

  testWidgets('target size: drawn alone, the close target meets the platform '
      'sizes', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        (_) => Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 360,
            child: StratumToastPlainLook(notice: _notice()),
          ),
        ),
      ),
    );
    await tester.pump();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });

  for (final (kind, glyph) in const [
    (FeedbackState.positive, PhosphorIconsRegular.checkCircle),
    (FeedbackState.info, PhosphorIconsRegular.info),
    (FeedbackState.warning, PhosphorIconsRegular.warning),
    (FeedbackState.negative, PhosphorIconsRegular.warningCircle),
  ]) {
    testWidgets(
      'a ${kind.name} notice draws its Figma kind glyph and the Figma X '
      'close glyph',
      (tester) async {
        await tester.pumpWidget(
          _app(
            (_) => Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 360,
                child: StratumToastPlainLook(notice: _notice(kind: kind)),
              ),
            ),
          ),
        );

        expect(find.byIcon(glyph), findsOneWidget);
        expect(find.byIcon(PhosphorIconsRegular.x), findsOneWidget);
      },
    );
  }

  testWidgets(
    'a notice an app draws in its own look shows that look glyph and none of '
    'the package look glyphs',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: StratumToastHost(
              builder: (context, notice) =>
                  const Icon(PhosphorIconsRegular.bell),
              child: child!,
            ),
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => context.showToast(message: 'Own look'),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.bell), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.x), findsNothing);
      expect(find.byIcon(PhosphorIconsRegular.checkCircle), findsNothing);
      expect(find.byIcon(PhosphorIconsRegular.info), findsNothing);
      expect(find.byIcon(PhosphorIconsRegular.warning), findsNothing);
      expect(find.byIcon(PhosphorIconsRegular.warningCircle), findsNothing);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    },
  );

  for (final (size, windowSize, fill) in const [
    (Size(1300, 800), 'desktop', Color(0xFF000000)),
    (Size(400, 800), 'mobile', Color(0xFFFFFFFF)),
  ]) {
    testWidgets('a solid notice whose '
        'customStyle sets a fill in an .at(desktop:) override paints and '
        'declares the $windowSize fill', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          (_) => StratumToastPlainLook(
            notice: StratumToastNotice(
              message: 'Could not save',
              kind: FeedbackState.negative,
              placement: const StratumToastPlacement.solid(
                StratumToastEdge.bottom,
              ),
              insets: EdgeInsets.zero,
              pageSnack: null,
              customStyle: const WidgetStyle(backgroundColor: Color(0xFFFFFFFF))
                  .at(
                    desktop: const WidgetStyle(
                      backgroundColor: Color(0xFF000000),
                    ),
                  ),
              close: () {},
              closeLabel: 'Close it',
              kindLabel: 'Error',
              action: null,
            ),
          ),
        ),
      );

      final look = find.byType(StratumToastPlainLook);
      final surface = tester.widget<ContainerLayout>(
        find.descendant(of: look, matching: find.byType(ContainerLayout)).first,
      );
      expect(surface.style?.backgroundColor, fill);
      expect(surface.style?.hasWindowOverrides, isFalse);
      expect(
        tester
            .widget<SystemBarFill>(
              find.descendant(of: look, matching: find.byType(SystemBarFill)),
            )
            .color,
        fill,
      );
    });
  }

  testWidgets('drawn alone in a bounded width, a long message '
      'wraps and the close button keeps its label and tap target', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        (_) => Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 320,
            child: StratumToastPlainLook(
              notice: StratumToastNotice(
                message: 'long ' * 100,
                kind: FeedbackState.negative,
                placement: const StratumToastPlacement.float(
                  StratumToastCorner.bottomEnd,
                ),
                insets: EdgeInsets.zero,
                pageSnack: null,
                customStyle: null,
                close: () {},
                closeLabel: 'Close it',
                kindLabel: 'Error',
                action: null,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(StratumToastPlainLook)).width, 320);
    expect(find.bySemanticsLabel('Close it'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  for (final (scale, label, stacked) in const [
    (1.0, 'Undo', false),
    (2.0, 'โทรหาไรเดอร์', true),
  ]) {
    testWidgets('text scale: drawn alone at ${scale}x the text size in a '
        'mobile window, a notice with an action renders with no overflow and '
        'the action ${stacked ? 'sits under' : 'shares the line of'} the '
        'message', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: StratumToastPlainLook(
              notice: _notice(
                action: StratumToastAction(label: label, onPressed: () {}),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      final message = tester.getRect(find.text('Could not save'));
      final action = tester.getRect(find.text(label));
      if (stacked) {
        expect(action.top, greaterThanOrEqualTo(message.bottom));
      } else {
        expect(action.top, lessThan(message.bottom));
      }
    });
  }

  for (final (layout, pump, label, stacked) in [
    ('stacked at twice the text size', _pumpStacked, _thaiAction, true),
    ('inline at the normal text size', _pumpInline, 'Undo', false),
  ]) {
    testWidgets('focus order: $layout, Tab moves to the action, then the '
        'close button, and a reader reaches the kind, message, action, '
        'close in that order', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester);

      expect(_isStacked(tester, label), stacked);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusIsIn(tester, _inkWellOf(find.text(label))), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        _focusIsIn(tester, _inkWellOf(find.byIcon(PhosphorIconsRegular.x))),
        isTrue,
      );

      final labels = _readingOrderLabels(tester);
      final positions = [
        for (final part in ['Error', 'Could not save', label, 'Close it'])
          labels.indexWhere((text) => text.contains(part)),
      ];
      expect(positions, everyElement(greaterThanOrEqualTo(0)));
      expect(positions, orderedEquals([...positions]..sort()));
      handle.dispose();
    });
  }

  for (final width in [40.0, 128.0, 136.0, 144.0]) {
    testWidgets('a look ${width}dp wide with a short action stacks it under '
        'the message and renders with no overflow', (tester) async {
      await tester.pumpWidget(
        _app(
          (_) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: StratumToastPlainLook(
                notice: _notice(
                  action: StratumToastAction(label: 'Ok', onPressed: () {}),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(_isStacked(tester, 'Ok'), isTrue);
    });
  }

  for (final (name, notice, scale) in [
    ('an inline action', _longNotice('Undo'), 1.0),
    ('a stacked action', _longNotice(_thaiAction), 2.0),
  ]) {
    testWidgets('intrinsic height: inside an IntrinsicHeight row, $name '
        'renders with no exception at the height it has laid out alone', (
      tester,
    ) async {
      const barWidth = 8.0;
      Widget framed(BuildContext context, Widget child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child,
      );
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final look = StratumToastPlainLook(notice: notice);

      await tester.pumpWidget(
        _app(
          (context) => framed(
            context,
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 390 - barWidth, child: look),
            ),
          ),
        ),
      );
      await tester.pump();
      final alone = tester.getSize(find.byType(StratumToastPlainLook)).height;

      await tester.pumpWidget(
        _app(
          (context) => framed(
            context,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(width: barWidth),
                  Expanded(child: look),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StratumToastPlainLook)).height, alone);
    });
  }

  for (final direction in TextDirection.values) {
    testWidgets('target size: in ${direction.name} text, an action label wider '
        'than the message slot wraps inside the look and clears the icon and '
        'close button', (tester) async {
      final label = 'Retry the whole upload ${'again ' * 20}';
      await tester.pumpWidget(
        _app(
          (_) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 390,
              child: Directionality(
                textDirection: direction,
                child: StratumToastPlainLook(
                  notice: _notice(
                    action: StratumToastAction(label: label, onPressed: () {}),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      final look = tester.getRect(find.byType(StratumToastPlainLook));
      final action = tester.getRect(find.text(label));
      final close = tester.getRect(
        _inkWellOf(find.byIcon(PhosphorIconsRegular.x)),
      );
      final icon = tester.getRect(
        find.byIcon(PhosphorIconsRegular.warningCircle),
      );
      expect(look.contains(action.topLeft), isTrue);
      expect(look.contains(action.bottomRight), isTrue);
      expect(action.overlaps(close), isFalse);
      expect(action.overlaps(icon), isFalse);
    });
  }

  for (final width in [40.0, 130.0, 200.0, 390.0]) {
    testWidgets('dry layout: at ${width}dp wide with a label wider than the '
        'row, the look sizes the same in dry and real layout', (tester) async {
      await tester.pumpWidget(
        _app(
          (_) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: StratumToastPlainLook(
                notice: _longNotice('Retry ${'again ' * 20}'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      final look = tester.renderObject<RenderBox>(
        find.byType(StratumToastPlainLook),
      );
      expect(look.getDryLayout(look.constraints), look.size);
    });
  }

  testWidgets('baseline: a baseline-aligned parent sizes the same in dry and '
      'real layout', (tester) async {
    await tester.pumpWidget(
      _app(
        (_) => Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 390,
            child: Row(
              key: const Key('baseline row'),
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                const Text('Sibling', style: TextStyle(fontSize: 40)),
                Expanded(
                  child: StratumToastPlainLook(
                    notice: _notice(
                      action: StratumToastAction(
                        label: 'Undo',
                        onPressed: () {},
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    final row = tester.renderObject<RenderBox>(
      find.byKey(const Key('baseline row')),
    );
    expect(row.getDryLayout(row.constraints), row.size);
  });

  testWidgets('target size: stacked at twice the text size, the action and '
      'close button keep their labels and meet the platform sizes', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpStacked(tester);

    expect(_isStacked(tester, _thaiAction), isTrue);
    expect(tester.takeException(), isNull);
    // The stacked column wraps its content, never filling the window height.
    expect(
      tester.getSize(find.byType(StratumToastPlainLook)).height,
      lessThan(500),
    );
    expect(find.bySemanticsLabel(_thaiAction), findsOneWidget);
    expect(find.bySemanticsLabel('Close it'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('drawn alone in an unbounded width, it reports a '
      'layout error, as its doc says', (tester) async {
    // One bad constraint cascades into later layout errors; the first
    // one names the cause.
    final reported = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) =>
        reported.add(details.exceptionAsString());
    addTearDown(() => FlutterError.onError = previous);

    await tester.pumpWidget(
      _app((_) => Row(children: [StratumToastPlainLook(notice: _notice())])),
    );

    expect(reported, isNotEmpty);
    expect(reported.first, contains('BoxConstraints forces an infinite'));
  });

  testWidgets('the action runs its callback, then closes the '
      'notice, as the close button does', (tester) async {
    var closed = 0;
    var pressed = 0;
    await tester.pumpWidget(
      _app(
        (_) => Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 360,
            child: StratumToastPlainLook(
              notice: _notice(
                close: () => closed++,
                action: StratumToastAction(
                  label: 'Undo',
                  onPressed: () => pressed++,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Undo'));
    await tester.pump();

    expect(pressed, 1);
    expect(closed, 1);
  });

  testWidgets('an app builder that wraps the plain look renders '
      'it inside the host', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: StratumToastHost(
            builder: (context, notice) => Padding(
              padding: const EdgeInsets.all(3),
              child: StratumToastPlainLook(notice: notice),
            ),
            child: child!,
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => context.showToast(message: 'Wrapped'),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.text('Wrapped'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Wrapped'),
        matching: find.byType(StratumToastPlainLook),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('Wrapped'), findsNothing);
  });
}
