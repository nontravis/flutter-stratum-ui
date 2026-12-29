import 'package:flutter/foundation.dart'
    show ValueListenable, defaultTargetPlatform;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_content_change.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_request.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_stack.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_surface_colors.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart' show ToastificationWrapper;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';
import '../../common/fakes/toast_surface.dart';

// What the host does with a notice whose work still runs. Such a notice draws
// an arc that never stops, so these tests pump by duration, never settle.

void _noop() {}

const _message = 'Uploading';

/// A phone-sized test view, logical pixels, reset after the test.
void _view(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [home] under the theme and the toast host, whose notices [builder] draws
/// when set.
Widget _app(Widget home, {StratumToastBuilder? builder}) => MaterialApp(
  builder: (context, child) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: StratumToastHost(builder: builder, child: child!),
  ),
  home: Scaffold(body: home),
);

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

/// Requests focus on the node labeled [label] through its semantics `focus`
/// action, since a tap on a notice's control closes it.
void _focusViaSemantics(WidgetTester tester, String label) {
  final id = tester.getSemantics(find.bySemanticsLabel(label)).id;
  tester.binding.renderViews.single.owner!.semanticsOwner!.performAction(
    id,
    SemanticsAction.focus,
  );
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

/// A platform that takes an announcement, which Android does not.
const _announcing = TargetPlatformVariant({TargetPlatform.iOS});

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

const _solid = StratumToastPlacement.solid(StratumToastEdge.top);

/// Shows one notice through [show] on a tap of `go` and returns its
/// controller.
Future<StratumToastController> _shown(
  WidgetTester tester,
  StratumToastController Function(BuildContext) show, {
  StratumToastBuilder? builder,
}) async {
  late StratumToastController controller;
  await tester.pumpWidget(
    _app(_button('go', (c) => controller = show(c)), builder: builder),
  );
  await _go(tester);
  return controller;
}

/// Shows one solid notice per entry of [messages] in one tap and returns
/// their controllers.
Future<List<StratumToastController>> _shownSolid(
  WidgetTester tester,
  List<String> messages, {
  StratumToastBuilder? builder,
}) async {
  final controllers = <StratumToastController>[];
  await tester.pumpWidget(
    _app(
      _button('go', (c) {
        for (final message in messages) {
          controllers.add(c.showToast(message: message, placement: _solid));
        }
      }),
      builder: builder,
    ),
  );
  await _go(tester);
  return controllers;
}

/// Updates to `Done` and lets the change land.
Future<void> _finish(
  WidgetTester tester,
  StratumToastController controller,
) async {
  controller.update(message: 'Done');
  await _runMotion(tester);
}

StratumToastNotice _drawn(WidgetTester tester) => tester
    .widget<StratumToastPlainLook>(find.byType(StratumToastPlainLook))
    .notice;

/// The plain look of the notice holding [message].
Finder _lookOf(String message) => find.ancestor(
  of: find.text(message),
  matching: find.byType(StratumToastPlainLook),
);

/// Holds that `Done`, timed from now, is still there just before [time] and
/// gone at it.
Future<void> _expectClosesAfter(WidgetTester tester, Duration time) async {
  await tester.pump(time - const Duration(milliseconds: 100));
  expect(find.text('Done'), findsOneWidget);
  await tester.pump(const Duration(milliseconds: 100));
  await _runMotion(tester);
  expect(find.text('Done'), findsNothing);
}

/// Runs [onMount] from `initState`, a build-phase call.
class _OnMount extends StatefulWidget {
  const new(this.onMount);

  final void Function(BuildContext) onMount;

  @override
  State<_OnMount> createState() => _OnMountState();
}

class _OnMountState extends State<_OnMount> {
  @override
  void initState() {
    super.initState();
    widget.onMount(context);
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A toast host under the app's, there while [isMounted] holds true, whose
/// `go` button shows one notice through [show].
Widget _nestedHost(
  ValueNotifier<bool> isMounted,
  void Function(BuildContext) show,
) => ValueListenableBuilder(
  valueListenable: isMounted,
  builder: (_, isThere, _) =>
      isThere ? StratumToastHost(child: _button('go', show)) : const SizedBox(),
);

/// Takes the nested host out and lets `toastification` remove its emptied
/// overlay entry.
Future<void> _remove(WidgetTester tester, ValueNotifier<bool> isMounted) async {
  isMounted.value = false;
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

StratumButton _action(String label) =>
    StratumButton(label: label, onPressed: _noop);

const _why = StratumLinkText(text: 'Why', onPressed: _noop, isExternal: false);

/// Shows the one notice of [show] over a page whose text field holds focus,
/// then moves focus to the notice's control labeled [focused], when set.
Future<(StratumToastController, FocusNode)> _shownOverField(
  WidgetTester tester,
  StratumToastController Function(BuildContext) show, {
  String? focused,
}) async {
  final field = FocusNode(debugLabel: 'field');
  addTearDown(field.dispose);
  late StratumToastController controller;
  await tester.pumpWidget(
    _app(
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextField(focusNode: field),
          _button('go', (c) => controller = show(c)),
        ],
      ),
    ),
  );
  await _go(tester);
  field.requestFocus();
  await tester.pump();
  if (focused != null) {
    _focusViaSemantics(tester, focused);
    await tester.pump();
    _expectFocused(tester, focused);
  }
  return (controller, field);
}

/// Holds that the control labeled [label] has focus.
void _expectFocused(WidgetTester tester, String label) => expect(
  tester.getSemantics(find.bySemanticsLabel(label)),
  isSemantics(isFocused: true),
  reason: 'focus sits on ${FocusManager.instance.primaryFocus}, not $label',
);

const _corner = StratumToastPlacement.float(StratumToastCorner.topStart);
const _style = WidgetStyle(backgroundColor: Color(0xFF123456));

/// The close paths an EndUser or a newer notice takes: all of them but the
/// app's own.
final _userClosePaths = <String, Future<void> Function(WidgetTester)>{
  'the link': (tester) => tester.tap(find.text('Details')),
  'a button': (tester) => tester.tap(find.text('Cancel')),
  'Esc with focus inside': (tester) async {
    _focusViaSemantics(tester, 'Close');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  },
  'a swipe': (tester) =>
      tester.fling(find.text(_message), const Offset(-300, 0), 1000),
  'the close button': (tester) =>
      tester.tap(find.byType(StratumModalCloseButton)),
  'the dismiss action': (tester) async => _dismiss(tester),
  'a 4th notice in its corner': (tester) => tester.tap(find.text('more')),
};

/// Shows one busy float notice in [_corner] on a tap of `go` and returns its
/// controller; a tap of `more` shows three further notices in that corner.
Future<StratumToastController> _shownBusy(WidgetTester tester) async {
  late StratumToastController controller;
  await tester.pumpWidget(
    _app(
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _button(
            'go',
            (c) => controller = c.showToast(
              message: _message,
              layout: StratumToastLayout.inline,
              size: WidgetSize.small,
              placement: _corner,
              customStyle: _style,
              primaryButton: const StratumButton(
                label: 'Cancel',
                onPressed: _noop,
              ),
              link: const StratumLinkText(
                text: 'Details',
                onPressed: _noop,
                isExternal: false,
              ),
              isBusy: true,
            ),
          ),
          _button('more', (c) {
            for (final message in ['two', 'three', 'four']) {
              c.showToast(message: message, placement: _corner);
            }
          }),
        ],
      ),
    ),
  );
  await _go(tester);
  return controller;
}

/// Closes the busy notice through [close] and lets it leave.
Future<void> _closeBy(
  WidgetTester tester,
  Future<void> Function(WidgetTester) close,
) async {
  await close(tester);
  await _runMotion(tester);
  expect(find.text(_message), findsNothing);
}

/// Pumps frames until the swiped card of the busy notice has slid off and
/// its space closes up.
Future<void> _untilResizing(WidgetTester tester) async {
  while (find.text(_message).evaluate().isNotEmpty) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// Shows one busy notice at [placement] and returns its controller.
Future<StratumToastController> _shownWorking(
  WidgetTester tester,
  StratumToastPlacement? placement,
) => _shown(
  tester,
  (c) => c.showToast(message: _message, placement: placement, isBusy: true),
);

/// The theme's `normal` level, the time of one content change.
final Duration _change =
    fakeTheme.animation.normal.duration ?? const Duration(milliseconds: 300);

final GlobalKey<State<StatefulWidget>> _screen = GlobalKey(
  debugLabel: 'screen',
);

/// The app under the host in a boundary whose pixels the test reads, with
/// [media] applied above the host.
Widget _screenApp(
  Widget home, {
  StratumToastBuilder? builder,
  ValueListenable<MediaQueryData Function(MediaQueryData)>? media,
  TextDirection direction = TextDirection.ltr,
}) => RepaintBoundary(
  key: _screen,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    builder: (context, child) {
      final app = Directionality(
        textDirection: direction,
        child: StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: StratumToastHost(builder: builder, child: child!),
        ),
      );
      if (media == null) return app;
      return ValueListenableBuilder(
        valueListenable: media,
        builder: (context, apply, _) =>
            MediaQuery(data: apply(MediaQuery.of(context)), child: app),
      );
    },
    home: Scaffold(body: home),
  ),
);

/// Shows one notice on the boundary's screen and returns its controller.
Future<StratumToastController> _onScreen(
  WidgetTester tester,
  StratumToastController Function(BuildContext) show, {
  StratumToastBuilder? builder,
  ValueListenable<MediaQueryData Function(MediaQueryData)>? media,
  TextDirection direction = TextDirection.ltr,
}) async {
  _view(tester);
  late StratumToastController controller;
  await tester.pumpWidget(
    _screenApp(
      _button('go', (c) => controller = show(c)),
      builder: builder,
      media: media,
      direction: direction,
    ),
  );
  await _go(tester);
  return controller;
}

Future<RenderedPixels> _pixels(WidgetTester tester) =>
    pixelsOf(tester, find.byKey(_screen));

Color _colorAt(RenderedPixels pixels, Offset point) {
  final i = (point.dy.floor() * pixels.width + point.dx.floor()) * 4;
  final rgba = pixels.rgba;
  return Color.fromARGB(rgba[i + 3], rgba[i], rgba[i + 1], rgba[i + 2]);
}

/// Holds that [mid] is a blend of [from] and [to], equal to neither.
void _expectBetween(Color mid, Color from, Color to) {
  expect(from, isNot(to), reason: 'the two ends must differ');
  expect(mid, isNot(from));
  expect(mid, isNot(to));
  for (final (m, a, b) in [
    (mid.r, from.r, to.r),
    (mid.g, from.g, to.g),
    (mid.b, from.b, to.b),
  ]) {
    expect(m, inInclusiveRange(a < b ? a : b, a < b ? b : a));
  }
}

/// Runs [update] and pumps to [fraction] of the change.
Future<void> _updateTo(
  WidgetTester tester,
  VoidCallback update,
  double fraction,
) async {
  update();
  await tester.pump();
  await tester.pump(_change * fraction);
}

/// The height of the one card, as eased.
double _cardHeight(WidgetTester tester) =>
    tester.getSize(find.byType(StratumToastPlainLook)).height;

/// Opens the boundary's screen with no notice, its corners of [screenRadius]
/// when set, and returns its pixels.
Future<RenderedPixels> _emptyScreen(
  WidgetTester tester, {
  double? screenRadius,
}) async {
  _view(tester);
  await tester.pumpWidget(
    _screenApp(
      const Center(child: Text('page')),
      media: screenRadius == null
          ? null
          // `copyWith` takes no corner radii.
          : ValueNotifier(
              (data) => MediaQueryData(
                size: data.size,
                devicePixelRatio: data.devicePixelRatio,
                displayCornerRadii: BorderRadius.circular(screenRadius),
              ),
            ),
    ),
  );
  await tester.pump();
  return _pixels(tester);
}

/// Shows a notice with no shadow on [_emptyScreen], with no tap whose ink
/// would count as paint.
StratumToastController _showBare(
  WidgetTester tester,
  String message, {
  StratumToastPlacement placement = _corner,
  FeedbackState? kind,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  bool isBusy = false,
}) => tester
    .element(find.text('page'))
    .showToast(
      message: message,
      kind: kind,
      accent: accent,
      placement: placement,
      customStyle: const WidgetStyle(dropShadow: []),
      isBusy: isBusy,
    );

/// The corners the surface of the notice holding [message] draws in this
/// frame.
BorderRadius _drawnCorners(WidgetTester tester, String message) {
  final surface = tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: _lookOf(message),
          matching: find.byType(DecoratedBox),
        ),
      )
      .map((box) => box.decoration)
      .whereType<StyleDecoration>()
      .first;
  return surface.borderRadius!.resolve(TextDirection.ltr);
}

/// Lets the motion of a call just made start, then runs [ms] of it.
Future<void> _toMotion(WidgetTester tester, int ms) async {
  for (var frame = 0; frame < 4; frame++) {
    await tester.pump();
  }
  await tester.pump(Duration(milliseconds: ms));
}

/// Holds that every pixel outside the cards stays as in [page] until a change
/// that starts now has ended.
Future<void> _expectNothingOutside(
  WidgetTester tester,
  RenderedPixels page,
) async {
  final looks = find.byType(StratumToastPlainLook);
  for (var step = 0; step < 10; step++) {
    final cards = [
      for (var i = 0; i < looks.evaluate().length; i++)
        tester.getRect(looks.at(i)).inflate(1),
    ];
    final pixels = await _pixels(tester);
    var outside = 0;
    for (var y = 0; y < pixels.height; y++) {
      for (var x = 0; x < pixels.width; x++) {
        final point = Offset(x + 0.5, y + 0.5);
        if (cards.any((card) => card.contains(point))) continue;
        if (_colorAt(pixels, point) != _colorAt(page, point)) outside++;
      }
    }
    expect(outside, 0, reason: 'step $step, cards $cards');
    await tester.pump(_change * 0.125);
  }
}

ToastContentDissolveState _dissolve(WidgetTester tester, [String? message]) =>
    tester.state<ToastContentDissolveState>(
      message == null
          ? find.byType(ToastContentDissolve)
          : find.ancestor(
              of: find.text(message),
              matching: find.byType(ToastContentDissolve),
            ),
    );

