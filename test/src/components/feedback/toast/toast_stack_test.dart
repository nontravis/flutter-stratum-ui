import 'package:flutter/rendering.dart'
    show
        ClipRectLayer,
        ContainerLayer,
        Layer,
        OpacityLayer,
        RenderObject,
        RendererBinding,
        SemanticsNode;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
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
import 'package:toastification/toastification.dart'
    show ToastificationWrapper, toastification;

import '../../common/fakes/fake_stratum_theme.dart';

// The float peek stack: the newest notice of a corner whole, the older ones
// as slivers, and how hover, focus, a sliver tap, the host shortcut, and a
// tap outside expand and collapse it while every timer waits.

void _noop() {}

const _phone = Size(390, 844);

const _bottomEnd = StratumToastPlacement.float(StratumToastCorner.bottomEnd);
const _topEnd = StratumToastPlacement.float(StratumToastCorner.topEnd);

/// A phone-sized test view, logical pixels, reset after the test.
void _view(WidgetTester tester) {
  tester.view.physicalSize = _phone;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [home] under the theme and the toast host above the app's navigator,
/// with [builder] replacing every look when set and [media] editing the
/// view's media data when set.
Widget _app(
  Widget home, {
  StratumToastBuilder? builder,
  MediaQueryData Function(MediaQueryData data)? media,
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
    return media == null
        ? app
        : MediaQuery(data: media(MediaQuery.of(context)), child: app);
  },
  home: Scaffold(body: home),
);

/// One action per message, labeled after it, so each notice holds a
/// focusable button and closes after its longer time.
StratumFeedbackAction _action(String message) =>
    StratumFeedbackAction(label: 'Act $message', onPressed: _noop);

/// A `go` button that shows one notice per entry of [messages] at
/// [placement], in order, each with an action when [withActions].
Widget _go(
  List<String> messages, {
  StratumToastPlacement placement = _bottomEnd,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  FeedbackState? kind,
  StratumToastLayout layout = StratumToastLayout.card,
  WidgetSize? size,
  bool withActions = false,
}) => Builder(
  builder: (c) => TextButton(
    onPressed: () {
      for (final message in messages) {
        c.showToast(
          message: message,
          placement: placement,
          accent: accent,
          kind: kind,
          layout: layout,
          size: size,
          primaryAction: withActions ? _action(message) : null,
        );
      }
    },
    child: const Text('go'),
  ),
);

/// Pumps [app], taps `go`, and settles.
Future<void> _showFrom(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

/// The stack slot of the notice holding [message].
Finder _slot(String message) => find.ancestor(
  of: find.text(message),
  matching: find.byType(ToastStackSlot),
);

/// The surface of the notice holding [message], under its slot.
Finder _fill(String message) => find
    .descendant(of: _slot(message), matching: find.byType(ContainerLayout))
    .first;

Rect _slotRect(WidgetTester tester, String message) =>
    tester.getRect(_slot(message));

/// The expanded gap between notices, `space.2xs`.
double _gap(WidgetTester tester) =>
    tester.element(find.byType(ToastStackSlot).first).theme.space.xs2;

/// How much of a medium older notice shows as a sliver, `space.sm`.
double _peek(WidgetTester tester) =>
    tester.element(find.byType(ToastStackSlot).first).theme.space.sm;

/// Whether the notice holding [message] shows whole with one gap toward the
/// newer notice: its slot is its surface plus the gap.
void _expectWholeAndSpaced(WidgetTester tester, String message) => expect(
  _slotRect(tester, message).height,
  closeTo(tester.getRect(_fill(message)).height + _gap(tester), 0.01),
  reason: '$message shows whole',
);

/// The drawn sliver of the notice holding [message].
Rect _sliverRect(WidgetTester tester, String message) => tester.getRect(
  find.descendant(of: _slot(message), matching: find.byType(ToastSliver)),
);

/// Whether the notice holding [message] shows as a sliver: its slot draws
/// a sliver of the medium extent and holds no whole notice.
void _expectSliver(WidgetTester tester, String message) {
  expect(
    _sliverRect(tester, message).height,
    closeTo(_peek(tester), 0.01),
    reason: '$message draws a sliver',
  );
  expect(
    _slotRect(tester, message).height,
    lessThanOrEqualTo(_leastTarget + 0.01),
    reason: '$message shows no whole notice',
  );
}

/// The least tap target a sliver's hit rect reaches, in logical px.
const double _leastTarget = 24;

/// The semantics node labeled [label] in the whole tree, or null.
SemanticsNode? _semanticsNode(WidgetTester tester, String label) {
  SemanticsNode? found;
  bool visit(SemanticsNode node) {
    if (node.label == label) found = node;
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// The style of the [index]th sliver drawn.
WidgetStyle _sliverStyle(WidgetTester tester, int index) => tester
    .widget<ContainerLayout>(
      find
          .descendant(
            of: find.byType(ToastSliver).at(index),
            matching: find.byType(ContainerLayout),
          )
          .first,
    )
    .style!;

/// Requests focus on the node labeled [label] through its semantics `focus`
/// action: a tap on a notice's button closes it.
void _focusViaSemantics(WidgetTester tester, String label) {
  final id = tester.getSemantics(find.bySemanticsLabel(label)).id;
  tester.binding.renderViews.single.owner!.semanticsOwner!.performAction(
    id,
    SemanticsAction.focus,
  );
}

/// Pins the stack of the corner holding [older] by a touch tap on its
/// sliver, then settles.
Future<void> _tapSliver(WidgetTester tester, String older) async {
  await tester.tapAt(_slotRect(tester, older).center);
  await tester.pumpAndSettle();
}

/// Every rect clip layer the screen paints through.
List<ClipRectLayer> _clipLayers() => _layers<ClipRectLayer>();

/// Every layer of type [T] the screen paints through.
List<T> _layers<T extends Layer>() {
  final clips = <T>[];
  void visit(Layer? layer) {
    if (layer is T) clips.add(layer);
    if (layer is! ContainerLayer) return;
    for (
      var child = layer.firstChild;
      child != null;
      child = child.nextSibling
    ) {
      visit(child);
    }
  }

  visit(RendererBinding.instance.renderViews.first.debugLayer);
  return clips;
}

void main() {
  testWidgets('a whole notice paints its shadow uncut', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a'])));
    expect(_clipLayers(), isEmpty, reason: 'a lone notice');
    await tester.pumpWidget(const SizedBox());
    await _showFrom(tester, _app(_go(['a', 'b'])));
    await _tapSliver(tester, 'a');
    _expectWholeAndSpaced(tester, 'a');
    expect(_clipLayers(), isEmpty, reason: 'an expanded stack');
    // Collapsed, the older look is cut only along its edge toward the
    // newer notice.
    await tester.tapAt(const Offset(10, 100));
    await tester.pumpAndSettle();
    final cut = _clipLayers().single.clipRect!;
    final slot = _slotRect(tester, 'a');
    expect(cut.left, lessThan(0));
    expect(cut.right, greaterThan(slot.width));
    expect(cut.top, lessThan(0));
    expect(cut.bottom, closeTo(slot.height, 0.01));
  });

  for (final placement in [_bottomEnd, _topEnd]) {
    final atTop = placement == _topEnd;
    final corner = atTop ? 'top' : 'bottom';

    /// The outer edge of the notice holding [message]: its slot's edge away
    /// from the screen edge.
    double edgeOf(WidgetTester tester, String message) {
      final slot = _slotRect(tester, message);
      return atTop ? slot.bottom : slot.top;
    }

    /// Fails when an edge in [paths] turns back or passes its rest, the
    /// edge once settled.
    void expectTowardRest(
      WidgetTester tester,
      Map<String, List<double>> paths,
    ) {
      for (final MapEntry(key: message, value: path) in paths.entries) {
        final rest = edgeOf(tester, message);
        final sign = (rest - path.first).sign;
        for (var i = 1; i < path.length; i++) {
          expect(
            (path[i] - path[i - 1]) * sign,
            greaterThanOrEqualTo(-0.01),
            reason: '$message turns back at frame $i: $path',
          );
          expect(
            (rest - path[i]) * sign,
            greaterThanOrEqualTo(-0.01),
            reason: '$message passes its rest $rest at frame $i: $path',
          );
        }
      }
    }

    testWidgets('older notices move only toward their rest while a fourth '
        'enters and the oldest leaves ($corner corner)', (tester) async {
      _view(tester);
      late BuildContext context;
      await _showFrom(
        tester,
        _app(
          Builder(
            builder: (c) {
              context = c;
              return _go(['a', 'b', 'c'], placement: placement);
            },
          ),
        ),
      );
      context.showToast(message: 'd', placement: placement);
      final paths = {'b': <double>[], 'c': <double>[]};
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        for (final MapEntry(key: message, value: path) in paths.entries) {
          path.add(edgeOf(tester, message));
        }
      }
      await tester.pumpAndSettle();
      expectTowardRest(tester, paths);
    });

    for (final (label, extraAt) in [('', null), (', a third mid-way', 5)]) {
      testWidgets('an older notice moves only toward its rest while a newer '
          'one enters ($corner corner$label)', (tester) async {
        _view(tester);
        late BuildContext context;
        await _showFrom(
          tester,
          _app(
            Builder(
              builder: (c) {
                context = c;
                return _go(['a'], placement: placement);
              },
            ),
          ),
        );
        context.showToast(message: 'b', placement: placement);
        final older = extraAt == null ? ['a'] : ['a', 'b'];
        final paths = {for (final m in older) m: <double>[]};
        for (var frame = 0; frame < 30; frame++) {
          if (frame == extraAt) {
            context.showToast(message: 'c', placement: placement);
          }
          await tester.pump(const Duration(milliseconds: 16));
          for (final message in older) {
            if (frame >= (message == 'b' ? (extraAt ?? 0) + 1 : 0)) {
              paths[message]!.add(edgeOf(tester, message));
            }
          }
        }
        await tester.pumpAndSettle();
        expectTowardRest(tester, paths);
      });
    }
  }

  testWidgets('a resting stack adds no opacity layer around its notices', (
    tester,
  ) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    final corner = find.byType(ToastFloatCorner);
    expect(
      find.ancestor(of: corner, matching: find.byType(FadeTransition)),
      findsNothing,
    );
    // Every render object from the corner down to each look and sliver;
    // a look's own controls are its business.
    final looks = {
      for (final look in find.byType(StratumToastPlainLook).evaluate())
        look.renderObject,
    };
    final layered = <RenderObject>[];
    void visit(RenderObject node) {
      if (looks.contains(node)) return;
      if (node.debugLayer is OpacityLayer) layered.add(node);
      node.visitChildren(visit);
    }

    visit(tester.renderObject(corner));
    expect(layered, isEmpty);
    // Every opacity layer in the tree belongs to a repaint boundary, so no
    // fade pushes one of its own at rest.
    final boundaries = <Layer>{};
    void own(RenderObject node) {
      if (node.debugLayer case final OpacityLayer layer) boundaries.add(layer);
      node.visitChildren(own);
    }

    own(tester.binding.renderViews.single);
    expect(_layers<OpacityLayer>().toSet(), boundaries);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  for (final (opacity, clipLayers) in [(0.5, 1), (1.0, 0)]) {
    testWidgets('a toast fade at opacity $opacity under a clip makes the clip '
        '${clipLayers == 1 ? 'a layer' : 'a canvas clip'}', (tester) async {
      await tester.pumpWidget(
        Center(
          child: ClipRect(
            child: ToastFade(
              opacity: AlwaysStoppedAnimation(opacity),
              child: const ColoredBox(
                color: Color(0xFF000000),
                child: SizedBox.square(dimension: 20),
              ),
            ),
          ),
        ),
      );
      expect(_layers<ClipRectLayer>(), hasLength(clipLayers));
    });
  }

  testWidgets('a lone float notice shows no sliver', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a'])));
    expect(find.byType(ToastSliver), findsNothing);
    expect(_slotRect(tester, 'a'), tester.getRect(_fill('a')));
  });

  testWidgets('three notices in a bottom corner show the newest whole and '
      'two slivers above it', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    expect(_slotRect(tester, 'c'), tester.getRect(_fill('c')));
    _expectSliver(tester, 'b');
    _expectSliver(tester, 'a');
    expect(_slotRect(tester, 'b').bottom, _slotRect(tester, 'c').top);
    expect(_slotRect(tester, 'a').bottom, _slotRect(tester, 'b').top);
    expect(find.byType(ToastSliver), findsNWidgets(2));
    // The sliver draws the Figma second toast: the popover fill and the
    // light ring, rounded on top and square against the newest.
    final theme = tester.element(find.byType(ToastSliver).first).theme;
    final radius = Radius.circular(theme.radius.cardSmall);
    final style = _sliverStyle(tester, 0);
    expect(style.backgroundColor, theme.color.background.control.popover);
    expect(style.borderRadius, BorderRadius.vertical(top: radius));
    expect(
      style.border,
      Border.all(color: theme.color.border.defaults.normal, width: 0.5),
    );
  });

  testWidgets('three notices in a top corner show the slivers below the '
      'newest', (tester) async {
    _view(tester);
    await _showFrom(
      tester,
      _app(
        _go(
          ['a', 'b', 'c'],
          placement: _topEnd,
          accent: StratumFeedbackAccent.medium,
        ),
      ),
    );
    expect(_slotRect(tester, 'c'), tester.getRect(_fill('c')));
    _expectSliver(tester, 'b');
    _expectSliver(tester, 'a');
    expect(_slotRect(tester, 'b').top, _slotRect(tester, 'c').bottom);
    expect(_slotRect(tester, 'a').top, _slotRect(tester, 'b').bottom);
    // Mirrored: rounded below, square against the newest, and the medium
    // accent's bar on the outer side.
    final theme = tester.element(find.byType(ToastSliver).first).theme;
    final style = _sliverStyle(tester, 0);
    expect(
      style.borderRadius,
      BorderRadius.vertical(bottom: Radius.circular(theme.radius.cardSmall)),
    );
    expect(
      style.border,
      Border(
        bottom: BorderSide(color: theme.color.icon.defaults.primary, width: 4),
      ),
    );
  });

  for (final size in [WidgetSize.medium, WidgetSize.small]) {
    testWidgets('a ${size.name} sliver shows its Figma extent and each sliver '
        'narrows on both sides by its depth', (tester) async {
      _view(tester);
      await _showFrom(tester, _app(_go(['a', 'b', 'c'], size: size)));
      final space = tester
          .element(find.byType(ToastStackSlot).first)
          .theme
          .space;
      final extent = size == WidgetSize.small ? space.xs2 : space.sm;
      expect(_slotRect(tester, 'b').height, closeTo(extent, 0.01));
      final newest = tester.getRect(_fill('c'));
      for (final (message, inset) in [('b', 20.0), ('a', 40.0)]) {
        final sliver = tester.getRect(
          find.descendant(
            of: _slot(message),
            matching: find.byType(ToastSliver),
          ),
        );
        expect(sliver.left, closeTo(newest.left + inset, 0.01));
        expect(sliver.right, closeTo(newest.right - inset, 0.01));
        expect(sliver.height, closeTo(extent, 0.01));
      }
    });
  }

  for (final placement in [_bottomEnd, _topEnd]) {
    final atTop = placement == _topEnd;
    testWidgets('hovering the stack expands it and pauses every timer until '
        'the pointer leaves (${atTop ? 'top' : 'bottom'} corner)', (
      tester,
    ) async {
      _view(tester);
      await _showFrom(tester, _app(_go(['a', 'b', 'c'], placement: placement)));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_fill('c')));
      await tester.pumpAndSettle();
      _expectWholeAndSpaced(tester, 'b');
      _expectWholeAndSpaced(tester, 'a');
      // Expanded, the newest stays nearest its edge and the oldest sits
      // farthest from it.
      final a = _slotRect(tester, 'a');
      final c = _slotRect(tester, 'c');
      expect(atTop ? c.top < a.top : c.bottom > a.bottom, isTrue);
      await tester.pump(const Duration(seconds: 10));
      for (final message in ['a', 'b', 'c']) {
        expect(find.text(message), findsOneWidget);
      }
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      _expectSliver(tester, 'b');
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      for (final message in ['a', 'b', 'c']) {
        expect(find.text(message), findsNothing);
      }
    });
  }

  group('nested hosts at one corner', () {
    /// An outer host that shows `O1` and `O2`, over an inner host that shows
    /// `I1`, each from its own button.
    Widget nested() => _app(
      Column(
        children: [
          _go(['O1', 'O2']),
          StratumToastHost(
            child: Builder(
              builder: (c) => TextButton(
                onPressed: () =>
                    c.showToast(message: 'I1', placement: _bottomEnd),
                child: const Text('inner'),
              ),
            ),
          ),
        ],
      ),
    );

    Future<void> showAll(WidgetTester tester) async {
      _view(tester);
      await tester.pumpWidget(nested());
      await tester.tap(find.text('go'));
      await tester.tap(find.text('inner'));
      await tester.pumpAndSettle();
    }

    testWidgets('each host draws its own newest notice whole and counts '
        'slivers from its own notices only', (tester) async {
      await showAll(tester);

      expect(_slotRect(tester, 'O2'), tester.getRect(_fill('O2')));
      expect(_slotRect(tester, 'I1'), tester.getRect(_fill('I1')));
      _expectSliver(tester, 'O1');
      expect(find.byType(ToastSliver), findsOneWidget);
    });

    testWidgets('expanding one host pauses only its own timers', (
      tester,
    ) async {
      await showAll(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_fill('O2')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(find.text('O1'), findsOneWidget);
      expect(find.text('O2'), findsOneWidget);
      expect(find.text('I1'), findsNothing);
      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('a host disposed while its stack is expanded takes its open '
        'notices off every list the frame after', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          StratumToastHost(
            child: Builder(
              builder: (c) => TextButton(
                onPressed: () =>
                    c.showToast(message: 'I1', placement: _bottomEnd),
                child: const Text('inner'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('inner'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_fill('I1')));
      await tester.pump();
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pump();

      expect(find.text('I1'), findsNothing);
      final listed = toastification.managers.values.expand(
        (manager) => manager.notifications,
      );
      expect(listed, isEmpty);
      await mouse.removePointer();
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('a host disposed in the frame its first notice lands leaves '
        'no item behind and throws nothing', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          StratumToastHost(
            child: Builder(
              builder: (c) => TextButton(
                onPressed: () =>
                    c.showToast(message: 'I1', placement: _bottomEnd),
                child: const Text('inner'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('inner'));
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      final listed = toastification.managers.values.expand(
        (manager) => manager.notifications,
      );
      expect(listed, isEmpty);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('closing a notice of one host leaves the other host notices', (
      tester,
    ) async {
      await showAll(tester);
      tester.element(find.text('inner')).dismissAllToasts();
      await tester.pumpAndSettle();

      expect(find.text('I1'), findsNothing);
      expect(find.text('O2'), findsOneWidget);
      expect(find.text('O1'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });
  });

  testWidgets('focus inside the stack expands it', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    await _showFrom(tester, _app(_go(['a', 'b', 'c'], withActions: true)));
    _expectSliver(tester, 'a');
    _focusViaSemantics(tester, 'Act a');
    await tester.pumpAndSettle();
    _expectWholeAndSpaced(tester, 'a');
    _expectWholeAndSpaced(tester, 'b');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    _expectSliver(tester, 'a');
    handle.dispose();
  });

  testWidgets('pointer and drag: a tap on a sliver expands the stack until a '
      'tap outside', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    await _tapSliver(tester, 'b');
    _expectWholeAndSpaced(tester, 'b');
    _expectWholeAndSpaced(tester, 'a');
    // No pointer rests on it and no focus is inside, yet it stays expanded
    // and every notice outlasts its close time.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    _expectWholeAndSpaced(tester, 'b');
    await tester.tapAt(const Offset(10, 100));
    await tester.pumpAndSettle();
    _expectSliver(tester, 'b');
  });

  testWidgets('a tap outside an expanded stack collapses it, reaches the '
      'control under it, and resumes each timer', (tester) async {
    _view(tester);
    var hits = 0;
    await _showFrom(
      tester,
      _app(
        Column(
          children: [
            _go(['a', 'b', 'c']),
            TextButton(onPressed: () => hits++, child: const Text('hit')),
          ],
        ),
      ),
    );
    await _tapSliver(tester, 'b');
    await tester.pump(const Duration(seconds: 10));
    await tester.tap(find.text('hit'));
    await tester.pumpAndSettle();
    expect(hits, 1);
    _expectSliver(tester, 'b');
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    for (final message in ['a', 'b', 'c']) {
      expect(find.text(message), findsNothing);
    }
  });

  testWidgets('a tap outside collapses the stack under an app wrapper above '
      'the app', (tester) async {
    _view(tester);
    await tester.pumpWidget(
      ToastificationWrapper(child: _app(_go(['a', 'b', 'c']))),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await _tapSliver(tester, 'b');
    _expectWholeAndSpaced(tester, 'b');
    await tester.tapAt(const Offset(10, 100));
    await tester.pumpAndSettle();
    _expectSliver(tester, 'b');
  });

  testWidgets('a tap outside while focus is inside gives focus to a '
      'focusable control, else to the focus return', (tester) async {
    _view(tester);
    final first = FocusNode(debugLabel: 'first');
    final second = FocusNode(debugLabel: 'second');
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await _showFrom(
      tester,
      _app(
        Column(
          children: [
            _go(['a', 'b', 'c'], withActions: true),
            TextField(focusNode: first),
            TextField(focusNode: second),
          ],
        ),
      ),
    );
    first.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pumpAndSettle();
    _expectWholeAndSpaced(tester, 'b');
    // A field takes focus on its own tap.
    await tester.tap(find.byType(TextField).last);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, second);
    _expectSliver(tester, 'b');
    // Elsewhere, focus goes where the host returns it: the field that
    // held it before the notice.
    first.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pumpAndSettle();
    _expectWholeAndSpaced(tester, 'b');
    await tester.tapAt(const Offset(10, 400));
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, first);
    _expectSliver(tester, 'b');
  });

  testWidgets('keyboard and focus: the host shortcut expands the stack it '
      'focuses', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'], withActions: true)));
    _expectSliver(tester, 'b');
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pumpAndSettle();
    _expectWholeAndSpaced(tester, 'b');
    _expectWholeAndSpaced(tester, 'a');
  });

  testWidgets('the stack animates its expand and collapse on the sine curve '
      'over the normal duration', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    final duration = tester
        .element(find.byType(ToastStackSlot).first)
        .theme
        .animation
        .normal
        .duration!;
    final whole = tester.getRect(_fill('b')).height + _gap(tester);
    await tester.tapAt(_slotRect(tester, 'b').center);
    await tester.pump();
    await tester.pump(duration * 0.25);
    final expected =
        _peek(tester) +
        (whole - _peek(tester)) * Curves.easeInOutSine.transform(0.25);
    expect(_slotRect(tester, 'b').height, closeTo(expected, 0.5));
    await tester.pumpAndSettle();
    _expectWholeAndSpaced(tester, 'b');
    await tester.tapAt(const Offset(10, 100));
    await tester.pump();
    await tester.pump(duration * 0.5);
    final height = _slotRect(tester, 'b').height;
    expect(height, greaterThan(_peek(tester)));
    expect(height, lessThan(whole));
  });

  for (final (source, app, platform) in [
    ('app', true, false),
    ('platform', false, true),
  ]) {
    testWidgets('reduced motion: under $source reduced motion the stack '
        'expands and collapses at once', (tester) async {
      _view(tester);
      if (platform) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      await _showFrom(
        tester,
        _app(
          _go(['a', 'b', 'c']),
          media: (data) => data.copyWith(disableAnimations: app),
        ),
      );
      await tester.tapAt(_slotRect(tester, 'b').center);
      await tester.pump();
      _expectWholeAndSpaced(tester, 'b');
      await tester.tapAt(const Offset(10, 100));
      await tester.pump();
      _expectSliver(tester, 'b');
    });
  }

  for (final (source, app, platform) in [
    ('app', true, false),
    ('platform', false, true),
  ]) {
    testWidgets('reduced motion: under $source reduced motion a newer notice '
        'enters and moves the older one at once', (tester) async {
      _view(tester);
      if (platform) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      late BuildContext context;
      await _showFrom(
        tester,
        _app(
          Builder(
            builder: (c) {
              context = c;
              return _go(['a', 'b', 'c']);
            },
          ),
          media: (data) => data.copyWith(disableAnimations: app),
        ),
      );
      // A fourth enters while the oldest leaves.
      context.showToast(message: 'd', placement: _bottomEnd);
      await tester.pump();
      final rects = {
        for (final m in ['b', 'c', 'd']) m: _slotRect(tester, m),
      };
      await tester.pumpAndSettle();
      expect(find.text('a'), findsNothing);
      for (final MapEntry(key: message, value: rect) in rects.entries) {
        expect(rect, _slotRect(tester, message), reason: message);
      }
      // A show and a dismiss-all in one handler leave nothing behind.
      context
        ..showToast(message: 'e', placement: _bottomEnd)
        ..dismissAllToasts();
      await tester.pumpAndSettle();
      expect(find.text('e'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('dismiss all while expanded leaves no paused timer and returns '
      'focus', (tester) async {
    _view(tester);
    final field = FocusNode(debugLabel: 'field');
    addTearDown(field.dispose);
    await _showFrom(
      tester,
      _app(
        Column(
          children: [
            _go(['a', 'b', 'c'], withActions: true),
            TextField(focusNode: field),
          ],
        ),
      ),
    );
    field.requestFocus();
    await tester.pump();
    // A sliver tap pins the stack while focus stays in the field; the
    // shortcut then moves focus inside the pinned stack.
    await _tapSliver(tester, 'b');
    _expectWholeAndSpaced(tester, 'b');
    expect(FocusManager.instance.primaryFocus, field);
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pumpAndSettle();
    final context = tester.element(find.text('go'));
    StratumToastHost.of(context).dismissAll();
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);
    expect(FocusManager.instance.primaryFocus, field);
    // A fresh notice there draws whole and closes on its own time.
    context.showToast(message: 'fresh', placement: _bottomEnd);
    await tester.pumpAndSettle();
    expect(find.text('fresh'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('fresh'), findsNothing);
  });

  for (final placement in [_bottomEnd, _topEnd]) {
    testWidgets('slivers keep the newest notice still when older texts '
        'differ in height (${placement == _topEnd ? 'top' : 'bottom'})', (
      tester,
    ) async {
      _view(tester);
      final long = 'long ' * 40;
      await _showFrom(tester, _app(_go(['newest'], placement: placement)));
      final alone = tester.getRect(_fill('newest'));
      await tester.pumpWidget(const SizedBox());
      await _showFrom(
        tester,
        _app(_go(['short', long.trim(), 'newest'], placement: placement)),
      );
      expect(tester.getRect(_fill('newest')), alone);
      _expectSliver(tester, 'short');
      _expectSliver(tester, long.trim());
    });
  }

  testWidgets('an app builder notice still counts in the sliver count', (
    tester,
  ) async {
    _view(tester);
    await _showFrom(
      tester,
      _app(
        _go(['a', 'b', 'c']),
        builder: (context, notice) =>
            SizedBox(height: 60, child: Text(notice.message)),
      ),
    );
    expect(find.byType(ToastSliver), findsNWidgets(2));
    _expectSliver(tester, 'b');
    _expectSliver(tester, 'a');
    expect(_slotRect(tester, 'c').height, 60);
  });

  for (final size in [WidgetSize.medium, WidgetSize.small]) {
    testWidgets('target size: the slivers take a tap across the least target '
        'height at the ${size.name} size, never over the newest notice', (
      tester,
    ) async {
      _view(tester);
      await _showFrom(tester, _app(_go(['a', 'b'], size: size)));
      final sliver = _sliverRect(tester, 'a');
      final newest = tester.getRect(_fill('b'));
      expect(newest.top, greaterThanOrEqualTo(sliver.bottom - 0.01));
      // A tap just inside the target's outer edge, away from the screen
      // edge, pins the stack.
      await tester.tapAt(
        Offset(sliver.center.dx, sliver.bottom - _leastTarget + 0.5),
      );
      await tester.pumpAndSettle();
      _expectWholeAndSpaced(tester, 'a');
    });
  }

  testWidgets('a tap or hover in the gutter beside an inset sliver leaves '
      'the stack collapsed', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    final sliver = _sliverRect(tester, 'b');
    final gutter = Offset(sliver.left - 5, sliver.center.dy);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: gutter);
    await tester.pumpAndSettle();
    _expectSliver(tester, 'b');
    await mouse.removePointer();
    await tester.tapAt(gutter);
    await tester.pumpAndSettle();
    _expectSliver(tester, 'b');
  });

  testWidgets('mouse cursor: a mouse resting on a sliver shows the click '
      'cursor', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: _sliverRect(tester, 'b').center);
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.click,
    );
    await mouse.removePointer();
    await tester.pumpAndSettle();
  });

  testWidgets('a mouse close of the hovered newest notice keeps the stack '
      'expanded under the pointer', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(_fill('c')));
    await tester.pumpAndSettle();
    final stack = tester.widget<ToastStackSlot>(_slot('c')).stack;
    final flips = <bool>[];
    void record() => flips.add(stack.expanded);
    stack.addListener(record);
    addTearDown(() => stack.removeListener(record));
    final close = find.descendant(
      of: _slot('c'),
      matching: find.byType(StratumModalCloseButton),
    );
    await mouse.moveTo(tester.getCenter(close));
    await tester.pump();
    await mouse.down(tester.getCenter(close));
    await mouse.up();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('c'), findsNothing);
    expect(flips, isNot(contains(false)));
    _expectWholeAndSpaced(tester, 'a');
  });

  testWidgets('screen reader: a collapsed older notice keeps its button in '
      'the semantics tree, and focusing it expands the stack', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    await _showFrom(tester, _app(_go(['a', 'b', 'c'], withActions: true)));
    _expectSliver(tester, 'b');
    final node = _semanticsNode(tester, 'Act b');
    expect(node, isNotNull);
    expect(node!.flagsCollection.isHidden, isFalse);
    expect(node.getSemanticsData().hasAction(SemanticsAction.focus), isTrue);
    _focusViaSemantics(tester, 'Act b');
    await tester.pumpAndSettle();
    _expectWholeAndSpaced(tester, 'b');
    _expectWholeAndSpaced(tester, 'a');
    handle.dispose();
  });

  testWidgets('a fourth notice draws at most two slivers while the oldest '
      'leaves', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(
      tester,
      _app(
        Builder(
          builder: (c) {
            context = c;
            return _go(['a', 'b', 'c']);
          },
        ),
      ),
    );
    context.showToast(message: 'd', placement: _bottomEnd);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(ToastSliver).evaluate().length, lessThanOrEqualTo(2));
    }
    await tester.pumpAndSettle();
  });

  for (final placement in [_bottomEnd, _topEnd]) {
    testWidgets('each sliver casts the toast shadow under the newest notice '
        '(${placement == _topEnd ? 'top' : 'bottom'} corner)', (tester) async {
      _view(tester);
      await _showFrom(tester, _app(_go(['a', 'b', 'c'], placement: placement)));
      final theme = tester.element(find.byType(ToastSliver).first).theme;
      for (final index in [0, 1]) {
        expect(_sliverStyle(tester, index).dropShadow, theme.shadow.level4);
      }
      // The newest paints last, over the shadows of the slivers.
      final order = <RenderObject>[];
      void visit(RenderObject node) {
        order.add(node);
        node.visitChildren(visit);
      }

      visit(tester.binding.renderViews.single);
      final newest = order.indexOf(tester.renderObject(_fill('c')));
      for (final sliver in find.byType(ToastSliver).evaluate()) {
        expect(order.indexOf(sliver.renderObject!), lessThan(newest));
      }
    });
  }

  testWidgets('the stacked look draws the Figma stack: slivers flush above '
      'the newest notice, each narrower by its depth', (tester) async {
    _view(tester);
    const newest = Key('newest');
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: StratumThemeSet(light: fakeTheme),
        themeMode: ThemeMode.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 320,
              child: ToastStackColumn(
                atTop: false,
                children: [
                  for (final depth in [2, 1])
                    ToastSliverBar(
                      depth: depth,
                      kind: FeedbackState.info,
                      accent: StratumFeedbackAccent.light,
                      layout: StratumToastLayout.card,
                      size: WidgetSize.medium,
                      atTop: false,
                    ),
                  const SizedBox(key: newest, height: 88),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final card = tester.getRect(find.byKey(newest));
    final theme = tester.element(find.byType(ToastSliver).first).theme;
    final rects = [
      for (final sliver in find.byType(ToastSliver).evaluate())
        tester.getRect(find.byWidget(sliver.widget)),
    ]..sort((a, b) => b.top.compareTo(a.top));
    var edge = card.top;
    for (final (index, rect) in rects.indexed) {
      final inset = 20.0 * (index + 1);
      expect(rect.bottom, closeTo(edge, 0.01), reason: 'flush, depth $index');
      expect(rect.height, closeTo(theme.space.sm, 0.01));
      expect(rect.left, closeTo(card.left + inset, 0.01));
      expect(rect.right, closeTo(card.right - inset, 0.01));
      edge = rect.top;
    }
  });

  testWidgets('a strong sliver takes its kind fill, and a medium one its kind '
      'bar', (tester) async {
    _view(tester);
    await _showFrom(
      tester,
      _app(
        _go(
          ['a', 'b'],
          kind: FeedbackState.info,
          accent: StratumFeedbackAccent.strong,
        ),
      ),
    );
    final theme = tester.element(find.byType(ToastSliver).first).theme;
    expect(
      _sliverStyle(tester, 0).backgroundColor,
      theme.color.background.color.blue,
    );
    expect(_sliverStyle(tester, 0).border, isNull);
    await tester.pumpWidget(const SizedBox());
    await _showFrom(
      tester,
      _app(
        _go(
          ['a', 'b'],
          kind: FeedbackState.positive,
          accent: StratumFeedbackAccent.medium,
        ),
      ),
    );
    expect(
      _sliverStyle(tester, 0).border,
      Border(top: BorderSide(color: theme.color.icon.color.positive, width: 4)),
    );
  });

  for (final direction in TextDirection.values) {
    testWidgets('a medium inline sliver draws its bar at the start '
        '(${direction.name})', (tester) async {
      _view(tester);
      await _showFrom(
        tester,
        _app(
          _go(
            ['a', 'b'],
            kind: FeedbackState.negative,
            accent: StratumFeedbackAccent.medium,
            layout: StratumToastLayout.inline,
          ),
          direction: direction,
        ),
      );
      final theme = tester.element(find.byType(ToastSliver).first).theme;
      final bar = BorderSide(color: theme.color.icon.color.negative, width: 4);
      expect(
        _sliverStyle(tester, 0).border,
        direction == TextDirection.rtl ? Border(right: bar) : Border(left: bar),
      );
    });
  }

  testWidgets('an expand rebuilds no widget after its first frame', (
    tester,
  ) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    await tester.tapAt(_slotRect(tester, 'b').center);
    await tester.pump();
    var rebuilds = 0;
    debugOnRebuildDirtyWidget = (_, _) => rebuilds++;
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    debugOnRebuildDirtyWidget = null;
    expect(rebuilds, 0);
    await tester.pumpAndSettle();
  });
}
