import 'package:flutter/rendering.dart'
    show
        ClipRectLayer,
        ContainerLayer,
        Layer,
        OpacityLayer,
        RenderBox,
        RenderObject,
        RendererBinding,
        SemanticsNode,
        TransformLayer;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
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
import 'package:toastification/toastification.dart'
    show ToastificationWrapper, toastification;

import '../../common/fakes/cursor_probe.dart' show withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/toast_surface.dart';

// The float peek stack: the newest notice of a corner whole, the older ones
// as scaled cards, and how hover, focus, a tap on one, the host shortcut, and a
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
StratumButton _action(String message) =>
    StratumButton(label: 'Act $message', onPressed: _noop);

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
          primaryButton: withActions ? _action(message) : null,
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
Finder _fill(String message) => toastSurface(message);

/// The card of the notice holding [message] as drawn: scaled and moved.
Rect _slotRect(WidgetTester tester, String message) =>
    tester.getRect(_slot(message));

/// The width of the float corner holding [message].
double _cornerWidth(WidgetTester tester, String message) => tester
    .getRect(
      find.ancestor(
        of: _slot(message),
        matching: find.byType(ToastFloatCorner),
      ),
    )
    .width;

/// The width of the notice holding [message] while it shows whole: a pill's
/// own, any other's the corner's.
double _wholeWidth(WidgetTester tester, String message) {
  final look = find.ancestor(
    of: find.text(message),
    matching: find.byType(StratumToastPlainLook),
  );
  final isPill =
      look.evaluate().isNotEmpty &&
      tester.widget<StratumToastPlainLook>(look).notice.layout ==
          StratumToastLayout.compact;
  return isPill
      ? tester
            .renderObject<RenderBox>(look)
            .getMaxIntrinsicWidth(double.infinity)
      : _cornerWidth(tester, message);
}

/// Whether the notice holding [message] shows whole: its card at its whole
/// width and its own height, its content opaque.
void _expectWhole(WidgetTester tester, String message) {
  final card = _slotRect(tester, message);
  expect(
    card.width,
    closeTo(_wholeWidth(tester, message), 0.01),
    reason: '$message shows whole',
  );
  expect(
    card.height,
    closeTo(tester.getRect(_fill(message)).height, 0.01),
    reason: '$message takes its own height',
  );
  expect(_opacityOf(tester, find.text(message)), 1, reason: message);
}

/// Whether the notice holding [message] shows pushed back: its card scaled
/// down with its content faded out and its surface kept.
void _expectBack(WidgetTester tester, String message) {
  expect(
    _slotRect(tester, message).width,
    lessThan(_wholeWidth(tester, message) - 1),
    reason: '$message is scaled down',
  );
  expect(_opacityOf(tester, find.text(message)), 0, reason: message);
  expect(_opacityOf(tester, _fill(message)), 1, reason: '$message surface');
}

/// The least tap target an older card's peek reaches, in logical px.
const double _leastTarget = 24;

/// How much smaller each older card is than the one in front of it.
const double scalePerDepth = 0.1;

/// The scale of the oldest card as a fourth notice evicts it.
const double evictionScale = 0.7;

/// How much of an older large notice shows past the card in front of it.
const double largePeek = 12;

/// How much of an older medium notice shows past the card in front of it.
const double mediumPeek = 8;

/// The gap an expanded corner leaves between two notices.
const double expandedGap = 8;

/// The notice sizes the stack tests cover: both steps of the Figma stack.
const _sizes = <WidgetSize>[WidgetSize.large, WidgetSize.medium];

/// The corners the stack tests cover: one at the bottom, one at the top.
const _corners = <StratumToastPlacement>[_bottomEnd, _topEnd];

/// The curve of each corner's one timeline.
const Curve stackCurve = Curves.easeInOutSine;

/// The time of each corner's one timeline: the host's normal duration.
Duration stackDuration(WidgetTester tester) => tester
    .element(find.byType(ToastStackSlot).first)
    .theme
    .animation
    .normal
    .duration!;

/// The opacity [finder]'s one widget paints at: the product of every toast
/// fade above it.
double _opacityOf(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);
  return find
      .ancestor(of: finder, matching: find.byType(ToastFade))
      .evaluate()
      .map((element) => (element.widget as ToastFade).opacity.value)
      .fold(1.0, (product, opacity) => product * opacity);
}

/// The scale a card of [message] draws at against its whole width.
double _scaleOf(WidgetTester tester, String message) =>
    _slotRect(tester, message).width / _wholeWidth(tester, message);

/// Expects the card of [message] at a scale strictly between [from] and
/// [to], neither one yet.
void _expectScaleBetween(
  WidgetTester tester,
  String message, {
  required double from,
  required double to,
}) {
  final scale = _scaleOf(tester, message);
  final (low, high) = from < to ? (from, to) : (to, from);
  expect(scale, greaterThan(low + 0.005), reason: '$message at $scale');
  expect(scale, lessThan(high - 0.005), reason: '$message at $scale');
}

/// The edge of [rect] away from the screen edge.
double _farEdge(Rect rect, {required bool atTop}) =>
    atTop ? rect.bottom : rect.top;

/// How far the card of [back] shows past the card of [front].
double _peekPast(
  WidgetTester tester,
  String back,
  String front, {
  bool atTop = false,
}) {
  final b = _farEdge(_slotRect(tester, back), atTop: atTop);
  final f = _farEdge(_slotRect(tester, front), atTop: atTop);
  return atTop ? b - f : f - b;
}

/// A point on the strip of [message]'s card that shows past the card in
/// front of it.
Offset _peekPoint(WidgetTester tester, String message, {bool atTop = false}) {
  final card = _slotRect(tester, message);
  return Offset(card.center.dx, atTop ? card.bottom - 2 : card.top + 2);
}

/// Where [finder] sits in paint order: later paints over earlier.
int _paintIndex(WidgetTester tester, Finder finder) {
  final order = <RenderObject>[];
  void visit(RenderObject node) {
    order.add(node);
    node.visitChildren(visit);
  }

  visit(tester.binding.renderViews.single);
  return order.indexOf(tester.renderObject(finder));
}

/// The layers of the cards of the corner the screen paints through, first
/// painted first: the transform layers that share one parent and number as
/// many as the cards on screen.
List<TransformLayer> _cardLayers() {
  final cards = find.byType(ToastStackSlot).evaluate().length;
  List<TransformLayer>? found;
  void visit(Layer? layer) {
    if (layer is! ContainerLayer) return;
    final siblings = <Layer>[];
    for (var c = layer.firstChild; c != null; c = c.nextSibling) {
      siblings.add(c);
    }
    if (siblings.length == cards &&
        siblings.every((l) => l is TransformLayer)) {
      found = siblings.cast<TransformLayer>();
    }
    siblings.forEach(visit);
  }

  visit(RendererBinding.instance.renderViews.first.debugLayer);
  return found!;
}

/// The timeline's share at [fraction] of its time.
double _eased(double fraction) => stackCurve.transform(fraction);

/// [_app] around a `Builder` showing [messages] from `go`, and the
/// context below the host it hands back through [onContext].
Widget _appWith(
  List<String> messages,
  void Function(BuildContext context) onContext, {
  StratumToastPlacement placement = _bottomEnd,
  WidgetSize? size,
  bool withActions = false,
  MediaQueryData Function(MediaQueryData data)? media,
}) => _app(
  Builder(
    builder: (c) {
      onContext(c);
      return _go(
        messages,
        placement: placement,
        size: size,
        withActions: withActions,
      );
    },
  ),
  media: media,
);

/// Pumps the [rest] of a timeline and one tick past it: an animation
/// completes only on a tick after its whole time.
Future<void> _passTimeline(WidgetTester tester, Duration rest) =>
    tester.pump(rest + const Duration(milliseconds: 1));