/// The opacity layers under the content of the one notice that no repaint
/// boundary owns: a fade pushed for the change itself.
Set<Layer> _fadeLayers(WidgetTester tester) {
  final layers = <Layer>{};
  void visit(Layer? layer) {
    if (layer is OpacityLayer) layers.add(layer);
    if (layer is! ContainerLayer) return;
    for (
      var child = layer.firstChild;
      child != null;
      child = child.nextSibling
    ) {
      visit(child);
    }
  }

  final boundaries = <Layer>{};
  void own(RenderObject node) {
    if (node.debugLayer case final OpacityLayer layer) boundaries.add(layer);
    node.visitChildren(own);
  }

  final content = tester.renderObject(find.byType(ToastContentDissolve));
  visit(content.debugLayer);
  own(content);
  return layers.difference(boundaries);
}

const _fourLines = 'a\nb\nc\nd';

/// Tall enough to run well past the card's least height half way through a
/// growth.
const _tenLines = 'a\nb\nc\nd\ne\nf\ng\nh\ni\nj';

/// The reduced motion settings, the app's and the platform's.
final _reducedMotion =
    <String, MediaQueryData Function(MediaQueryData)? Function(WidgetTester)>{
      "the app's setting": (_) =>
          (data) => data.copyWith(disableAnimations: true),
      "the platform's setting": (tester) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        return null;
      },
    };

MediaQueryData _asIs(MediaQueryData data) => data;

/// Runs [update] every [every] ms for [time] of 16 ms frames.
Future<void> _keepUpdating(
  WidgetTester tester,
  VoidCallback update, {
  required int every,
  required Duration time,
}) async {
  const frame = Duration(milliseconds: 16);
  var due = 0;
  for (var at = 0; at < time.inMilliseconds; at += frame.inMilliseconds) {
    if (at >= due) {
      update();
      due += every;
    }
    await tester.pump(frame);
  }
}

/// How opaque the content of the notice holding [message] paints.
double _contentOpacity(WidgetTester tester, String message) => tester
    .widget<ToastFade>(
      find
          .ancestor(of: find.text(message), matching: find.byType(ToastFade))
          .first,
    )
    .opacity
    .value;

/// Updates that keep coming, each of them sooner than one change ends.
void _steadyUpdateTests() {
  // The frame that adds the notice, then twice the time of one change.
  final settled = _change * 2 + const Duration(milliseconds: 32);

  for (final every in const [16, 33, 50]) {
    testWidgets('a notice updated every $every ms from its call on reaches '
        'its place and full opacity', (tester) async {
      _view(tester);
      late StratumToastController controller;
      await tester.pumpWidget(
        _app(
          _button(
            'go',
            (c) => controller = c.showToast(
              message: 'p',
              placement: _corner,
              isBusy: true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      var step = 0;
      await _keepUpdating(
        tester,
        () => controller.update(message: 'p ${++step}', isBusy: true),
        every: every,
        time: settled,
      );
      final rect = tester.getRect(find.byType(StratumToastPlainLook));
      final opacity = _contentOpacity(tester, 'p $step');
      await _runMotion(tester);

      expect(rect, tester.getRect(find.byType(StratumToastPlainLook)));
      expect(opacity, 1);
    });

    for (final placement in const [_corner, _solid]) {
      final where = placement == _solid ? 'solid' : 'float';

      testWidgets('a message that grows shows whole while updates come every '
          '$every ms: $where', (tester) async {
        _view(tester);
        final controller = await _shownWorking(tester, placement);
        var step = 0;
        String message() => '$_fourLines $step';
        await _keepUpdating(
          tester,
          () {
            step++;
            controller.update(message: message(), isBusy: true);
          },
          every: every,
          time: settled,
        );
        final height = _cardHeight(tester);
        final text = tester.getRect(find.text(message()));
        final card = tester.getRect(find.byType(StratumToastPlainLook));
        await _runMotion(tester);

        expect(height, _cardHeight(tester));
        expect(card.contains(text.topLeft), isTrue);
        expect(card.contains(text.bottomRight), isTrue);
      });
    }

    testWidgets('a second notice of the corner shows while the first updates '
        'every $every ms', (tester) async {
      _view(tester);
      final controller = await _shownWorking(tester, _corner);
      tester
          .element(find.text('go'))
          .showToast(message: 'Connection lost', placement: _corner);
      var step = 0;
      await _keepUpdating(
        tester,
        () => controller.update(message: 'p ${++step}', isBusy: true),
        every: every,
        time: settled,
      );
      final rect = tester.getRect(_lookOf('Connection lost'));
      final opacity = _contentOpacity(tester, 'Connection lost');
      await _runMotion(tester);

      expect(rect, tester.getRect(_lookOf('Connection lost')));
      expect(opacity, 1);
    });

    testWidgets("the medium accent's bar reaches a new color while updates "
        'come every $every ms', (tester) async {
      final controller = await _onScreen(
        tester,
        (c) => c.showToast(
          message: _message,
          kind: FeedbackState.positive,
          accent: StratumFeedbackAccent.medium,
          isBusy: true,
        ),
      );
      final point =
          tester.getRect(find.byType(StratumToastPlainLook)).topCenter +
          const Offset(0, 1);
      final old = _colorAt(await _pixels(tester), point);
      var step = 0;
      await _keepUpdating(
        tester,
        () => controller.update(
          message: 'p ${++step}',
          kind: FeedbackState.negative,
          isBusy: true,
        ),
        every: every,
        time: settled,
      );
      final during = _colorAt(await _pixels(tester), point);
      await _runMotion(tester);

      expect(during, isNot(old));
      expect(during, _colorAt(await _pixels(tester), point));
    });
  }

  testWidgets('a notice whose height keeps changing as it enters still comes '
      'into view and shows its content', (tester) async {
    _view(tester);
    late StratumToastController controller;
    await tester.pumpWidget(
      _app(
        _button(
          'go',
          (c) => controller = c.showToast(
            message: 'a',
            placement: _corner,
            isBusy: true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    var message = 'a';
    await _keepUpdating(
      tester,
      () {
        message = message == 'a' ? _tenLines : 'a';
        controller.update(message: message, isBusy: true);
      },
      every: 16,
      time: settled,
    );

    expect(_contentOpacity(tester, message), 1);
    expect(
      tester.getRect(find.byType(StratumToastPlainLook)).top,
      greaterThanOrEqualTo(0),
    );
    await _runMotion(tester);
  });

  testWidgets('a notice whose height changes on every slow frame still comes '
      'into view', (tester) async {
    _view(tester);
    final frame = _change * 0.75;
    await tester.pumpWidget(_app(const Center(child: Text('page'))));
    final controller = _showBare(tester, 'a', isBusy: true);
    await _toMotion(tester, 0);

    var isTall = false;
    for (var i = 0; i < 8; i++) {
      isTall = !isTall;
      controller.update(message: isTall ? _tenLines : 'a', isBusy: true);
      await tester.pump(frame);
    }

    expect(
      tester.getRect(find.byType(StratumToastPlainLook)).top,
      greaterThanOrEqualTo(0),
    );
    await _runMotion(tester);
  });

  for (final placement in const [_corner, _solid]) {
    final where = placement == _solid ? 'solid' : 'float';

    testWidgets('a new height that meets the end of the last ease on a slow '
        'frame does not jump: $where', (tester) async {
      _view(tester);
      final controller = await _shownWorking(tester, placement);
      await _updateTo(
        tester,
        () => controller.update(message: _tenLines, isBusy: true),
        0.5,
      );
      final height = _cardHeight(tester);

      controller.update(message: 'a', isBusy: true);
      await tester.pump(_change);

      expect(_cardHeight(tester), closeTo(height, 1));
      await _runMotion(tester);
    });

    testWidgets('a notice follows a height that changes on every frame: '
        '$where', (tester) async {
      _view(tester);
      final controller = await _shownWorking(tester, placement);
      controller.update(message: _fourLines, isBusy: true);
      await _runMotion(tester);
      final least = _cardHeight(tester);
      controller.update(message: 'a', isBusy: true);
      await _runMotion(tester);
      expect(_cardHeight(tester), lessThan(least - 20));

      var isTall = false;
      await _keepUpdating(
        tester,
        () {
          isTall = !isTall;
          controller.update(
            message: isTall ? _tenLines : _fourLines,
            isBusy: true,
          );
        },
        every: 16,
        time: settled,
      );

      expect(_cardHeight(tester), greaterThanOrEqualTo(least));
      await _runMotion(tester);
    });
  }

  testWidgets('no text repaints while a stack of two heights opens', (
    tester,
  ) async {
    await _emptyScreen(tester);
    _showBare(tester, _tenLines);
    await _runMotion(tester);
    _showBare(tester, 'two');
    await _runMotion(tester);
    double olderHeight() => tester.getSize(_lookOf(_tenLines)).height;
    final collapsed = olderHeight();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('two')));
    await tester.pump();

    final painted = <RenderObject>[];
    debugOnProfilePaint = painted.add;
    addTearDown(() => debugOnProfilePaint = null);
    await tester.pump(_change * 0.25);
    await tester.pump(_change * 0.25);
    debugOnProfilePaint = null;

    expect(olderHeight(), greaterThan(collapsed), reason: 'its height eases');
    expect(painted.whereType<RenderParagraph>(), isEmpty);
    await _runMotion(tester);
  });

  testWidgets('a busy notice behind the newest asks for no frame until it '
      'comes forward', (tester) async {
    _view(tester);
    await _shownWorking(tester, _corner);
    final newest = tester
        .element(find.text('go'))
        .showToast(message: 'two', placement: _corner);
    await _runMotion(tester);

    expect(tester.binding.hasScheduledFrame, isFalse);

    newest.close();
    await _runMotion(tester);
    expect(tester.binding.hasScheduledFrame, isTrue);
  });
}

void _changeTests() {
  testWidgets('an update dissolves the old content into the new', (
    tester,
  ) async {
    final controller = await _onScreen(
      tester,
      (c) => c.showToast(message: 'X'),
    );
    final text = tester.getRect(find.text('X'));
    // One glyph of the test font is one square em; ' X' draws one em on.
    final oldPoint = text.centerLeft + const Offset(7, 0);
    final newPoint = text.centerLeft + const Offset(21, 0);
    final before = await _pixels(tester);

    await _updateTo(tester, () => controller.update(message: ' X'), 0.5);
    final mid = await _pixels(tester);
    await tester.pump(_change * 0.5);
    final after = await _pixels(tester);

    _expectBetween(
      _colorAt(mid, oldPoint),
      _colorAt(before, oldPoint),
      _colorAt(after, oldPoint),
    );
    _expectBetween(
      _colorAt(mid, newPoint),
      _colorAt(before, newPoint),
      _colorAt(after, newPoint),
    );
    expect(_dissolve(tester).hasPicture, isFalse);
    expect(_fadeLayers(tester), isEmpty);
  });

  for (final (from, to, message, next) in const [
    (
      StratumFeedbackAccent.light,
      StratumFeedbackAccent.medium,
      'a',
      _fourLines,
    ),
    (
      StratumFeedbackAccent.medium,
      StratumFeedbackAccent.light,
      _fourLines,
      'a',
    ),
  ]) {
    testWidgets('the close button of an inline row stands still while an '
        'update turns its accent from ${from.name} to ${to.name} and changes '
        'its height', (tester) async {
      final controller = await _onScreen(
        tester,
        (c) => c.showToast(
          message: message,
          layout: StratumToastLayout.inline,
          accent: from,
          placement: _corner,
        ),
      );
      Rect close() => tester.getRect(find.byType(StratumModalCloseButton));
      final rest = close();
      final height = _cardHeight(tester);

      controller.update(message: next, accent: to);
      await tester.pump();
      for (var step = 0; step <= 20; step++) {
        expect(close(), rectMoreOrLessEquals(rest), reason: 'step $step');
        await tester.pump(_change * 0.0625);
      }
      expect(_cardHeight(tester), isNot(closeTo(height, 20)));
    });
  }

  testWidgets('the fill and the border move with an update', (tester) async {
    final controller = await _onScreen(
      tester,
      (c) => c.showToast(message: _message),
    );
    final look = tester.getRect(find.byType(StratumToastPlainLook));
    final edge = look.centerLeft;
    final inside = edge + const Offset(6, 0);
    final before = await _pixels(tester);
    void update() => controller.update(
      message: _message,
      kind: FeedbackState.negative,
      accent: StratumFeedbackAccent.strong,
    );

    await _updateTo(tester, update, 0.5);
    final mid = await _pixels(tester);
    await tester.pump(_change * 0.5);
    final after = await _pixels(tester);
    final theme = tester.element(find.byType(StratumToastPlainLook)).theme;
    final fill = toastFillOf(
      theme,
      FeedbackState.negative,
      StratumFeedbackAccent.strong,
    );
    final ring = theme.color.border.control.solidOnColor;

    _expectBetween(
      _colorAt(mid, inside),
      _colorAt(before, inside),
      _colorAt(after, inside),
    );
    // The ring of the light accent turns into the strong accent's.
    expect(_colorAt(before, edge), isNot(_colorAt(before, inside)));
    expect(_colorAt(mid, edge), isNot(_colorAt(mid, inside)));
    expect(
      _colorAt(after, edge),
      isSameColorAs(Color.alphaBlend(ring, fill), threshold: 0.01),
    );
    expect(_colorAt(after, inside), isSameColorAs(fill));
  });

  testWidgets("the medium accent's bar moves with an update", (tester) async {
    final controller = await _onScreen(
      tester,
      (c) => c.showToast(
        message: _message,
        layout: StratumToastLayout.card,
        kind: FeedbackState.positive,
        accent: StratumFeedbackAccent.medium,
      ),
    );
    final look = tester.getRect(find.byType(StratumToastPlainLook));
    final point = look.topCenter + const Offset(0, 1);
    final before = await _pixels(tester);
    void update() =>
        controller.update(message: _message, kind: FeedbackState.negative);

    await _updateTo(tester, update, 0.5);
    final mid = await _pixels(tester);
    await tester.pump(_change * 0.5);
    final after = await _pixels(tester);

    _expectBetween(
      _colorAt(mid, point),
      _colorAt(before, point),
      _colorAt(after, point),
    );
  });

  testWidgets("the medium accent's bar fades with a change to no bar", (
    tester,
  ) async {
    final controller = await _onScreen(
      tester,
      (c) => c.showToast(
        message: _message,
        layout: StratumToastLayout.card,
        kind: FeedbackState.negative,
        accent: StratumFeedbackAccent.medium,
      ),
    );
    final look = tester.getRect(find.byType(StratumToastPlainLook));
    final point = look.topCenter + const Offset(0, 1);
    final before = await _pixels(tester);
    void update() => controller.update(
      message: _message,
      kind: FeedbackState.negative,
      accent: StratumFeedbackAccent.light,
    );

    await _updateTo(tester, update, 0.5);
    final mid = await _pixels(tester);
    await tester.pump(_change * 0.5);
    final after = await _pixels(tester);

    _expectBetween(
      _colorAt(mid, point),
      _colorAt(before, point),
      _colorAt(after, point),
    );
  });

  for (final placement in const [null, _solid]) {
    final where = placement == null ? 'float' : 'solid';

    testWidgets('the height moves with an update on the sine curve: $where', (
      tester,
    ) async {
      final controller = await _onScreen(
        tester,
        (c) => c.showToast(message: 'a', placement: placement),
      );
      final short = _cardHeight(tester);
      controller.update(message: _fourLines);
      await _runMotion(tester);
      final tall = _cardHeight(tester);
      expect(tall, greaterThan(short + 20));
      controller.update(message: 'a');
      await _runMotion(tester);

      for (final (message, from, to) in [
        (_fourLines, short, tall),
        ('a', tall, short),
      ]) {
        await _updateTo(
          tester,
          () => controller.update(message: message),
          0.25,
        );
        expect(
          _cardHeight(tester),
          closeTo(from + Curves.easeInOutSine.transform(0.25) * (to - from), 1),
        );
        for (var step = 0; step < 8; step++) {
          await tester.pump(_change * 0.125);
          expect(tester.takeException(), isNull);
        }
        expect(_cardHeight(tester), closeTo(to, 0.01));
      }
    });

    testWidgets('a second update starts from what is on screen: $where', (
      tester,
    ) async {
      final controller = await _onScreen(
        tester,
        (c) => c.showToast(message: 'a', placement: placement),
      );
      final short = _cardHeight(tester);
      Offset point() => tester
          .getRect(find.byType(StratumToastPlainLook))
          .centerLeft
          .translate(6, 0);
      final rest = _colorAt(await _pixels(tester), point());

      await _updateTo(
        tester,
        () => controller.update(
          message: _fourLines,
          kind: FeedbackState.negative,
          accent: StratumFeedbackAccent.strong,
        ),
        0.5,
      );
      final height = _cardHeight(tester);
      final fill = _colorAt(await _pixels(tester), point());
      expect(height, greaterThan(short + 10));
      expect(fill, isNot(rest));

      // An update keeps the accent, so the rest look needs it named.
      controller.update(message: 'a', accent: StratumFeedbackAccent.light);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      final frame = 16 / _change.inMilliseconds * 1.6;
      expect(
        _cardHeight(tester),
        // Half of the run is left for the whole way back.
        closeTo(height, (height - short) * frame * 2 + 1),
      );
      final next = _colorAt(await _pixels(tester), point());
      for (final (a, b) in [
        (next.r, fill.r),
        (next.g, fill.g),
        (next.b, fill.b),
      ]) {
        expect(a, closeTo(b, frame));
      }
      await _runMotion(tester);
      expect(_colorAt(await _pixels(tester), point()), rest);
      expect(_cardHeight(tester), closeTo(short, 0.01));
    });
  }

  testWidgets('updates closer together than one change show the newest words '
      'at once', (tester) async {
    final controller = await _onScreen(
      tester,
      (c) => c.showToast(message: 'X'),
    );
    final text = tester.getRect(find.text('X'));
    // One glyph of the test font is one square em; ' X' draws one em on.
    final points = {
      'X': text.centerLeft + const Offset(7, 0),
      ' X': text.centerLeft + const Offset(21, 0),
    };
    final settled = await _pixels(tester);
    final ink = _colorAt(settled, points['X']!);
    final fill = _colorAt(settled, points[' X']!);
    // The first update after a rest dissolves.
    controller.update(message: ' X');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    for (var i = 0; i < 8; i++) {
      final (newest, older) = i.isEven ? ('X', ' X') : (' X', 'X');
      controller.update(message: newest);
      await tester.pump();
      final pixels = await _pixels(tester);

      expect(_colorAt(pixels, points[newest]!), ink, reason: 'update $i');
      expect(_colorAt(pixels, points[older]!), fill, reason: 'update $i');
      await tester.pump(const Duration(milliseconds: 50));
    }
  });

  for (final placement in const [_corner, _solid]) {
    final where = placement == _solid ? 'solid' : 'float';

    testWidgets('a shrink in the middle of a growth paints nothing outside the '
        'card: $where', (tester) async {
      final controller = await _onScreen(
        tester,
        (c) => c.showToast(
          message: 'a',
          placement: placement,
          customStyle: const WidgetStyle(dropShadow: []),
        ),
      );
      final page = await _pixels(tester);

      await _updateTo(tester, () => controller.update(message: _tenLines), 0.5);
      controller.update(message: 'a');
      await tester.pump();

      await _expectNothingOutside(tester, page);
    });
  }

  // The card's height runs on the corner's motion here, not on the change's.
  for (final ms in const [50, 100, 138]) {
    testWidgets('an update $ms ms into the entry paints nothing outside the '
        'card', (tester) async {
      final page = await _emptyScreen(tester);
      final controller = _showBare(tester, _tenLines);
      await _toMotion(tester, ms);

      controller.update(message: 'a');
      await tester.pump();

      await _expectNothingOutside(tester, page);
    });
  }

  testWidgets('a shrink after a growth whose first frame came late paints '
      'nothing outside a solid notice', (tester) async {
    final page = await _emptyScreen(tester);
    final controller = _showBare(tester, 'a', placement: _solid);
    await _runMotion(tester);
    controller.update(message: _tenLines);
    // The growth starts in this frame, so it still runs once the time of one
    // change has passed since the update.
    await tester.pump(_change * 0.6);
    await tester.pump(_change * 0.42);

    controller.update(message: 'a');
    await tester.pump();

    await _expectNothingOutside(tester, page);
  });

  testWidgets('an update of a card a newer one pushes back paints nothing '
      'outside the cards', (tester) async {
    final page = await _emptyScreen(tester);
    final older = _showBare(tester, _tenLines, isBusy: true);
    await _runMotion(tester);
    _showBare(tester, 'two');
    await _toMotion(tester, 50);

    older.update(message: 'a', isBusy: true);
    await tester.pump();

    await _expectNothingOutside(tester, page);
  });

  testWidgets('an update of a card that comes forward paints nothing outside '
      'it', (tester) async {
    final page = await _emptyScreen(tester);
    final older = _showBare(tester, _tenLines, isBusy: true);
    await _runMotion(tester);
    final newer = _showBare(tester, 'two');
    await _runMotion(tester);
    newer.close();
    await _toMotion(tester, 150);

    older.update(message: 'a', isBusy: true);
    await tester.pump();

    await _expectNothingOutside(tester, page);
  });

  testWidgets('a notice closed in a corner leaves while its neighbor keeps '
      'updating', (tester) async {
    _view(tester);
    late StratumToastController older;
    late StratumToastController newer;
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          older = c.showToast(message: 'one', placement: _corner);
          newer = c.showToast(message: 'two', placement: _corner);
        }),
      ),
    );
    await _go(tester);

    older.close();
    await tester.pump();
    await tester.pump(_change * 0.5);
    double card() => tester
        .widget<ToastFade>(
          find
              .ancestor(of: find.text('one'), matching: find.byType(ToastFade))
              .last,
        )
        .opacity
        .value;
    newer.update(message: 'half way');
    await tester.pump();
    // An update beside it leaves the fade of the leaving card where it was.
    expect(card(), closeTo(0.5, 0.01));

    const step = Duration(milliseconds: 50);
    final steps = (_change * 1.5).inMilliseconds ~/ step.inMilliseconds;
    for (var i = 0; i < steps; i++) {
      newer.update(message: 'step $i');
      await tester.pump(step);
    }
    await tester.pump();

    expect(find.text('one'), findsNothing);
    await _runMotion(tester);
  });

  testWidgets('an update that narrows the content keeps the whole old picture '
      'in a right-to-left app', (tester) async {
    final controller = await _onScreen(
      tester,
      (c) => c.showToast(
        message: _message,
        layout: StratumToastLayout.inline,
        primaryButton: _action('Cancel'),
        showCloseable: false,
      ),
      direction: TextDirection.rtl,
    );
    final look = tester.getRect(find.byType(StratumToastPlainLook));
    final button = tester.getRect(find.byType(StratumButton));
    final space = tester
        .element(find.byType(StratumToastPlainLook))
        .theme
        .space;
    // The medium accent's wider start padding moves the old picture this far
    // past the end of the new content.
    final shift = space.md - space.sm;
    expect(shift, greaterThan(1));
    final old = Offset(button.left - shift / 2, button.center.dy);
    final blank = Offset(old.dx, look.top + 2);

    await _updateTo(
      tester,
      () => controller.update(
        message: _message,
        accent: StratumFeedbackAccent.medium,
        primaryButton: _action('Cancel'),
        showCloseable: false,
      ),
      0.5,
    );
    final mid = await _pixels(tester);

    expect(_colorAt(mid, old), isNot(_colorAt(mid, blank)));
  });

  testWidgets('a second update starts from what is on screen: the medium '
      "accent's bar", (tester) async {
    final controller = await _onScreen(
      tester,
      (c) => c.showToast(
        message: _message,
        layout: StratumToastLayout.card,
        kind: FeedbackState.positive,
        accent: StratumFeedbackAccent.medium,
      ),
    );
    final point =
        tester.getRect(find.byType(StratumToastPlainLook)).topCenter +
        const Offset(0, 1);
    final rest = _colorAt(await _pixels(tester), point);

    await _updateTo(
      tester,
      () => controller.update(message: _message, kind: FeedbackState.negative),
      0.5,
    );
    final mid = _colorAt(await _pixels(tester), point);
    controller.update(message: _message, kind: FeedbackState.info);
    await tester.pump();
    final next = _colorAt(await _pixels(tester), point);

    expect(mid, isNot(rest));
    expect(next.r, closeTo(mid.r, 0.05));
    expect(next.g, closeTo(mid.g, 0.05));
    expect(next.b, closeTo(mid.b, 0.05));
  });

  testWidgets("the medium accent's bar keeps to the card's corners while they "
      'flatten', (tester) async {
    await _emptyScreen(tester, screenRadius: 60);
    final older = _showBare(
      tester,
      'one',
      kind: FeedbackState.negative,
      accent: StratumFeedbackAccent.medium,
      isBusy: true,
    );
    await _runMotion(tester);
    final curved = _drawnCorners(tester, 'one');
    final bar = _colorAt(
      await _pixels(tester),
      tester.getRect(_lookOf('one')).topCenter + const Offset(0, 1),
    );

    // The push comes within the time of the change, so the corners ease.
    older.update(message: 'uno', kind: FeedbackState.negative, isBusy: true);
    await tester.pump();
    _showBare(tester, 'two');
    await _toMotion(tester, 0);
    for (var step = 0; step < 5; step++) {
      final card = tester.getRect(_lookOf('uno'));
      final surface = _drawnCorners(tester, 'uno').toRRect(card).inflate(1);
      final pixels = await _pixels(tester);
      var past = 0;
      for (var y = card.top.floor(); y < card.bottom; y++) {
        for (var x = card.left.floor(); x < card.right; x++) {
          final point = Offset(x + 0.5, y + 0.5);
          if (surface.contains(point)) continue;
          if (_colorAt(pixels, point) == bar) past++;
        }
      }
      expect(past, 0, reason: 'step $step, surface $surface');
      await tester.pump(const Duration(milliseconds: 16));
    }
    await _runMotion(tester);

    expect(
      _drawnCorners(tester, 'uno').topLeft.x,
      lessThan(curved.topLeft.x),
      reason: 'the push flattens the corners',
    );
  });

  testWidgets('the other notices of the corner move with the changed one', (
    tester,
  ) async {
    _view(tester);
    late StratumToastController newest;
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          c
            ..showToast(message: 'one', placement: _corner)
            ..showToast(message: 'two', placement: _corner);
          newest = c.showToast(message: 'three', placement: _corner);
        }),
      ),
    );
    await _go(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('three')));
    await _runMotion(tester);
    var top = 'three';
    List<double> gaps() => [
      tester.getRect(_lookOf('two')).top - tester.getRect(_lookOf(top)).bottom,
      tester.getRect(_lookOf('one')).top -
          tester.getRect(_lookOf('two')).bottom,
    ];
    const gap = 8.0;
    final before = tester.getRect(_lookOf('one')).top;

    top = _fourLines;
    await _updateTo(tester, () => newest.update(message: top), 0.25);
    expect(gaps(), everyElement(closeTo(gap, 0.01)));
    final quarter = tester.getRect(_lookOf('one')).top;
    await tester.pump(_change * 0.25);
    expect(gaps(), everyElement(closeTo(gap, 0.01)));
    final half = tester.getRect(_lookOf('one')).top;

    expect(quarter, greaterThan(before));
    expect(half, greaterThan(quarter));
  });

  for (final MapEntry(key: name, value: setting) in _reducedMotion.entries) {
    for (final placement in const [null, _solid]) {
      final where = placement == null ? 'float' : 'solid';

      testWidgets(
        'reduced motion: an update shows at once under $name: $where',
        (tester) async {
          final apply = setting(tester) ?? _asIs;
          final controller = await _onScreen(
            tester,
            (c) => c.showToast(message: 'a', placement: placement),
            media: ValueNotifier(apply),
          );

          controller.update(
            message: _fourLines,
            kind: FeedbackState.negative,
            accent: StratumFeedbackAccent.medium,
          );
          await tester.pump();
          final rect = tester.getRect(find.byType(StratumToastPlainLook));
          final first = await _pixels(tester);
          await tester.pump(_change * 2);

          expect(tester.getRect(find.byType(StratumToastPlainLook)), rect);
          expect((await _pixels(tester)).rgba, first.rgba);
        },
      );
    }
  }

  for (final placement in const [null, _solid]) {
    final where = placement == null ? 'float' : 'solid';

    testWidgets('reduced motion turned on during a change lands it: $where', (
      tester,
    ) async {
      final media = ValueNotifier<MediaQueryData Function(MediaQueryData)>(
        _asIs,
      );
      final controller = await _onScreen(
        tester,
        (c) => c.showToast(
          message: 'a',
          placement: placement,
          layout: StratumToastLayout.card,
          kind: FeedbackState.positive,
          accent: StratumFeedbackAccent.medium,
        ),
        media: media,
      );
      await _updateTo(
        tester,
        () => controller.update(
          message: _fourLines,
          kind: FeedbackState.negative,
        ),
        0.5,
      );

      media.value = (data) => data.copyWith(disableAnimations: true);
      await tester.pump();
      final rect = tester.getRect(find.byType(StratumToastPlainLook));
      final landed = await _pixels(tester);
      await tester.pump(_change * 2);

      expect(tester.getRect(find.byType(StratumToastPlainLook)), rect);
      expect((await _pixels(tester)).rgba, landed.rgba);
      expect(_dissolve(tester).hasPicture, isFalse);
    });
  }

  testWidgets('an update of a notice behind the newest shows nothing of its '
      'content', (tester) async {
    _view(tester);
    late StratumToastController older;
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _button(
              'go',
              (c) => older = c.showToast(message: 'one', placement: _corner),
            ),
            _button(
              'more',
              (c) => c.showToast(message: 'two', placement: _corner),
            ),
          ],
        ),
      ),
    );
    await _go(tester);
    await tester.tap(find.text('more'));
    await _runMotion(tester);
    double opacity(String message) => tester
        .widget<ToastFade>(
          find
              .ancestor(
                of: find.text(message),
                matching: find.byType(ToastFade),
              )
              .first,
        )
        .opacity
        .value;

    older.update(message: 'Done', kind: FeedbackState.positive, isBusy: true);
    await tester.pump();
    for (var step = 0; step < 6; step++) {
      expect(opacity('Done'), 0);
      expect(_dissolve(tester, 'Done').hasPicture, isFalse);
      await tester.pump(_change * 0.2);
    }
  });

  testWidgets('a keyed icon kept through an update throws nothing', (
    tester,
  ) async {
    final key = GlobalKey();
    final controller = await _onScreen(
      tester,
      (c) => c.showToast(
        message: _message,
        icon: SizedBox(key: key),
      ),
    );

    await _updateTo(
      tester,
      () => controller.update(
        message: 'Done',
        icon: SizedBox(key: key),
      ),
      0.5,
    );
    await _runMotion(tester);

    expect(tester.takeException(), isNull);
    expect(find.byKey(key), findsOneWidget);
  });

  final ownLooks = <String, StratumToastBuilder>{
    'its own text': (_, notice) =>
        ColoredBox(color: const Color(0xFFEEEEEE), child: Text(notice.message)),
    'the Figma look inside': (_, notice) =>
        StratumToastPlainLook(notice: notice),
  };
  for (final MapEntry(key: name, value: builder) in ownLooks.entries) {
    for (final placement in const [null, _solid]) {
      final where = placement == null ? 'float' : 'solid';

      testWidgets("an app's own look changes its content at once and eases "
          'its height: $name, $where', (tester) async {
        final controller = await _onScreen(
          tester,
          (c) => c.showToast(message: 'a', placement: placement),
          builder: builder,
        );
        double height() =>
            tester.getSize(find.byType(ToastCardFit).first).height;
        double eased() => placement == null
            ? height()
            : tester.getSize(find.byType(ToastHeightEase)).height;
        final short = eased();
        controller.update(message: _fourLines);
        await _runMotion(tester);
        final tall = eased();
        controller.update(message: 'a');
        await _runMotion(tester);

        controller.update(message: _fourLines);
        await tester.pump();

        expect(find.text(_fourLines), findsOneWidget);
        expect(find.byType(ToastContentDissolve), findsNothing);
        await tester.pump(_change * 0.25);
        expect(
          eased(),
          closeTo(
            short + Curves.easeInOutSine.transform(0.25) * (tall - short),
            1,
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a look drawn alone changes at once', (tester) async {
    await _onScreen(tester, (c) => c.showToast(message: _message));
    final notice = _drawn(tester);
    Widget alone(StratumToastNotice notice) => RepaintBoundary(
      key: _screen,
      child: themedHost(
        SizedBox(width: 300, child: StratumToastPlainLook(notice: notice)),
      ),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(alone(notice));

    await tester.pumpWidget(
      alone(
        notice.copyWith(message: 'Done', accent: StratumFeedbackAccent.strong),
      ),
    );
    final first = await _pixels(tester);
    await tester.pump(_change * 2);

    expect(find.byType(ToastContentDissolve), findsNothing);
    expect((await _pixels(tester)).rgba, first.rgba);
  });

  testWidgets('text scale: an update at twice the text size grows the notice '
      'with nothing cut', (tester) async {
    final controller = await _onScreen(
      tester,
      (c) => c.showToast(message: 'a'),
      media: ValueNotifier(
        (data) => data.copyWith(textScaler: const TextScaler.linear(2)),
      ),
    );
    final short = _cardHeight(tester);

    controller.update(message: _fourLines);
    await _runMotion(tester);

    final look = tester.getRect(find.byType(StratumToastPlainLook));
    final text = tester.getRect(find.text(_fourLines));
    expect(look.height, greaterThan(short));
    expect(text.top, greaterThanOrEqualTo(look.top));
    expect(text.bottom, lessThanOrEqualTo(look.bottom));
    expect(tester.takeException(), isNull);
  });

  for (final layout in StratumToastLayout.values) {
    testWidgets('text scale: a busy notice and its outcome at twice the text '
        'size cut nothing: ${layout.name}', (tester) async {
      const busy = 'Uploading the yearly report to the shared folder';
      const outcome = 'The yearly report is in the shared folder now';
      final controller = await _onScreen(
        tester,
        (c) => c.showToast(
          message: busy,
          layout: layout,
          primaryButton: _action('Cancel'),
          isBusy: true,
        ),
        media: ValueNotifier(
          (data) => data.copyWith(textScaler: const TextScaler.linear(2)),
        ),
      );
      void expectWhole(String message, String action) {
        final card = tester.getRect(find.byType(StratumToastPlainLook));
        for (final text in [message, action]) {
          final rect = tester.getRect(find.text(text));
          expect(card.expandToInclude(rect), card, reason: text);
        }
        expect(
          tester
              .renderObject<RenderParagraph>(
                find.descendant(
                  of: find.text(message),
                  matching: find.byType(RichText),
                ),
              )
              .didExceedMaxLines,
          isFalse,
        );
        expect(tester.takeException(), isNull);
      }

      expectWhole(busy, 'Cancel');
      controller.update(
        message: outcome,
        kind: FeedbackState.positive,
        primaryButton: _action('Open'),
      );
      await _runMotion(tester);

      expectWhole(outcome, 'Open');
    });
  }

  for (final placement in const [null, _solid]) {
    final where = placement == null ? 'float' : 'solid';

    testWidgets('a busy spinner repaints neither the card surface nor its '
        'shadow: $where', (tester) async {
      await _onScreen(
        tester,
        (c) =>
            c.showToast(message: _message, placement: placement, isBusy: true),
      );
      // The surface and its shadow paint in the render objects from the look
      // down to the content.
      final content = find.ancestor(
        of: find.text(_message),
        matching: find.byType(ToastCardContent),
      );
      final look = tester.renderObject(find.byType(StratumToastPlainLook));
      final surface = <RenderObject>{};
      for (
        var node = tester.renderObject(content).parent;
        node != null;
        node = node.parent
      ) {
        surface.add(node);
        if (identical(node, look)) break;
      }
      final arc = tester.renderObject(
        find.descendant(
          of: find.byType(CircularProgressIndicator),
          matching: find.byType(CustomPaint),
        ),
      );
      final painted = <RenderObject>{};
      debugOnProfilePaint = painted.add;
      addTearDown(() => debugOnProfilePaint = null);

      await tester.pump(const Duration(milliseconds: 100));
      debugOnProfilePaint = null;

      expect(painted, contains(arc));
      expect(painted.intersection(surface), isEmpty);
    });
  }
}

/// Shows the notices of [messages] at [placement] from one tap, the first
/// one busy when [isBusy], and returns their controllers; a tap of `more`
/// shows `d` there.
Future<List<StratumToastController>> _shownStack(
  WidgetTester tester,
  List<String> messages, {
  StratumToastPlacement placement = _corner,
  bool isBusy = true,
  double? screenRadius,
}) async {
  _view(tester);
  final controllers = <StratumToastController>[];
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) {
        final app = StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: StratumToastHost(child: child!),
        );
        if (screenRadius == null) return app;
        final data = MediaQuery.of(context);
        // `copyWith` takes no corner radii.
        return MediaQuery(
          data: MediaQueryData(
            size: data.size,
            devicePixelRatio: data.devicePixelRatio,
            displayCornerRadii: BorderRadius.circular(screenRadius),
          ),
          child: app,
        );
      },
      home: Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _button('go', (c) {
              for (final (index, message) in messages.indexed) {
                controllers.add(
                  c.showToast(
                    message: message,
                    placement: placement,
                    primaryButton: _action('Act $message'),
                    isBusy: isBusy && index == 0,
                  ),
                );
              }
            }),
            _button(
              'more',
              (c) => c.showToast(message: 'd', placement: placement),
            ),
          ],
        ),
      ),
    ),
  );
  await _go(tester);
  return controllers;
}