/// Lets every notice's timer run out, so a test leaves no timer pending.
Future<void> _drain(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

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

/// Requests focus on the node labeled [label] through its semantics `focus`
/// action: a tap on a notice's button closes it.
void _focusViaSemantics(WidgetTester tester, String label) {
  final id = tester.getSemantics(find.bySemanticsLabel(label)).id;
  tester.binding.renderViews.single.owner!.semanticsOwner!.performAction(
    id,
    SemanticsAction.focus,
  );
}

/// Pins the stack of the corner holding [older] by a touch tap on the strip
/// of its card that shows, then settles.
Future<void> _tapBack(
  WidgetTester tester,
  String older, {
  bool atTop = false,
}) async {
  await tester.tapAt(_peekPoint(tester, older, atTop: atTop));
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

/// How much of an older notice of [size] shows past the card in front.
double _peekOf(WidgetSize size) =>
    size == WidgetSize.medium ? mediumPeek : largePeek;

/// A label for the case under test, so a failure names where it drifted.
String _caseLabel(
  StratumToastLayout layout,
  WidgetSize size,
  StratumToastPlacement placement,
) {
  final edge = placement == _topEnd ? 'top' : 'bottom';
  return '${layout.name} ${size.name} at the $edge';
}

/// Pumps a fresh app, shows `a`, `b`, `c` in that order at [placement] in
/// [layout] and [size], and settles.
Future<void> _showStack(
  WidgetTester tester,
  StratumToastLayout layout,
  WidgetSize size,
  StratumToastPlacement placement,
) async {
  await tester.pumpWidget(const SizedBox());
  await _showFrom(
    tester,
    _app(
      _go(['a', 'b', 'c'], placement: placement, layout: layout, size: size),
    ),
  );
}

/// Expects the cards of `b` and `a` behind the newest `c` as the same
/// cards scaled down by their depth, centered across the corner, at the
/// newest card's height, each showing the peek of [size] past the card in
/// front of it on the side away from the screen edge, its content faded out
/// and its surface kept.
void _expectStackedCards(
  WidgetTester tester,
  StratumToastLayout layout,
  WidgetSize size,
  StratumToastPlacement placement,
) {
  final atTop = placement == _topEnd;
  final label = _caseLabel(layout, size, placement);
  final newest = _slotRect(tester, 'c');
  _expectWhole(tester, 'c');
  for (final (message, front, depth) in [('b', 'c', 1), ('a', 'b', 2)]) {
    final card = _slotRect(tester, message);
    final scale = 1 - scalePerDepth * depth;
    expect(
      card.width,
      closeTo(newest.width * scale, 0.01),
      reason: '$message $label',
    );
    expect(
      card.center.dx,
      closeTo(newest.center.dx, 0.01),
      reason: '$message centered $label',
    );
    expect(
      card.height,
      closeTo(newest.height * scale, 0.01),
      reason: '$message at the newest height $label',
    );
    expect(
      _peekPast(tester, message, front, atTop: atTop),
      closeTo(_peekOf(size), 0.01),
      reason: '$message peek $label',
    );
    _expectBack(tester, message);
  }
}

/// Pins the stack open and expects every notice whole, `b` and `a` each one
/// [expandedGap] from the notice nearer the edge, then collapses it.
Future<void> _expectExpandedWholeWithGap(
  WidgetTester tester,
  StratumToastLayout layout,
  WidgetSize size,
  StratumToastPlacement placement,
) async {
  final label = _caseLabel(layout, size, placement);
  final atTop = placement == _topEnd;
  await _tapBack(tester, 'b', atTop: atTop);
  for (final message in ['a', 'b', 'c']) {
    _expectWhole(tester, message);
  }
  final c = _slotRect(tester, 'c');
  final b = _slotRect(tester, 'b');
  final a = _slotRect(tester, 'a');
  if (atTop) {
    expect(b.top - c.bottom, closeTo(expandedGap, 0.01), reason: 'b $label');
    expect(a.top - b.bottom, closeTo(expandedGap, 0.01), reason: 'a $label');
  } else {
    expect(c.top - b.bottom, closeTo(expandedGap, 0.01), reason: 'b $label');
    expect(b.top - a.bottom, closeTo(expandedGap, 0.01), reason: 'a $label');
  }
  await tester.tapAt(const Offset(10, 400));
  await _drain(tester);
}

/// Expects one notice of [layout] and [size] at the top corner to show
/// whole while three at the bottom corner push two back.
Future<void> _expectLoneNoticeShowsWhole(
  WidgetTester tester,
  StratumToastLayout layout,
  WidgetSize size,
) async {
  late BuildContext context;
  await _showFrom(tester, _appWith(['a', 'b', 'c'], (c) => context = c));
  context.showToast(
    message: 'z',
    placement: _topEnd,
    layout: layout,
    size: size,
  );
  await tester.pumpAndSettle();
  _expectWhole(tester, 'z');
  _expectBack(tester, 'b');
  _expectBack(tester, 'a');
  await _drain(tester);
}

/// Expects, under reduced motion, one pump after a third notice joins two
/// settled ones to land every older card at its depth, and one pump after
/// each tap to open and close the stack.
Future<void> _expectOnePumpSettlesStack(
  WidgetTester tester,
  StratumToastLayout layout,
  WidgetSize size,
  StratumToastPlacement placement,
) async {
  final label = _caseLabel(layout, size, placement);
  final atTop = placement == _topEnd;
  late BuildContext context;
  await _showFrom(
    tester,
    _app(
      Builder(
        builder: (c) {
          context = c;
          return _go(
            ['a', 'b'],
            placement: placement,
            layout: layout,
            size: size,
          );
        },
      ),
      media: (data) => data.copyWith(disableAnimations: true),
    ),
  );
  context.showToast(
    message: 'c',
    placement: placement,
    layout: layout,
    size: size,
  );
  await tester.pump();
  for (final (message, depth) in [('b', 1), ('a', 2)]) {
    expect(
      _scaleOf(tester, message),
      closeTo(1 - scalePerDepth * depth, 0.001),
      reason: '$message $label',
    );
  }
  final settled = {
    for (final m in ['a', 'b', 'c']) m: _slotRect(tester, m),
  };
  await tester.pumpAndSettle();
  for (final MapEntry(key: message, value: rect) in settled.entries) {
    expect(_slotRect(tester, message), rect, reason: '$message $label');
  }
  await tester.tapAt(_peekPoint(tester, 'b', atTop: atTop));
  await tester.pump();
  final opened = {
    for (final m in ['a', 'b', 'c']) m: _slotRect(tester, m),
  };
  _expectWhole(tester, 'b');
  _expectWhole(tester, 'a');
  await tester.pumpAndSettle();
  for (final MapEntry(key: message, value: rect) in opened.entries) {
    expect(_slotRect(tester, message), rect, reason: 'opened $message $label');
  }
  await tester.tapAt(const Offset(10, 400));
  await tester.pump();
  for (final MapEntry(key: message, value: rect) in settled.entries) {
    expect(_slotRect(tester, message), rect, reason: 'closed $message $label');
  }
  await _drain(tester);
}

/// Runs long enough for every enter and change motion to end, without
/// settling: a busy notice's arc never stops.
Future<void> _runBusyMotion(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Shows the busy `a`, then `b` and `c`, from one tap at [placement], and
/// returns the controller of `a`.
Future<StratumToastController> _showWorkingStack(
  WidgetTester tester, {
  StratumToastPlacement placement = _bottomEnd,
  StratumToastBuilder? builder,
  MediaQueryData Function(MediaQueryData data)? media,
}) async {
  late StratumToastController controller;
  await tester.pumpWidget(
    _app(
      Builder(
        builder: (c) => TextButton(
          onPressed: () {
            controller = c.showToast(
              message: 'a',
              placement: placement,
              isBusy: true,
            );
            c
              ..showToast(message: 'b', placement: placement)
              ..showToast(message: 'c', placement: placement);
          },
          child: const Text('go'),
        ),
      ),
      builder: builder,
      media: media,
    ),
  );
  await tester.tap(find.text('go'));
  await _runBusyMotion(tester);
  return controller;
}

/// Holds that the card of [front] sits nearer the bottom edge than that of
/// [back].
void _expectInFront(
  WidgetTester tester, {
  required String front,
  required String back,
}) => expect(
  _slotRect(tester, front).bottom,
  greaterThan(_slotRect(tester, back).bottom),
  reason: '$front stands in front of $back',
);

/// An app's own look that counts the taps on its count.
class _Counter extends StatefulWidget {
  const new(this.message);

  final String message;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 60,
    child: Column(
      children: [
        Text(widget.message),
        GestureDetector(
          onTap: () => setState(() => _count++),
          child: Text('${widget.message} count $_count'),
        ),
      ],
    ),
  );
}

void main() {
  for (final placement in _corners) {
    final atTop = placement == _topEnd;
    final corner = atTop ? 'top' : 'bottom';

    testWidgets('an outcome behind the newest comes to the front '
        '($corner corner)', (tester) async {
      _view(tester);
      final controller = await _showWorkingStack(tester, placement: placement);

      controller.update(message: 'done');
      await _runBusyMotion(tester);

      _expectWhole(tester, 'done');
      for (final (message, front, depth) in [('c', 'done', 1), ('b', 'c', 2)]) {
        expect(
          _scaleOf(tester, message),
          closeTo(1 - scalePerDepth * depth, 0.001),
          reason: message,
        );
        expect(
          _peekPast(tester, message, front, atTop: atTop),
          closeTo(mediumPeek, 0.01),
          reason: message,
        );
        _expectBack(tester, message);
      }
      await _drain(tester);
    });

    testWidgets('it enters from the screen edge in front of the others '
        '($corner corner)', (tester) async {
      _view(tester);
      final controller = await _showWorkingStack(tester, placement: placement);

      controller.update(message: 'done');
      await tester.pump();
      final duration = stackDuration(tester);
      await tester.pump(duration * 0.25);
      final mid = _slotRect(tester, 'done');

      for (final older in ['b', 'c']) {
        expect(
          _paintIndex(tester, _fill(older)),
          lessThan(_paintIndex(tester, _fill('done'))),
          reason: older,
        );
      }
      _expectScaleBetween(tester, 'c', from: 1, to: 1 - scalePerDepth);
      await _runBusyMotion(tester);
      final rest = _slotRect(tester, 'done');
      expect(
        atTop ? rest.top - mid.top : mid.top - rest.top,
        closeTo(rest.height * (1 - _eased(0.25)), 0.5),
        reason: 'partly past its rest, toward the screen edge',
      );
      await _drain(tester);
    });
  }

  testWidgets('a notice pushed back in the frame it comes forward eases to its '
      'place', (tester) async {
    _view(tester);
    final controller = await _showWorkingStack(tester);
    final context = tester.element(find.text('go'));

    controller.update(message: 'done');
    context.showToast(message: 'd', placement: _bottomEnd);
    await tester.pump();
    await tester.pump(stackDuration(tester) * 0.25);

    _expectScaleBetween(
      tester,
      'done',
      from: 1 - scalePerDepth * 2,
      to: 1 - scalePerDepth,
    );
    await _runBusyMotion(tester);
    await _drain(tester);
  });

  testWidgets('the notice that comes to the front keeps its State', (
    tester,
  ) async {
    _view(tester);
    final controller = await _showWorkingStack(
      tester,
      builder: (context, notice) => _Counter(notice.message),
    );
    await tester.tapAt(_peekPoint(tester, 'b'));
    await _runBusyMotion(tester);
    await tester.tap(find.text('a count 0'));
    await tester.tapAt(const Offset(10, 400));
    await _runBusyMotion(tester);
    final state = tester.state(
      find.ancestor(of: find.text('a'), matching: find.byType(_Counter)),
    );

    controller.update(message: 'done');
    await _runBusyMotion(tester);

    _expectInFront(tester, front: 'done count 1', back: 'c');
    expect(find.text('done count 1'), findsOneWidget);
    expect(
      tester.state(
        find.ancestor(of: find.text('done'), matching: find.byType(_Counter)),
      ),
      same(state),
    );
    await _drain(tester);
  });

  testWidgets('keyboard and focus: Tab follows the order on screen after a '
      'notice comes to the front', (tester) async {
    _view(tester);
    final controller = await _showWorkingStack(tester);
    controller.update(message: 'done');
    await _runBusyMotion(tester);
    final slots = {
      for (final m in ['done', 'b', 'c'])
        tester.widget<ToastStackSlot>(_slot(m)).item: m,
    };
    final reached = <String>[];
    for (var i = 0; i < 12 && reached.length < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final slot = FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<ToastStackSlot>();
      final message = slots[slot?.item];
      if (message != null && !reached.contains(message)) reached.add(message);
    }

    expect(reached, ['b', 'c', 'done']);
    await tester.tapAt(const Offset(10, 400));
    await _drain(tester);
  });

  testWidgets('reduced motion: it comes to the front at once', (tester) async {
    _view(tester);
    final controller = await _showWorkingStack(
      tester,
      media: (data) => data.copyWith(disableAnimations: true),
    );

    controller.update(message: 'done');
    await tester.pump();

    _expectWhole(tester, 'done');
    final front = _slotRect(tester, 'done');
    await tester.pumpAndSettle();
    expect(_slotRect(tester, 'done'), front);
    for (final (message, depth) in [('c', 1), ('b', 2)]) {
      expect(
        _scaleOf(tester, message),
        closeTo(1 - scalePerDepth * depth, 0.001),
        reason: message,
      );
    }
    await _drain(tester);
  });

  testWidgets('a card fading out does not jump when its neighbor is swiped '
      'away', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    await _tapBack(tester, 'b');
    // `b` slides off, then its space closes up for 300 ms before it leaves.
    await tester.fling(find.text('b'), const Offset(-300, 0), 1000);
    while (find.text('b').evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(
      find.descendant(
        of: _slot('a'),
        matching: find.byType(StratumModalCloseButton),
      ),
    );
    await tester.pump();
    var opacity = _opacityOf(tester, _fill('a'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 5));
      final next = _opacityOf(tester, _fill('a'));
      expect((opacity - next).abs(), lessThan(0.1), reason: 'a at frame $i');
      opacity = next;
    }
    expect(find.byType(ToastStackSlot), findsNWidgets(2), reason: 'b left');
    await _drain(tester);
  });

  testWidgets('a whole notice paints its shadow uncut', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a'])));
    expect(_clipLayers(), isEmpty, reason: 'a lone notice');
    await tester.pumpWidget(const SizedBox());
    await _showFrom(tester, _app(_go(['a', 'b'])));
    await _tapBack(tester, 'a');
    _expectWhole(tester, 'a');
    expect(_clipLayers(), isEmpty, reason: 'an expanded stack');
    // Collapsed, the older card is the whole card scaled down, never cut.
    await tester.tapAt(const Offset(10, 100));
    await tester.pumpAndSettle();
    _expectBack(tester, 'a');
    expect(_clipLayers(), isEmpty, reason: 'a collapsed stack');
  });

  testWidgets('an older notice stays the same card as it moves back', (
    tester,
  ) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(tester, _appWith(['a'], (c) => context = c));
    final look = tester.element(find.byType(StratumToastPlainLook));
    final card = tester.renderObject(_slot('a'));
    context.showToast(message: 'b', placement: _bottomEnd);
    await tester.pumpAndSettle();
    _expectBack(tester, 'a');
    expect(
      tester.element(
        find.ancestor(
          of: find.text('a'),
          matching: find.byType(StratumToastPlainLook),
        ),
      ),
      same(look),
    );
    expect(tester.renderObject(_slot('a')), same(card));
    // One card per notice: no other piece stands in for the older one.
    expect(
      find.descendant(
        of: _slot('a'),
        matching: find.byType(StratumToastPlainLook),
      ),
      findsOneWidget,
    );
    expect(
      tester.getRect(_fill('a')),
      _slotRect(tester, 'a'),
      reason: 'its own surface draws the card',
    );
    await _drain(tester);
  });

  testWidgets('in a corner that mixes sizes each older card peeks by its own '
      'size', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(
      tester,
      _appWith(['a'], (c) => context = c, size: WidgetSize.large),
    );
    context
      ..showToast(message: 'b', placement: _bottomEnd, size: WidgetSize.medium)
      ..showToast(message: 'c', placement: _bottomEnd, size: WidgetSize.large);
    await tester.pumpAndSettle();
    expect(_peekPast(tester, 'b', 'c'), closeTo(mediumPeek, 0.01));
    expect(_peekPast(tester, 'a', 'b'), closeTo(largePeek, 0.01));
    _expectBack(tester, 'b');
    _expectBack(tester, 'a');
    await _drain(tester);
  });

  testWidgets('an app builder card scales and moves back while its content '
      'stays opaque', (tester) async {
    _view(tester);
    await _showFrom(
      tester,
      _app(
        _go(['a', 'b', 'c']),
        builder: (context, notice) =>
            SizedBox(height: 60, child: Text(notice.message)),
      ),
    );
    expect(_slotRect(tester, 'c').height, 60);
    for (final (message, depth) in [('b', 1), ('a', 2)]) {
      final scale = 1 - scalePerDepth * depth;
      expect(_scaleOf(tester, message), closeTo(scale, 0.001));
      expect(_slotRect(tester, message).height, closeTo(60 * scale, 0.01));
      expect(_opacityOf(tester, find.text(message)), 1, reason: message);
    }
    await _drain(tester);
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
    // Every render object from the corner down to each look;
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

  testWidgets('a lone float notice shows whole', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a'])));
    _expectWhole(tester, 'a');
    expect(_slotRect(tester, 'a'), tester.getRect(_fill('a')));
  });

  for (final placement in [_bottomEnd, _topEnd]) {
    testWidgets('an older card keeps its surface, border, and shadow under '
        'the newest while its content fades out '
        '(${placement == _topEnd ? 'top' : 'bottom'} corner)', (tester) async {
      _view(tester);
      await _showFrom(
        tester,
        _app(
          _go(
            ['a', 'b', 'c'],
            placement: placement,
            kind: FeedbackState.info,
            accent: StratumFeedbackAccent.strong,
          ),
        ),
      );
      final theme = tester.element(find.byType(ToastStackSlot).first).theme;
      for (final message in ['a', 'b']) {
        _expectBack(tester, message);
        final style = toastSurfaceStyle(tester, message);
        expect(style.backgroundColor, theme.color.background.color.blue);
        expect(style.dropShadow, theme.shadow.level4);
        expect(
          _paintIndex(tester, _fill(message)),
          lessThan(_paintIndex(tester, _fill('c'))),
          reason: 'the newest paints over $message',
        );
      }
      await _drain(tester);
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
      _expectWhole(tester, 'b');
      _expectWhole(tester, 'a');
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
      _expectBack(tester, 'b');
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      for (final message in ['a', 'b', 'c']) {
        expect(find.text(message), findsNothing);
      }
    });
  }

  for (final placement in _corners) {
    final atTop = placement == _topEnd;
    testWidgets('a still mouse on the sliver of a medium stack opens it once '
        '(${atTop ? 'top' : 'bottom'} corner)', (tester) async {
      _view(tester);
      await _showFrom(
        tester,
        _app(_go(['a', 'b'], size: WidgetSize.medium, placement: placement)),
      );
      final stack = tester.widget<ToastStackSlot>(_slot('a')).stack;
      final changes = <bool>[];
      void record() {
        if (changes.lastOrNull != stack.expanded) changes.add(stack.expanded);
      }

      stack.addListener(record);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: _peekPoint(tester, 'a', atTop: atTop));
      for (var frame = 0; frame < 120; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(changes, [true]);
      await mouse.moveTo(const Offset(10, 400));
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
      stack.removeListener(record);
      await _drain(tester);
    });
  }

  for (final drift in const [0.0, 1.0, 3.0, 8.0]) {
    testWidgets('a mouse click in the gap of an open stack closes it until the '
        'mouse moves: a drift of $drift px', (tester) async {
      _view(tester);
      await _showFrom(tester, _app(_go(['a', 'b'], size: WidgetSize.medium)));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: _peekPoint(tester, 'a'));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      final gap = Offset(
        _slotRect(tester, 'b').center.dx,
        (_slotRect(tester, 'a').bottom + _slotRect(tester, 'b').top) / 2,
      );
      await mouse.moveTo(gap);
      await tester.pumpAndSettle();
      _expectWhole(tester, 'a');

      await mouse.down(gap);
      await mouse.moveTo(gap + Offset(drift, 0));
      await mouse.up();
      await tester.pumpAndSettle();
      _expectBack(tester, 'a');
      expect(_slotRect(tester, 'a').contains(gap), isTrue);

      await mouse.moveTo(gap + Offset(drift + 1, 0));
      await tester.pumpAndSettle();
      _expectWhole(tester, 'a');
      await mouse.moveTo(Offset.zero);
      await _drain(tester);
    });
  }

  for (final (rest, messages) in const [
    ('the newest notice', ['a', 'b']),
    ('the gap of an open stack', ['a', 'b']),
    ('a lone notice', ['b']),
  ]) {
    testWidgets('a second mouse that leaves does not let the timers run while '
        'the first rests on $rest', (tester) async {
      _view(tester);
      await _showFrom(tester, _app(_go(messages, size: WidgetSize.medium)));
      final first = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await first.addPointer(location: tester.getCenter(_fill('b')));
      addTearDown(first.removePointer);
      await tester.pumpAndSettle();
      if (rest == 'the gap of an open stack') {
        final newest = _slotRect(tester, 'b');
        await first.moveTo(newest.topCenter - const Offset(0, expandedGap / 2));
        await tester.pumpAndSettle();
      }

      final stack = tester.widget<ToastStackSlot>(_slot('b')).stack;
      final wasExpanded = stack.expanded;
      final changes = <bool>[];
      void record() {
        if (stack.expanded != wasExpanded) changes.add(stack.expanded);
      }

      stack.addListener(record);
      final second = TestPointer(2, PointerDeviceKind.mouse, 7);
      await tester.sendEventToBinding(second.addPointer(location: Offset.zero));
      await tester.sendEventToBinding(
        second.hover(tester.getCenter(_fill('b'))),
      );
      await tester.pumpAndSettle();
      await tester.sendEventToBinding(second.hover(const Offset(2, 2)));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      for (final message in messages) {
        expect(find.text(message), findsOneWidget);
      }
      expect(changes, isEmpty, reason: 'the stack stays as it was');
      stack.removeListener(record);

      await first.moveTo(Offset.zero);
      await _drain(tester);
      for (final message in messages) {
        expect(find.text(message), findsNothing);
      }
    });
  }

  testWidgets('a second mouse opens a stack that the click of a still one '
      'closed', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b'], size: WidgetSize.medium)));
    final first = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await first.addPointer(location: _peekPoint(tester, 'a'));
    addTearDown(first.removePointer);
    await tester.pumpAndSettle();
    final gap =
        _slotRect(tester, 'b').topCenter - const Offset(0, expandedGap / 2);
    await first.moveTo(gap);
    await first.down(gap);
    await first.up();
    await tester.pumpAndSettle();
    _expectBack(tester, 'a');

    final second = TestPointer(2, PointerDeviceKind.mouse, 7);
    await tester.sendEventToBinding(second.addPointer(location: Offset.zero));
    await tester.sendEventToBinding(second.hover(tester.getCenter(_fill('b'))));
    await tester.pumpAndSettle();
    _expectWhole(tester, 'a');

    await tester.sendEventToBinding(second.hover(const Offset(2, 2)));
    await tester.pumpAndSettle();
    _expectBack(tester, 'a');
    await _drain(tester);
  });

  testWidgets('a tap in the gap of an open stack collapses it', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b'], size: WidgetSize.medium)));
    await _tapBack(tester, 'a');
    _expectWhole(tester, 'a');
    final between = Offset(
      _slotRect(tester, 'a').center.dx,
      (_slotRect(tester, 'a').bottom + _slotRect(tester, 'b').top) / 2,
    );

    await tester.tapAt(between);
    await tester.pumpAndSettle();

    _expectBack(tester, 'a');
    await _drain(tester);
  });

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
        'older cards from its own notices only', (tester) async {
      await showAll(tester);

      expect(_slotRect(tester, 'O2'), tester.getRect(_fill('O2')));
      expect(_slotRect(tester, 'I1'), tester.getRect(_fill('I1')));
      _expectBack(tester, 'O1');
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
    _expectBack(tester, 'a');
    _focusViaSemantics(tester, 'Act a');
    await tester.pumpAndSettle();
    _expectWhole(tester, 'a');
    _expectWhole(tester, 'b');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    _expectBack(tester, 'a');
    handle.dispose();
  });

  testWidgets(
    'pointer and drag: a tap on an older card expands the stack until a '
    'tap outside',
    (tester) async {
      _view(tester);
      await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
      await _tapBack(tester, 'b');
      _expectWhole(tester, 'b');
      _expectWhole(tester, 'a');
      // No pointer rests on it and no focus is inside, yet it stays expanded
      // and every notice outlasts its close time.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      _expectWhole(tester, 'b');
      await tester.tapAt(const Offset(10, 100));
      await tester.pumpAndSettle();
      _expectBack(tester, 'b');
    },
  );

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
    await _tapBack(tester, 'b');
    await tester.pump(const Duration(seconds: 10));
    await tester.tap(find.text('hit'));
    await tester.pumpAndSettle();
    expect(hits, 1);
    _expectBack(tester, 'b');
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
    await _tapBack(tester, 'b');
    _expectWhole(tester, 'b');
    await tester.tapAt(const Offset(10, 100));
    await tester.pumpAndSettle();
    _expectBack(tester, 'b');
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
    _expectWhole(tester, 'b');
    // A field takes focus on its own tap.
    await tester.tap(find.byType(TextField).last);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, second);
    _expectBack(tester, 'b');
    // Elsewhere, focus goes where the host returns it: the field that
    // held it before the notice.
    first.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pumpAndSettle();
    _expectWhole(tester, 'b');
    await tester.tapAt(const Offset(10, 400));
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, first);
    _expectBack(tester, 'b');
  });

  testWidgets('keyboard and focus: the host shortcut expands the stack it '
      'focuses', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'], withActions: true)));
    _expectBack(tester, 'b');
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pumpAndSettle();
    _expectWhole(tester, 'b');
    _expectWhole(tester, 'a');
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
    const scale = 1 - scalePerDepth;
    await tester.tapAt(_peekPoint(tester, 'b'));
    await tester.pump();
    await tester.pump(duration * 0.25);
    expect(
      _scaleOf(tester, 'b'),
      closeTo(
        scale + (1 - scale) * Curves.easeInOutSine.transform(0.25),
        0.005,
      ),
    );
    await tester.pumpAndSettle();
    _expectWhole(tester, 'b');
    await tester.tapAt(const Offset(10, 100));
    await tester.pump();
    await tester.pump(duration * 0.5);
    _expectScaleBetween(tester, 'b', from: 1, to: scale);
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
      await tester.tapAt(_peekPoint(tester, 'b'));
      await tester.pump();
      _expectWhole(tester, 'b');
      await tester.tapAt(const Offset(10, 100));
      await tester.pump();
      _expectBack(tester, 'b');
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
    // A tap on an older card pins the stack while focus stays in the field; the
    // shortcut then moves focus inside the pinned stack.
    await _tapBack(tester, 'b');
    _expectWhole(tester, 'b');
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
    testWidgets('older cards keep the newest notice still and take its height '
        'when their texts differ in height '
        '(${placement == _topEnd ? 'top' : 'bottom'})', (tester) async {
      _view(tester);
      final long = ('long ' * 40).trim();
      await _showFrom(tester, _app(_go(['newest'], placement: placement)));
      final alone = tester.getRect(_fill('newest'));
      await tester.pumpWidget(const SizedBox());
      await _showFrom(
        tester,
        _app(_go(['short', long, 'newest'], placement: placement)),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getRect(_fill('newest')), alone);
      for (final (message, depth) in [(long, 1), ('short', 2)]) {
        _expectBack(tester, message);
        expect(
          _slotRect(tester, message).height,
          closeTo(alone.height * (1 - scalePerDepth * depth), 0.01),
          reason: message,
        );
      }
      await _drain(tester);
    });
  }

  for (final size in [WidgetSize.large, WidgetSize.medium]) {
    for (final placement in _corners) {
      final atTop = placement == _topEnd;
      testWidgets('target size: an older card takes a tap across the least '
          'target height at the ${size.name} size, never over the newest '
          'notice (${atTop ? 'top' : 'bottom'} corner)', (tester) async {
        _view(tester);
        await _showFrom(
          tester,
          _app(_go(['a', 'b'], size: size, placement: placement)),
        );
        final back = _slotRect(tester, 'a');
        final newest = _slotRect(tester, 'b');
        expect(
          _peekPast(tester, 'a', 'b', atTop: atTop),
          closeTo(_peekOf(size), 0.01),
        );
        // A tap just inside the target's outer edge, away from the screen
        // edge, pins the stack.
        final edge = _farEdge(newest, atTop: atTop);
        await tester.tapAt(
          Offset(
            back.center.dx,
            atTop ? edge + _leastTarget - 0.5 : edge - _leastTarget + 0.5,
          ),
        );
        await tester.pumpAndSettle();
        _expectWhole(tester, 'a');
        await _drain(tester);
      });
    }
  }

  for (final placement in _corners) {
    final atTop = placement == _topEnd;
    final corner = atTop ? 'top' : 'bottom';

    testWidgets('keyboard and focus: Tab reaches the notices of a $corner '
        'corner in their order on screen, top to bottom', (tester) async {
      _view(tester);
      final field = FocusNode(debugLabel: 'field');
      addTearDown(field.dispose);
      await _showFrom(
        tester,
        _app(
          Column(
            children: [
              _go(['a', 'b', 'c'], withActions: true, placement: placement),
              TextField(focusNode: field),
            ],
          ),
        ),
      );
      field.requestFocus();
      await tester.pump();
      final slots = {
        for (final m in ['a', 'b', 'c'])
          tester.widget<ToastStackSlot>(_slot(m)).item: m,
      };
      final reached = <String>[];
      for (var i = 0; i < 12 && reached.length < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final slot = FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<ToastStackSlot>();
        final message = slots[slot?.item];
        if (message != null && !reached.contains(message)) {
          reached.add(message);
        }
      }
      expect(reached, atTop ? ['c', 'b', 'a'] : ['a', 'b', 'c']);
      await tester.tapAt(const Offset(10, 400));
      await _drain(tester);
    });

    testWidgets('an app builder look shorter than the newest shows its peek '
        'on the side away from the screen edge ($corner corner)', (
      tester,
    ) async {
      _view(tester);
      await _showFrom(
        tester,
        _app(
          _go(['a', 'b', 'c'], placement: placement),
          builder: (context, notice) => ColoredBox(
            key: ValueKey('look ${notice.message}'),
            color: const Color(0xFF000000),
            child: SizedBox(
              height: notice.message == 'c' ? 80 : 40,
              child: Text(notice.message),
            ),
          ),
        ),
      );
      for (final message in ['a', 'b']) {
        final card = _slotRect(tester, message);
        final look = tester.getRect(find.byKey(ValueKey('look $message')));
        expect(
          _farEdge(look, atTop: atTop),
          closeTo(_farEdge(card, atTop: atTop), 0.01),
          reason: '$message sits at its far edge',
        );
      }
      await _drain(tester);
    });
  }

  testWidgets('a running timeline lays out no card while no card changes '
      'its height', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(tester, _appWith(['a', 'b'], (c) => context = c));
    // c, d, and e hold an action, so b, shorter, takes a taller front height
    // that stays the same while e pushes the stack back.
    for (final message in ['c', 'd']) {
      context.showToast(
        message: message,
        placement: _bottomEnd,
        primaryButton: _action(message),
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('a'), findsNothing, reason: 'evicted by d');
    context.showToast(
      message: 'e',
      placement: _bottomEnd,
      primaryButton: _action('e'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final cards = ['b', 'c', 'd', 'e'];
    final last = {
      for (final m in cards)
        m: tester.renderObject<RenderBox>(_slot(m)).constraints,
    };
    var layouts = 0;
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      for (final m in cards) {
        final now = tester.renderObject<RenderBox>(_slot(m)).constraints;
        if (!identical(now, last[m])) layouts++;
        last[m] = now;
      }
    }
    expect(_scaleOf(tester, 'b'), lessThan(1 - scalePerDepth * 2));
    expect(layouts, 0);
    await _drain(tester);
  });

  testWidgets('a tap or hover in the gutter beside a scaled older card '
      'leaves the stack collapsed', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    final back = _slotRect(tester, 'b');
    final gutter = Offset(back.left - 5, _peekPoint(tester, 'b').dy);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: gutter);
    await tester.pumpAndSettle();
    _expectBack(tester, 'b');
    await mouse.removePointer();
    await tester.tapAt(gutter);
    await tester.pumpAndSettle();
    _expectBack(tester, 'b');
  });

  testWidgets('mouse cursor: a mouse resting on an older card shows the '
      'adaptive tap cursor', (tester) async {
    _view(tester);
    await _showFrom(tester, withCursorSentinel(_app(_go(['a', 'b', 'c']))));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: _peekPoint(tester, 'b'));
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      WidgetStateMouseCursor.adaptiveClickable.resolve(const {}),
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
    expect(find.text('c'), findsOneWidget, reason: 'it fades out first');
    await tester.pumpAndSettle();
    expect(find.text('c'), findsNothing);
    expect(flips, isNot(contains(false)));
    _expectWhole(tester, 'a');
  });

  testWidgets('screen reader: a collapsed older notice keeps its button in '
      'the semantics tree, and focusing it expands the stack', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    await _showFrom(tester, _app(_go(['a', 'b', 'c'], withActions: true)));
    _expectBack(tester, 'b');
    final node = _semanticsNode(tester, 'Act b');
    expect(node, isNotNull);
    expect(node!.flagsCollection.isHidden, isFalse);
    expect(node.getSemanticsData().hasAction(SemanticsAction.focus), isTrue);
    _focusViaSemantics(tester, 'Act b');
    await tester.pumpAndSettle();
    _expectWhole(tester, 'b');
    _expectWhole(tester, 'a');
    handle.dispose();
  });

  testWidgets('the stack preview draws the resting stack: each older card '
      'scaled by its depth, centered, peeking past the one in front', (
    tester,
  ) async {
    _view(tester);
    const keys = [Key('a'), Key('b'), Key('c')];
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
              child: ToastStackPreview(
                size: WidgetSize.large,
                looks: [
                  for (final key in keys)
                    ColoredBox(
                      key: key,
                      color: const Color(0xFF000000),
                      child: const SizedBox(height: 88),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final newest = tester.getRect(find.byKey(keys.last));
    expect(newest.width, 320);
    expect(newest.height, 88);
    var front = newest;
    for (final (index, key) in keys.reversed.skip(1).indexed) {
      final card = tester.getRect(find.byKey(key));
      final scale = 1 - scalePerDepth * (index + 1);
      expect(card.width, closeTo(320 * scale, 0.01));
      expect(card.height, closeTo(88 * scale, 0.01));
      expect(card.center.dx, closeTo(newest.center.dx, 0.01));
      expect(front.top - card.top, closeTo(largePeek, 0.01));
      front = card;
    }
  });

  testWidgets('an expand rebuilds no widget after its first frame', (
    tester,
  ) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    await tester.tapAt(_peekPoint(tester, 'b'));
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

  for (final placement in [_bottomEnd, _topEnd]) {
    final atTop = placement == _topEnd;
    final corner = atTop ? 'top' : 'bottom';

    /// How far [rect] sits past [rest] toward the screen edge.
    double towardEdge(Rect rect, Rect rest) =>
        atTop ? rest.top - rect.top : rect.top - rest.top;

    /// The edge of [rect] away from the screen edge.
    double outerEdge(Rect rect) => atTop ? rect.bottom : rect.top;

    testWidgets('a new notice in a collapsed corner slides in from the screen '
        'edge in front of the older ones, which scale back on the timeline '
        'with no jump ($corner corner)', (tester) async {
      _view(tester);
      late BuildContext context;
      await _showFrom(
        tester,
        _appWith(['a', 'b'], (c) => context = c, placement: placement),
      );
      final before = {
        for (final m in ['a', 'b']) m: _slotRect(tester, m),
      };
      context.showToast(message: 'c', placement: placement);
      await tester.pump();
      // No older card jumps when the new one lands.
      for (final message in ['a', 'b']) {
        expect(
          outerEdge(_slotRect(tester, message)),
          closeTo(outerEdge(before[message]!), 0.01),
          reason: message,
        );
      }
      final duration = stackDuration(tester);
      await tester.pump(duration * 0.25);
      final mid = tester.getRect(_fill('c'));
      final opacity = _opacityOf(tester, find.text('c'));
      // Its surface is opaque from the first frame, so no older content
      // shows through it; only its content fades in.
      expect(_opacityOf(tester, _fill('c')), 1);
      // The former newest scales back on the timeline.
      expect(
        _scaleOf(tester, 'b'),
        closeTo(1 - scalePerDepth * _eased(0.25), 0.002),
      );
      _expectScaleBetween(
        tester,
        'a',
        from: 1 - scalePerDepth,
        to: 1 - scalePerDepth * 2,
      );
      for (final older in ['a', 'b']) {
        expect(
          _paintIndex(tester, _fill(older)),
          lessThan(_paintIndex(tester, _fill('c'))),
        );
      }
      await tester.pump(duration * 0.75);
      final rest = tester.getRect(_fill('c'));
      expect(mid.height, closeTo(rest.height, 0.01), reason: 'slides whole');
      expect(
        towardEdge(mid, rest),
        closeTo(rest.height * (1 - _eased(0.25)), 0.5),
      );
      expect(opacity, closeTo(_eased(0.25), 0.02));
      expect(_opacityOf(tester, find.text('c')), 1);
      expect(_scaleOf(tester, 'b'), closeTo(1 - scalePerDepth, 0.001));
      await _drain(tester);
    });

    testWidgets('a new notice in an expanded corner enters whole at the '
        'screen edge while the others slide to make room ($corner corner)', (
      tester,
    ) async {
      _view(tester);
      late BuildContext context;
      await _showFrom(
        tester,
        _appWith(['a', 'b'], (c) => context = c, placement: placement),
      );
      await _tapBack(tester, 'a', atTop: atTop);
      final bBefore = outerEdge(_slotRect(tester, 'b'));
      context.showToast(message: 'c', placement: placement);
      await tester.pump();
      final duration = stackDuration(tester);
      await tester.pump(duration * 0.25);
      final mid = tester.getRect(_fill('c'));
      final bMid = outerEdge(_slotRect(tester, 'b'));
      await tester.pump(duration * 0.75);
      final rest = tester.getRect(_fill('c'));
      final bRest = outerEdge(_slotRect(tester, 'b'));
      expect(mid.height, closeTo(rest.height, 0.01), reason: 'enters whole');
      expect(
        towardEdge(mid, rest),
        closeTo(rest.height * (1 - _eased(0.25)), 0.5),
      );
      // b slides away from the screen edge, part way at a quarter.
      expect((bMid - bBefore) / (bRest - bBefore), closeTo(_eased(0.25), 0.02));
      _expectWhole(tester, 'b');
      _expectWhole(tester, 'a');
      await tester.tapAt(const Offset(10, 400));
      await _drain(tester);
    });
  }

  for (final size in _sizes) {
    testWidgets('an older notice scales back while its content fades out and '
        'its surface stays (${size.name})', (tester) async {
      _view(tester);
      late BuildContext context;
      await _showFrom(
        tester,
        _appWith(['a', 'b'], (c) => context = c, size: size),
      );
      context.showToast(message: 'c', placement: _bottomEnd, size: size);
      await tester.pump();
      final duration = stackDuration(tester);
      await tester.pump(duration * 0.25);
      expect(
        _opacityOf(tester, find.text('b')),
        closeTo(1 - _eased(0.25), 0.02),
      );
      expect(_opacityOf(tester, _fill('b')), 1, reason: 'surface stays');
      _expectScaleBetween(tester, 'b', from: 1, to: 1 - scalePerDepth);
      _expectScaleBetween(
        tester,
        'a',
        from: 1 - scalePerDepth,
        to: 1 - scalePerDepth * 2,
      );
      await tester.pump(duration * 0.75);
      for (final (message, front, depth) in [('b', 'c', 1), ('a', 'b', 2)]) {
        _expectBack(tester, message);
        expect(
          _scaleOf(tester, message),
          closeTo(1 - scalePerDepth * depth, 0.001),
        );
        expect(_peekPast(tester, message, front), closeTo(_peekOf(size), 0.01));
      }
      await _drain(tester);
    });
  }

  testWidgets('a fourth notice scales the oldest back one more step with no '
      'peek while the whole card fades, then closes it', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(tester, _appWith(['a', 'b', 'c'], (c) => context = c));
    final oldest = tester.widget<ToastStackSlot>(_slot('a')).item;
    context.showToast(message: 'd', placement: _bottomEnd);
    await tester.pump();
    final duration = stackDuration(tester);
    await tester.pump(duration * 0.5);
    expect(find.text('a'), findsOneWidget, reason: 'still painted');
    _expectScaleBetween(
      tester,
      'a',
      from: 1 - scalePerDepth * 2,
      to: evictionScale,
    );
    expect(_opacityOf(tester, _fill('a')), closeTo(1 - _eased(0.5), 0.02));
    expect(
      _paintIndex(tester, _fill('a')),
      lessThan(_paintIndex(tester, _fill('b'))),
    );
    await tester.pump(duration * 0.5);
    expect(_scaleOf(tester, 'a'), closeTo(evictionScale, 0.001));
    expect(_peekPast(tester, 'a', 'b'), closeTo(0, 0.01), reason: 'no peek');
    await _passTimeline(tester, Duration.zero);
    expect(find.text('a'), findsNothing);
    expect(find.byType(ToastStackSlot), findsNWidgets(3));
    _expectBack(tester, 'b');
    _expectBack(tester, 'c');
    final listed = toastification.managers.values.expand(
      (manager) => manager.notifications,
    );
    expect(listed, isNot(contains(oldest)));
    await _drain(tester);
  });

  testWidgets('a fourth notice in an expanded corner fades the oldest out at '
      'the far end while the others slide away from the edge', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(tester, _appWith(['a', 'b', 'c'], (c) => context = c));
    await _tapBack(tester, 'b');
    final aHeight = _slotRect(tester, 'a').height;
    final cBefore = _slotRect(tester, 'c').top;
    context.showToast(message: 'd', placement: _bottomEnd);
    await tester.pump();
    final duration = stackDuration(tester);
    await tester.pump(duration * 0.5);
    expect(_opacityOf(tester, find.text('a')), closeTo(1 - _eased(0.5), 0.02));
    expect(_slotRect(tester, 'a').height, closeTo(aHeight, 0.01));
    final a = _slotRect(tester, 'a');
    for (final message in ['b', 'c']) {
      expect(a.bottom, lessThanOrEqualTo(_slotRect(tester, message).top));
    }
    expect(_slotRect(tester, 'c').top, lessThan(cBefore));
    await _passTimeline(tester, duration * 0.5);
    expect(find.text('a'), findsNothing);
    expect(find.byType(ToastStackSlot), findsNWidgets(3));
    _expectWhole(tester, 'b');
    _expectWhole(tester, 'c');
    await tester.tapAt(const Offset(10, 400));
    await _drain(tester);
  });

  testWidgets('when the front notice closes the next older scales forward to '
      'whole and each older card moves up one depth', (tester) async {
    _view(tester);
    late BuildContext context;
    // a and b hold an action and outlast c, which closes on its timer.
    await _showFrom(
      tester,
      _appWith(['a', 'b'], (c) => context = c, withActions: true),
    );
    context.showToast(message: 'c', placement: _bottomEnd);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('c'), findsOneWidget, reason: 'its exit is under way');
    await tester.pump();
    final duration = stackDuration(tester);
    await tester.pump(duration * 0.5);
    expect(
      _scaleOf(tester, 'b'),
      closeTo(1 - scalePerDepth * (1 - _eased(0.5)), 0.002),
    );
    final content = _opacityOf(tester, find.text('b'));
    expect(content, greaterThan(0));
    expect(content, lessThan(1));
    _expectScaleBetween(
      tester,
      'a',
      from: 1 - scalePerDepth * 2,
      to: 1 - scalePerDepth,
    );
    await _passTimeline(tester, duration * 0.5);
    expect(find.text('c'), findsNothing);
    _expectWhole(tester, 'b');
    expect(_scaleOf(tester, 'a'), closeTo(1 - scalePerDepth, 0.001));
    expect(_peekPast(tester, 'a', 'b'), closeTo(mediumPeek, 0.01));
    await _drain(tester);
  });

  testWidgets('an older card of a collapsed corner that closes leaves by '
      'shrinking and fading, not at once', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(
      tester,
      _appWith(['a'], (c) => context = c, withActions: true),
    );
    // Only b holds no action, so it alone closes on its timer.
    context
      ..showToast(message: 'b', placement: _bottomEnd)
      ..showToast(
        message: 'c',
        placement: _bottomEnd,
        primaryButton: _action('c'),
      );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('b'), findsOneWidget, reason: 'its exit is under way');
    await tester.pump();
    final duration = stackDuration(tester);
    await tester.pump(duration * 0.5);
    expect(find.text('b'), findsOneWidget, reason: 'still painted');
    _expectScaleBetween(
      tester,
      'b',
      from: 1 - scalePerDepth,
      to: 1 - scalePerDepth * 2,
    );
    expect(_opacityOf(tester, _fill('b')), closeTo(1 - _eased(0.5), 0.02));
    _expectWhole(tester, 'c');
    _expectScaleBetween(
      tester,
      'a',
      from: 1 - scalePerDepth * 2,
      to: 1 - scalePerDepth,
    );
    final cards = _cardLayers();
    expect(
      cards.first.transform!.getTranslation().y,
      greaterThan(cards[1].transform!.getTranslation().y),
      reason: 'the closing card paints first, behind the one moving forward',
    );
    await _passTimeline(tester, duration * 0.5);
    expect(find.text('b'), findsNothing);
    _expectWhole(tester, 'c');
    expect(_scaleOf(tester, 'a'), closeTo(1 - scalePerDepth, 0.001));
    expect(_peekPast(tester, 'a', 'c'), closeTo(mediumPeek, 0.01));
    await _drain(tester);
  });

  testWidgets('the oldest card of a collapsed corner that closes shrinks one '
      'more step than its depth while it fades', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(tester, _appWith(['a'], (c) => context = c));
    context
      ..showToast(
        message: 'b',
        placement: _bottomEnd,
        primaryButton: _action('b'),
      )
      ..showToast(
        message: 'c',
        placement: _bottomEnd,
        primaryButton: _action('c'),
      );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('a'), findsOneWidget, reason: 'its exit is under way');
    await tester.pump();
    final duration = stackDuration(tester);
    await tester.pump(duration * 0.5);
    _expectScaleBetween(
      tester,
      'a',
      from: 1 - scalePerDepth * 2,
      to: 1 - scalePerDepth * 3,
    );
    expect(_opacityOf(tester, _fill('a')), closeTo(1 - _eased(0.5), 0.02));
    await _passTimeline(tester, duration * 0.5);
    expect(find.text('a'), findsNothing);
    _expectBack(tester, 'b');
    await _drain(tester);
  });

  testWidgets('an older card of a collapsed corner that closes at once '
      'drops at once while the card behind it moves forward', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'], withActions: true)));
    tester
        .widget<ToastFloatCorner>(find.byType(ToastFloatCorner))
        .stack
        .remove(tester.widget<ToastStackSlot>(_slot('b')).item, atOnce: true);
    await tester.pump();
    expect(find.text('b'), findsNothing);
    final duration = stackDuration(tester);
    await tester.pump(duration * 0.5);
    _expectScaleBetween(
      tester,
      'a',
      from: 1 - scalePerDepth * 2,
      to: 1 - scalePerDepth,
    );
    _expectWhole(tester, 'c');
    await _drain(tester);
  });

  testWidgets('reduced motion: an older card of a collapsed corner that '
      'closes goes at once', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(
      tester,
      _appWith(
        ['a'],
        (c) => context = c,
        withActions: true,
        media: (data) => data.copyWith(disableAnimations: true),
      ),
    );
    context
      ..showToast(message: 'b', placement: _bottomEnd)
      ..showToast(
        message: 'c',
        placement: _bottomEnd,
        primaryButton: _action('c'),
      );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('b'), findsNothing, reason: 'gone in the closing frame');
    expect(_scaleOf(tester, 'a'), closeTo(1 - scalePerDepth, 0.001));
    _expectWhole(tester, 'c');
    await _drain(tester);
  });

  testWidgets('an evicted notice that holds focus returns focus to the '
      'control that held it before', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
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
    _focusViaSemantics(tester, 'Act a');
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isNot(field));
    tester
        .element(find.text('go'))
        .showToast(message: 'd', placement: _bottomEnd);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, field);
    expect(find.text('a'), findsOneWidget, reason: 'it fades out first');
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);
    handle.dispose();
    await _drain(tester);
  });

  for (final (source, app, platform) in [
    ('app', true, false),
    ('platform', false, true),
  ]) {
    testWidgets('reduced motion: under $source reduced motion a new notice '
        'only fades in and every other stack change lands at once', (
      tester,
    ) async {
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
        _appWith(
          ['a', 'b', 'c'],
          (c) => context = c,
          media: (data) => data.copyWith(disableAnimations: app),
        ),
      );
      // A fourth enters while the oldest leaves.
      context.showToast(message: 'd', placement: _bottomEnd);
      await tester.pump();
      expect(find.text('a'), findsNothing);
      _expectBack(tester, 'b');
      _expectBack(tester, 'c');
      expect(_slotRect(tester, 'd'), tester.getRect(_fill('d')));
      final rects = {
        for (final m in ['b', 'c', 'd']) m: _slotRect(tester, m),
      };
      await tester.pump(stackDuration(tester) * 0.5);
      final opacity = _opacityOf(tester, find.text('d'));
      expect(opacity, greaterThan(0));
      expect(opacity, lessThan(1));
      expect(_opacityOf(tester, _fill('d')), 1, reason: 'the card at once');
      await tester.pumpAndSettle();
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
      await _drain(tester);
    });
  }

  /// The close button of the notice holding [message].
  Finder closeOf(String message) => find.descendant(
    of: _slot(message),
    matching: find.byType(StratumModalCloseButton),
  );

  for (final (path, layout) in [
    ('close button', StratumToastLayout.card),
    ('close button', StratumToastLayout.inline),
    ('timer', StratumToastLayout.card),
  ]) {
    testWidgets('a ${layout.name} notice closed by its $path slides back to '
        'the screen edge as it fades out while the next older moves '
        'forward', (tester) async {
      _view(tester);
      late BuildContext context;
      // a and b hold an action and outlast c, which closes on its timer.
      await _showFrom(
        tester,
        _appWith(['a', 'b'], (c) => context = c, withActions: true),
      );
      context.showToast(message: 'c', placement: _bottomEnd, layout: layout);
      await tester.pumpAndSettle();
      final before = _slotRect(tester, 'c');
      if (path == 'close button') {
        await tester.tap(closeOf('c'));
      } else {
        await tester.pump(const Duration(seconds: 4));
      }
      await tester.pump();
      await tester.pump(stackDuration(tester) * 0.5);
      expect(find.text('c'), findsOneWidget, reason: 'still painted');
      final card = _opacityOf(tester, _fill('c'));
      expect(card, greaterThan(0));
      expect(card, lessThan(1));
      expect(
        _slotRect(tester, 'c').top,
        greaterThan(before.top + 1),
        reason: 'it moves toward the screen edge',
      );
      _expectScaleBetween(tester, 'b', from: 1 - scalePerDepth, to: 1);
      await tester.pumpAndSettle();
      expect(find.text('c'), findsNothing);
      _expectWhole(tester, 'b');
      await _drain(tester);
    });
  }

  // A compact notice that is not busy draws no close button.
  for (final layout in const [
    StratumToastLayout.card,
    StratumToastLayout.inline,
  ]) {
    testWidgets('a lone ${layout.name} notice closed by a mouse slides back to '
        'the screen edge, as it has no stack to expand', (tester) async {
      _view(tester);
      await _showFrom(tester, _app(_go(['a'], layout: layout)));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_fill('a')));
      await tester.pumpAndSettle();
      final before = _slotRect(tester, 'a');
      final close = tester.getCenter(closeOf('a'));
      await mouse.moveTo(close);
      await tester.pump();
      await mouse.down(close);
      await mouse.up();
      await tester.pump();
      await tester.pump(stackDuration(tester) * 0.5);
      expect(find.text('a'), findsOneWidget, reason: 'still painted');
      expect(
        _slotRect(tester, 'a').top,
        greaterThan(before.top + 1),
        reason: 'it moves toward the screen edge',
      );
      final card = _opacityOf(tester, _fill('a'));
      expect(card, greaterThan(0));
      expect(card, lessThan(1));
      await mouse.removePointer();
      await tester.pumpAndSettle();
      expect(find.text('a'), findsNothing);
    });
  }

  testWidgets('a notice closed in an expanded corner fades out in place '
      'while the others close the gap', (tester) async {
    _view(tester);
    await _showFrom(tester, _app(_go(['a', 'b', 'c'])));
    await _tapBack(tester, 'b');
    final before = _slotRect(tester, 'c');
    final bBefore = _slotRect(tester, 'b');
    await tester.tap(closeOf('c'));
    await tester.pump();
    await tester.pump(stackDuration(tester) * 0.5);
    expect(_slotRect(tester, 'c'), before, reason: 'in place');
    final card = _opacityOf(tester, _fill('c'));
    expect(card, greaterThan(0));
    expect(card, lessThan(1));
    final bMid = _slotRect(tester, 'b').top;
    expect(bMid, greaterThan(bBefore.top + 1), reason: 'b closes the gap');
    await tester.pumpAndSettle();
    expect(find.text('c'), findsNothing);
    await tester.tapAt(const Offset(10, 400));
    await _drain(tester);
  });

  testWidgets('reduced motion: a closed notice goes at once', (tester) async {
    _view(tester);
    await _showFrom(
      tester,
      _app(
        _go(['a', 'b']),
        media: (data) => data.copyWith(disableAnimations: true),
      ),
    );
    await tester.tap(closeOf('b'));
    await tester.pump();
    expect(find.text('b'), findsNothing);
    _expectWhole(tester, 'a');
    await _drain(tester);
  });

  testWidgets('a notice closed by Esc with focus inside returns focus at the '
      'start of its exit, then fades out in place in the corner its focus '
      'expanded', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    final field = FocusNode(debugLabel: 'field');
    addTearDown(field.dispose);
    await _showFrom(
      tester,
      _app(
        Column(
          children: [
            _go(['a', 'b'], withActions: true),
            TextField(focusNode: field),
          ],
        ),
      ),
    );
    field.requestFocus();
    await tester.pump();
    _focusViaSemantics(tester, 'Act b');
    await tester.pumpAndSettle();
    final before = _slotRect(tester, 'b');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, field);
    await tester.pump(stackDuration(tester) * 0.5);
    expect(find.text('b'), findsOneWidget, reason: 'it fades out first');
    expect(_slotRect(tester, 'b'), before, reason: 'in place');
    final card = _opacityOf(tester, _fill('b'));
    expect(card, greaterThan(0));
    expect(card, lessThan(1));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsNothing);
    handle.dispose();
    await _drain(tester);
  });

  testWidgets('a notice closed mid-timeline leaves the corner settled with '
      'no stray slot', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(tester, _appWith(['a', 'b'], (c) => context = c));
    context.showToast(message: 'c', placement: _bottomEnd);
    await tester.pump();
    await tester.pump(stackDuration(tester) * 0.5);
    await tester.tap(
      find.descendant(
        of: _slot('c'),
        matching: find.byType(StratumModalCloseButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('c'), findsNothing);
    expect(find.byType(ToastStackSlot), findsNWidgets(2));
    expect(_slotRect(tester, 'b'), tester.getRect(_fill('b')));
    _expectBack(tester, 'a');
    await _drain(tester);
  });

  testWidgets('several notices shown in one frame settle at the cap on one '
      'timeline and the overflow fades out', (tester) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(tester, _appWith(['a'], (c) => context = c));
    for (final message in ['b', 'c', 'd', 'e']) {
      context.showToast(message: message, placement: _bottomEnd);
    }
    await tester.pump();
    final duration = stackDuration(tester);
    await tester.pump(duration * 0.5);
    final faded = _opacityOf(tester, find.text('a'));
    expect(faded, greaterThan(0));
    expect(faded, lessThan(1));
    expect(_opacityOf(tester, find.text('b')), 0, reason: 'never shown');
    await _passTimeline(tester, duration * 0.5);
    for (final message in ['a', 'b']) {
      expect(find.text(message), findsNothing, reason: message);
    }
    expect(find.byType(ToastStackSlot), findsNWidgets(3));
    expect(_slotRect(tester, 'e'), tester.getRect(_fill('e')));
    _expectBack(tester, 'd');
    _expectBack(tester, 'c');
    await _drain(tester);
  });

  testWidgets('reduced motion turned on mid-timeline lands the stack at once', (
    tester,
  ) async {
    _view(tester);
    late BuildContext context;
    await _showFrom(tester, _appWith(['a', 'b'], (c) => context = c));
    context.showToast(message: 'c', placement: _bottomEnd);
    await tester.pump();
    await tester.pump(stackDuration(tester) * 0.25);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    expect(_slotRect(tester, 'c'), tester.getRect(_fill('c')));
    _expectBack(tester, 'b');
    _expectBack(tester, 'a');
    await _drain(tester);
  });

  for (final layout in StratumToastLayout.values) {
    testWidgets('a new ${layout.name} notice enters with its surface opaque '
        'while only its content fades in', (tester) async {
      _view(tester);
      late BuildContext context;
      await _showFrom(tester, _appWith(['a'], (c) => context = c));
      context.showToast(message: 'b', placement: _bottomEnd, layout: layout);
      await tester.pump();
      await tester.pump(stackDuration(tester) * 0.5);
      expect(_opacityOf(tester, _fill('b')), 1);
      final content = _opacityOf(tester, find.text('b'));
      expect(content, greaterThan(0));
      expect(content, lessThan(1));
      await _drain(tester);
    });
  }

  testWidgets('a new app builder notice enters opaque', (tester) async {
    _view(tester);
    late BuildContext context;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
        builder: (context, notice) =>
            SizedBox(height: 60, child: Text(notice.message)),
      ),
    );
    context.showToast(message: 'b', placement: _bottomEnd);
    await tester.pump();
    await tester.pump(context.theme.animation.normal.duration! * 0.5);
    expect(_slot('b'), findsOneWidget);
    expect(_opacityOf(tester, find.text('b')), 1);
    await _drain(tester);
  });

  testWidgets('screen reader: an older card keeps its semantics rect with its '
      'drawn card while the timeline runs', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    late BuildContext context;
    await _showFrom(
      tester,
      _appWith(['a', 'b'], (c) => context = c, withActions: true),
    );
    // c holds an action too, so no card changes its height: the timeline
    // only repaints.
    context.showToast(
      message: 'c',
      placement: _bottomEnd,
      primaryButton: _action('c'),
    );
    await tester.pumpAndSettle();
    // A collapse with nothing else changing: only the cards move.
    await tester.tapAt(_peekPoint(tester, 'b'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 400));
    await tester.pump();
    await tester.pump(stackDuration(tester) * 0.5);
    final button = find.bySemanticsLabel('Act b');
    final drawn = tester.getRect(button);
    var rect = tester.getSemantics(button).rect;
    for (
      SemanticsNode? node = tester.getSemantics(button);
      node != null;
      node = node.parent
    ) {
      final transform = node.transform;
      if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
    }
    expect(rect.top, closeTo(drawn.top, 0.5));
    expect(rect.width, closeTo(drawn.width, 0.5));
    handle.dispose();
    await _drain(tester);
  });

  for (final layout in StratumToastLayout.values) {
    final name = layout.name;

    testWidgets('$name stack: the two older notices sit scaled by their depth '
        'and peek by their size step on the side away from the screen edge', (
      tester,
    ) async {
      _view(tester);
      for (final size in _sizes) {
        for (final placement in _corners) {
          await _showStack(tester, layout, size, placement);
          _expectStackedCards(tester, layout, size, placement);
          await _drain(tester);
        }
      }
    });

    testWidgets('$name stack: an expanded corner shows every notice whole '
        'with the stacked gap', (tester) async {
      _view(tester);
      for (final size in _sizes) {
        for (final placement in _corners) {
          await _showStack(tester, layout, size, placement);
          await _expectExpandedWholeWithGap(tester, layout, size, placement);
        }
      }
    });

    testWidgets('$name stack: a corner with one notice shows it whole', (
      tester,
    ) async {
      _view(tester);
      for (final size in _sizes) {
        await tester.pumpWidget(const SizedBox());
        await _expectLoneNoticeShowsWhole(tester, layout, size);
      }
    });

    testWidgets('reduced motion: one pump settles the $name stack', (
      tester,
    ) async {
      _view(tester);
      for (final size in _sizes) {
        for (final placement in _corners) {
          await tester.pumpWidget(const SizedBox());
          await _expectOnePumpSettlesStack(tester, layout, size, placement);
        }
      }
    });
  }
}