/// Holds that the notices show in [order], the one nearest the screen edge
/// first: each older one further down a top corner and behind the one before.
void _expectOrder(WidgetTester tester, List<String> order) {
  final slots = [
    for (final message in order)
      tester.getRect(
        find.ancestor(
          of: find.text(message),
          matching: find.byType(ToastStackSlot),
        ),
      ),
  ];
  for (var i = 1; i < slots.length; i++) {
    expect(
      slots[i].bottom,
      greaterThan(slots[i - 1].bottom),
      reason: '${order[i]} stands behind ${order[i - 1]}',
    );
  }
}

/// The corners the notice holding [message] draws.
BorderRadiusGeometry? _radiusOf(WidgetTester tester, String message) =>
    toastSurfaceStyle(tester, message).borderRadius;

/// Pins the stack of the float corner holding [older] open by a tap on the
/// strip of its card that shows below the card in front.
Future<void> _expand(WidgetTester tester, String older) async {
  final card = tester.getRect(
    find.ancestor(of: find.text(older), matching: find.byType(ToastStackSlot)),
  );
  await tester.tapAt(Offset(card.center.dx, card.bottom - 2));
  await _runMotion(tester);
}

void _frontTests() {
  testWidgets('an update that stays busy keeps its place', (tester) async {
    final [controller, ...] = await _shownStack(tester, ['a', 'b', 'c']);

    controller.update(message: 'still working', isBusy: true);
    await _runMotion(tester);

    _expectOrder(tester, ['c', 'b', 'still working']);
  });

  testWidgets('an outcome in an expanded stack keeps its place', (
    tester,
  ) async {
    final [controller, ...] = await _shownStack(tester, ['a', 'b', 'c']);
    await _expand(tester, 'b');

    controller.update(message: 'Done', primaryButton: _action('Act a'));
    await _runMotion(tester);
    _expectOrder(tester, ['c', 'b', 'Done']);

    await tester.tapAt(const Offset(10, 800));
    await _runMotion(tester);
    _expectOrder(tester, ['c', 'b', 'Done']);
  });

  testWidgets('a plain notice updated behind another comes to the front', (
    tester,
  ) async {
    final [controller, ...] = await _shownStack(tester, [
      'a',
      'b',
      'c',
    ], isBusy: false);

    controller.update(message: 'Done', primaryButton: _action('Act a'));
    await _runMotion(tester);

    _expectOrder(tester, ['Done', 'c', 'b']);
  });

  testWidgets('the host shortcut reaches the notice that came to the front', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final [controller, ...] = await _shownStack(tester, ['a', 'b', 'c']);
    controller.update(message: 'Done', primaryButton: _action('Act a'));
    await _runMotion(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await _runMotion(tester);

    _expectFocused(tester, 'Act a');
    handle.dispose();
  });

  testWidgets('a notice after that closes the oldest by the new order', (
    tester,
  ) async {
    final [controller, ...] = await _shownStack(tester, ['a', 'b', 'c']);
    controller.update(message: 'Done', primaryButton: _action('Act a'));
    await _runMotion(tester);

    await tester.tap(find.text('more'));
    await _runMotion(tester);

    expect(find.text('b'), findsNothing);
    _expectOrder(tester, ['d', 'Done', 'c']);
  });

  testWidgets('a notice that comes to the front follows the screen corner: '
      'after the move', (tester) async {
    final [controller, ...] = await _shownStack(tester, [
      'a',
      'b',
      'c',
    ], screenRadius: 55);
    final curved = _radiusOf(tester, 'c');
    expect(_radiusOf(tester, 'a'), isNot(curved), reason: 'behind');

    controller.update(message: 'Done', primaryButton: _action('Act a'));
    await _runMotion(tester);

    expect(_radiusOf(tester, 'Done'), curved);
  });

  testWidgets('a notice that comes to the front follows the screen corner: '
      'updated behind, once the newest closes', (tester) async {
    final [first, second] = await _shownStack(tester, [
      'a',
      'b',
    ], screenRadius: 55);
    final curved = _radiusOf(tester, 'b');
    first.update(message: 'Done');
    await _runMotion(tester);
    second.update(message: 'still working', isBusy: true);
    await _runMotion(tester);
    final flat = _radiusOf(tester, 'still working');
    expect(flat, isNot(curved), reason: 'rebuilt while behind');

    await tester.tap(
      find.descendant(
        of: _lookOf('Done'),
        matching: find.byType(StratumModalCloseButton),
      ),
    );
    await _runMotion(tester);

    expect(_radiusOf(tester, 'still working'), curved);
  });

  testWidgets('a card closed from behind keeps its corners as it leaves', (
    tester,
  ) async {
    final [first, _] = await _shownStack(tester, ['a', 'b'], screenRadius: 55);
    first.update(message: 'still working', isBusy: true);
    await _runMotion(tester);
    final flat = _radiusOf(tester, 'still working');
    expect(flat, isNot(_radiusOf(tester, 'b')), reason: 'rebuilt while behind');

    first.close();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(_radiusOf(tester, 'still working'), flat);
    await _runMotion(tester);
  });
}

void main() {
  testWidgets('a content change in an app laid out narrower than its window '
      'throws nothing', (tester) async {
    tester.view.physicalSize = const Size(1600, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.binding.setSurfaceSize(const Size(400, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final controller = await _shown(
      tester,
      (c) => c.showToast(
        message: _message,
        placement: const StratumToastPlacement.float(
          StratumToastCorner.bottomCenter,
        ),
      ),
    );
    await _finish(tester, controller);
    expect(tester.takeException(), isNull);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('a content change in an empty box shows the new content and '
      'throws nothing', (tester) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message),
    );
    await tester.binding.setSurfaceSize(Size.zero);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await _finish(tester, controller);
    expect(tester.takeException(), isNull);
    expect(find.text('Done', skipOffstage: false), findsOneWidget);
  });

  _frontTests();
  testWidgets('an outcome that waited for a swipe comes to the front once the '
      'card behind springs back', (tester) async {
    final [controller] = await _shownStack(tester, ['a']);
    final finger = await tester.startGesture(tester.getCenter(find.text('a')));
    await finger.moveBy(const Offset(-30, 0));
    await finger.moveBy(const Offset(-30, 0));
    await tester.pump();
    controller.update(message: 'Done', primaryButton: _action('Act a'));
    await tester.tap(find.text('more'));
    await _runMotion(tester);
    expect(find.text('a'), findsOneWidget, reason: 'the outcome still waits');
    _expectOrder(tester, ['d', 'a']);

    await finger.up();
    await _runMotion(tester);

    _expectOrder(tester, ['Done', 'd']);
  });

  _changeTests();
  _steadyUpdateTests();
  for (final (name, button) in const [
    ('no button', null),
    ('a button', StratumButton(label: 'Cancel', onPressed: _noop)),
  ]) {
    testWidgets('a busy notice stays with no close timer: $name', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          _button(
            'go',
            (c) => c.showToast(
              message: _message,
              primaryButton: button,
              isBusy: true,
            ),
          ),
        ),
      );
      await _go(tester);

      await tester.pump(const Duration(seconds: 60));
      await _runMotion(tester);

      expect(find.text(_message), findsOneWidget);
    });
  }

  final closePaths = <String, Future<void> Function(WidgetTester)>{
    'dismissAllToasts': (tester) async =>
        tester.element(find.text('go')).dismissAllToasts(),
    'the link': (tester) => tester.tap(find.text('Details')),
    'a button': (tester) => tester.tap(find.text('Cancel')),
    'Esc with focus inside': (tester) async {
      _focusViaSemantics(tester, 'Close');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    },
    'a swipe': (tester) =>
        tester.fling(find.text(_message), const Offset(-300, 0), 1000),
    'the close button': (tester) =>
        tester.tap(find.byType(StratumModalCloseButton)),
    'the dismiss action': (tester) async => _dismiss(tester),
  };
  for (final MapEntry(key: path, value: close) in closePaths.entries) {
    testWidgets('a busy notice closes by each path: $path', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _button(
            'go',
            (c) => c.showToast(
              message: _message,
              primaryButton: const StratumButton(
                label: 'Cancel',
                onPressed: _noop,
              ),
              link: const StratumLinkText(
                text: 'Details',
                onPressed: _noop,
                isExternal: false,
              ),
              isBusy: true,
            ),
          ),
        ),
      );
      await _go(tester);

      await close(tester);
      await _runMotion(tester);

      expect(find.text(_message), findsNothing);
      handle.dispose();
    });
  }

  final heldPaths = <String, Future<void> Function(WidgetTester)>{
    'a tap on the close button': (tester) =>
        tester.tap(find.byType(StratumModalCloseButton)),
    'a swipe': (tester) =>
        tester.fling(find.text(_message), const Offset(-300, 0), 1000),
    'Esc after the host shortcut moved focus in': (tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.f8);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    },
  };
  for (final MapEntry(key: path, value: close) in heldPaths.entries) {
    testWidgets('a busy notice with show closeable off can still be removed: '
        '$path', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          _button(
            'go',
            (c) => c.showToast(
              message: _message,
              showCloseable: false,
              isBusy: true,
            ),
          ),
        ),
      );
      await _go(tester);

      await close(tester);
      await _runMotion(tester);

      expect(find.text(_message), findsNothing);
    });
  }

  testWidgets("an app's own look receives isBusy", (tester) async {
    _view(tester);
    final seen = <bool>[];
    await tester.pumpWidget(
      _app(
        _button('go', (c) => c.showToast(message: _message, isBusy: true)),
        builder: (context, notice) {
          seen.add(notice.isBusy);
          return Text(notice.message);
        },
      ),
    );

    await _go(tester);

    expect(seen, isNotEmpty);
    expect(seen, everyElement(isTrue));
  });

  testWidgets("an app's own look receives showCloseable true while busy", (
    tester,
  ) async {
    _view(tester);
    final seen = <bool>[];
    await tester.pumpWidget(
      _app(
        _button(
          'go',
          (c) => c.showToast(
            message: _message,
            showCloseable: false,
            isBusy: true,
          ),
        ),
        builder: (context, notice) {
          seen.add(notice.showCloseable);
          return Text(notice.message);
        },
      ),
    );

    await _go(tester);

    expect(seen, isNotEmpty);
    expect(seen, everyElement(isTrue));
  });

  testWidgets('showing a busy notice announces the notice alone', (
    tester,
  ) async {
    _view(tester);
    final announced = _announceRecorder(tester);
    var isBusy = false;
    await tester.pumpWidget(
      _app(
        _button('go', (c) => c.showToast(message: _message, isBusy: isBusy)),
      ),
    );
    await _go(tester);
    tester.element(find.text('go')).dismissAllToasts();
    await _runMotion(tester);
    final plain = [...announced];
    announced.clear();

    isBusy = true;
    await _go(tester);

    expect(plain, hasLength(1));
    expect(announced, plain);
  }, variant: _announcing);

  testWidgets('a busy solid notice leaves with its nested host', (
    tester,
  ) async {
    _view(tester);
    final nested = ValueNotifier(true);
    addTearDown(nested.dispose);
    await tester.pumpWidget(
      _app(
        ValueListenableBuilder(
          valueListenable: nested,
          builder: (_, isMounted, _) => isMounted
              ? StratumToastHost(
                  child: _button(
                    'go',
                    (c) => c.showToast(
                      message: _message,
                      placement: const StratumToastPlacement.solid(
                        StratumToastEdge.top,
                      ),
                      isBusy: true,
                    ),
                  ),
                )
              : const SizedBox(),
        ),
      ),
    );
    await _go(tester);
    expect(find.text(_message), findsOneWidget);

    nested.value = false;
    await tester.pump();
    await tester.pump();

    expect(find.text(_message), findsNothing);
    expect(tester.takeException(), isNull);
    // Lets `toastification` remove its emptied overlay entry.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('update shows the new content in the same notice', (
    tester,
  ) async {
    _view(tester);
    const style = WidgetStyle(backgroundColor: Color(0xFF123456));
    const corner = StratumToastPlacement.float(StratumToastCorner.topStart);
    final controller = await _shown(
      tester,
      (c) => c.showToast(
        message: _message,
        title: 'Report',
        kind: FeedbackState.info,
        layout: StratumToastLayout.inline,
        size: WidgetSize.small,
        placement: corner,
        customStyle: style,
      ),
    );
    final look = tester.element(find.byType(StratumToastPlainLook));

    controller.update(
      message: 'Failed',
      title: 'Upload',
      kind: FeedbackState.negative,
      accent: StratumFeedbackAccent.medium,
      primaryButton: const StratumButton(label: 'Retry', onPressed: _noop),
      secondaryButton: const StratumButton(label: 'Skip', onPressed: _noop),
      link: const StratumLinkText(
        text: 'Why',
        onPressed: _noop,
        isExternal: false,
      ),
      icon: const Icon(Icons.star),
    );
    await _runMotion(tester);

    expect(tester.element(find.byType(StratumToastPlainLook)), same(look));
    for (final text in ['Failed', 'Upload', 'Retry', 'Skip', 'Why']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text(_message), findsNothing);
    expect(find.text('Report'), findsNothing);
    expect(find.byIcon(Icons.star), findsOneWidget);
    final notice = _drawn(tester);
    expect(notice.kind, FeedbackState.negative);
    expect(notice.accent, StratumFeedbackAccent.medium);
    expect(notice.layout, StratumToastLayout.inline);
    expect(notice.size, WidgetSize.small);
    expect(notice.placement, corner);
    expect(notice.customStyle, style);

    controller.update(message: 'Failed', showIcon: false, showCloseable: false);
    await _runMotion(tester);

    expect(tester.element(find.byType(StratumToastPlainLook)), same(look));
    expect(find.byIcon(Icons.star), findsNothing);
    expect(_drawn(tester).showIcon, isFalse);
    expect(find.byType(StratumModalCloseButton), findsNothing);
  });

  testWidgets('an update of the accent keeps the content mounted', (
    tester,
  ) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message, kind: FeedbackState.info),
    );
    _focusViaSemantics(tester, 'Close');
    await tester.pump();
    final close = tester.element(find.byType(StratumModalCloseButton));
    final focused = FocusManager.instance.primaryFocus;

    for (final accent in const [
      StratumFeedbackAccent.medium,
      StratumFeedbackAccent.light,
      StratumFeedbackAccent.strong,
    ]) {
      controller.update(
        message: _message,
        kind: FeedbackState.info,
        accent: accent,
      );
      await _runMotion(tester);

      expect(_drawn(tester).accent, accent);
      expect(
        tester.element(find.byType(StratumModalCloseButton)),
        same(close),
        reason: '$accent',
      );
      expect(
        FocusManager.instance.primaryFocus,
        same(focused),
        reason: '$accent',
      );
    }
    handle.dispose();
  });

  testWidgets('show closeable off takes effect at the outcome', (tester) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message, showCloseable: false, isBusy: true),
    );
    expect(find.byType(StratumModalCloseButton), findsOneWidget);

    controller.update(message: 'Done', showCloseable: false);
    await _runMotion(tester);
    expect(find.byType(StratumModalCloseButton), findsNothing);
    await tester.fling(find.text('Done'), const Offset(-300, 0), 1000);
    await _runMotion(tester);

    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('a drag running at the outcome ends as it began', (tester) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message, showCloseable: false, isBusy: true),
    );
    final rest = tester.getRect(find.byType(StratumToastPlainLook)).left;
    final gesture = await tester.startGesture(
      tester.getCenter(find.text(_message)),
    );
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(
      tester.getRect(find.byType(StratumToastPlainLook)).left,
      greaterThan(rest),
    );

    controller.update(message: 'Done', showCloseable: false);
    await tester.pump();
    await gesture.up();
    await _runMotion(tester);

    expect(tester.getRect(find.byType(StratumToastPlainLook)).left, rest);
    await tester.fling(find.text('Done'), const Offset(300, 0), 1000);
    await _runMotion(tester);
    expect(find.text('Done'), findsOneWidget);
    expect(tester.getRect(find.byType(StratumToastPlainLook)).left, rest);
  });

  testWidgets('an update drops what it leaves out and keeps the accent', (
    tester,
  ) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(
        message: _message,
        title: 'Report',
        accent: StratumFeedbackAccent.strong,
        primaryButton: const StratumButton(label: 'Cancel', onPressed: _noop),
        icon: const Icon(Icons.star),
        showCloseable: false,
      ),
    );

    await _finish(tester, controller);

    expect(find.text('Report'), findsNothing);
    expect(find.text('Cancel'), findsNothing);
    expect(find.byIcon(Icons.star), findsNothing);
    expect(find.byType(StratumModalCloseButton), findsOneWidget);
    expect(_drawn(tester).accent, StratumFeedbackAccent.strong);
  });

  for (final (name, button, screenReader, time) in const [
    ('plain', null, false, Duration(seconds: 4)),
    (
      'with a button',
      StratumButton(label: 'Open', onPressed: _noop),
      false,
      Duration(seconds: 8),
    ),
    (
      'with a button under a screen reader',
      StratumButton(label: 'Open', onPressed: _noop),
      true,
      null,
    ),
  ]) {
    testWidgets('the close time starts at the update: $name', (tester) async {
      _view(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(accessibleNavigation: screenReader);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = await _shown(
        tester,
        (c) => c.showToast(message: _message, isBusy: true),
      );
      await tester.pump(const Duration(seconds: 60));

      controller.update(message: 'Done', primaryButton: button);

      if (time != null) return _expectClosesAfter(tester, time);
      await tester.pump(const Duration(seconds: 60));
      await _runMotion(tester);
      expect(find.text('Done'), findsOneWidget);
    });
  }

  testWidgets('the close time starts at the update: again at each update of '
      'a plain notice', (tester) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message),
    );
    await tester.pump(const Duration(seconds: 2));
    controller.update(message: 'Halfway');
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Halfway'), findsOneWidget);

    controller.update(message: 'Done');

    await _expectClosesAfter(tester, const Duration(seconds: 4));
  });

  Future<void> expectHeld(
    WidgetTester tester,
    StratumToastController controller,
    Future<void> Function() release,
  ) async {
    controller.update(message: 'Done');
    await tester.pump(const Duration(seconds: 20));
    await _runMotion(tester);
    expect(find.text('Done'), findsOneWidget);

    await release();
    await tester.pump();

    await _expectClosesAfter(tester, const Duration(seconds: 4));
  }

  testWidgets('a pause held at the update holds the new time: a resting '
      'pointer', (tester) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text(_message)));
    await tester.pump();

    await expectHeld(tester, controller, () => mouse.moveTo(Offset.zero));
  });

  testWidgets('a pause held at the update holds the new time: focus inside', (
    tester,
  ) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message),
    );
    _focusViaSemantics(tester, 'Close');
    await tester.pump();

    await expectHeld(
      tester,
      controller,
      () async => FocusManager.instance.primaryFocus!.unfocus(),
    );
    handle.dispose();
  });

  testWidgets('a notice held by two fingers stays open until both lift', (
    tester,
  ) async {
    _view(tester);
    await _shown(tester, (c) => c.showToast(message: 'Done'));
    final at = tester.getCenter(find.text('Done'));
    final first = await tester.startGesture(at, pointer: 21);
    final second = await tester.startGesture(at, pointer: 22);
    await first.up();
    await tester.pump(const Duration(seconds: 10));
    await _runMotion(tester);
    expect(find.text('Done'), findsOneWidget);

    await second.up();
    await tester.pump(const Duration(seconds: 10));
    await _runMotion(tester);
    expect(find.text('Done'), findsNothing);
  });

  testWidgets('a pause held at the update holds the new time: a finger down', (
    tester,
  ) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.text(_message)),
    );
    await tester.pump();

    await expectHeld(tester, controller, finger.up);
  });

  testWidgets('a pause held at the update holds the new time: an expanded '
      'stack', (tester) async {
    _view(tester);
    late StratumToastController controller;
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          controller = c.showToast(message: _message);
          c.showToast(message: 'Other', isBusy: true);
        }),
      ),
    );
    await _go(tester);
    final older = tester.getRect(_lookOf(_message));
    await tester.tapAt(Offset(older.center.dx, older.top + 2));
    await _runMotion(tester);

    await expectHeld(
      tester,
      controller,
      () => tester.tapAt(const Offset(10, 400)),
    );
  });

  testWidgets('a pause that starts after the update holds the new time', (
    tester,
  ) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message),
    );
    controller.update(message: 'Done');
    await _runMotion(tester);

    final finger = await tester.startGesture(
      tester.getCenter(find.text('Done')),
    );
    await tester.pump(const Duration(seconds: 20));
    await _runMotion(tester);
    expect(find.text('Done'), findsOneWidget);
    await finger.up();
    await tester.pump(const Duration(seconds: 4));
    await _runMotion(tester);

    expect(find.text('Done'), findsNothing);
  });

  for (final placement in const [null, _solid]) {
    final where = placement == null ? 'float' : 'solid';
    testWidgets('a finger that lifts after its notice closed throws nothing: '
        '$where', (tester) async {
      _view(tester);
      final controller = await _shown(
        tester,
        (c) => c.showToast(message: _message, placement: placement),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.text(_message)),
      );

      controller.close();
      await _runMotion(tester);
      await finger.up();
      await _runMotion(tester);

      expect(find.text(_message), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('an update to busy stops the close timer', (tester) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message),
    );

    controller.update(message: 'Still going', isBusy: true);
    await tester.pump(const Duration(seconds: 60));
    await _runMotion(tester);

    expect(find.text('Still going'), findsOneWidget);
  });

  testWidgets('an update to a waiting solid notice changes it in its turn', (
    tester,
  ) async {
    _view(tester);
    final announced = _announceRecorder(tester);
    final controllers = await _shownSolid(tester, ['one', 'two', 'three']);

    controllers[1].update(message: 'two changed');
    await _runMotion(tester);
    expect(find.text('two changed'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await _runMotion(tester);

    expect(find.text('two changed'), findsOneWidget);
    expect(find.text('three'), findsNothing);
    expect(announced, ['one', 'two changed']);
  }, variant: _announcing);

  testWidgets('close takes a waiting solid notice out of the queue', (
    tester,
  ) async {
    _view(tester);
    final controllers = await _shownSolid(tester, ['one', 'two', 'three']);

    controllers[1].close();
    controllers[0].close();
    await _runMotion(tester);

    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsNothing);
    expect(find.text('three'), findsOneWidget);
  });

  testWidgets('close of the last waiting solid notice frees the slot', (
    tester,
  ) async {
    _view(tester);
    final closes = <String, VoidCallback>{};
    final controllers = <StratumToastController>[];
    var messages = ['one', 'two'];
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          for (final message in messages) {
            controllers.add(c.showToast(message: message, placement: _solid));
          }
        }),
        builder: (context, notice) {
          closes[notice.message] = notice.close;
          return Text(notice.message);
        },
      ),
    );
    await _go(tester);

    // The close of `one` lands in the frame's first phase, so the slot passes
    // only once the frame ends, after the callback registered here.
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => controllers[1].close())
      ..scheduleFrameCallback((_) => closes['one']!());
    await _runMotion(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsNothing);
    messages = ['three'];
    await _go(tester);
    expect(find.text('three'), findsOneWidget);
  });

  testWidgets('the solid queue waits behind a busy notice', (tester) async {
    _view(tester);
    late StratumToastController busy;
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          busy = c.showToast(
            message: _message,
            placement: _solid,
            isBusy: true,
          );
          c.showToast(message: 'two', placement: _solid);
        }),
      ),
    );
    await _go(tester);

    await tester.pump(const Duration(seconds: 60));
    await _runMotion(tester);
    expect(find.text(_message), findsOneWidget);
    expect(find.text('two'), findsNothing);
    busy.close();
    await _runMotion(tester);

    expect(find.text('two'), findsOneWidget);
  });

  final endings =
      <String, Future<void> Function(WidgetTester, StratumToastController)>{
        'close': (tester, controller) async => controller.close(),
        'dismissAllToasts': (tester, _) async =>
            tester.element(find.text('go')).dismissAllToasts(),
        'its timer': (tester, _) => tester.pump(const Duration(seconds: 4)),
        'its close button': (tester, _) =>
            tester.tap(find.byType(StratumModalCloseButton)),
      };
  for (final MapEntry(key: name, value: end) in endings.entries) {
    testWidgets('an update after the notice ended shows nothing: $name', (
      tester,
    ) async {
      _view(tester);
      final controller = await _shown(
        tester,
        (c) => c.showToast(message: _message),
      );
      await end(tester, controller);
      await _runMotion(tester);

      controller
        ..update(message: 'Late')
        ..close()
        ..close();
      await _runMotion(tester);

      expect(find.text('Late'), findsNothing);
      expect(find.text(_message), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('an update after the notice ended shows nothing: its host left '
      'the tree', (tester) async {
    _view(tester);
    final isMounted = ValueNotifier(true);
    addTearDown(isMounted.dispose);
    late StratumToastController controller;
    await tester.pumpWidget(
      _app(
        _nestedHost(
          isMounted,
          (c) => controller = c.showToast(message: _message),
        ),
      ),
    );
    await _go(tester);
    await _remove(tester, isMounted);

    controller
      ..update(message: 'Late')
      ..close()
      ..close();
    await _runMotion(tester);

    expect(find.text('Late'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final placement in const [null, _solid]) {
    final where = placement == null ? 'float' : 'solid';

    testWidgets('an update or a close in the frame of the call lands on that '
        'notice: a $where one from a tap', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          _button('go', (c) {
            c
                .showToast(message: _message, placement: placement)
                .update(message: 'Done');
          }),
        ),
      );
      await _go(tester);
      expect(find.text('Done'), findsOneWidget);
      expect(find.text(_message), findsNothing);
      tester.element(find.text('go')).dismissAllToasts();
      await _runMotion(tester);

      await tester.pumpWidget(
        _app(
          _button('go', (c) {
            c.showToast(message: 'gone', placement: placement).close();
          }),
        ),
      );
      await _go(tester);

      expect(find.text('gone'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an update or a close in the frame of the call lands on that '
        'notice: a $where one from initState', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          _OnMount((c) {
            c
                .showToast(message: _message, placement: placement)
                .update(message: 'Done');
            c.showToast(message: 'gone', placement: placement).close();
          }),
        ),
      );
      await _runMotion(tester);

      expect(find.text('Done'), findsOneWidget);
      expect(find.text(_message), findsNothing);
      expect(find.text('gone'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('an update or a close in the frame of the call lands on that '
      'notice: none after a dismiss-all', (tester) async {
    _view(tester);
    await tester.pumpWidget(
      _app(
        _OnMount((c) {
          final controller = c.showToast(message: _message);
          c.dismissAllToasts();
          controller.update(message: 'Done');
        }),
      ),
    );
    await _runMotion(tester);

    expect(find.text(_message), findsNothing);
    expect(find.text('Done'), findsNothing);
  });

  testWidgets('an update or a close in the frame of the call lands on that '
      'notice: a close that runs before the notice lands', (tester) async {
    _view(tester);
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          SchedulerBinding.instance.scheduleFrameCallback((_) {
            late final StratumToastController controller;
            // Registered ahead of the show's own deferred work.
            SchedulerBinding.instance.addPostFrameCallback(
              (_) => controller.close(),
            );
            controller = c.showToast(message: _message);
          });
        }),
      ),
    );
    await _go(tester);

    expect(find.text(_message), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('show on a host that left returns a controller that does '
      'nothing', (tester) async {
    _view(tester);
    final isMounted = ValueNotifier(true);
    addTearDown(isMounted.dispose);
    late StratumToastHostState host;
    await tester.pumpWidget(
      _app(_nestedHost(isMounted, (c) => host = StratumToastHost.of(c))),
    );
    await _go(tester);
    await _remove(tester, isMounted);

    host.show(
        const StratumToastRequest(
          message: _message,
          kind: null,
          accent: StratumFeedbackAccent.light,
          layout: StratumToastLayout.card,
        ),
      )
      ..update(message: 'Late')
      ..close();
    await _runMotion(tester);

    expect(find.text(_message), findsNothing);
    expect(find.text('Late'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an update with an empty message or title asserts in debug '
      'builds', (tester) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message),
    );

    expect(() => controller.update(message: ''), throwsAssertionError);
    expect(
      () => controller.update(message: 'Done', title: ''),
      throwsAssertionError,
    );
  });

  testWidgets("an app's own look receives the updated notice", (tester) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message, isBusy: true),
      builder: (context, notice) => Text('${notice.message}:${notice.isBusy}'),
    );

    await _finish(tester, controller);

    expect(find.text('Done:false'), findsOneWidget);
    expect(find.text('$_message:true'), findsNothing);
  });

  testWidgets('an updated solid notice leaves with its nested host', (
    tester,
  ) async {
    _view(tester);
    final isMounted = ValueNotifier(true);
    addTearDown(isMounted.dispose);
    late StratumToastController controller;
    await tester.pumpWidget(
      _app(
        _nestedHost(
          isMounted,
          (c) => controller = c.showToast(message: _message, placement: _solid),
        ),
      ),
    );
    await _go(tester);
    await _finish(tester, controller);

    await _remove(tester, isMounted);

    expect(find.text('Done'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (name, button, isUpdated) in const [
    (
      'shown with a button',
      StratumButton(label: 'Open', onPressed: _noop),
      false,
    ),
    (
      'updated to a button',
      StratumButton(label: 'Open', onPressed: _noop),
      true,
    ),
  ]) {
    testWidgets('a solid notice no timer closes leaves with its host under a '
        'live one: $name under a screen reader', (tester) async {
      _view(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final isMounted = ValueNotifier(true);
      addTearDown(isMounted.dispose);
      late StratumToastController controller;
      await tester.pumpWidget(
        _app(
          _nestedHost(
            isMounted,
            (c) => controller = c.showToast(
              message: _message,
              placement: _solid,
              primaryButton: isUpdated ? null : button,
            ),
          ),
        ),
      );
      await _go(tester);
      if (isUpdated) {
        controller.update(message: _message, primaryButton: button);
        await _runMotion(tester);
      }

      await _remove(tester, isMounted);

      expect(find.text(_message), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (name, button, isBusy, isUpdated, screenReader) in const [
    (
      'updated to a button under a screen reader, then hovered',
      StratumButton(label: 'Open', onPressed: _noop),
      false,
      true,
      true,
    ),
    ('updated plain, then hovered', null, false, true, false),
    ('updated to busy, then hovered', null, true, true, false),
  ]) {
    testWidgets('a solid notice a pointer touched leaves with its host under a '
        'live one: $name', (tester) async {
      _view(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(accessibleNavigation: screenReader);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final isMounted = ValueNotifier(true);
      addTearDown(isMounted.dispose);
      late StratumToastController controller;
      await tester.pumpWidget(
        _app(
          _nestedHost(
            isMounted,
            (c) =>
                controller = c.showToast(message: _message, placement: _solid),
          ),
        ),
      );
      await _go(tester);
      if (isUpdated) {
        controller.update(
          message: _message,
          primaryButton: button,
          isBusy: isBusy,
        );
        await _runMotion(tester);
      }
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(10, 800));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text(_message)));
      await tester.pump();
      if (isUpdated) {
        await mouse.moveTo(const Offset(10, 800));
        await tester.pump();
      }

      await _remove(tester, isMounted);

      expect(find.text(_message), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a timed solid notice leaves with a host that was the only one, '
      "under the app's own wrapper", (tester) async {
    _view(tester);
    final isMounted = ValueNotifier(true);
    addTearDown(isMounted.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: ToastificationWrapper(child: child!),
        ),
        home: Scaffold(
          body: _nestedHost(
            isMounted,
            (c) => c.showToast(message: _message, placement: _solid),
          ),
        ),
      ),
    );
    await _go(tester);

    await _remove(tester, isMounted);

    expect(find.text(_message), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a busy solid notice leaves with a host that was the only one, '
      "under the app's own wrapper", (tester) async {
    _view(tester);
    final isMounted = ValueNotifier(true);
    addTearDown(isMounted.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: ToastificationWrapper(child: child!),
        ),
        home: Scaffold(
          body: _nestedHost(
            isMounted,
            (c) =>
                c.showToast(message: _message, placement: _solid, isBusy: true),
          ),
        ),
      ),
    );
    await _go(tester);
    expect(find.text(_message), findsOneWidget);

    await _remove(tester, isMounted);

    expect(find.text(_message), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a solid notice never updated stays under a resting pointer as '
      'its host leaves, then closes once the pointer leaves', (tester) async {
    _view(tester);
    final isMounted = ValueNotifier(true);
    addTearDown(isMounted.dispose);
    await tester.pumpWidget(
      _app(
        _nestedHost(
          isMounted,
          (c) => c.showToast(message: _message, placement: _solid),
        ),
      ),
    );
    await _go(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(10, 800));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text(_message)));
    await tester.pump();

    await _remove(tester, isMounted);
    await tester.pump(const Duration(seconds: 60));
    expect(find.text(_message), findsOneWidget);
    await mouse.moveTo(const Offset(10, 800));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(_message), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await _runMotion(tester);

    expect(find.text(_message), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final MapEntry(key: path, value: close) in _userClosePaths.entries) {
    testWidgets('an outcome shows after its busy notice was closed: $path', (
      tester,
    ) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      final announced = _announceRecorder(tester);
      final controller = await _shownBusy(tester);
      final hint = builtInLabelsOf(tester.element(find.text('go')))
          .noticeShortcutHint('Option+T');
      await _closeBy(tester, close);
      announced.clear();

      controller.update(message: 'Processing', isBusy: true);
      await _runMotion(tester);
      expect(find.text('Processing'), findsNothing);
      expect(announced, isEmpty);

      await _finish(tester, controller);

      expect(find.text('Done'), findsOneWidget);
      final notice = tester
          .widget<StratumToastPlainLook>(_lookOf('Done'))
          .notice;
      expect(notice.layout, StratumToastLayout.inline);
      expect(notice.size, WidgetSize.small);
      expect(notice.placement, _corner);
      expect(notice.customStyle, _style);
      expect(announced, ['Done, $hint']);
      handle.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('the controller holds the notice it showed again', (
    tester,
  ) async {
    _view(tester);
    final controller = await _shownBusy(tester);
    await _closeBy(tester, _userClosePaths['the close button']!);
    await _finish(tester, controller);
    final look = tester.element(find.byType(StratumToastPlainLook));

    controller.update(message: 'Done twice');
    await _runMotion(tester);
    expect(tester.element(find.byType(StratumToastPlainLook)), same(look));
    expect(find.text('Done twice'), findsOneWidget);

    controller.close();
    await _runMotion(tester);
    expect(find.text('Done twice'), findsNothing);
  });

  testWidgets('the controller holds the notice it showed again: none once that '
      'notice closed by itself', (tester) async {
    _view(tester);
    final controller = await _shownBusy(tester);
    await _closeBy(tester, _userClosePaths['the close button']!);
    await _finish(tester, controller);
    await tester.pump(const Duration(seconds: 4));
    await _runMotion(tester);

    controller.update(message: 'Late');
    await _runMotion(tester);

    expect(find.text('Late'), findsNothing);
  });

  for (final path in const ['the close button', 'a 4th notice in its corner']) {
    testWidgets(
      'an outcome after a dismiss-all shows nothing: closed by $path',
      (tester) async {
        _view(tester);
        final controller = await _shownBusy(tester);
        await _closeBy(tester, _userClosePaths[path]!);
        tester.element(find.text('go')).dismissAllToasts();
        await _runMotion(tester);

        await _finish(tester, controller);

        expect(find.text('Done'), findsNothing);
      },
    );

    testWidgets(
      'an outcome after the app closed its busy notice shows nothing: '
      'after $path',
      (tester) async {
        _view(tester);
        final controller = await _shownBusy(tester);
        await _closeBy(tester, _userClosePaths[path]!);
        controller.close();

        await _finish(tester, controller);

        expect(find.text('Done'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('an outcome after the app closed its busy notice shows nothing: '
      'closed by the app alone', (tester) async {
    _view(tester);
    final controller = await _shownBusy(tester);
    controller.close();
    await _runMotion(tester);

    await _finish(tester, controller);

    expect(find.text('Done'), findsNothing);
  });

  testWidgets('an outcome that lands during the exit shows once', (
    tester,
  ) async {
    _view(tester);
    final controller = await _shownBusy(tester);
    final exit = tester
        .element(find.text('go'))
        .theme
        .animation
        .normal
        .duration!;
    await tester.tap(find.byType(StratumModalCloseButton));
    await tester.pump();
    await tester.pump(exit ~/ 4);

    controller.update(message: 'Done');
    await tester.pump();

    expect(find.text('Done'), findsOneWidget);
    expect(find.text(_message), findsOneWidget);
    await _runMotion(tester);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text(_message), findsNothing);
  });

  testWidgets('a tap whose callback starts the work again still gets its '
      'outcome', (tester) async {
    _view(tester);
    late StratumToastController controller;
    await tester.pumpWidget(
      _app(
        _button(
          'go',
          (c) => controller = c.showToast(
            message: 'Failed',
            kind: FeedbackState.negative,
            primaryButton: StratumButton(
              label: 'Retry',
              onPressed: () =>
                  controller.update(message: 'Retrying', isBusy: true),
            ),
          ),
        ),
      ),
    );
    await _go(tester);
    await tester.tap(find.text('Retry'));
    await _runMotion(tester);
    expect(find.text('Retrying'), findsNothing);

    await _finish(tester, controller);

    expect(find.text('Done'), findsOneWidget);
  });

  for (final isClosedWhileWaiting in const [false, true]) {
    final name = isClosedWhileWaiting ? 'unless the app closes it' : 'in order';
    testWidgets('a solid outcome waits its turn: $name', (tester) async {
      _view(tester);
      late StratumToastController controller;
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _button(
                'go',
                (c) => controller = c.showToast(
                  message: _message,
                  placement: _solid,
                  isBusy: true,
                ),
              ),
              _button(
                'more',
                (c) => c.showToast(message: 'two', placement: _solid),
              ),
            ],
          ),
        ),
      );
      await _go(tester);
      await _closeBy(tester, _userClosePaths['the close button']!);
      await tester.tap(find.text('more'));
      await _runMotion(tester);

      await _finish(tester, controller);
      expect(find.text('Done'), findsNothing);
      expect(find.text('two'), findsOneWidget);
      if (isClosedWhileWaiting) controller.close();
      await tester.pump(const Duration(seconds: 4));
      await _runMotion(tester);

      expect(
        find.text('Done'),
        isClosedWhileWaiting ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets(
    'an outcome keeps an accent the app changed while nothing showed',
    (tester) async {
      _view(tester);
      final controller = await _shownBusy(tester);
      await _closeBy(tester, _userClosePaths['the close button']!);
      controller.update(
        message: _message,
        accent: StratumFeedbackAccent.strong,
        isBusy: true,
      );

      await _finish(tester, controller);

      expect(_drawn(tester).accent, StratumFeedbackAccent.strong);
    },
  );

  for (final placement in const [null, _solid]) {
    final where = placement == null ? 'float' : 'solid';

    for (final isResizing in const [false, true]) {
      final when = isResizing ? 'its space closes' : 'it slides off';
      testWidgets('an outcome that lands on a swiped busy notice shows once '
          'as a new one: $where, while $when', (tester) async {
        _view(tester);
        final controller = await _shownWorking(tester, placement);
        await tester.fling(find.text(_message), const Offset(-300, 0), 1000);
        if (isResizing) {
          await _untilResizing(tester);
        } else {
          await tester.pump(const Duration(milliseconds: 16));
          expect(find.text(_message), findsOneWidget);
        }

        controller.update(message: 'Done');
        await tester.pump();
        await _runMotion(tester);

        expect(find.text('Done'), findsOneWidget);
        expect(find.text(_message), findsNothing);
        await tester.pump(const Duration(seconds: 4));
        await _runMotion(tester);
        expect(find.text('Done'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('an outcome that lands while a drag springs back changes that '
        'notice: $where', (tester) async {
      _view(tester);
      final controller = await _shownWorking(tester, placement);
      final look = tester.element(find.byType(StratumToastPlainLook));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text(_message)),
      );
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 16));

      controller.update(message: 'Done');
      await _runMotion(tester);

      expect(tester.element(find.byType(StratumToastPlainLook)), same(look));
      expect(find.text('Done'), findsOneWidget);
      expect(find.text(_message), findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await _runMotion(tester);
      expect(find.text('Done'), findsNothing);
    });
  }

  testWidgets('an update during a spring-back restarts the time of a notice '
      'about to close', (tester) async {
    _view(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message),
    );
    // The notice landed a second ago, so 10 ms of its time are left.
    await tester.pump(const Duration(milliseconds: 2990));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text(_message)),
    );
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(const Offset(120, 0));
    await tester.pump();
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 1));

    controller.update(message: 'Done');
    await _runMotion(tester);

    expect(find.text('Done'), findsOneWidget);
  });

  for (final isHovered in const [false, true]) {
    final name = isHovered ? 'under a resting pointer' : 'with no pointer';
    testWidgets('a solid notice waiting in a nested host that left never '
        'shows: $name', (tester) async {
      _view(tester);
      final isMounted = ValueNotifier(true);
      addTearDown(isMounted.dispose);
      await tester.pumpWidget(
        _app(
          _nestedHost(isMounted, (c) {
            c
              ..showToast(message: _message, placement: _solid)
              ..showToast(message: 'two', placement: _solid);
          }),
        ),
      );
      await _go(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(10, 800));
      addTearDown(mouse.removePointer);
      if (isHovered) {
        await mouse.moveTo(tester.getCenter(find.text(_message)));
        await tester.pump();
      }

      await _remove(tester, isMounted);
      await mouse.moveTo(const Offset(10, 800));
      await tester.pump(const Duration(seconds: 5));
      await _runMotion(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(_message), findsNothing);
      expect(find.text('two'), findsNothing);
    });
  }

  testWidgets('an outcome after the host of its closed busy notice left shows '
      'nothing', (tester) async {
    _view(tester);
    final isMounted = ValueNotifier(true);
    addTearDown(isMounted.dispose);
    late StratumToastController controller;
    await tester.pumpWidget(
      _app(
        _nestedHost(
          isMounted,
          (c) => controller = c.showToast(message: _message, isBusy: true),
        ),
      ),
    );
    await _go(tester);
    await _closeBy(tester, _userClosePaths['the close button']!);
    await _remove(tester, isMounted);

    await _finish(tester, controller);

    expect(find.text('Done'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'screen reader: an update announces its kind name, title, and message '
    'once',
    (tester) async {
      _view(tester);
      final announced = _announceRecorder(tester);
      final (controller, field) = await _shownOverField(
        tester,
        (c) => c.showToast(
          message: _message,
          title: 'Report',
          kind: FeedbackState.info,
        ),
      );
      final hint = defaultTargetPlatform == TargetPlatform.macOS
          ? ', Press Option+T to reach it'
          : '';
      expect(announced, ['Information, Report, Uploading$hint']);

      for (final (message, title, kind, spoken) in const [
        ('Half', 'Report', FeedbackState.info, 'Information, Report, Half'),
        ('Half', 'Photos', FeedbackState.info, 'Information, Photos, Half'),
        ('Half', 'Photos', FeedbackState.positive, 'Success, Photos, Half'),
      ]) {
        announced.clear();
        controller.update(message: message, title: title, kind: kind);
        await _runMotion(tester);

        expect(announced, [spoken]);
        expect(FocusManager.instance.primaryFocus, same(field));
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('an update of the look alone is silent', (tester) async {
    _view(tester);
    final announced = _announceRecorder(tester);
    final controller = await _shown(
      tester,
      (c) => c.showToast(message: _message, title: 'Report'),
    );
    announced.clear();

    controller.update(
      message: _message,
      title: 'Report',
      accent: StratumFeedbackAccent.strong,
      icon: const Icon(Icons.star),
      primaryButton: _action('Cancel'),
      isBusy: true,
    );
    await _runMotion(tester);

    expect(find.text('Cancel'), findsOneWidget);
    expect(announced, isEmpty);
  }, variant: _announcing);

  testWidgets('an update to a waiting solid notice is silent until it shows', (
    tester,
  ) async {
    _view(tester);
    final announced = _announceRecorder(tester);
    late StratumToastController waiting;
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          c.showToast(message: _message, placement: _solid);
          waiting = c.showToast(message: 'Waiting', placement: _solid);
        }),
      ),
    );
    await _go(tester);
    announced.clear();

    waiting
      ..update(message: 'Half')
      ..update(message: 'Done');
    await _runMotion(tester);
    expect(announced, isEmpty);
    await tester.pump(const Duration(seconds: 4));
    await _runMotion(tester);

    expect(announced, hasLength(1));
    expect(announced.single, startsWith('Done'));
  }, variant: _announcing);

  for (final layout in StratumToastLayout.values) {
    testWidgets('keyboard and focus: an update leaves focus on a button it '
        'keeps: the close button, ${layout.name}', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      final (controller, field) = await _shownOverField(
        tester,
        (c) => c.showToast(
          message: _message,
          layout: layout,
          primaryButton: _action('Cancel'),
        ),
        focused: 'Close',
      );
      final focused = FocusManager.instance.primaryFocus;

      for (final button in [null, _action('Retry'), null]) {
        controller.update(message: _message, primaryButton: button);
        await _runMotion(tester);

        // A compact notice draws no close button once its button goes.
        expect(
          FocusManager.instance.primaryFocus,
          same(layout == StratumToastLayout.compact ? field : focused),
        );
      }
      handle.dispose();
    });

    testWidgets('keyboard and focus: an update leaves focus on a button it '
        'keeps: the secondary button, ${layout.name}', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      final (controller, _) = await _shownOverField(
        tester,
        (c) => c.showToast(
          message: _message,
          layout: layout,
          primaryButton: _action('Cancel'),
          secondaryButton: _action('Skip'),
        ),
        focused: 'Skip',
      );
      final focused = FocusManager.instance.primaryFocus;

      controller.update(message: _message, secondaryButton: _action('Skip'));
      await _runMotion(tester);

      expect(FocusManager.instance.primaryFocus, same(focused));
      handle.dispose();
    });

    testWidgets('keyboard and focus: an update leaves focus on a button it '
        'keeps: the link as the button goes, ${layout.name}', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      final (controller, _) = await _shownOverField(
        tester,
        (c) => c.showToast(
          message: _message,
          layout: layout,
          primaryButton: _action('Cancel'),
          link: _why,
        ),
        focused: 'Why',
      );
      final focused = FocusManager.instance.primaryFocus;

      controller.update(message: _message, link: _why);
      await _runMotion(tester);

      expect(FocusManager.instance.primaryFocus, same(focused));
      handle.dispose();
    });

    testWidgets('keyboard and focus: focus moves on when its control goes: a '
        'button the update disables, ${layout.name}', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      final (controller, _) = await _shownOverField(
        tester,
        (c) => c.showToast(
          message: _message,
          layout: layout,
          primaryButton: _action('Cancel'),
        ),
        focused: 'Cancel',
      );

      controller.update(
        message: _message,
        primaryButton: const StratumButton(label: 'Cancel'),
      );
      await _runMotion(tester);

      _expectFocused(tester, 'Close');
      handle.dispose();
    });

    testWidgets('keyboard and focus: an update leaves focus on a button it '
        'keeps: the primary button as its label changes, ${layout.name}', (
      tester,
    ) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      final (controller, _) = await _shownOverField(
        tester,
        (c) => c.showToast(
          message: _message,
          layout: layout,
          primaryButton: _action('Cancel'),
        ),
        focused: 'Cancel',
      );
      final focused = FocusManager.instance.primaryFocus;

      controller.update(message: _message, primaryButton: _action('Stop'));
      await _runMotion(tester);

      expect(FocusManager.instance.primaryFocus, same(focused));
      _expectFocused(tester, 'Stop');
      handle.dispose();
    });

    for (final (name, secondary, link, expected) in [
      ('the button left', _action('Skip'), null, 'Skip'),
      ('a link added', null, _why, 'Why'),
      // A compact notice with nothing left draws no close button, so focus
      // returns to the page.
      (
        'no button left',
        null,
        null,
        layout == StratumToastLayout.compact ? null : 'Close',
      ),
    ]) {
      testWidgets('keyboard and focus: focus moves on when its control goes: '
          'to $name, ${layout.name}', (tester) async {
        _view(tester);
        final handle = tester.ensureSemantics();
        final (controller, field) = await _shownOverField(
          tester,
          (c) => c.showToast(
            message: _message,
            layout: layout,
            primaryButton: _action('Cancel'),
          ),
          focused: 'Cancel',
        );

        controller.update(
          message: _message,
          secondaryButton: secondary,
          link: link,
        );
        await _runMotion(tester);

        if (expected == null) {
          expect(FocusManager.instance.primaryFocus, same(field));
        } else {
          _expectFocused(tester, expected);
        }
        handle.dispose();
      });
    }

    testWidgets('keyboard and focus: focus moves on when its control goes: to '
        'the page when nothing is left, ${layout.name}', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      final (controller, field) = await _shownOverField(
        tester,
        (c) => c.showToast(
          message: _message,
          layout: layout,
          primaryButton: _action('Cancel'),
        ),
        focused: 'Cancel',
      );

      controller.update(message: _message, showCloseable: false);
      await _runMotion(tester);

      expect(FocusManager.instance.primaryFocus, same(field));
      handle.dispose();
    });

    testWidgets('keyboard and focus: focus moves on when its control goes: the '
        'close button of a busy notice at the outcome, ${layout.name}', (
      tester,
    ) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      final (controller, field) = await _shownOverField(
        tester,
        (c) => c.showToast(
          message: _message,
          layout: layout,
          showCloseable: false,
          isBusy: true,
        ),
        focused: 'Close',
      );

      controller.update(message: 'Done', showCloseable: false);
      await _runMotion(tester);

      expect(FocusManager.instance.primaryFocus, same(field));
      handle.dispose();
    });
  }

  testWidgets('keyboard and focus: focus moves on when its control goes: to '
      'the page control Tab left when nothing is left', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    final (controller, field) = await _shownOverField(
      tester,
      (c) => c.showToast(message: _message, primaryButton: _action('Cancel')),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final last = FocusManager.instance.primaryFocus;
    expect(last, isNot(same(field)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    _expectFocused(tester, 'Cancel');

    controller.update(message: _message, showCloseable: false);
    await _runMotion(tester);

    expect(FocusManager.instance.primaryFocus, same(last));
    handle.dispose();
  });

  testWidgets('keyboard and focus: the close time runs once focus left with '
      'the last control', (tester) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    final (controller, _) = await _shownOverField(
      tester,
      (c) => c.showToast(message: _message, primaryButton: _action('Cancel')),
      focused: 'Cancel',
    );

    controller.update(message: 'Done', showCloseable: false);
    await _runMotion(tester);

    await _expectClosesAfter(tester, const Duration(seconds: 3));
    handle.dispose();
  });

  testWidgets('keyboard and focus: an expanded stack collapses once focus left '
      'with the last control', (tester) async {
    _view(tester);
    late StratumToastController older;
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          older = c.showToast(
            message: _message,
            primaryButton: _action('Cancel'),
          );
          c.showToast(message: 'two');
        }),
      ),
    );
    await _go(tester);
    Focus.of(tester.element(find.text('Cancel'))).requestFocus();
    await _runMotion(tester);
    final stack = tester
        .widget<ToastStackSlot>(find.byType(ToastStackSlot).first)
        .stack;
    expect(stack.expanded, isTrue);

    older.update(message: _message, showCloseable: false);
    await _runMotion(tester);

    expect(stack.expanded, isFalse);
  });

  testWidgets('an update moves no focus the app moved in the same turn', (
    tester,
  ) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    final (controller, field) = await _shownOverField(
      tester,
      (c) => c.showToast(message: _message, primaryButton: _action('Cancel')),
      focused: 'Cancel',
    );

    controller.update(message: _message);
    field.requestFocus();
    await _runMotion(tester);

    expect(FocusManager.instance.primaryFocus, same(field));
    handle.dispose();
  });

  testWidgets('an expanded stack stays expanded while focus moves on', (
    tester,
  ) async {
    _view(tester);
    late StratumToastController older;
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          older = c.showToast(
            message: _message,
            primaryButton: _action('Cancel'),
          );
          c.showToast(message: 'two');
        }),
      ),
    );
    await _go(tester);
    Focus.of(tester.element(find.text('Cancel'))).requestFocus();
    await _runMotion(tester);
    final stack = tester
        .widget<ToastStackSlot>(find.byType(ToastStackSlot).first)
        .stack;
    expect(stack.expanded, isTrue);
    final changes = <bool>[];
    void record() => changes.add(stack.expanded);
    stack.addListener(record);
    addTearDown(() => stack.removeListener(record));

    older.update(message: _message);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(stack.expanded, isTrue);
    }

    expect(changes, everyElement(isTrue));
    expect(
      find.ancestor(
        of: find.byElementPredicate(
          (e) => e == FocusManager.instance.primaryFocus?.context,
        ),
        matching: _lookOf(_message),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an update with focus elsewhere moves no focus', (tester) async {
    _view(tester);
    final (controller, field) = await _shownOverField(
      tester,
      (c) => c.showToast(message: _message, primaryButton: _action('Cancel')),
    );

    controller.update(message: 'Done', showCloseable: false);
    await _runMotion(tester);

    expect(FocusManager.instance.primaryFocus, same(field));
  });

  for (final placement in const [null, _solid]) {
    final where = placement == null ? 'float' : 'solid';

    testWidgets('an outcome that lands mid-drag waits for the swipe, which '
        'shows it once as a new notice: $where', (tester) async {
      _view(tester);
      final announced = _announceRecorder(tester);
      final controller = await _shownWorking(tester, placement);
      announced.clear();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text(_message)),
      );
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump();

      controller.update(message: 'Done');
      await tester.pump();
      expect(find.text('Done'), findsNothing);
      await gesture.moveBy(const Offset(-250, 0));
      await gesture.up();
      await _runMotion(tester);

      expect(find.text('Done'), findsOneWidget);
      expect(find.text(_message), findsNothing);
      expect(announced, hasLength(1));
      await tester.pump(const Duration(seconds: 4));
      await _runMotion(tester);
      expect(find.text('Done'), findsNothing);
    }, variant: _announcing);

    testWidgets('an outcome that lands mid-drag changes that notice once it '
        'rests: $where', (tester) async {
      _view(tester);
      final announced = _announceRecorder(tester);
      final controller = await _shownWorking(tester, placement);
      announced.clear();
      final look = tester.element(find.byType(StratumToastPlainLook));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text(_message)),
      );
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();

      controller.update(message: 'Done');
      await tester.pump();
      expect(announced, isEmpty);
      await gesture.up();
      await _runMotion(tester);

      expect(tester.element(find.byType(StratumToastPlainLook)), same(look));
      expect(find.text('Done'), findsOneWidget);
      expect(announced, ['Done']);
    }, variant: _announcing);
  }

  final sameFrameCloses =
      <String, void Function(BuildContext, StratumToastController)>{
        'its own close': (_, controller) => controller.close(),
        'a dismiss-all': (c, _) => c.dismissAllToasts(),
        'its own close, once it landed': (_, controller) => SchedulerBinding
            .instance
            .addPostFrameCallback((_) => controller.close()),
      };
  for (final MapEntry(key: name, value: close) in sameFrameCloses.entries) {
    testWidgets('reduced motion: a solid notice closed in the frame it shows '
        'leaves with no error, and the next one shows: $name', (tester) async {
      await _onScreen(
        tester,
        (c) {
          final controller = c.showToast(message: _message, placement: _solid);
          close(c, controller);
          return controller;
        },
        media: ValueNotifier((data) => data.copyWith(disableAnimations: true)),
      );

      expect(tester.takeException(), isNull);
      expect(find.text(_message), findsNothing);

      tester
          .element(find.text('go'))
          .showToast(message: 'next', placement: _solid);
      await _runMotion(tester);
      expect(find.text('next'), findsOneWidget);
    });
  }

  for (final isWaiting in const [true, false]) {
    final name = isWaiting ? 'one that waits' : 'one shown right after';
    testWidgets('a solid notice closed at the end of a frame leaves the next '
        'one its place through the 50 ms overlay teardown: $name', (
      tester,
    ) async {
      _view(tester);
      final controller = await _shown(tester, (c) {
        final shown = c.showToast(message: _message, placement: _solid);
        if (isWaiting) c.showToast(message: 'two', placement: _solid);
        return shown;
      });
      final context = tester.element(find.text('go'));

      SchedulerBinding.instance
        ..addPostFrameCallback((_) {
          controller.close();
          if (!isWaiting) {
            context.showToast(message: 'two', placement: _solid);
          }
        })
        ..scheduleFrame();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await _runMotion(tester);

      expect(find.text(_message), findsNothing);
      expect(find.text('two'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a dismiss-all at the end of a frame keeps the exit motion of a '
      'solid notice', (tester) async {
    _view(tester);
    await _shown(
      tester,
      (c) => c.showToast(message: _message, placement: _solid),
    );
    final context = tester.element(find.text('go'));

    SchedulerBinding.instance
      ..addPostFrameCallback((_) => context.dismissAllToasts())
      ..scheduleFrame();
    await tester.pump();
    await tester.pump();
    await tester.pump(_change * 0.25);
    expect(find.text(_message), findsOneWidget);

    await _runMotion(tester);
    expect(find.text(_message), findsNothing);
  });

  testWidgets('the update called last wins when an earlier one waits for the '
      'frame to end', (tester) async {
    _view(tester);
    final controller = await _shownWorking(tester, null);

    // Runs ahead of the work the build-phase call leaves for the frame's end.
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => controller.update(message: 'Done'),
    );
    SchedulerBinding.instance.scheduleFrameCallback(
      (_) => controller.update(message: '9 of 10', isBusy: true),
    );
    await _runMotion(tester);

    expect(find.text('Done'), findsOneWidget);
    expect(find.text('9 of 10'), findsNothing);
    expect(_drawn(tester).isBusy, isFalse);
  });

  testWidgets('a solid notice changing as its host leaves throws nothing and '
      'keeps clear of the status bar', (tester) async {
    _view(tester);
    tester.view.viewPadding = const FakeViewPadding(top: 40);
    tester.view.padding = const FakeViewPadding(top: 40);
    final isMounted = ValueNotifier(true);
    addTearDown(isMounted.dispose);
    late StratumToastController controller;
    // The app's own wrapper sits above the host, so the notice outlives it.
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: ToastificationWrapper(
            child: ValueListenableBuilder(
              valueListenable: isMounted,
              builder: (_, isThere, _) =>
                  isThere ? StratumToastHost(child: child!) : child!,
            ),
          ),
        ),
        home: Scaffold(
          body: _button(
            'go',
            (c) =>
                controller = c.showToast(message: _message, placement: _solid),
          ),
        ),
      ),
    );
    await _go(tester);
    expect(_drawn(tester).insets.top, 40);

    controller.update(message: 'Done');
    isMounted.value = false;
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(_drawn(tester).insets.top, 40);
    await _remove(tester, isMounted);
    expect(find.text('Done'), findsNothing);
  });

  for (final placement in const [null, _solid]) {
    final where = placement == null ? 'float' : 'solid';

    testWidgets('a trackpad swipe held as an update turns the close button off '
        'springs back: $where', (tester) async {
      _view(tester);
      final controller = await _shown(
        tester,
        (c) => c.showToast(message: _message, placement: placement),
      );
      final rest = tester.getRect(find.byType(StratumToastPlainLook));
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
      );
      final at = tester.getCenter(find.text(_message));
      await gesture.panZoomStart(at);
      await gesture.panZoomUpdate(at, pan: const Offset(40, 0));
      await gesture.panZoomUpdate(at, pan: const Offset(100, 0));
      await tester.pump();
      expect(
        tester.getRect(find.byType(StratumToastPlainLook)).left,
        greaterThan(rest.left + 20),
      );

      controller.update(message: 'Synced', showCloseable: false);
      await tester.pump();
      await gesture.panZoomEnd();
      await _runMotion(tester);

      expect(
        tester.getRect(find.byType(StratumToastPlainLook)).left,
        rest.left,
      );
      expect(
        tester.widget<Dismissible>(find.byType(Dismissible)).direction,
        DismissDirection.none,
      );
    });
  }
}
