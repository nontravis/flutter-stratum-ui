import 'package:flutter/foundation.dart' show FlutterTimeline;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show RenderRepaintBoundary, RendererBinding, SelectedContent;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/assertion_matchers.dart';
import '../fakes/cursor_probe.dart' show enabledTapCursor;
import '../fakes/fake_stratum_theme.dart';
import '../fakes/rendered_pixels.dart';
import 'show_modal_by_type.dart';

// The reduced-motion row has no test in the `ModalLayout` group: the modal
// layout itself moves and resizes nothing. The route's enter, exit, and snap
// motion tests sit in the `show functions` group.

void _noop() {}

Widget _modal({
  ModalLayoutStyle? type = ModalLayoutStyle.modal,
  ModalLayoutSize size = ModalLayoutSize.medium,
  ModalLayoutCustomStyle? style,
  bool showClose = true,
  VoidCallback? onClose,
  Widget? top,
  Widget? tab,
  Widget body = const Text('Body'),
  BorderRadiusGeometry? radius,
  bool? safeArea,
  bool? reachesTop,
  bool scrollBody = true,
}) => ModalLayout(
  style: type,
  size: size,
  top: top,
  tab: tab,
  body: body,
  showClose: showClose,
  onClose: onClose,
  borderRadius: radius,
  safeArea: safeArea,
  reachesTop: reachesTop,
  scrollBody: scrollBody,
  customStyle: style,
);

/// [child] under the route scope the show functions publish.
Widget _scoped(
  Widget child, {
  ModalLayoutStyle type = ModalLayoutStyle.float,
  bool showBackground = true,
  bool reachesTop = false,
  bool dismissOnDrag = true,
  bool dragsSheet = false,
  VoidCallback onDismiss = _noop,
}) => ModalLayoutScope(
  style: type,
  showBackground: showBackground,
  reachesTop: reachesTop,
  dismissOnDrag: dismissOnDrag,
  dragsSheet: dragsSheet,
  onDismiss: onDismiss,
  child: child,
);

/// [child] under its own context's media data, edited by [edit], so the
/// window size and width stay the test view's.
Widget _media(
  Widget child,
  MediaQueryData Function(MediaQueryData data) edit,
) => Builder(
  builder: (context) =>
      MediaQuery(data: edit(MediaQuery.of(context)), child: child),
);

/// A test view [size] logical pixels large, reset after the test.
void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _phone = Size(390, 844);

/// The label of every semantics node under the root, in tree order.
List<String> _semanticsLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    labels.add(node.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  visit(owner.rootSemanticsNode!);
  return labels;
}

/// A slot 40 px tall that shows [name].
Widget _slot(String name) =>
    SizedBox(key: Key(name), height: 40, child: Text(name));

/// The surface box: the first `AnimatedStyledBox` under the modal layout.
Finder get _surface => find
    .descendant(
      of: find.byType(ModalLayout),
      matching: find.byType(AnimatedStyledBox),
    )
    .first;

WidgetStyle _surfaceStyle(WidgetTester tester) =>
    tester.widget<AnimatedStyledBox>(_surface).style!;

/// The box the surface paints its shadow and fill in.
Finder get _surfaceBox =>
    find.descendant(of: _surface, matching: find.byType(DecoratedBox)).first;

/// Every color the surface paints in a rounded shape, in paint order: its
/// shadows first, then its fill.
List<Color> _surfacePaints(WidgetTester tester) {
  final colors = <Color>[];
  expect(
    tester.renderObject(_surfaceBox),
    paints..everything((method, arguments) {
      if (method == #drawRRect) colors.add((arguments[1] as Paint).color);
      return true;
    }),
  );
  return colors;
}

/// Every ring color the surface paints around its fill, in paint order.
List<Color> _surfaceOutlines(WidgetTester tester) {
  final colors = <Color>[];
  expect(
    tester.renderObject(_surfaceBox),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) colors.add((arguments[2] as Paint).color);
      return true;
    }),
  );
  return colors;
}

/// Matches a color list that holds every one of [expected].
Matcher _paintsEach(Iterable<Color> expected) =>
    allOf([for (final color in expected) anyElement(isSameColorAs(color))]);

/// The part box whose semantics label is [label]: `Close` or `Dismiss`.
Finder _part(String label) => find.byWidgetPredicate(
  (widget) => widget is ContainerLayout && widget.semantics?.label == label,
);

Finder get _close => _part('Close');

/// The close button's painted box: the face that pads the glyph by 8.
Finder get _closeFace => find.descendant(
  of: _close,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is ContainerLayout &&
        widget.style?.padding == const EdgeInsets.all(8),
  ),
);

/// The scroll view the modal layout wraps its body in.
Finder get _bodyScroll => find.descendant(
  of: find.byType(ModalLayout),
  matching: find.byType(SingleChildScrollView),
);

SingleChildScrollView _bodyScrollView(WidgetTester tester) =>
    tester.widget<SingleChildScrollView>(_bodyScroll);

Finder get _handle => _part('Dismiss');

/// A point of the handle's tap target above the first slot, centered on the
/// pill.
Offset _handleBand(WidgetTester tester) =>
    tester.getTopLeft(_handle) + Offset(tester.getSize(_handle).width / 2, 12);

Future<void> _tapHandle(WidgetTester tester) =>
    tester.tapAt(_handleBand(tester));

/// The handle pill, found by its Figma size, whether or not it has an
/// action and a label.
Finder get _pill => find.byWidgetPredicate(
  (widget) =>
      widget is ContainerLayout &&
      widget.style?.width == 40 &&
      widget.style?.height == 4,
);

/// The rect the handle's tap target should take: the platform minimum,
/// centered on the pill, moved down to start no higher than the layout.
Rect _expectedHandleTarget(WidgetTester tester) {
  final pill = tester.getRect(_pill).center;
  final size = TapTargetSize.currentMinimum;
  final layoutTop = tester.getTopLeft(find.byType(ModalLayout)).dy;
  final top = pill.dy - size.height / 2 < layoutTop
      ? layoutTop
      : pill.dy - size.height / 2;
  return Rect.fromLTWH(pill.dx - size.width / 2, top, size.width, size.height);
}

/// The global rect, in logical pixels, of the semantics node of [finder].
Rect _semanticsRect(WidgetTester tester, Finder finder) {
  final node = tester.getSemantics(finder);
  var rect = node.rect;
  for (SemanticsNode? at = node; at != null; at = at.parent) {
    final transform = at.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  final ratio = tester.view.devicePixelRatio;
  return Rect.fromLTRB(
    rect.left / ratio,
    rect.top / ratio,
    rect.right / ratio,
    rect.bottom / ratio,
  );
}

/// The points 1 px inside each corner of [rect].
List<Offset> _innerCorners(Rect rect) => [
  rect.topLeft + const Offset(1, 1),
  rect.topRight + const Offset(-1, 1),
  rect.bottomLeft + const Offset(1, -1),
  rect.bottomRight + const Offset(-1, -1),
];

/// The color the handle pill paints.
Color _pillColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(
            of: _pill,
            // A box inside the modal paints through a DecoratedBox subtype
            // that bends its corners.
            matching: find.byWidgetPredicate(
              (widget) => widget is DecoratedBox,
            ),
          )
          .first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawRRect) color = (arguments[1] as Paint).color;
      return true;
    }),
  );
  return color;
}

/// The contrast ratio of [mark] over the opaque [under].
double _contrast(Color mark, Color under) {
  final a = Color.alphaBlend(mark, under).computeLuminance();
  final b = under.computeLuminance();
  return ((a > b ? a : b) + 0.05) / ((a > b ? b : a) + 0.05);
}

WidgetStyle _partStyle(WidgetTester tester, Finder part) =>
    tester.widget<ContainerLayout>(part).style!;

/// The color of the ring the close button's `StratumInkWell` paints.
Color _closeRing(WidgetTester tester) => _ringOf(tester, _close);

typedef _Fill = ({Size size, double radius, Color color});

/// Every rounded fill the close button paints, in paint order.
List<_Fill> _closeFills(WidgetTester tester) {
  final fills = <_Fill>[];
  // `paints` replays the whole subtree, so the outermost box suffices.
  final box = find
      .descendant(of: _close, matching: find.byType(DecoratedBox))
      .first;
  expect(
    tester.renderObject(box),
    paints..everything((method, arguments) {
      if (method == #drawRRect) {
        final rrect = arguments[0] as RRect;
        fills.add((
          size: rrect.outerRect.size,
          radius: rrect.tlRadiusX,
          color: (arguments[1] as Paint).color,
        ));
      }
      return true;
    }),
  );
  return fills;
}

/// Every visible rect and rounded-rect fill painted under [part], in paint
/// order; a fully transparent paint shows nothing and is left out.
List<Rect> _fills(WidgetTester tester, Finder part) {
  final fills = <Rect>[];
  expect(
    tester.renderObject(part),
    paints..everything((method, arguments) {
      final paint = arguments.whereType<Paint>().firstOrNull;
      if (paint == null || paint.color.a == 0) return true;
      if (method == #drawRect) fills.add(arguments[0] as Rect);
      if (method == #drawRRect) fills.add((arguments[0] as RRect).outerRect);
      return true;
    }),
  );
  return fills;
}

/// A mouse pointer over the close button, hovering it; pass [press] to hold
/// it down too.
Future<TestGesture> _pointAtClose(
  WidgetTester tester, {
  bool press = false,
}) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  final center = tester.getCenter(find.byIcon(PhosphorIconsRegular.x));
  await gesture.moveTo(center);
  if (press) await gesture.down(center);
  await tester.pumpAndSettle();
  return gesture;
}

Color _closeGlyph(WidgetTester tester) =>
    tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.x)).color!;

/// The color of the ring the `StratumInkWell` of [part] paints.
Color _ringOf(WidgetTester tester, Finder part) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: part, matching: find.byType(StratumFocusBorder)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

bool _focused(WidgetTester tester, String label) => isSemantics(isFocused: true)
    .matches(
      tester.getSemantics(find.bySemanticsLabel(label)),
      <dynamic, dynamic>{},
    );

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// A body text only as wide as its glyphs, at the start: the close button
/// overlays the top end corner of the slots, so a full-width text would
/// sample the close icon as well and hide the surface contrast.
const _startBody = Align(
  alignment: AlignmentDirectional.centerStart,
  child: Text('Body'),
);

/// A focusable box labeled [label], standing in for an app's control.
Widget _button(String label) => ContainerLayout(
  style: const WidgetStyle(width: 48, height: 48),
  interaction: const Interaction(onTap: _noop),
  semantics: SemanticsProperties(label: label),
);

const _desktop = Size(1400, 900);

/// A body with a State of its own, to see whether a rebuild keeps it.
class _Stateful extends StatefulWidget {
  const new();

  @override
  State<_Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<_Stateful> {
  @override
  Widget build(BuildContext context) => const Text('Body');
}

/// A page whose `Open` button shows a modal layout and keeps its result,
/// beside a `Page button` that counts its taps.
class _Opener extends StatefulWidget {
  const new({
    this.type,
    this.showBackground = true,
    this.inverseBackground = false,
    this.dismissOnDrag = true,
    this.dismissOnTapOutside = true,
    this.semanticsLabel,
    this.body,
    this.scrollBody = true,
    this.useRootNavigator = true,
    this.safeArea,
    this.customStyle,
  });

  final ModalLayoutStyle? type;
  final bool showBackground;
  final bool inverseBackground;
  final bool dismissOnDrag;
  final bool dismissOnTapOutside;
  final String? semanticsLabel;

  /// The modal layout's body; null shows a `Choose A` button that closes
  /// it with `เลือก A`.
  final Widget? body;

  final bool scrollBody;
  final bool useRootNavigator;
  final bool? safeArea;
  final ModalLayoutCustomStyle? customStyle;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  Object? result = 'none';
  int pageTaps = 0;

  Future<void> _open() async {
    final value = await showModalByType<String>(
      context,
      widget.type,
      showBackground: widget.showBackground,
      inverseBackground: widget.inverseBackground,
      dismissOnDrag: widget.dismissOnDrag,
      dismissOnTapOutside: widget.dismissOnTapOutside,
      semanticsLabel: widget.semanticsLabel,
      useRootNavigator: widget.useRootNavigator,
      builder: (c) => ModalLayout(
        scrollBody: widget.scrollBody,
        safeArea: widget.safeArea,
        customStyle: widget.customStyle,
        body:
            widget.body ??
            TextButton(
              onPressed: () => Navigator.pop(c, 'เลือก A'),
              child: const Text('Choose A'),
            ),
      ),
    );
    if (mounted) setState(() => result = value);
  }

  @override
  Widget build(BuildContext context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextButton(onPressed: _open, child: const Text('Open')),
      TextButton(onPressed: () => pageTaps++, child: const Text('Page button')),
    ],
  );
}

/// [home] in a `MaterialApp` under [theme], else [fakeTheme], with the
/// view's media data edited by [media], in [locale], else English.
Widget _app(
  Widget home, {
  StratumThemeData? theme,
  MediaQueryData Function(MediaQueryData data)? media,
  Locale locale = const Locale('en'),
}) => MaterialApp(
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('th')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  builder: (context, child) {
    final app = StratumThemeApplication(
      themes: StratumThemeSet(light: theme ?? fakeTheme),
      themeMode: ThemeMode.light,
      child: child!,
    );
    return media == null
        ? app
        : MediaQuery(data: media(MediaQuery.of(context)), child: app);
  },
  home: Scaffold(body: home),
);

/// Pumps [_app] in a test view [size] logical pixels large: a sized view,
/// never an outer `MediaQuery`, so the route reads the view's insets and
/// the app's own media edits.
Future<void> _pumpApp(
  WidgetTester tester,
  Widget home, {
  Size size = _phone,
  StratumThemeData? theme,
  MediaQueryData Function(MediaQueryData data)? media,
}) async {
  _view(tester, size);
  await tester.pumpWidget(_app(home, theme: theme, media: media));
}

/// Pumps [_app] with the app's `disableAnimations` on: the one reduced-motion
/// signal the sheet's motion tests share.
Future<void> _pumpAppReduced(WidgetTester tester, Widget home) => _pumpApp(
  tester,
  home,
  media: (data) => data.copyWith(disableAnimations: true),
);

_OpenerState _opener(WidgetTester tester) =>
    tester.state<_OpenerState>(find.byType(_Opener));

/// Taps `Open` and lets the route settle.
Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

/// The top edge of the shown modal layout.
double _top(WidgetTester tester) =>
    tester.getTopLeft(find.byType(ModalLayout)).dy;

/// The scrim box the show functions draw beside the route's barrier.
Finder get _scrim => find.descendant(
  of: find.ancestor(
    of: find.byType(ModalBarrier),
    matching: find.byType(StackLayout),
  ),
  matching: find.byType(ContainerLayout),
);

/// A body box [height] logical pixels tall.
Widget _tall(double height) =>
    ContainerLayout(style: WidgetStyle(height: height));

/// Drags the shown sheet by [dy] from near its top, which stays on screen
/// at half height, in slow steps, then holds still before lifting, so the
/// release carries no fling velocity.
Future<void> _slowDrag(WidgetTester tester, double dy, {Offset? from}) async {
  final gesture = await tester.startGesture(
    from ?? tester.getTopLeft(find.byType(ModalLayout)) + const Offset(40, 10),
  );
  const steps = 10;
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(Offset(0, dy / steps));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pump(const Duration(milliseconds: 100));
  await gesture.up();
}

void main() {
  group('rules', () {
    test('a set type wins over the window size', () {
      expect(
        resolveModalLayoutStyle(ModalLayoutStyle.float, WindowSize.desktop),
        ModalLayoutStyle.float,
      );
    });
    test('a modal on a 1400 px desktop is 400, 600, 800 wide by size '
        'and fills the window less both 40 px margins for fillWidth', () {
      double w(ModalLayoutSize s) => modalContentWidth(
        style: ModalLayoutStyle.modal,
        size: s,
        window: WindowSize.desktop,
        windowWidth: 1400,
        edgeMargin: 20,
        modalMargin: 40,
      );
      expect(w(ModalLayoutSize.medium), 400);
      expect(w(ModalLayoutSize.large), 600);
      expect(w(ModalLayoutSize.huge), 800);
      expect(w(ModalLayoutSize.fillWidth), 1320);
    });
    test('fill width spans the window for a bottom sheet, less 8 a side for '
        'a floating sheet, and less 40 a side for a centered modal', () {
      double fill(ModalLayoutStyle type, double windowWidth) =>
          modalContentWidth(
            style: type,
            size: ModalLayoutSize.fillWidth,
            window: WindowSize.tablet,
            windowWidth: windowWidth,
            edgeMargin: 20,
            modalMargin: 40,
          );
      expect(fill(ModalLayoutStyle.bottomSheet, 1000), 1000);
      expect(fill(ModalLayoutStyle.float, 1000), 984);
      expect(fill(ModalLayoutStyle.modal, 1000), 920);
    });
    test('fill width never goes below 0 on a window narrower than both '
        'margins', () {
      for (final type in ModalLayoutStyle.values) {
        expect(
          modalContentWidth(
            style: type,
            size: ModalLayoutSize.fillWidth,
            window: WindowSize.tablet,
            windowWidth: 6,
            edgeMargin: 20,
            modalMargin: 40,
          ),
          greaterThanOrEqualTo(0),
          reason: type.name,
        );
      }
      expect(
        modalContentWidth(
          style: ModalLayoutStyle.modal,
          size: ModalLayoutSize.fillWidth,
          window: WindowSize.tablet,
          windowWidth: 60,
          edgeMargin: 20,
          modalMargin: 40,
        ),
        0,
      );
    });
    test('a medium modal on a 390 px window clamps to 350', () {
      expect(
        modalContentWidth(
          style: ModalLayoutStyle.modal,
          size: ModalLayoutSize.medium,
          window: WindowSize.mobile,
          windowWidth: 390,
          edgeMargin: 20,
          modalMargin: 40,
        ),
        350,
      );
    });
    test('every width clamps to the window less both margins', () {
      for (final size in ModalLayoutSize.values) {
        expect(
          modalContentWidth(
            style: ModalLayoutStyle.modal,
            size: size,
            window: WindowSize.tablet,
            windowWidth: 768,
            edgeMargin: 20,
            modalMargin: 40,
          ),
          lessThanOrEqualTo(728),
          reason: size.name,
        );
      }
      expect(
        modalContentWidth(
          style: ModalLayoutStyle.modal,
          size: ModalLayoutSize.medium,
          window: WindowSize.watch,
          windowWidth: 30,
          edgeMargin: 20,
          modalMargin: 40,
        ),
        0,
      );
    });

    const r40 = BorderRadius.all(Radius.circular(40));
    const r46 = BorderRadius.all(Radius.circular(46));
    BorderRadius corners(
      ModalLayoutStyle t,
      BorderRadius? s, {
      bool full = false,
    }) => modalCorners(
      style: t,
      screen: s,
      sheetTop: 40,
      cardLarge: 24,
      reachesTop: full,
    );
    test('a sheet takes a 40 px screen radius as its corners', () {
      expect(corners(ModalLayoutStyle.bottomSheet, r40), r40);
    });
    test('a sheet with no known screen radius rounds only its top '
        'corners by the sheet radius', () {
      expect(
        corners(ModalLayoutStyle.bottomSheet, null),
        const BorderRadius.vertical(top: Radius.circular(40)),
      );
    });
    test('a full-height sheet takes the screen radius on '
        'top', () {
      expect(
        corners(ModalLayoutStyle.bottomSheet, r46, full: true).topLeft,
        const Radius.circular(46),
      );
      expect(
        corners(ModalLayoutStyle.bottomSheet, null, full: true).topLeft,
        const Radius.circular(40),
      );
    });
    test('a bottom sheet that leaves a gap at the screen sides keeps its '
        'sheet radius on top and is flat at the bottom', () {
      const gap = BorderRadius.vertical(top: Radius.circular(40));
      expect(
        modalCorners(
          style: ModalLayoutStyle.bottomSheet,
          screen: r46,
          sheetTop: 40,
          cardLarge: 24,
          reachesTop: true,
          touchesScreenSides: false,
        ),
        gap,
      );
    });
    for (final (screen, expected) in <(double?, double)>[
      (62, 54),
      (46, 38),
      (30, 38),
      (null, 38),
    ]) {
      test('floating on a screen radius of $screen is $expected round: less 8, '
          'never under 38', () {
        expect(
          corners(
            ModalLayoutStyle.float,
            screen == null ? null : BorderRadius.circular(screen),
          ),
          BorderRadius.circular(expected),
        );
      });
    }
    test('a floating sheet that leaves a gap at the screen sides is 38 round '
        'whatever the screen radius', () {
      expect(
        modalCorners(
          style: ModalLayoutStyle.float,
          screen: r46,
          sheetTop: 40,
          cardLarge: 24,
          touchesScreenSides: false,
        ),
        const BorderRadius.all(Radius.circular(38)),
      );
    });
    test('a modal takes card-large whatever the screen', () {
      expect(
        corners(ModalLayoutStyle.modal, r46),
        const BorderRadius.all(Radius.circular(24)),
      );
    });
    test('resolveModalLayoutStyle with no type gives a bottom '
        'sheet on watch and mobile and a modal from tablet up', () {
      for (final window in [WindowSize.watch, WindowSize.mobile]) {
        expect(
          resolveModalLayoutStyle(null, window),
          ModalLayoutStyle.bottomSheet,
          reason: window.name,
        );
      }
      for (final window in [
        WindowSize.tablet,
        WindowSize.desktop,
        WindowSize.bigDesktop,
      ]) {
        expect(
          resolveModalLayoutStyle(null, window),
          ModalLayoutStyle.modal,
          reason: window.name,
        );
      }
    });
    test('resolveModalLayoutStyle with no type below tablet gives a floating '
        'sheet from a 32 px smaller bottom corner and a bottom sheet under it '
        'or with no screen radius', () {
      BorderRadius bottom(double left, double right) => BorderRadius.only(
        bottomLeft: Radius.circular(left),
        bottomRight: Radius.circular(right),
      );
      ModalLayoutStyle pick(BorderRadius? screen) =>
          resolveModalLayoutStyle(null, WindowSize.mobile, screen: screen);
      expect(pick(r46), ModalLayoutStyle.float);
      expect(pick(bottom(32, 46)), ModalLayoutStyle.float);
      expect(pick(bottom(46, 31.9)), ModalLayoutStyle.bottomSheet);
      expect(pick(bottom(46, 0)), ModalLayoutStyle.bottomSheet);
      expect(pick(null), ModalLayoutStyle.bottomSheet);
    });
    test('resolveModalLayoutStyle with no type at tablet and above gives a '
        'modal whatever the screen radius, and a set type wins', () {
      expect(
        resolveModalLayoutStyle(null, WindowSize.tablet, screen: r46),
        ModalLayoutStyle.modal,
      );
      expect(
        resolveModalLayoutStyle(
          ModalLayoutStyle.bottomSheet,
          WindowSize.mobile,
          screen: r46,
        ),
        ModalLayoutStyle.bottomSheet,
      );
    });
    test('a sheet below tablet takes the window width up to 440 and at most '
        '400 above, a floating sheet less 8 on each side, bar fill width', () {
      double width(ModalLayoutStyle type, double windowWidth) =>
          modalContentWidth(
            style: type,
            size: ModalLayoutSize.large,
            window: WindowSize.mobile,
            windowWidth: windowWidth,
            edgeMargin: 20,
            modalMargin: 40,
          );
      expect(width(ModalLayoutStyle.bottomSheet, 440), 440);
      expect(width(ModalLayoutStyle.float, 440), 424);
      expect(width(ModalLayoutStyle.bottomSheet, 441), 400);
      expect(width(ModalLayoutStyle.float, 441), 384);
      expect(width(ModalLayoutStyle.bottomSheet, 390), 390);
    });
    test('a floating sheet from tablet up draws its card at the size step '
        'less its 8 px margin on each side', () {
      double card(ModalLayoutSize size) => modalContentWidth(
        style: ModalLayoutStyle.float,
        size: size,
        window: WindowSize.desktop,
        windowWidth: 1400,
        edgeMargin: 20,
        modalMargin: 40,
      );
      expect(card(ModalLayoutSize.medium), 384);
      expect(card(ModalLayoutSize.large), 584);
      expect(card(ModalLayoutSize.huge), 784);
      expect(card(ModalLayoutSize.fillWidth), 1384);
    });
    test("modalContentWidth keeps each sheet type's width on "
        'every window size', () {
      // Below tablet a bottom sheet spans the window up to 400 and a
      // floating sheet spans it; from tablet up the size sets the width,
      // clamped to the window less both margins.
      double width(ModalLayoutStyle type, WindowSize window) =>
          modalContentWidth(
            style: type,
            size: ModalLayoutSize.large,
            window: window,
            windowWidth: 500,
            edgeMargin: 20,
            modalMargin: 40,
          );
      for (final window in [WindowSize.watch, WindowSize.mobile]) {
        expect(
          width(ModalLayoutStyle.bottomSheet, window),
          400,
          reason: '${window.name} sheet',
        );
        expect(
          width(ModalLayoutStyle.float, window),
          384,
          reason: '${window.name} floating',
        );
      }
      for (final window in [
        WindowSize.tablet,
        WindowSize.desktop,
        WindowSize.bigDesktop,
      ]) {
        expect(
          width(ModalLayoutStyle.bottomSheet, window),
          460,
          reason: '${window.name} sheet',
        );
        expect(
          width(ModalLayoutStyle.float, window),
          460,
          reason: '${window.name} floating',
        );
      }
    });
  });

  group('ModalLayout', () {
    testWidgets('null top and tab do not show', (tester) async {
      await tester.pumpWidget(themedHost(_modal()));
      expect(find.text('Body'), findsOneWidget);
      expect(find.byType(ModalLayout), findsOneWidget);
      // The body's box only: no top, tab, or handle box.
      expect(
        find.descendant(
          of: find.byType(ColumnLayout),
          matching: find.byType(ContainerLayout),
        ),
        findsOneWidget,
      );
    });

    for (final absent in ['top', 'tab']) {
      testWidgets('with $absent null it takes no space, no gap, and no '
          'semantics node', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_modal()));
        final bareSurface = tester.getRect(_surface);
        final bareBodyOffset =
            tester.getTopLeft(find.text('Body')).dy - bareSurface.top;
        await tester.pumpWidget(
          themedHost(_modal(top: _slot('top'), tab: _slot('tab'))),
        );
        final withAll = _semanticsLabels(tester);

        final present = absent == 'top' ? 'tab' : 'top';
        await tester.pumpWidget(
          themedHost(
            _modal(
              top: absent == 'top' ? null : _slot('top'),
              tab: absent == 'tab' ? null : _slot('tab'),
            ),
          ),
        );
        final slot = tester.getRect(find.byKey(Key(present)));
        final surface = tester.getRect(_surface);
        expect(slot.top - surface.top, bareBodyOffset);
        expect(tester.getTopLeft(find.text('Body')).dy, slot.bottom);
        expect(surface.height, bareSurface.height + slot.height);
        expect(find.text(absent), findsNothing);
        expect(
          _semanticsLabels(tester),
          withAll.where((label) => label != absent).toList(),
        );
        handle.dispose();
      });
    }

    testWidgets('the close button draws the Figma X glyph', (tester) async {
      await tester.pumpWidget(themedHost(_modal(onClose: _noop)));
      expect(find.byIcon(PhosphorIconsRegular.x), findsOneWidget);
    });

    testWidgets('the close button draws its glyph at 20 px', (tester) async {
      await tester.pumpWidget(themedHost(_modal(onClose: _noop)));
      expect(
        tester.getSize(find.byIcon(PhosphorIconsRegular.x)),
        const Size(20, 20),
      );
    });

    testWidgets(
      'text scale: the close glyph stays 20 px at twice the text size',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            _media(
              _modal(onClose: _noop),
              (data) => data.copyWith(textScaler: const TextScaler.linear(2)),
            ),
          ),
        );
        expect(
          tester.getSize(find.byIcon(PhosphorIconsRegular.x)),
          const Size(20, 20),
        );
      },
    );

    testWidgets(
      "target size: the close button's hit area keeps the platform target "
      'while it paints 36 px',
      (tester) async {
        var closed = 0;
        await tester.pumpWidget(themedHost(_modal(onClose: () => closed++)));
        final size = tester.getSize(_close);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
        await _pointAtClose(tester);
        expect(
          _closeFills(tester).map((fill) => fill.size),
          contains(const Size(36, 36)),
        );
        final center = tester.getCenter(find.byIcon(PhosphorIconsRegular.x));
        await tester.tapAt(center - const Offset(22, 0));
        expect(closed, 1);
      },
    );

    testWidgets('screen reader: a bottomSheet shows no close button '
        'whatever showClose says', (tester) async {
      final handle = tester.ensureSemantics();
      for (final showClose in [true, false]) {
        await tester.pumpWidget(
          themedHost(
            _modal(
              type: ModalLayoutStyle.bottomSheet,
              onClose: _noop,
              showClose: showClose,
            ),
          ),
        );
        expect(find.byIcon(PhosphorIconsRegular.x), findsNothing);
        expect(find.bySemanticsLabel('Close'), findsNothing);
      }
      await _pumpApp(tester, const _Opener(type: ModalLayoutStyle.bottomSheet));
      await _open(tester);
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.x), findsNothing);
      expect(find.bySemanticsLabel('Close'), findsNothing);
      handle.dispose();
    });

    testWidgets('the centered modal paints a 36 px close box, 8 padding, '
        'radius 10, 12 in from the top and end, mirrored under '
        'right-to-left text', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          themedHost(
            Directionality(
              textDirection: direction,
              child: _modal(onClose: _noop),
            ),
          ),
        );
        final gesture = await _pointAtClose(tester);
        final fill = _closeFills(tester).single;
        expect(fill.size, const Size(36, 36), reason: direction.name);
        expect(fill.radius, 10, reason: direction.name);
        final card = tester.getRect(_surfaceBox);
        final box = tester.getRect(_closeFace);
        expect(box.size, const Size(36, 36), reason: direction.name);
        expect(
          tester.getRect(find.byIcon(PhosphorIconsRegular.x)),
          box.deflate(8),
          reason: direction.name,
        );
        expect(box.top - card.top, 12, reason: direction.name);
        expect(
          direction == TextDirection.ltr
              ? card.right - box.right
              : box.left - card.left,
          12,
          reason: direction.name,
        );
        await gesture.removePointer();
      }
    });

    testWidgets(
      'the close glyph takes icon.default.secondary, and '
      'icon.default.primary while hovered or pressed',
      (tester) async {
        await tester.pumpWidget(themedHost(_modal(onClose: _noop)));
        final icon = fakeTheme.color.icon.defaults;
        expect(_closeGlyph(tester), isSameColorAs(icon.secondary));
        final gesture = await _pointAtClose(tester);
        expect(_closeGlyph(tester), isSameColorAs(icon.primary));
        await gesture.down(
          tester.getCenter(find.byIcon(PhosphorIconsRegular.x)),
        );
        await tester.pumpAndSettle();
        expect(_closeGlyph(tester), isSameColorAs(icon.primary));
        await gesture.up();
        await gesture.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        expect(_closeGlyph(tester), isSameColorAs(icon.secondary));
      },
    );

    testWidgets('a hovered close button paints only the state.hover-light '
        'fill, a pressed one only state.press-light', (tester) async {
      await tester.pumpWidget(themedHost(_modal(onClose: _noop)));
      expect(_closeFills(tester), isEmpty);
      final state = fakeTheme.color.state;
      final gesture = await _pointAtClose(tester);
      var fills = _closeFills(tester);
      expect(fills, hasLength(1));
      expect(fills.single.color, isSameColorAs(state.hoverLight));
      await gesture.down(tester.getCenter(find.byIcon(PhosphorIconsRegular.x)));
      await tester.pumpAndSettle();
      fills = _closeFills(tester);
      expect(fills, hasLength(1));
      expect(fills.single.color, isSameColorAs(state.pressLight));
    });

    testWidgets("a customStyle close radius shapes the close button's hover "
        'fill', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _modal(
            onClose: _noop,
            style: ModalLayoutCustomStyle(
              close: WidgetStyle(borderRadius: BorderRadius.circular(18)),
            ),
          ),
        ),
      );
      await _pointAtClose(tester);
      expect(_closeFills(tester).single.radius, 18);
    });

    testWidgets('no color-only meaning: under StratumHighContrastMode the '
        'hovered and pressed close button shows its rounded 36 px fill box, '
        'which the idle button does not', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: _modal(onClose: _noop)),
          ),
        ),
      );
      expect(_closeFills(tester), isEmpty);
      final gesture = await _pointAtClose(tester);
      for (var pressed = 0; pressed < 2; pressed++) {
        final fill = _closeFills(tester).single;
        expect(fill.size, const Size(36, 36));
        expect(fill.radius, 10);
        if (pressed == 0) {
          await gesture.down(
            tester.getCenter(find.byIcon(PhosphorIconsRegular.x)),
          );
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets(
      'contrast in every theme: the close glyph holds 3:1 on the surface',
      (tester) async {
        for (final theme in [
          defaultThemeSet.light,
          defaultThemeSet.dark!,
          defaultThemeSet.highContrastLight!,
          defaultThemeSet.highContrastDark!,
        ]) {
          await tester.pumpWidget(
            themedHost(_modal(onClose: _noop), theme: theme),
          );
          expect(
            _contrast(
              _closeGlyph(tester),
              theme.color.background.defaults.normal,
            ),
            greaterThanOrEqualTo(3),
          );
        }
      },
    );

    testWidgets('showClose hides or shows the close button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_modal(showClose: false, onClose: _noop)),
      );
      expect(find.bySemanticsLabel('Close'), findsNothing);
      await tester.pumpWidget(themedHost(_modal(onClose: _noop)));
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the body keeps its state when the close button or the handle '
        'comes and goes', (tester) async {
      for (final (type, toggles) in [
        (
          ModalLayoutStyle.modal,
          [
            (showClose: true, onClose: _noop),
            (showClose: false, onClose: _noop),
          ],
        ),
        (
          ModalLayoutStyle.bottomSheet,
          [(showClose: true, onClose: null), (showClose: true, onClose: _noop)],
        ),
      ]) {
        await tester.pumpWidget(const SizedBox());
        State<_Stateful>? first;
        for (final toggle in [...toggles, ...toggles]) {
          await tester.pumpWidget(
            themedHost(
              _modal(
                type: type,
                showClose: toggle.showClose,
                onClose: toggle.onClose,
                body: const _Stateful(),
              ),
            ),
          );
          final state = tester.state<State<_Stateful>>(find.byType(_Stateful));
          first ??= state;
          expect(state, same(first), reason: '${type.name} $toggle');
        }
      }
    });

    testWidgets('screen reader: an inline bottomSheet with no onClose shows '
        'no close button and draws its handle as decoration that a screen '
        'reader and Tab skip', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _keyboardHost(
          _modal(type: ModalLayoutStyle.bottomSheet, body: _button('Body')),
        ),
      );
      expect(find.byIcon(PhosphorIconsRegular.x), findsNothing);
      expect(find.bySemanticsLabel('Close'), findsNothing);
      expect(find.bySemanticsLabel('Dismiss'), findsNothing);
      expect(_pill, findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focused(tester, 'Body'), isTrue, reason: 'Tab ${i + 1}');
      }
      handle.dispose();
    });

    testWidgets('inline in a scrolling page, it sizes to its '
        'content', (tester) async {
      await tester.pumpWidget(
        themedHost(
          ListViewLayout.builder(
            itemCount: 2,
            itemBuilder: (_, index) => index == 0
                ? _modal(top: const Text('Top'))
                : const Text('After'),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('After'), findsOneWidget);
    });

    testWidgets('no type on a phone is a full-width bottom '
        'sheet with a handle', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(themedHost(_modal(type: null)));
      expect(_surfaceStyle(tester).width, 390);
      expect(_pill, findsOneWidget);
    });

    testWidgets("a bottom sheet's handle paints a 40 × 4 pill in "
        'misc.sheet-handle', (tester) async {
      await tester.pumpWidget(
        themedHost(_modal(type: ModalLayoutStyle.bottomSheet, onClose: _noop)),
      );
      expect(tester.getSize(_pill), const Size(40, 4));
      expect(
        _pillColor(tester),
        isSameColorAs(fakeTheme.color.misc.sheetHandle),
      );
    });

    testWidgets('a theme whose misc.sheet-handle differs paints the handle in '
        'that color', (tester) async {
      const red = Color(0x80FF0000);
      final theme = fakeTheme.copyWith(
        color: StratumColorTokens.fromMap({
          ...defaultThemeConfig.color.light,
          'misc.sheet-handle': red,
        }),
      );
      await tester.pumpWidget(
        themedHost(
          _modal(type: ModalLayoutStyle.bottomSheet, onClose: _noop),
          theme: theme,
        ),
      );
      expect(_pillColor(tester), isSameColorAs(red));
    });

    testWidgets('a bottom and a floating sheet pad 20 at the top and leave the '
        'bottom to the content', (tester) async {
      for (final type in [
        ModalLayoutStyle.bottomSheet,
        ModalLayoutStyle.float,
      ]) {
        await tester.pumpWidget(themedHost(_modal(type: type)));
        expect(
          _surfaceStyle(tester).padding,
          const EdgeInsets.only(top: 20),
          reason: type.name,
        );
      }
    });

    testWidgets('a bottom sheet holds the home indicator inside its surface, '
        'and a floating sheet floats above it', (tester) async {
      Widget sheet(ModalLayoutStyle type, {bool? safeArea}) => themedHost(
        _media(
          _modal(type: type, safeArea: safeArea),
          (data) => data.copyWith(padding: const EdgeInsets.only(bottom: 34)),
        ),
      );

      await tester.pumpWidget(sheet(ModalLayoutStyle.bottomSheet));
      expect(
        _surfaceStyle(tester).padding,
        const EdgeInsets.only(top: 20, bottom: 34),
      );

      await tester.pumpWidget(sheet(ModalLayoutStyle.float));
      expect(_surfaceStyle(tester).padding, const EdgeInsets.only(top: 20));
      expect(
        _surfaceStyle(tester).margin,
        const EdgeInsets.fromLTRB(8, 8, 8, 42),
      );

      await tester.pumpWidget(sheet(ModalLayoutStyle.float, safeArea: false));
      expect(_surfaceStyle(tester).margin, const EdgeInsets.all(8));
    });

    for (final withClose in [false, true]) {
      testWidgets('a bottomSheet handle pill paints from 18 to 22 below the '
          'surface top and the first slot starts at 24, '
          'with${withClose ? '' : 'out'} a dismiss action', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _modal(
              type: ModalLayoutStyle.bottomSheet,
              onClose: withClose ? _noop : null,
            ),
          ),
        );
        final top = tester.getTopLeft(_surfaceBox).dy;
        final pill = tester.getRect(_pill);
        expect(pill.top - top, 18);
        expect(pill.bottom - top, 22);
        expect(tester.getTopLeft(find.text('Body')).dy - top, 24);
      });
    }

    for (final type in [ModalLayoutStyle.modal, ModalLayoutStyle.bottomSheet]) {
      testWidgets('the top, tab, and body slots touch on ${type.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _modal(
              type: type,
              top: const Text('Top'),
              tab: const Text('Tab'),
              body: const Text('Body'),
            ),
          ),
        );
        final topBottom = tester.getBottomLeft(find.text('Top')).dy;
        expect(tester.getTopLeft(find.text('Tab')).dy, topBottom);
        expect(
          tester.getTopLeft(find.text('Body')).dy,
          tester.getBottomLeft(find.text('Tab')).dy,
        );
      });
    }

    testWidgets('no type on a tablet is a 400 px modal with '
        'no handle', (tester) async {
      await tester.pumpWidget(themedHost(_modal(type: null)));
      expect(tester.getSize(_surface).width, 400);
      expect(_surfaceStyle(tester).borderRadius, BorderRadius.circular(24));
      expect(_pill, findsNothing);
    });

    testWidgets('no type inline on a phone with 46 px screen corners is a '
        'floating sheet', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        themedHost(
          _media(
            _modal(type: null),
            (data) => data.applyDisplayCornerRadii(
              const BorderRadius.all(Radius.circular(46)),
            ),
          ),
        ),
      );
      final style = _surfaceStyle(tester);
      expect(style.width, 374);
      expect(style.margin, const EdgeInsets.all(8));
      expect(style.borderRadius, BorderRadius.circular(38));
    });

    testWidgets('a floating sheet on a phone opens 8 px in from '
        'the screen edges with concentric corners', (tester) async {
      _view(tester, _phone);
      const r46 = BorderRadius.all(Radius.circular(46));
      await tester.pumpWidget(
        themedHost(
          _media(
            _modal(type: ModalLayoutStyle.float),
            (data) => data.applyDisplayCornerRadii(r46),
          ),
        ),
      );
      final style = _surfaceStyle(tester);
      expect(style.width, 374);
      expect(style.margin, const EdgeInsets.all(8));
      expect(style.borderRadius, BorderRadius.circular(38));
    });

    testWidgets('the app-wide parts style beats the corner rule, '
        'borderRadius beats it, and customStyle beats both', (tester) async {
      const r8 = BorderRadius.all(Radius.circular(8));
      const r12 = BorderRadius.all(Radius.circular(12));
      const r16 = BorderRadius.all(Radius.circular(16));
      Widget host(Widget child) => StratumThemeApplication(
        themes: StratumThemeSet(light: fakeTheme),
        themeMode: ThemeMode.light,
        componentPartDefaults: (theme) => {
          ModalLayout: const ModalLayoutCustomStyle(
            surface: WidgetStyle(borderRadius: r8),
          ),
        },
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: child),
        ),
      );
      await tester.pumpWidget(host(_modal()));
      expect(_surfaceStyle(tester).borderRadius, r8);
      await tester.pumpWidget(host(_modal(radius: r12)));
      expect(_surfaceStyle(tester).borderRadius, r12);
      await tester.pumpWidget(
        host(
          _modal(
            radius: r12,
            style: const ModalLayoutCustomStyle(
              surface: WidgetStyle(borderRadius: r16),
            ),
          ),
        ),
      );
      expect(_surfaceStyle(tester).borderRadius, r16);
    });

    testWidgets("a centered modal's card has no padding and its slots take "
        '400, 600, and 800', (tester) async {
      _view(tester, const Size(1400, 900));
      for (final (size, width) in [
        (ModalLayoutSize.medium, 400.0),
        (ModalLayoutSize.large, 600.0),
        (ModalLayoutSize.huge, 800.0),
      ]) {
        await tester.pumpWidget(
          themedHost(
            _modal(
              size: size,
              top: const SizedBox(key: Key('top'), height: 10),
              body: const SizedBox(key: Key('body'), height: 10),
            ),
          ),
        );
        expect(
          _surfaceStyle(tester).padding,
          EdgeInsets.zero,
          reason: size.name,
        );
        expect(tester.getSize(find.byType(ModalLayout)).width, width);
        expect(tester.getSize(find.byKey(const Key('top'))).width, width);
        expect(tester.getSize(find.byKey(const Key('body'))).width, width);
      }
    });

    testWidgets('a centered modal shorter than its close button grows to hold '
        "the button's whole tap target", (tester) async {
      var closed = 0;
      await tester.pumpWidget(
        themedHost(
          _modal(
            onClose: () => closed++,
            body: const SizedBox(height: 10, child: Text('Body')),
          ),
        ),
      );
      final card = tester.getRect(find.byType(ModalLayout));
      final glyph = tester.getCenter(find.byIcon(PhosphorIconsRegular.x));
      expect(card.height, greaterThanOrEqualTo(54));
      expect(glyph.dy + 24, lessThanOrEqualTo(card.bottom));
      await tester.tapAt(glyph + const Offset(0, 23));
      expect(closed, 1);
    });

    testWidgets('a bottom sheet keeps its content above the '
        'home indicator, and once its top reaches the status bar below it', (
      tester,
    ) async {
      _view(tester, _phone);
      const insets = EdgeInsets.only(top: 47, bottom: 34);
      Widget sheet({bool? reachesTop}) => themedHost(
        _media(
          _modal(type: ModalLayoutStyle.bottomSheet, reachesTop: reachesTop),
          (data) => data.copyWith(padding: insets),
        ),
      );
      await tester.pumpWidget(sheet());
      expect(
        _surfaceStyle(tester).padding,
        const EdgeInsets.only(top: 20, bottom: 34),
      );
      await tester.pumpWidget(sheet(reachesTop: true));
      expect(
        _surfaceStyle(tester).padding,
        const EdgeInsets.only(top: 67, bottom: 34),
      );
    });

    testWidgets('a '
        'surface padding and fill set in an .at() override add to the inset '
        'and declare the painted color at that window size', (tester) async {
      _view(tester, _phone);
      const white = Color(0xFFFFFFFF);
      const black = Color(0xFF000000);
      await tester.pumpWidget(
        themedHost(
          _media(
            _modal(
              type: ModalLayoutStyle.bottomSheet,
              style: ModalLayoutCustomStyle(
                surface:
                    const WidgetStyle(
                      padding: EdgeInsets.all(8),
                      backgroundColor: white,
                    ).at(
                      mobile: const WidgetStyle(
                        padding: EdgeInsets.all(16),
                        backgroundColor: black,
                      ),
                    ),
              ),
            ),
            (data) => data.copyWith(padding: const EdgeInsets.only(bottom: 34)),
          ),
        ),
      );

      final surface = _surfaceStyle(tester);
      expect(surface.padding, const EdgeInsets.fromLTRB(16, 16, 16, 16 + 34.0));
      expect(surface.hasWindowOverrides, isFalse);
      expect(
        tester
            .widget<SystemBarFill>(
              find.descendant(
                of: find.byType(ModalLayout),
                matching: find.byType(SystemBarFill),
              ),
            )
            .color,
        black,
      );
    });

    testWidgets('a modal adds no inset by default, and with '
        'safeArea it keeps clear of every inset', (tester) async {
      const insets = EdgeInsets.fromLTRB(10, 20, 30, 40);
      Widget modal({bool? safeArea}) => themedHost(
        _media(
          _modal(safeArea: safeArea),
          (data) => data.copyWith(padding: insets),
        ),
      );
      await tester.pumpWidget(modal());
      expect(_surfaceStyle(tester).padding, EdgeInsets.zero);
      await tester.pumpWidget(modal(safeArea: true));
      expect(_surfaceStyle(tester).padding, insets);
    });

    testWidgets('with safeArea the close button sits 12 in from the inset '
        'top and end corner, mirrored under right-to-left text', (
      tester,
    ) async {
      const insets = EdgeInsets.fromLTRB(10, 20, 30, 40);
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          themedHost(
            _media(
              _modal(safeArea: true, onClose: _noop),
              (data) => data.copyWith(padding: insets),
            ),
            textDirection: direction,
          ),
        );
        final card = tester.getRect(_surfaceBox);
        final box = tester.getRect(_closeFace);
        expect(box.top - card.top, 20 + 12, reason: direction.name);
        expect(
          direction == TextDirection.ltr
              ? card.right - box.right
              : box.left - card.left,
          direction == TextDirection.ltr ? 30 + 12 : 10 + 12,
          reason: direction.name,
        );
      }
    });

    testWidgets('the surface draws the theme shadow/4', (tester) async {
      final shadow = fakeTheme.shadow;
      const level4 = [BoxShadow(blurRadius: 7)];
      final theme = fakeTheme.copyWith(
        shadow: StratumShadowTokens.fromMap({
          '1': shadow.level1,
          '2': shadow.level2,
          '3': shadow.level3,
          '4': level4,
          '5': shadow.level5,
          '6': shadow.level6,
          'text': shadow.text,
          'hover': shadow.hover,
          'hover-light': shadow.hoverLight,
          'hover-destructive': shadow.hoverDestructive,
        }),
      );
      await tester.pumpWidget(themedHost(_modal()));
      expect(_surfaceStyle(tester).dropShadow, shadow.level4);
      await tester.pumpWidget(themedHost(_modal(), theme: theme));
      expect(_surfaceStyle(tester).dropShadow, level4);
    });

    testWidgets('the close button blurs nothing behind it', (tester) async {
      await tester.pumpWidget(themedHost(_modal(onClose: _noop)));
      expect(_partStyle(tester, _close).backgroundBlur, isNull);
      expect(
        find.descendant(of: _close, matching: find.byType(BackdropFilter)),
        findsNothing,
      );
    });

    testWidgets('with scrollBody false a list body gets the '
        'bounded height unwrapped and scrolls itself', (tester) async {
      _view(tester, const Size(390, 600));
      await tester.pumpWidget(
        themedHost(
          _modal(
            type: null,
            scrollBody: false,
            top: const Text('Top'),
            body: ListView.builder(
              itemCount: 77,
              itemBuilder: (_, index) =>
                  SizedBox(height: 40, child: Text('Row $index')),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: find.byType(ModalLayout),
          matching: find.byType(SingleChildScrollView),
        ),
        findsNothing,
      );
      expect(tester.getBottomLeft(_surface).dy, lessThanOrEqualTo(600));
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();
      expect(find.text('Row 0'), findsNothing);
      expect(find.text('Row 12'), findsOneWidget);
    });

    testWidgets('the body scroll view takes the primary scroll '
        'controller under a route scope, never inline', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(themedHost(_modal(type: null)));
      expect(_bodyScrollView(tester).primary, isFalse);
      await tester.pumpWidget(
        themedHost(
          _scoped(_modal(type: null), type: ModalLayoutStyle.bottomSheet),
        ),
      );
      expect(_bodyScrollView(tester).primary, isTrue);
    });

    group('route scope', () {
      testWidgets('a null type takes the scope type; an own type '
          'wins', (tester) async {
        await tester.pumpWidget(themedHost(_scoped(_modal(type: null))));
        expect(_surfaceStyle(tester).borderRadius, BorderRadius.circular(38));
        expect(_surfaceStyle(tester).margin, const EdgeInsets.all(8));
        await tester.pumpWidget(themedHost(_scoped(_modal())));
        expect(_surfaceStyle(tester).borderRadius, BorderRadius.circular(24));
      });

      testWidgets('a scope whose sheet reaches the top gives it the '
          'screen radius on top; an own false wins', (tester) async {
        const r46 = BorderRadius.all(Radius.circular(46));
        _view(tester, _phone);
        Widget sheet({bool? reachesTop}) => themedHost(
          _media(
            _scoped(
              _modal(type: null, reachesTop: reachesTop),
              type: ModalLayoutStyle.bottomSheet,
              reachesTop: true,
            ),
            (data) => data.applyDisplayCornerRadii(r46),
          ),
        );
        await tester.pumpWidget(sheet());
        expect(_surfaceStyle(tester).borderRadius, r46);
        await tester.pumpWidget(sheet(reachesTop: false));
        expect(
          (_surfaceStyle(tester).borderRadius! as BorderRadius).topLeft,
          const Radius.circular(40),
        );
      });

      testWidgets('the handle dismisses through the scope; onClose wins', (
        tester,
      ) async {
        var dismissed = 0;
        var closed = 0;
        Widget sheet({VoidCallback? onClose}) => themedHost(
          _scoped(
            _modal(type: null, onClose: onClose),
            type: ModalLayoutStyle.bottomSheet,
            onDismiss: () => dismissed++,
          ),
        );
        await tester.pumpWidget(sheet());
        await _tapHandle(tester);
        await tester.pump();
        expect(dismissed, 1);
        await tester.pumpWidget(sheet(onClose: () => closed++));
        await _tapHandle(tester);
        await tester.pump();
        expect((dismissed, closed), (1, 1));
      });

      testWidgets(
        'color-only meaning: with no scrim the surface also shows its outline '
        'with its shadow',
        (tester) async {
          await tester.pumpWidget(themedHost(_modal()));
          expect(_surfaceOutlines(tester), isEmpty);
          await tester.pumpWidget(
            themedHost(
              _scoped(
                _modal(),
                type: ModalLayoutStyle.modal,
                showBackground: false,
              ),
            ),
          );
          expect(
            _surfaceOutlines(tester),
            anyElement(isSameColorAs(fakeTheme.color.border.defaults.normal)),
          );
          final shadow = _paintsEach([
            for (final layer in fakeTheme.shadow.level4) layer.color,
          ]);
          expect(_surfacePaints(tester), shadow);
          await tester.pumpWidget(
            themedHost(
              _scoped(
                _modal(
                  style: const ModalLayoutCustomStyle(
                    surface: WidgetStyle(dropShadow: []),
                  ),
                ),
                type: ModalLayoutStyle.modal,
                showBackground: false,
              ),
            ),
          );
          expect(_surfacePaints(tester), isNot(shadow));
        },
      );
    });

    group('accessibility gate', () {
      testWidgets(
        "target size: a bottomSheet handle's tap target is the platform "
        'minimum, centered on the pill, inline and reaching the top, and its '
        'screen-reader rect is that rect',
        (tester) async {
          final handle = tester.ensureSemantics();
          var closed = 0;
          for (final reachesTop in [false, true]) {
            await tester.pumpWidget(
              themedHost(
                _media(
                  _scoped(
                    _modal(type: null, onClose: () => closed++),
                    type: ModalLayoutStyle.bottomSheet,
                    reachesTop: reachesTop,
                  ),
                  (data) =>
                      data.copyWith(padding: const EdgeInsets.only(top: 47)),
                ),
              ),
            );
            final target = _expectedHandleTarget(tester);
            final reason = 'reachesTop $reachesTop';
            expect(tester.getRect(_handle), target, reason: reason);
            expect(_semanticsRect(tester, _handle), target, reason: reason);
            for (final corner in _innerCorners(target)) {
              await tester.tapAt(corner);
              expect(closed, 1, reason: '$reason: a tap at $corner');
              closed = 0;
            }
          }
          handle.dispose();
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.android,
          TargetPlatform.iOS,
        }),
      );

      testWidgets(
        "target size: a floating handle's tap target is the platform minimum, "
        'centered on the pill below the surface margin',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              _media(
                _scoped(
                  _modal(type: null),
                  type: ModalLayoutStyle.float,
                  reachesTop: false,
                ),
                (data) =>
                    data.copyWith(padding: const EdgeInsets.only(top: 47)),
              ),
            ),
          );

          final target = _expectedHandleTarget(tester);
          expect(tester.getRect(_handle), target);
          expect(_semanticsRect(tester, _handle), target);
          handle.dispose();
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.android,
          TargetPlatform.iOS,
        }),
      );

      testWidgets(
        'a bottomSheet handle lies above the first slot: a slot control '
        "under the handle's target loses the tap to it, and takes the tap "
        'below it',
        (tester) async {
          var closed = 0;
          var taps = 0;
          await tester.pumpWidget(
            themedHost(
              _modal(
                type: ModalLayoutStyle.bottomSheet,
                onClose: () => closed++,
                top: ContainerLayout(
                  style: const WidgetStyle(height: 80),
                  interaction: Interaction(onTap: () => taps++),
                ),
              ),
            ),
          );
          final target = tester.getRect(_handle);
          await tester.tapAt(target.bottomCenter - const Offset(0, 1));
          expect((closed, taps), (1, 0));
          await tester.tapAt(target.bottomCenter + const Offset(0, 1));
          expect((closed, taps), (1, 1));
        },
      );

      testWidgets(
        'a pressed or hovered bottomSheet handle paints no fill over the '
        'first slot',
        (tester) async {
          var closed = 0;
          await tester.pumpWidget(
            themedHost(
              _modal(
                type: ModalLayoutStyle.bottomSheet,
                onClose: () => closed++,
              ),
            ),
          );
          final point = _handleBand(tester);
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          addTearDown(mouse.removePointer);
          await mouse.moveTo(point);
          await tester.pumpAndSettle();
          expect(_fills(tester, _handle), isEmpty, reason: 'hovered');
          await mouse.down(point);
          await tester.pump(const Duration(milliseconds: 200));
          expect(_fills(tester, _handle), isEmpty, reason: 'pressed');
          await mouse.up();
          expect(closed, 1, reason: 'the pointer was on the handle');
        },
      );

      testWidgets(
        'keyboard and focus: Tab reaches the bottomSheet handle after the '
        'body and the handle draws the focus ring',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _keyboardHost(
              _modal(
                type: ModalLayoutStyle.bottomSheet,
                onClose: _noop,
                body: _button('Body'),
              ),
            ),
          );
          final idle = _ringOf(tester, _handle);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_focused(tester, 'Body'), isTrue);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(_focused(tester, 'Dismiss'), isTrue);
          expect(_ringOf(tester, _handle), isNot(isSameColorAs(idle)));
          handle.dispose();
        },
      );

      testWidgets(
        'contrast: the handle pill holds 2.44:1 on the default light page '
        'background, the Figma look, and 3.21:1 on the default dark one',
        (tester) async {
          final ratios = <double>[];
          for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
            await tester.pumpWidget(
              themedHost(
                _modal(type: ModalLayoutStyle.bottomSheet, onClose: _noop),
                theme: theme,
              ),
            );
            ratios.add(
              _contrast(
                _pillColor(tester),
                theme.color.background.defaults.normal,
              ),
            );
          }
          expect(ratios[0], closeTo(2.44, 0.01));
          expect(ratios[1], closeTo(3.21, 0.01));
        },
      );

      testWidgets(
        'contrast and labels: text contrast and labeled tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              _modal(
                type: ModalLayoutStyle.bottomSheet,
                onClose: _noop,
                body: _startBody,
              ),
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );

      testWidgets(
        'keyboard and focus: Tab reaches the close button and changes its '
        'look',
        (tester) async {
          await tester.pumpWidget(_keyboardHost(_modal(onClose: _noop)));
          final idle = _closeRing(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(_closeRing(tester), isNot(isSameColorAs(idle)));
        },
      );

      testWidgets(
        'keyboard and focus: Tab order is top, tab, body, then the handle on a '
        'sheet and the close button on the centered modal',
        (tester) async {
          final handle = tester.ensureSemantics();
          for (final (type, last) in [
            (ModalLayoutStyle.bottomSheet, 'Dismiss'),
            (ModalLayoutStyle.modal, 'Close'),
          ]) {
            // A fresh tree, so no focus carries over from the last type.
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              _keyboardHost(
                _modal(
                  type: type,
                  onClose: _noop,
                  top: _button('Top'),
                  tab: _button('Tab'),
                  body: _button('Body'),
                ),
              ),
            );
            final order = ['Top', 'Tab', 'Body', last];
            final visited = <String>[];
            for (var i = 0; i < order.length; i++) {
              await tester.sendKeyEvent(LogicalKeyboardKey.tab);
              await tester.pump();
              visited.add(
                order.singleWhere((label) => _focused(tester, label)),
              );
            }
            expect(visited, order, reason: type.name);
          }
          handle.dispose();
        },
      );

      testWidgets('text scale: renders at twice the text size with no '
          'overflow; the body scrolls in a short window', (tester) async {
        Widget scaled(Widget child) => themedHost(
          _media(
            child,
            (data) => data.copyWith(textScaler: const TextScaler.linear(2)),
          ),
        );
        const topKey = Key('top');
        const tabKey = Key('tab');
        Widget modal() => _modal(
          top: const Text('A title that wraps at twice the size', key: topKey),
          tab: const Text(
            'A tab label that wraps at twice the size',
            key: tabKey,
          ),
        );
        await tester.pumpWidget(themedHost(modal()));
        final top1 = tester.getSize(find.byKey(topKey)).height;
        final tab1 = tester.getSize(find.byKey(tabKey)).height;
        final card1 = tester.getSize(find.byType(ModalLayout)).height;
        await tester.pumpWidget(scaled(modal()));
        expect(tester.getSize(find.byKey(topKey)).height, greaterThan(top1));
        expect(tester.getSize(find.byKey(tabKey)).height, greaterThan(tab1));
        expect(
          tester.getSize(find.byType(ModalLayout)).height,
          greaterThan(card1),
        );
        expect(tester.takeException(), isNull);
        _view(tester, const Size(390, 400));
        await tester.pumpWidget(
          scaled(
            _modal(
              type: null,
              top: const Text('Top'),
              body: ColumnLayout(
                children: [for (var i = 0; i < 20; i++) Text('Field label $i')],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_bodyScroll, findsOneWidget);
        await tester.drag(_bodyScroll, const Offset(0, -200));
        await tester.pump();
        expect(tester.getTopLeft(find.text('Field label 0')).dy, lessThan(0));
      });

      for (final type in [
        ModalLayoutStyle.modal,
        ModalLayoutStyle.bottomSheet,
      ]) {
        testWidgets('target size: every target of a ${type.name} meets the '
            'platform size', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(_modal(type: type, onClose: _noop)),
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
          handle.dispose();
        });
      }

      testWidgets(
        "screen reader: the close button and each sheet's handle read as "
        'labeled buttons',
        (tester) async {
          final handle = tester.ensureSemantics();
          for (final (type, label) in [
            (ModalLayoutStyle.modal, 'Close'),
            (ModalLayoutStyle.bottomSheet, 'Dismiss'),
            (ModalLayoutStyle.float, 'Dismiss'),
          ]) {
            await tester.pumpWidget(
              themedHost(_modal(type: type, onClose: _noop)),
            );
            expect(
              tester.getSemantics(find.bySemanticsLabel(label)),
              matchesSemantics(
                label: label,
                isButton: true,
                hasEnabledState: true,
                isEnabled: true,
                isFocusable: true,
                hasTapAction: true,
                hasFocusAction: true,
              ),
              reason: type.name,
            );
          }
          handle.dispose();
        },
      );

      testWidgets(
        'contrast in every theme: text contrast passes in every bundled theme',
        (tester) async {
          final handle = tester.ensureSemantics();
          final themes = [
            defaultThemeSet.light,
            defaultThemeSet.dark,
            defaultThemeSet.highContrastLight,
            defaultThemeSet.highContrastDark,
          ].nonNulls;
          for (final theme in themes) {
            await tester.pumpWidget(
              themedHost(
                _modal(onClose: _noop, body: _startBody),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
          handle.dispose();
        },
      );

      testWidgets(
        'color-only meaning: shown also reads as a shape: the surface draws '
        'its shadow under high contrast',
        (tester) async {
          await tester.pumpWidget(
            StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              highContrast: StratumHighContrastMode.on,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Center(child: _modal()),
              ),
            ),
          );
          final shadow = defaultThemeSet.highContrastLight!.shadow.level4;
          expect(
            _surfacePaints(tester),
            _paintsEach([for (final layer in shadow) layer.color]),
          );
        },
      );

      testWidgets(
        'pointer and drag: the handle and the close button close by tap '
        'or key alone',
        (tester) async {
          var closed = 0;
          await tester.pumpWidget(
            _keyboardHost(
              _modal(
                type: ModalLayoutStyle.bottomSheet,
                onClose: () => closed++,
              ),
            ),
          );
          await _tapHandle(tester);
          await tester.pump();
          expect(closed, 1);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
          expect(closed, 2);
          await tester.pumpWidget(
            _keyboardHost(_modal(onClose: () => closed++)),
          );
          await tester.tap(_close);
          await tester.pump();
          expect(closed, 3);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
          expect(closed, 4);
        },
      );

      testWidgets('theme look: the surface follows the theme', (tester) async {
        await tester.pumpWidget(
          themedHost(_modal(), theme: defaultThemeSet.light),
        );
        final light = defaultThemeSet.light.color.background.defaults.normal;
        final dark = defaultThemeSet.dark!.color.background.defaults.normal;
        expect(light, isNot(isSameColorAs(dark)));
        expect(_surfacePaints(tester), _paintsEach([light]));
        await tester.pumpWidget(
          themedHost(_modal(), theme: defaultThemeSet.dark),
        );
        await tester.pumpAndSettle();
        expect(_surfacePaints(tester), _paintsEach([dark]));
        expect(_surfacePaints(tester), isNot(_paintsEach([light])));
      });

      testWidgets(
        'custom style: a customStyle surface color shows and the shadow '
        'keeps the theme default',
        (tester) async {
          const red = Color(0xFFFF0000);
          await tester.pumpWidget(
            themedHost(
              _modal(
                style: const ModalLayoutCustomStyle(
                  surface: WidgetStyle(backgroundColor: red),
                ),
              ),
            ),
          );
          expect(
            _surfacePaints(tester),
            _paintsEach([
              red,
              for (final layer in fakeTheme.shadow.level4) layer.color,
            ]),
          );
        },
      );
    });
  });

  group('modal shape', () {
    const red = Color(0xFFFF0000);
    const partKey = Key('part');

    /// A probe that records the modal shape scope above it in [found].
    Widget probe(List<ModalShapeScope?> found) => Builder(
      builder: (context) {
        found.add(ModalShapeScope.maybeOf(context));
        return const SizedBox(key: partKey, height: 40);
      },
    );

    /// The color at [at] in the pixels of the boundary [boundary] finds.
    Future<Color> pixelAt(
      WidgetTester tester,
      Finder boundary,
      Offset at,
    ) async {
      final pixels = await pixelsOf(tester, boundary);
      final i = (at.dy.floor() * pixels.width + at.dx.floor()) * 4;
      return Color.fromARGB(
        pixels.rgba[i + 3],
        pixels.rgba[i],
        pixels.rgba[i + 1],
        pixels.rgba[i + 2],
      );
    }

    /// The corners a square box layout found by [part] paints this frame.
    BorderRadius bentOf(WidgetTester tester, Finder part) => tester
        .renderObject<RenderBentRadius>(
          find.descendant(of: part, matching: find.byType(BentRadius)).first,
        )
        .resolve(BorderRadius.zero);

    /// The corners a square part at [part] bends to against the surface the
    /// test drew, measured from the outside.
    BorderRadius expectedBend(WidgetTester tester, Rect part) {
      final surface = tester.getRect(_surfaceBox);
      return bendCorners(
        own: BorderRadius.zero,
        part: part.shift(-surface.topLeft),
        shape: ModalShape(
          corners: _surfaceStyle(tester).borderRadius!
              .resolve(TextDirection.ltr),
          size: surface.size,
        ),
      );
    }

    for (final type in ModalLayoutStyle.values) {
      testWidgets('a part in a ${type.name} bends to the surface corners '
          'at its place in the painted surface', (tester) async {
        _view(tester, _phone);
        await tester.pumpWidget(
          themedHost(
            _modal(
              type: type,
              showClose: false,
              body: const ContainerLayout(
                key: partKey,
                style: WidgetStyle(height: 120),
              ),
              scrollBody: false,
            ),
          ),
        );

        final part = find.byKey(partKey);
        final bent = bentOf(tester, part);
        expect(bent, expectedBend(tester, tester.getRect(part)));
        expect(bent, isNot(BorderRadius.zero));
      });
    }

    testWidgets('a part sees the borderRadius, and a customStyle surface '
        'radius over it', (tester) async {
      const r12 = BorderRadius.all(Radius.circular(12));
      const r16 = BorderRadius.all(Radius.circular(16));
      final found = <ModalShapeScope?>[];
      await tester.pumpWidget(
        themedHost(_modal(radius: r12, body: probe(found), scrollBody: false)),
      );
      expect(found.last!.corners, r12);

      await tester.pumpWidget(
        themedHost(
          _modal(
            radius: r12,
            style: const ModalLayoutCustomStyle(
              surface: WidgetStyle(borderRadius: r16),
            ),
            body: probe(found),
            scrollBody: false,
          ),
        ),
      );

      expect(found.last!.corners, r16);
    });

    testWidgets('a focus ring around a row at a floating sheet corner '
        'bends with the row and shows whole under the clip', (tester) async {
      const boundary = Key('boundary');
      _view(tester, _phone);
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: themedHost(
            _media(
              _modal(
                type: ModalLayoutStyle.float,
                showClose: false,
                scrollBody: false,
                // The sheet adds 4 px above its body, so the row sits 12 px
                // from both edges.
                style: const ModalLayoutCustomStyle(
                  surface: WidgetStyle(
                    padding: EdgeInsets.fromLTRB(12, 8, 12, 12),
                  ),
                ),
                body: const Align(
                  alignment: AlignmentDirectional.topStart,
                  child: StratumFocusBorder(
                    state: FullWidgetState.focused,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    customStyle: StratumFocusBorderStyle(
                      color: WidgetStatePropertyAll(red),
                    ),
                    child: SizedBox(key: partKey, width: 100, height: 64),
                  ),
                ),
              ),
              (data) => data.applyDisplayCornerRadii(
                const BorderRadius.all(Radius.circular(46)),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final part = tester.getRect(find.byKey(partKey));
      expect(
        part.topLeft - tester.getTopLeft(_surfaceBox),
        const Offset(12, 12),
      );
      expect(_surfaceStyle(tester).borderRadius, BorderRadius.circular(38));
      // The row bends to 26 px, so its ring, 2 px out and 3 px wide, crosses
      // the corner's diagonal 4 to 6 px in, inside the sheet's curve.
      final boundaryBox = find.byKey(boundary);
      expect(
        await pixelAt(tester, boundaryBox, part.topLeft + const Offset(5, 5)),
        red,
      );
      expect(
        await pixelAt(
          tester,
          boundaryBox,
          part.centerLeft + const Offset(-4, 0),
        ),
        red,
      );
    });

    testWidgets('a part in a modal inside another modal sees the inner '
        'one', (tester) async {
      const outer = BorderRadius.all(Radius.circular(30));
      const inner = BorderRadius.all(Radius.circular(10));
      final found = <ModalShapeScope?>[];
      await tester.pumpWidget(
        themedHost(
          _modal(
            radius: outer,
            scrollBody: false,
            body: _modal(radius: inner, body: probe(found), scrollBody: false),
          ),
        ),
      );

      expect(found.last!.corners, inner);
    });

    testWidgets('a modal inside another modal at its corner bends its parts '
        'and clips to the corners its surface paints', (tester) async {
      const innerKey = Key('inner');
      const boundary = Key('boundary');
      const noPadding = ModalLayoutCustomStyle(
        surface: WidgetStyle(padding: EdgeInsets.zero),
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: themedHost(
            _modal(
              radius: const BorderRadius.all(Radius.circular(48)),
              showClose: false,
              scrollBody: false,
              style: const ModalLayoutCustomStyle(
                surface: WidgetStyle(padding: EdgeInsets.all(4)),
              ),
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(
                  key: innerKey,
                  width: 200,
                  child: _modal(
                    radius: const BorderRadius.all(Radius.circular(16)),
                    showClose: false,
                    scrollBody: false,
                    style: noPadding,
                    body: const ContainerLayout(
                      key: partKey,
                      style: WidgetStyle(height: 120),
                      child: ColoredBox(color: red),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final innerBox = find
          .descendant(
            of: find
                .descendant(
                  of: find.byKey(innerKey),
                  matching: find.byType(AnimatedStyledBox),
                )
                .first,
            matching: find.byWidgetPredicate(
              (widget) => widget is DecoratedBox,
            ),
          )
          .first;
      final outerRect = tester.getRect(_surfaceBox);
      final innerRect = tester.getRect(innerBox);
      final painted = bendCorners(
        own: const BorderRadius.all(Radius.circular(16)),
        part: innerRect.shift(-outerRect.topLeft),
        shape: ModalShape(
          corners: const BorderRadius.all(Radius.circular(48)),
          size: outerRect.size,
        ),
      );
      expect(painted.topLeft.x, greaterThan(16));
      final part = find.byKey(partKey);

      expect(bentOf(tester, part).topLeft, painted.topLeft);
      // Inside the inner surface's own 16 px curve, outside the curve it
      // paints: the clip trims the part there.
      final corner = innerRect.topLeft + const Offset(8, 8);
      expect(await pixelAt(tester, find.byKey(boundary), corner), isNot(red));
    });

    testWidgets('the slots are clipped along the surface corners', (
      tester,
    ) async {
      const boundary = Key('boundary');
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: themedHost(
            _modal(
              radius: const BorderRadius.all(Radius.circular(24)),
              showClose: false,
              scrollBody: false,
              body: const ColoredBox(color: red, child: SizedBox(height: 200)),
            ),
          ),
        ),
      );
      await tester.pump();
      final surface = tester.getRect(_surfaceBox);

      expect(
        await pixelAt(
          tester,
          find.byKey(boundary),
          surface.topLeft + const Offset(2, 2),
        ),
        isNot(red),
      );
      expect(await pixelAt(tester, find.byKey(boundary), surface.center), red);
    });

    testWidgets('the clip follows the surface corners while they animate', (
      tester,
    ) async {
      const boundary = Key('boundary');
      Widget host(double radius) => RepaintBoundary(
        key: boundary,
        child: themedHost(
          _modal(
            showClose: false,
            scrollBody: false,
            style: ModalLayoutCustomStyle(
              surface: WidgetStyle(
                borderRadius: BorderRadius.all(Radius.circular(radius)),
                animationStyle: const AnimationStyle(
                  duration: Duration(milliseconds: 200),
                  curve: Curves.linear,
                ),
              ),
            ),
            body: const ColoredBox(color: red, child: SizedBox(height: 200)),
          ),
        ),
      );
      await tester.pumpWidget(host(0));
      await tester.pumpWidget(host(40));
      await tester.pump(const Duration(milliseconds: 100));
      final surface = tester.getRect(_surfaceBox);

      // Inside the painted 20 px curve halfway through, but outside the
      // 40 px curve the corners end on.
      expect(
        await pixelAt(
          tester,
          find.byKey(boundary),
          surface.topLeft + const Offset(8, 8),
        ),
        red,
      );
    });

    testWidgets('target size: a tap on the corner of a part that the '
        'surface curve trims still reaches the part', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        themedHost(
          _modal(
            radius: const BorderRadius.all(Radius.circular(24)),
            showClose: false,
            scrollBody: false,
            style: const ModalLayoutCustomStyle(
              surface: WidgetStyle(padding: EdgeInsets.zero),
            ),
            body: GestureDetector(
              key: partKey,
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox(height: 200),
            ),
          ),
        ),
      );
      final surface = tester.getRect(_surfaceBox);
      final corner = surface.topLeft + const Offset(2, 2);
      expect(tester.getRect(find.byKey(partKey)).contains(corner), isTrue);
      expect(
        const BorderRadius.all(Radius.circular(24))
            .toRRect(surface)
            .contains(corner),
        isFalse,
      );

      await tester.tapAt(corner);

      expect(taps, 1);
    });

    testWidgets('a part flush with a padded sheet bottom keeps what lies '
        'inside the surface curve', (tester) async {
      _view(tester, _phone);
      const boundary = Key('boundary');
      const radius = 55.0;
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: themedHost(
            _modal(
              type: ModalLayoutStyle.bottomSheet,
              radius: const BorderRadius.all(Radius.circular(radius)),
              style: const ModalLayoutCustomStyle(
                surface: WidgetStyle(
                  padding: EdgeInsets.symmetric(vertical: 20),
                ),
              ),
              safeArea: false,
              scrollBody: false,
              body: const ColoredBox(color: red, child: SizedBox(height: 200)),
            ),
          ),
        ),
      );
      await tester.pump();
      final surface = tester.getRect(_surfaceBox);
      final padding = _surfaceStyle(tester).padding!.resolve(TextDirection.ltr);
      // Inside the surface's bottom-left curve, but outside a curve of the
      // same radius drawn on the padded slot box.
      final probe = Offset(
        surface.left + 25,
        surface.bottom - padding.bottom - 1.5,
      );

      expect(await pixelAt(tester, find.byKey(boundary), probe), red);
    });

    testWidgets('a part flush with a floating sheet painted edge bends '
        'from it, and again after a rebuild', (tester) async {
      _view(tester, _phone);
      Widget sheet(ModalLayoutSize size) => themedHost(
        _modal(
          type: ModalLayoutStyle.float,
          size: size,
          showClose: false,
          body: const ContainerLayout(
            key: partKey,
            style: WidgetStyle(height: 120),
          ),
          scrollBody: false,
        ),
      );
      await tester.pumpWidget(sheet(ModalLayoutSize.medium));
      final part = find.byKey(partKey);

      expect(tester.getTopLeft(part).dx, tester.getTopLeft(_surfaceBox).dx);
      expect(bentOf(tester, part), expectedBend(tester, tester.getRect(part)));

      await tester.pumpWidget(sheet(ModalLayoutSize.large));

      expect(bentOf(tester, part), expectedBend(tester, tester.getRect(part)));
      expect(bentOf(tester, part), isNot(BorderRadius.zero));
    });

    for (final (name, transform, bends) in [
      ('rotate', Transform.rotate(angle: 0.1), false),
      ('scale', Transform.scale(scale: 0.5), false),
      ('translate', Transform.translate(offset: const Offset(6, 0)), true),
    ]) {
      testWidgets('a part under a $name transform '
          '${bends ? 'bends at its moved place' : 'keeps its own radius'}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _modal(
              radius: const BorderRadius.all(Radius.circular(60)),
              showClose: false,
              scrollBody: false,
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: Transform(
                  transform: transform.transform,
                  child: const ContainerLayout(
                    key: partKey,
                    style: WidgetStyle(width: 100, height: 100),
                  ),
                ),
              ),
            ),
          ),
        );
        final part = find.byKey(partKey);

        final bent = bentOf(tester, part);

        if (bends) {
          expect(bent, expectedBend(tester, tester.getRect(part)));
          expect(bent, isNot(BorderRadius.zero));
        } else {
          expect(bent, BorderRadius.zero);
        }
      });
    }

    for (final reduced in [false, true]) {
      testWidgets(
        'a popover opened from a part at a modal corner keeps its '
        'own radius on every frame${reduced ? ' under reduced motion' : ''}',
        (tester) async {
          const popKey = Key('pop');
          const own = BorderRadius.all(Radius.circular(8));
          final controller = StratumOverlayController();
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            themedHost(
              _media(
                _modal(
                  radius: const BorderRadius.all(Radius.circular(40)),
                  showClose: false,
                  scrollBody: false,
                  style: const ModalLayoutCustomStyle(
                    surface: WidgetStyle(
                      height: 300,
                      padding: EdgeInsets.all(4),
                    ),
                  ),
                  body: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: AnchoredOverlay(
                      controller: controller,
                      side: StratumOverlaySide.top,
                      overlayBuilder: (context, side, arrow) =>
                          const ContainerLayout(
                            key: popKey,
                            style: WidgetStyle(
                              width: 60,
                              height: 32,
                              backgroundColor: red,
                              borderRadius: own,
                            ),
                          ),
                      child: const SizedBox(width: 24, height: 24),
                    ),
                  ),
                ),
                (data) => data.copyWith(disableAnimations: reduced),
              ),
            ),
          );

          controller.open();
          await tester.pump();
          for (var frame = 1; frame <= 3; frame++) {
            final painted = <RRect>[];
            expect(
              tester.renderObject(
                find.descendant(
                  of: find.byKey(popKey),
                  matching: find.byType(BentRadius),
                ),
              ),
              paints..everything((method, arguments) {
                if (method == #drawRRect) painted.add(arguments[0] as RRect);
                return true;
              }),
            );
            expect(
              painted.first.tlRadius,
              own.topLeft,
              reason: 'frame $frame, reduced motion $reduced',
            );
            if (!tester.binding.hasScheduledFrame) break;
            await tester.pump(const Duration(milliseconds: 16));
          }
        },
      );
    }

    testWidgets('a part at the top of a bottom sheet bends further when the '
        'sheet reaches the status bar and its corners grow', (tester) async {
      _view(tester, _phone);
      Widget sheet({required bool reachesTop}) => themedHost(
        _media(
          _modal(
            type: ModalLayoutStyle.bottomSheet,
            reachesTop: reachesTop,
            showClose: false,
            scrollBody: false,
            style: const ModalLayoutCustomStyle(
              surface: WidgetStyle(padding: EdgeInsets.zero),
            ),
            body: const ContainerLayout(
              key: partKey,
              style: WidgetStyle(height: 120, backgroundColor: red),
            ),
          ),
          (data) => data.applyDisplayCornerRadii(
            const BorderRadius.all(Radius.circular(46)),
          ),
        ),
      );
      Radius paintedTopLeft() {
        final painted = <RRect>[];
        expect(
          tester.renderObject(
            find.descendant(
              of: find.byKey(partKey),
              matching: find.byType(BentRadius),
            ),
          ),
          paints..everything((method, arguments) {
            if (method == #drawRRect) painted.add(arguments[0] as RRect);
            return true;
          }),
        );
        return painted.first.tlRadius;
      }

      await tester.pumpWidget(sheet(reachesTop: false));
      await tester.pumpAndSettle();
      final part = find.byKey(partKey);
      final below = paintedTopLeft();
      expect(below, expectedBend(tester, tester.getRect(part)).topLeft);

      await tester.pumpWidget(sheet(reachesTop: true));
      await tester.pumpAndSettle();

      final reaching = paintedTopLeft();
      expect(reaching, expectedBend(tester, tester.getRect(part)).topLeft);
      expect(reaching.x, greaterThan(below.x));
    });

    testWidgets('a modal layout times its corner pass on the timeline', (
      tester,
    ) async {
      FlutterTimeline.debugCollectionEnabled = true;
      addTearDown(() => FlutterTimeline.debugCollectionEnabled = false);

      await tester.pumpWidget(
        themedHost(
          _modal(showClose: false, scrollBody: false, body: const Text('A')),
        ),
      );

      expect(
        FlutterTimeline.debugCollect().timedBlocks.map((block) => block.name),
        contains('ModalBendPass'),
      );
    });
  });

  group('show functions', () {
    for (final (name, height, reachesTop) in [
      ('a short sheet', 200.0, false),
      ('a sheet that reaches the top', 2000.0, true),
    ]) {
      testWidgets('$name pads its scrolling body by the status bar and the '
          'home indicator once, the surface padding only', (tester) async {
        Widget opener() => _Opener(
          type: ModalLayoutStyle.bottomSheet,
          body: ContainerLayout(
            key: const Key('content'),
            style: WidgetStyle(height: height),
          ),
        );
        Rect content() => tester.getRect(find.byKey(const Key('content')));
        Rect sheet() => tester.getRect(find.byType(ModalLayout));

        await _pumpApp(tester, opener());
        await _open(tester);
        final start = content().top - sheet().top;
        await tester.pumpWidget(const SizedBox());

        tester.view
          ..padding = const FakeViewPadding(top: 47, bottom: 34)
          ..viewPadding = const FakeViewPadding(top: 47, bottom: 34);
        await _pumpApp(tester, opener());
        await _open(tester);
        expect(sheet().top, reachesTop ? 0 : greaterThan(47));
        expect(content().top - sheet().top, start + (reachesTop ? 47 : 0));

        final position = tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byType(ModalLayout),
                matching: find.byType(Scrollable),
              ),
            )
            .position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(sheet().bottom - content().bottom, 34);
      });
    }

    testWidgets('a choice completes the future with '
        'its value', (tester) async {
      await _pumpApp(tester, const _Opener());
      await _open(tester);
      await tester.tap(find.text('Choose A'));
      await tester.pumpAndSettle();
      expect(_opener(tester).result, 'เลือก A');
      expect(find.byType(ModalLayout), findsNothing);
    });

    testWidgets('Esc completes with null and focus '
        'returns to the opener', (tester) async {
      await _pumpApp(tester, const _Opener(), size: _desktop);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final opener = Focus.of(tester.element(find.text('Open')));
      expect(FocusManager.instance.primaryFocus, opener);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(FocusManager.instance.primaryFocus, isNot(opener));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
      expect(FocusManager.instance.primaryFocus, opener);
    });

    testWidgets('keyboard and focus: Tab and Shift+Tab stay inside a '
        'modal', (tester) async {
      await _pumpApp(
        tester,
        const _Opener(type: ModalLayoutStyle.modal),
        size: _desktop,
      );
      await _open(tester);
      Future<void> expectInside() async {
        await tester.pump();
        final focused = FocusManager.instance.primaryFocus!.context!;
        expect(
          find.descendant(
            of: find.byType(ModalLayout),
            matching: find.byWidget(focused.widget),
          ),
          findsOneWidget,
        );
      }

      for (var i = 0; i < 5; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await expectInside();
      }
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      for (var i = 0; i < 5; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await expectInside();
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    });

    testWidgets('screen reader: a sheet route is a named scope '
        'labeled Sheet, the page behind hidden', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, const _Opener());
      await _open(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Sheet')),
        isSemantics(label: 'Sheet', scopesRoute: true, namesRoute: true),
      );
      expect(find.semantics.byLabel('Page button'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: a modal route is labeled Dialog, '
        'and a semantics label overrides it', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, const _Opener(), size: _desktop);
      await _open(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Dialog')),
        isSemantics(label: 'Dialog', scopesRoute: true, namesRoute: true),
      );
      expect(find.semantics.byLabel('Page button'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await _pumpApp(
        tester,
        const _Opener(semanticsLabel: 'Pick a plan'),
        size: _desktop,
      );
      await _open(tester);
      expect(find.bySemanticsLabel('Pick a plan'), findsOneWidget);
      expect(find.bySemanticsLabel('Dialog'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: with no background the page '
        'behind stays hidden from a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, const _Opener(showBackground: false));
      await _open(tester);
      expect(find.semantics.byLabel('Page button'), findsNothing);
      handle.dispose();
    });

    final reducers = <String, Future<void> Function(WidgetTester tester)>{
      'app disableAnimations': (tester) => _pumpAppReduced(
        tester,
        const _Opener(type: ModalLayoutStyle.bottomSheet),
      ),
      'platform reduceMotion': (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await _pumpApp(
          tester,
          const _Opener(type: ModalLayoutStyle.bottomSheet),
        );
      },
    };
    for (final MapEntry(key: reason, value: pump) in reducers.entries) {
      testWidgets('reduced motion: under $reason a sheet '
          'fades in with no slide', (tester) async {
        await pump(tester);
        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump();
        final atOnce = tester.getRect(find.byType(ModalLayout));
        final fades = tester
            .widgetList<FadeTransition>(
              find.ancestor(
                of: find.byType(ModalLayout),
                matching: find.byType(FadeTransition),
              ),
            )
            .map((fade) => fade.opacity.value);
        expect(fades.any((opacity) => opacity < 1), isTrue);
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(ModalLayout)), atOnce);
      });
    }

    testWidgets('reduced motion: under app disableAnimations a drag that ends '
        'short of dismissal jumps to the resting height', (tester) async {
      await _pumpAppReduced(
        tester,
        const _Opener(type: ModalLayoutStyle.bottomSheet),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final height = tester.getSize(find.byType(ModalLayout)).height;
      final full = _top(tester);
      await _slowDrag(tester, height * 0.4);
      await tester.pump();
      expect(_top(tester), closeTo(full + height / 2, 1));
    });

    testWidgets('a sheet slides in over the normal level and '
        'settles at its end', (tester) async {
      await _pumpApp(tester, const _Opener(type: ModalLayoutStyle.bottomSheet));
      await tester.tap(find.text('Open'));
      await tester.pump();
      final normal = fakeTheme.animation.normal.duration!;
      await tester.pump(normal ~/ 2);
      final midway = _top(tester);
      await tester.pump(normal ~/ 2);
      final settled = _top(tester);
      await tester.pumpAndSettle();
      expect(midway, greaterThan(settled));
      expect(_top(tester), settled);
    });

    testWidgets('back closes the modal with null and the '
        'page stays', (tester) async {
      await _pumpApp(tester, const _Opener());
      await _open(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(_opener(tester).result, isNull);
    });

    group('dismissOnTapOutside false', () {
      const types = [ModalLayoutStyle.modal, ModalLayoutStyle.bottomSheet];

      for (final type in types) {
        testWidgets('a tap on the scrim with dismissOnTapOutside false keeps '
            'the ${type.name} open', (tester) async {
          await _pumpApp(
            tester,
            _Opener(type: type, dismissOnTapOutside: false),
            size: _desktop,
          );
          await _open(tester);
          await tester.tapAt(const Offset(5, 5));
          await tester.pumpAndSettle();
          expect(find.byType(ModalLayout), findsOneWidget);
          expect(_opener(tester).result, 'none');
        });

        testWidgets('with no background and dismissOnTapOutside false a page '
            'tap on a ${type.name} neither acts nor closes', (tester) async {
          await _pumpApp(
            tester,
            _Opener(
              type: type,
              showBackground: false,
              dismissOnTapOutside: false,
            ),
            size: _desktop,
          );
          await _open(tester);
          await tester.tapAt(tester.getCenter(find.text('Page button')));
          await tester.pumpAndSettle();
          expect(_opener(tester).pageTaps, 0);
          expect(find.byType(ModalLayout), findsOneWidget);
          expect(_opener(tester).result, 'none');
        });

        testWidgets('screen reader: with dismissOnTapOutside false the scrim '
            'adds no dismiss node on a ${type.name}', (tester) async {
          final handle = tester.ensureSemantics();
          await _pumpApp(
            tester,
            _Opener(type: type, dismissOnTapOutside: false),
            size: _desktop,
          );
          await _open(tester);
          // A sheet's own handle still reads Dismiss; only the scrim's node
          // is gone.
          expect(
            find.bySemanticsLabel('Dismiss'),
            type == ModalLayoutStyle.modal ? findsNothing : findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byType(ModalLayout),
              matching: find.bySemanticsLabel('Dismiss'),
            ),
            type == ModalLayoutStyle.modal ? findsNothing : findsOneWidget,
          );
          expect(find.semantics.byLabel('Page button'), findsNothing);
          handle.dispose();
        });

        testWidgets('keyboard and focus: Esc still closes a ${type.name} '
            'with dismissOnTapOutside false and focus returns to the '
            'opener', (tester) async {
          await _pumpApp(
            tester,
            _Opener(
              type: type,
              dismissOnTapOutside: false,
              body: const Text('Body'),
            ),
            size: _desktop,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final opener = Focus.of(tester.element(find.text('Open')));
          expect(FocusManager.instance.primaryFocus, opener);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          expect(find.byType(ModalLayout), findsOneWidget);
          expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.byType(ModalLayout), findsNothing);
          expect(_opener(tester).result, isNull);
          expect(FocusManager.instance.primaryFocus, opener);
        });
      }

      testWidgets('a refused tap outside a modal plays no system '
          'sound', (tester) async {
        final calls = <MethodCall>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            calls.add(call);
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        await _pumpApp(
          tester,
          const _Opener(
            type: ModalLayoutStyle.modal,
            dismissOnTapOutside: false,
          ),
          size: _desktop,
        );
        await _open(tester);
        calls.clear();
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(
          calls.where((call) => call.method == 'SystemSound.play'),
          isEmpty,
        );
      });

      testWidgets('keyboard and focus: with dismissOnTapOutside false a pop '
          'scope that refuses keeps the centered modal open on Esc', (
        tester,
      ) async {
        var attempts = 0;
        await _pumpApp(
          tester,
          _Opener(
            type: ModalLayoutStyle.modal,
            dismissOnTapOutside: false,
            body: PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: (_, _) => attempts++,
              child: const Text('Body'),
            ),
          ),
          size: _desktop,
        );
        await _open(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_opener(tester).result, 'none');
        expect(attempts, 1);
      });

      testWidgets('a tap beside a narrower desktop sheet with '
          'dismissOnTapOutside false does nothing', (tester) async {
        await _pumpApp(
          tester,
          _Opener(
            type: ModalLayoutStyle.bottomSheet,
            dismissOnTapOutside: false,
            body: _tall(400),
          ),
          size: _desktop,
        );
        await _open(tester);
        final rect = tester.getRect(_surface);
        await tester.tapAt(Offset(rect.left - 100, rect.center.dy));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_opener(tester).result, 'none');
      });
    });

    group('mouse drag', () {
      Future<void> mouseDrag(
        WidgetTester tester,
        Offset from,
        double dy,
      ) async {
        final mouse = await tester.startGesture(
          from,
          kind: PointerDeviceKind.mouse,
        );
        const steps = 20;
        for (var i = 0; i < steps; i++) {
          await mouse.moveBy(Offset(0, dy / steps));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pump(const Duration(milliseconds: 100));
        await mouse.up();
        await tester.pump();
      }

      testWidgets('a mouse drag on a sheet handle moves the sheet '
          '(bottomSheet)', (tester) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(400)),
        );
        await _open(tester);
        final top = _top(tester);
        final mouse = await tester.startGesture(
          tester.getCenter(_pill),
          kind: PointerDeviceKind.mouse,
        );
        for (var i = 0; i < 6; i++) {
          await mouse.moveBy(const Offset(0, 10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(_top(tester), greaterThan(top));
        await mouse.cancel();
      });

      testWidgets('a mouse drag on the sheet body moves the sheet', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(400)),
        );
        await _open(tester);
        final top = _top(tester);
        final mouse = await tester.startGesture(
          tester.getCenter(find.byType(ModalLayout)),
          kind: PointerDeviceKind.mouse,
        );
        for (var i = 0; i < 6; i++) {
          await mouse.moveBy(const Offset(0, 10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(_top(tester), greaterThan(top));
        await mouse.cancel();
      });

      testWidgets('a mouse drag far down dismisses the sheet with null', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(400)),
        );
        await _open(tester);
        await mouseDrag(tester, tester.getCenter(_pill), 400);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
      });

      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        for (final scrollsList in [true, false]) {
          testWidgets(
            'a ${kind.name} drag ${scrollsList ? 'up' : 'down'} inside a body '
            'list ${scrollsList ? 'scrolls the list' : 'moves the sheet'}',
            (tester) async {
              await _pumpApp(
                tester,
                _Opener(
                  type: ModalLayoutStyle.bottomSheet,
                  scrollBody: false,
                  body: SizedBox(
                    height: 400,
                    child: ListView(
                      children: [
                        for (var i = 0; i < 30; i++)
                          SizedBox(height: 40, child: Text('Row $i')),
                      ],
                    ),
                  ),
                ),
              );
              await _open(tester);
              final top = _top(tester);
              final list = tester.state<ScrollableState>(
                find.descendant(
                  of: find.byType(ModalLayout),
                  matching: find.byType(Scrollable),
                ),
              );
              final gesture = await tester.startGesture(
                tester.getCenter(find.text('Row 3')),
                kind: kind,
              );
              for (var i = 0; i < 10; i++) {
                await gesture.moveBy(Offset(0, scrollsList ? -10 : 10));
                await tester.pump(const Duration(milliseconds: 16));
              }
              if (scrollsList) {
                expect(list.position.pixels, greaterThan(0));
              } else {
                expect(list.position.pixels, 0);
                expect(_top(tester), greaterThan(top));
              }
              await gesture.cancel();
            },
          );
        }
      }

      testWidgets('a mouse click on a body button still fires it', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          const _Opener(type: ModalLayoutStyle.bottomSheet),
        );
        await _open(tester);
        await tester.tapAt(
          tester.getCenter(find.text('Choose A')),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(_opener(tester).result, 'เลือก A');
      });

      Future<({SelectedContent? selected, double moved})> dragOverText(
        WidgetTester tester,
        Offset step,
        int steps,
      ) async {
        SelectedContent? selected;
        await _pumpApp(
          tester,
          _Opener(
            type: ModalLayoutStyle.bottomSheet,
            body: SelectionArea(
              onSelectionChanged: (value) => selected = value,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text('First line'), Text('Second line')],
              ),
            ),
          ),
        );
        await _open(tester);
        final top = _top(tester);
        final mouse = await tester.startGesture(
          tester.getTopLeft(find.text('First line')) + const Offset(2, 6),
          kind: PointerDeviceKind.mouse,
        );
        for (var i = 0; i < steps; i++) {
          await mouse.moveBy(step);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await mouse.up();
        await tester.pump();
        return (selected: selected, moved: _top(tester) - top);
      }

      testWidgets('a mouse drag that also moves sideways over text in a '
          'SelectionArea inside the body selects it and leaves the sheet', (
        tester,
      ) async {
        final result = await dragOverText(tester, const Offset(4, 4), 8);
        expect(result.selected?.plainText, isNotEmpty);
        expect(result.moved, 0);
      });

      testWidgets('a slow purely vertical mouse drag over text in a '
          'SelectionArea inside the body moves the sheet and selects '
          'nothing', (tester) async {
        final result = await dragOverText(tester, const Offset(0, 1), 30);
        expect(result.selected, isNull);
        expect(result.moved, greaterThan(0));
      });

      testWidgets('a rebuild under the same scroll behavior keeps the '
          'behavior the sheet content reads', (tester) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(400)),
        );
        await _open(tester);
        ScrollBehavior behavior() =>
            ScrollConfiguration.of(tester.element(find.byType(ModalLayout)));
        final before = behavior();
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(400)),
          media: (data) =>
              data.copyWith(textScaler: const TextScaler.linear(1.2)),
        );
        await tester.pump();
        expect(identical(behavior(), before), isTrue);
      });
    });

    group('bottom sheet pulled up', () {
      const rows = SizedBox(height: 168);

      /// The color of the pixel at [at] in the route's painted image.
      Future<Color> pixelAt(WidgetTester tester, Offset at) async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find
              .ancestor(
                of: find.byType(ModalLayout),
                matching: find.byType(RepaintBoundary),
              )
              .first,
        );
        final image = (await tester.runAsync(boundary.toImage))!;
        final data = (await tester.runAsync(image.toByteData))!;
        final i = (at.dy.floor() * image.width + at.dx.floor()) * 4;
        return Color.fromARGB(
          data.getUint8(i + 3),
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
        );
      }

      /// Drags the handle up by [dy] in 10 px steps and holds.
      Future<TestGesture> pullUp(
        WidgetTester tester,
        PointerDeviceKind kind,
        double dy,
      ) async {
        final gesture = await tester.startGesture(
          tester.getCenter(_pill),
          kind: kind,
        );
        for (var i = 0; i < dy / 10; i++) {
          await gesture.moveBy(const Offset(0, -10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        return gesture;
      }

      /// The boxes under [ModalLayout] that paint [color] past its bottom edge.
      Finder fillBelow(WidgetTester tester, Color color) {
        final layout = tester.getRect(find.byType(ModalLayout));
        return find.byWidgetPredicate((widget) {
          if (widget is! ColoredBox || widget.color != color) return false;
          final rect = tester.getRect(find.byWidget(widget));
          return rect.top <= layout.bottom && rect.bottom > layout.bottom;
        });
      }

      testWidgets('a bottom sheet dragged up past its height leaves no gap '
          'under it with a touch drag', (tester) async {
        await _pumpApp(
          tester,
          const _Opener(type: ModalLayoutStyle.bottomSheet, body: rows),
        );
        await _open(tester);
        final color = _surfaceStyle(tester).backgroundColor!;
        final rest = tester.getRect(find.byType(ModalLayout));
        final gesture = await pullUp(tester, PointerDeviceKind.touch, 150);
        final lifted = tester.getRect(find.byType(ModalLayout));
        expect(lifted.bottom, lessThan(rest.bottom - 5), reason: 'lifted');
        final fill = fillBelow(tester, color);
        expect(fill, findsOneWidget);
        expect(
          tester.getRect(fill).bottom,
          greaterThanOrEqualTo(_phone.height),
        );
        await gesture.up();
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(ModalLayout)), rest);
      });

      testWidgets('a bottom sheet pulled up fills under it in the custom '
          'surface color', (tester) async {
        const custom = Color(0xFF123456);
        await _pumpApp(
          tester,
          const _Opener(
            type: ModalLayoutStyle.bottomSheet,
            body: rows,
            customStyle: ModalLayoutCustomStyle(
              surface: WidgetStyle(backgroundColor: custom),
            ),
          ),
        );
        await _open(tester);
        await pullUp(tester, PointerDeviceKind.touch, 150);
        expect(fillBelow(tester, custom), findsOneWidget);
      });

      testWidgets('the fill under a pulled-up bottom sheet takes no node and '
          'no tap', (tester) async {
        await _pumpApp(
          tester,
          const _Opener(type: ModalLayoutStyle.bottomSheet, body: rows),
        );
        await _open(tester);
        final color = _surfaceStyle(tester).backgroundColor!;
        await pullUp(tester, PointerDeviceKind.touch, 150);
        final fill = fillBelow(tester, color);
        expect(
          tester
              .widget<ExcludeSemantics>(
                find
                    .ancestor(of: fill, matching: find.byType(ExcludeSemantics))
                    .first,
              )
              .excluding,
          isTrue,
        );
        expect(
          tester
              .widget<IgnorePointer>(
                find
                    .ancestor(of: fill, matching: find.byType(IgnorePointer))
                    .first,
              )
              .ignoring,
          isTrue,
        );
      });

      testWidgets('the fill under a pulled-up bottom sheet is not clipped and '
          'spans the surface', (tester) async {
        await _pumpApp(
          tester,
          const _Opener(type: ModalLayoutStyle.bottomSheet, body: rows),
        );
        await _open(tester);
        final color = _surfaceStyle(tester).backgroundColor!;
        await pullUp(tester, PointerDeviceKind.touch, 150);
        final layout = tester.getRect(find.byType(ModalLayout));
        final band = Rect.fromLTRB(
          layout.left,
          layout.bottom,
          layout.right,
          _phone.height,
        );
        final fill = fillBelow(tester, color);
        final fillRect = tester.getRect(fill);
        expect(fillRect.left, layout.left);
        expect(fillRect.right, layout.right);
        var child = tester.renderObject(fill);
        while (child.parent != null) {
          final parent = child.parent!;
          final clip = parent.describeApproximatePaintClip(child);
          if (clip != null && parent is RenderBox) {
            final global = MatrixUtils.transformRect(
              parent.getTransformTo(null),
              clip,
            );
            expect(
              global.inflate(0.5).contains(band.topLeft) &&
                  global.inflate(0.5).contains(band.bottomRight),
              isTrue,
              reason: '${parent.runtimeType} clips to $global, band $band',
            );
          }
          child = parent;
        }
      });

      testWidgets('with round bottom corners the fill never covers the body '
          'or the corner notches at rest and fills both when pulled up', (
        tester,
      ) async {
        const red = Color(0xFFFF0000);
        const radius = 40.0;
        await _pumpApp(
          tester,
          const _Opener(
            type: ModalLayoutStyle.bottomSheet,
            customStyle: ModalLayoutCustomStyle(
              surface: WidgetStyle(
                borderRadius: BorderRadius.all(Radius.circular(radius)),
              ),
            ),
            body: ContainerLayout(
              key: Key('red'),
              style: WidgetStyle(height: 168, backgroundColor: red),
            ),
          ),
        );
        await _open(tester);
        final body = tester.getRect(find.byKey(const Key('red')));
        final layout = tester.getRect(find.byType(ModalLayout));
        expect(
          layout.bottom - body.bottom,
          lessThan(radius),
          reason: 'overlap',
        );
        final probe = Offset(body.center.dx, body.bottom - 3);
        expect(await pixelAt(tester, probe), red);
        final surfaceColor = _surfaceStyle(tester).backgroundColor!;
        expect(
          await pixelAt(tester, Offset(layout.left + 2, layout.bottom - 2)),
          isNot(surfaceColor),
          reason: 'the notch beside a round bottom corner at rest',
        );
        await pullUp(tester, PointerDeviceKind.touch, 150);
        final lifted = tester.getRect(find.byType(ModalLayout));
        final notch = Offset(lifted.left + 2, lifted.bottom - 2);
        expect(await pixelAt(tester, notch), surfaceColor);
        expect(
          await pixelAt(tester, Offset(lifted.center.dx, lifted.bottom + 10)),
          surfaceColor,
        );
      });

      // The seam shows where the surface's bottom edge lands between pixels;
      // these distances leave it a tenth, over half, and nine tenths into a
      // pixel.
      for (final dy in [70.0, 90.0, 150.0]) {
        testWidgets('a bottom sheet pulled up $dy px shows no seam where the '
            'surface meets the fill', (tester) async {
          await _pumpApp(
            tester,
            const _Opener(type: ModalLayoutStyle.bottomSheet, body: rows),
          );
          await _open(tester);
          final color = _surfaceStyle(tester).backgroundColor!;
          await pullUp(tester, PointerDeviceKind.touch, dy);
          final layout = tester.getRect(find.byType(ModalLayout));
          final edge = layout.bottom.floor();
          for (var row = edge - 2; row <= edge + 2; row++) {
            expect(
              await pixelAt(tester, Offset(layout.left + 20, row + 0.5)),
              color,
              reason: 'row $row, the surface ends at ${layout.bottom}',
            );
          }
        });
      }

      testWidgets('a floating sheet pulled up leaves the gap under it', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          const _Opener(type: ModalLayoutStyle.float, body: rows),
        );
        await _open(tester);
        final color = _surfaceStyle(tester).backgroundColor!;
        await pullUp(tester, PointerDeviceKind.touch, 150);
        expect(
          tester.getRect(find.byType(ModalLayout)).bottom,
          lessThan(_phone.height - 5),
        );
        expect(fillBelow(tester, color), findsNothing);
      });
    });

    group('handle tap', () {
      Future<void> openSheet(
        WidgetTester tester,
        ModalLayoutStyle type, {
        bool dismissOnTapOutside = true,
      }) async {
        await _pumpApp(
          tester,
          _Opener(
            type: type,
            dismissOnTapOutside: dismissOnTapOutside,
            body: _tall(400),
          ),
        );
        await _open(tester);
      }

      bool handleFocused(WidgetTester tester) =>
          isSemantics(isFocused: true)
              .matches(tester.getSemantics(_handle), <dynamic, dynamic>{});

      /// Presses Tab until the handle holds focus.
      Future<void> tabToHandle(WidgetTester tester) async {
        for (var i = 0; i < 6 && !handleFocused(tester); i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(handleFocused(tester), isTrue);
      }

      testWidgets('pointer and drag: a touch tap on the handle of a '
          'sheet that reaches the top closes it with null', (tester) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(2000)),
        );
        await _open(tester);
        expect(_top(tester), 0);
        await tester.tapAt(_handleBand(tester));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
      });

      testWidgets('pointer and drag: a sheet whose top sits 10 px under the '
          'window top leaves no scrim to tap, so a handle tap closes it', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(800)),
        );
        await _open(tester);
        final extra =
            _phone.height -
            10 -
            tester.getSize(find.byType(ModalLayout)).height;
        await tester.pumpWidget(const SizedBox());
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(800 + extra)),
        );
        await _open(tester);
        expect(_top(tester), closeTo(10, 0.5));
        await tester.tapAt(_handleBand(tester));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
      });

      testWidgets('pointer and drag: a full-height sheet narrower than a wide '
          'window leaves scrim beside it, so a handle tap does nothing and a '
          'side tap closes it', (tester) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(2000)),
          size: _desktop,
        );
        await _open(tester);
        final rect = tester.getRect(find.byType(ModalLayout));
        expect(_top(tester), 0);
        expect(rect.width, lessThan(_desktop.width - 2 * 48));
        await tester.tapAt(_handleBand(tester));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        await tester.tapAt(Offset(10, _desktop.height / 2));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
      });

      testWidgets('pointer and drag: resizing the window to a phone width '
          'under a full-height sheet leaves no scrim, so a handle tap closes '
          'it', (tester) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(2000)),
          size: _desktop,
        );
        await _open(tester);
        expect(_top(tester), 0);
        tester.view.physicalSize = const Size(390, 900);
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(ModalLayout)).width, 390);
        await tester.tapAt(_handleBand(tester));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
      });

      testWidgets('keyboard and focus: a focused handle keeps focus while the '
          'tap rule flips, and Enter still closes the sheet', (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(2000)),
        );
        await _open(tester);
        await tabToHandle(tester);
        await _slowDrag(tester, 300);
        await tester.pumpAndSettle();
        expect(_top(tester), greaterThan(100), reason: 'rule flipped');
        expect(handleFocused(tester), isTrue, reason: 'after dragging down');
        await tester.tapAt(_handleBand(tester));
        await tester.pumpAndSettle();
        expect(
          find.byType(ModalLayout),
          findsOneWidget,
          reason: 'the rule flipped: a pointer tap no longer closes',
        );
        expect(handleFocused(tester), isTrue, reason: 'after the tap');
        await _slowDrag(tester, -300);
        await tester.pumpAndSettle();
        expect(handleFocused(tester), isTrue, reason: 'after dragging up');
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
        handle.dispose();
      });

      testWidgets('a touch tap on a bottomSheet handle leaves the '
          'sheet open', (tester) async {
        await openSheet(tester, ModalLayoutStyle.bottomSheet);
        await tester.tapAt(_handleBand(tester));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_opener(tester).result, 'none');
      });

      for (final (key, name) in [
        (LogicalKeyboardKey.enter, 'Enter'),
        (LogicalKeyboardKey.space, 'Space'),
      ]) {
        testWidgets('keyboard and focus: $name on the focused '
            'bottomSheet handle closes the sheet', (tester) async {
          final handle = tester.ensureSemantics();
          await openSheet(tester, ModalLayoutStyle.bottomSheet);
          await tabToHandle(tester);
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
          expect(find.byType(ModalLayout), findsNothing);
          expect(_opener(tester).result, isNull);
          handle.dispose();
        });
      }

      testWidgets('screen reader: the dismiss action on a bottomSheet '
          'handle closes the sheet', (tester) async {
        final handle = tester.ensureSemantics();
        await openSheet(tester, ModalLayoutStyle.bottomSheet);
        final node = tester.getSemantics(_handle);
        expect(
          node,
          matchesSemantics(
            label: 'Dismiss',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        node.owner!.performAction(node.id, SemanticsAction.tap);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
        handle.dispose();
      });

      testWidgets('with dismissOnTapOutside false a touch tap on a '
          'bottomSheet handle closes the sheet', (tester) async {
        await openSheet(
          tester,
          ModalLayoutStyle.bottomSheet,
          dismissOnTapOutside: false,
        );
        await tester.tapAt(_handleBand(tester));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
      });
    });

    group('handle cursor', () {
      Future<TestGesture> mouseAt(WidgetTester tester, Offset at) async {
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(at);
        await tester.pump();
        return mouse;
      }

      MouseCursor cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;

      for (final dismissOnDrag in [true, false]) {
        testWidgets(
          'mouse cursor: a mouse over a sheet handle shows the grab cursor '
          'for ${ModalLayoutStyle.bottomSheet} with dismissOnDrag '
          '$dismissOnDrag',
          (tester) async {
            await _pumpApp(
              tester,
              _Opener(
                type: ModalLayoutStyle.bottomSheet,
                dismissOnDrag: dismissOnDrag,
                body: _tall(400),
              ),
            );
            await _open(tester);
            await mouseAt(tester, tester.getCenter(_pill));
            expect(cursor(), SystemMouseCursors.grab);
          },
        );
      }

      testWidgets('mouse cursor: a pressed handle shows the grabbing cursor '
          'while it drags', (tester) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(400)),
        );
        await _open(tester);
        final top = _top(tester);
        final at = tester.getCenter(_pill);
        final mouse = await mouseAt(tester, at);
        await mouse.down(at);
        for (var i = 0; i < 4; i++) {
          await mouse.moveBy(const Offset(0, 10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(_top(tester), greaterThan(top), reason: 'the sheet follows');
        expect(cursor(), SystemMouseCursors.grabbing);
        await mouse.up();
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        await mouse.moveTo(tester.getCenter(_pill));
        await tester.pump();
        expect(cursor(), SystemMouseCursors.grab);
      });

      testWidgets(
        'mouse cursor: a secondary button press on the handle keeps the grab '
        'cursor',
        (tester) async {
          await _pumpApp(
            tester,
            _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(400)),
          );
          await _open(tester);
          final at = tester.getCenter(_pill);
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
            buttons: kSecondaryMouseButton,
          );
          await mouse.addPointer(location: at);
          addTearDown(mouse.removePointer);
          await tester.pump();
          await mouse.down(at);
          await tester.pump();
          expect(cursor(), SystemMouseCursors.grab);
          await mouse.up();
        },
      );

      testWidgets('with dismissOnDrag false a mouse tap on a control '
          'under the handle band still fires it', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          _keyboardHost(
            _scoped(
              _modal(
                type: ModalLayoutStyle.bottomSheet,
                onClose: _noop,
                top: Align(
                  alignment: Alignment.topCenter,
                  child: ContainerLayout(
                    style: const WidgetStyle(width: 48, height: 48),
                    interaction: Interaction(onTap: () => taps++),
                    semantics: const SemanticsProperties(label: 'Top'),
                  ),
                ),
                body: const Text('Body'),
              ),
              type: ModalLayoutStyle.bottomSheet,
              dismissOnDrag: false,
              dragsSheet: true,
            ),
          ),
        );
        final band = tester.getRect(_pill).center + const Offset(0, 10);
        final control = tester.getRect(find.bySemanticsLabel('Top'));
        expect(control.contains(band), isTrue, reason: 'inside the band');
        await tester.tapAt(band, kind: PointerDeviceKind.mouse);
        await tester.pump();
        expect(taps, 1);
      });

      testWidgets('with dismissOnDrag false a touch drag that starts on the '
          'handle moves the sheet', (tester) async {
        await _pumpApp(
          tester,
          _Opener(
            type: ModalLayoutStyle.bottomSheet,
            dismissOnDrag: false,
            body: _tall(400),
          ),
        );
        await _open(tester);
        final top = _top(tester);
        final touch = await tester.startGesture(tester.getCenter(_pill));
        for (var i = 0; i < 8; i++) {
          await touch.moveBy(const Offset(0, 10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(_top(tester), greaterThan(top));
        await touch.up();
      });

      for (final onClose in <VoidCallback?>[null, _noop]) {
        testWidgets(
          'mouse cursor: an inline sheet handle shows no grab cursor, the '
          '${onClose == null ? 'arrow with no' : 'enabled tap cursor with an'} '
          'onClose',
          (tester) async {
            await tester.pumpWidget(
              themedHost(
                _modal(
                  type: ModalLayoutStyle.bottomSheet,
                  onClose: onClose,
                  body: _tall(40),
                ),
              ),
            );
            await mouseAt(tester, tester.getCenter(_pill));
            expect(
              cursor(),
              onClose == null ? SystemMouseCursors.basic : enabledTapCursor,
            );
          },
        );
      }

      testWidgets(
        'mouse cursor: an inline sheet under a scope with no route keeps the '
        'basic cursor',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              ModalLayoutScope(
                style: ModalLayoutStyle.bottomSheet,
                onDismiss: _noop,
                dismissOnDrag: false,
                child: _modal(type: ModalLayoutStyle.bottomSheet),
              ),
            ),
          );
          await mouseAt(tester, tester.getCenter(_pill));
          expect(cursor(), SystemMouseCursors.basic);
        },
      );

      testWidgets('mouse cursor: a centered modal shows no grab cursor', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          _Opener(type: ModalLayoutStyle.modal, body: _tall(400)),
          size: _desktop,
        );
        await _open(tester);
        final rect = tester.getRect(find.byType(ModalLayout));
        await mouseAt(tester, rect.topCenter + const Offset(0, 10));
        expect(cursor(), SystemMouseCursors.basic);
      });
    });

    group('dismissOnDrag false', () {
      Widget sheet(ModalLayoutStyle type, {Widget? body}) =>
          _Opener(type: type, dismissOnDrag: false, body: body ?? _tall(400));

      testWidgets('with dismissOnDrag false a drag down past the closing '
          'point settles at half and stays open (bottomSheet)', (tester) async {
        await _pumpApp(tester, sheet(ModalLayoutStyle.bottomSheet));
        await _open(tester);
        final height = tester.getSize(find.byType(ModalLayout)).height;
        final full = _top(tester);
        await _slowDrag(tester, height * 0.85);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_opener(tester).result, 'none');
        expect(_top(tester), closeTo(full + height / 2, 1));
      });

      testWidgets('with dismissOnDrag false a downward fling from half '
          'settles at half (bottomSheet)', (tester) async {
        await _pumpApp(tester, sheet(ModalLayoutStyle.bottomSheet));
        await _open(tester);
        final height = tester.getSize(find.byType(ModalLayout)).height;
        final full = _top(tester);
        await _slowDrag(tester, height * 0.7);
        await tester.pumpAndSettle();
        expect(_top(tester), closeTo(full + height / 2, 1));
        await tester.flingFrom(
          tester.getTopLeft(find.byType(ModalLayout)) + const Offset(40, 10),
          const Offset(0, 400),
          3000,
        );
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_opener(tester).result, 'none');
        expect(_top(tester), closeTo(full + height / 2, 1));
      });

      testWidgets('with dismissOnDrag false a drag still resizes the sheet '
          'between half and full', (tester) async {
        await _pumpApp(tester, sheet(ModalLayoutStyle.bottomSheet));
        await _open(tester);
        final height = tester.getSize(find.byType(ModalLayout)).height;
        final full = _top(tester);
        await _slowDrag(tester, height * 0.7);
        await tester.pumpAndSettle();
        expect(_top(tester), closeTo(full + height / 2, 1));
        await _slowDrag(tester, -height * 0.5);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_top(tester), closeTo(full, 1));
      });

      testWidgets('reduced motion: under app disableAnimations with '
          'dismissOnDrag false a drag below half jumps to half after one '
          'pump', (tester) async {
        await _pumpAppReduced(tester, sheet(ModalLayoutStyle.bottomSheet));
        await _open(tester);
        final height = tester.getSize(find.byType(ModalLayout)).height;
        final full = _top(tester);
        await _slowDrag(tester, height * 0.85);
        await tester.pump();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_top(tester), closeTo(full + height / 2, 1));
      });

      testWidgets('with dismissOnDrag false a drag below half settles on '
          'half within the fast level', (tester) async {
        await _pumpApp(tester, sheet(ModalLayoutStyle.bottomSheet));
        await _open(tester);
        final height = tester.getSize(find.byType(ModalLayout)).height;
        final full = _top(tester);
        await _slowDrag(tester, height * 0.85);
        await tester.pump();
        final fast = fakeTheme.animation.fast.duration!;
        await tester.pump(fast ~/ 2);
        expect(_top(tester), greaterThan(full + height / 2 + 1));
        expect(_top(tester), lessThan(full + height));
        await tester.pump(fast ~/ 2);
        expect(_top(tester), closeTo(full + height / 2, 0.5));
        expect(find.byType(ModalLayout), findsOneWidget);
      });

      testWidgets('with dismissOnDrag false a sheet held at the bottom edge '
          'and released settles at half', (tester) async {
        await _pumpApp(tester, sheet(ModalLayoutStyle.bottomSheet));
        await _open(tester);
        final height = tester.getSize(find.byType(ModalLayout)).height;
        final full = _top(tester);
        final gesture = await tester.startGesture(
          tester.getTopLeft(find.byType(ModalLayout)) + const Offset(40, 24),
        );
        for (var i = 0; i < 12; i++) {
          await gesture.moveBy(Offset(0, height / 10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_opener(tester).result, 'none');
        expect(_top(tester), closeTo(full + height / 2, 1));
      });

      testWidgets('a pop scope that refuses keeps the sheet open on Esc', (
        tester,
      ) async {
        var attempts = 0;
        await _pumpApp(
          tester,
          sheet(
            ModalLayoutStyle.bottomSheet,
            body: PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: (_, _) => attempts++,
              child: _tall(400),
            ),
          ),
          size: _desktop,
        );
        await _open(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_opener(tester).result, 'none');
        expect(attempts, 1);
      });

      testWidgets('with dismissOnDrag false Esc and back still close the '
          'sheet with null', (tester) async {
        await _pumpApp(
          tester,
          sheet(ModalLayoutStyle.bottomSheet, body: const Text('Body')),
          size: _desktop,
        );
        await _open(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
        await _open(tester);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
      });

      /// Shows a ModalLayout of [type] with `dismissOnDrag` false, whose
      /// `onClose` runs [onClose], and runs [onPopped] when the route pops.
      Future<void> openWithOnClose(
        WidgetTester tester,
        ModalLayoutStyle type, {
        VoidCallback onClose = _noop,
        VoidCallback onPopped = _noop,
      }) async {
        _view(tester, _phone);
        await tester.pumpWidget(
          _app(
            Builder(
              builder: (context) => TextButton(
                onPressed: () => showModalByType<String>(
                  context,
                  type,
                  dismissOnDrag: false,
                  builder: (_) => ModalLayout(
                    onClose: onClose,
                    top: _button('Top'),
                    tab: _button('Tab'),
                    body: _button('Body'),
                  ),
                ).whenComplete(onPopped),
                child: const Text('Open'),
              ),
            ),
          ),
        );
        await _open(tester);
      }

      testWidgets('with dismissOnDrag false a tap on the handle does nothing, '
          'even with onClose', (tester) async {
        var closed = 0;
        var popped = false;
        await openWithOnClose(
          tester,
          ModalLayoutStyle.bottomSheet,
          onClose: () => closed++,
          onPopped: () => popped = true,
        );
        final rect = tester.getRect(find.byType(ModalLayout));
        await tester.tapAt(Offset(rect.center.dx, rect.top + 10));
        await tester.pumpAndSettle();
        expect(closed, 0);
        expect(popped, isFalse);
        expect(find.byType(ModalLayout), findsOneWidget);
      });

      testWidgets('screen reader: with dismissOnDrag false the handle adds no '
          'node', (tester) async {
        final handle = tester.ensureSemantics();
        await openWithOnClose(tester, ModalLayoutStyle.bottomSheet);
        expect(_handle, findsNothing);
        expect(_pill, findsOneWidget);
        for (final label in ['Top', 'Tab', 'Body']) {
          expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
        }
        expect(
          tester.getSemantics(find.bySemanticsLabel('Sheet')),
          isSemantics(label: 'Sheet', scopesRoute: true, namesRoute: true),
        );
        handle.dispose();
      });

      testWidgets('keyboard and focus: with dismissOnDrag false Tab visits '
          'top, tab, body and never the handle', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _keyboardHost(
            _scoped(
              _modal(
                type: ModalLayoutStyle.bottomSheet,
                onClose: _noop,
                top: _button('Top'),
                tab: _button('Tab'),
                body: _button('Body'),
              ),
              dismissOnDrag: false,
            ),
          ),
        );
        for (final label in ['Top', 'Tab', 'Body']) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_focused(tester, label), isTrue, reason: label);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_handle, findsNothing);
        expect(_focused(tester, 'Top'), isTrue, reason: 'Tab wraps');
        handle.dispose();
      });

      testWidgets("with dismissOnDrag false the centered modal's close button "
          'still runs onClose', (tester) async {
        var closed = 0;
        await openWithOnClose(
          tester,
          ModalLayoutStyle.modal,
          onClose: () => closed++,
        );
        await tester.tap(_close);
        await tester.pumpAndSettle();
        expect(closed, 1);
      });

      testWidgets('a centered modal ignores dismissOnDrag false', (
        tester,
      ) async {
        for (final close in <Future<void> Function()>[
          () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
          () => tester.tapAt(const Offset(5, 5)),
          () => tester.tap(_close),
        ]) {
          await tester.pumpWidget(const SizedBox());
          await _pumpApp(
            tester,
            const _Opener(type: ModalLayoutStyle.modal, dismissOnDrag: false),
            size: _desktop,
          );
          await _open(tester);
          await close();
          await tester.pumpAndSettle();
          expect(find.byType(ModalLayout), findsNothing);
          expect(_opener(tester).result, isNull);
        }
      });
    });

    testWidgets('with no background a page tap does '
        'not act, closes the modal, and no scrim draws', (tester) async {
      await _pumpApp(
        tester,
        const _Opener(showBackground: false),
        size: _desktop,
      );
      await _open(tester);
      expect(_scrim, findsNothing);
      await tester.tapAt(tester.getCenter(find.text('Page button')));
      await tester.pumpAndSettle();
      expect(_opener(tester).pageTaps, 0);
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
    });

    testWidgets('pointer and drag: the scrim reads Dismiss and a tap '
        'closes with no drag', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, const _Opener(), size: _desktop);
      await _open(tester);
      expect(find.bySemanticsLabel('Dismiss'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
      handle.dispose();
    });

    testWidgets('the scrim draws normal-inverse at opacity.scrim '
        'with the blur/1 token', (tester) async {
      await _pumpApp(tester, const _Opener());
      await _open(tester);
      final style = tester.widget<ContainerLayout>(_scrim).style!;
      expect(
        style.backgroundColor,
        fakeTheme.color.background.defaults.normalInverse.withValues(
          alpha: fakeTheme.opacity.scrim,
        ),
      );
      expect(style.backgroundBlur, fakeTheme.blur.level1);
    });

    for (final type in [ModalLayoutStyle.modal, ModalLayoutStyle.bottomSheet]) {
      testWidgets('inverseBackground draws the $type scrim in normal at '
          'opacity.scrim with the blur/1 token', (tester) async {
        await _pumpApp(tester, _Opener(type: type, inverseBackground: true));
        await _open(tester);
        final fill = tester
            .widgetList<DecoratedBox>(
              find.descendant(of: _scrim, matching: find.byType(DecoratedBox)),
            )
            .map((box) => box.decoration)
            .whereType<StyleDecoration>()
            .first
            .color;
        final normal = fakeTheme.color.background.defaults.normal;
        expect(
          fill,
          normal.withValues(alpha: normal.a * fakeTheme.opacity.scrim),
        );
        expect(
          tester
              .widget<BackdropFilter>(
                find.descendant(
                  of: _scrim,
                  matching: find.byType(BackdropFilter),
                ),
              )
              .filter,
          fakeTheme.blur.level1.blur,
        );
      });
    }

    testWidgets('theme look: a theme with another blur/1 '
        'and opacity.scrim restyles the open scrim', (tester) async {
      final blur = fakeTheme.blur;
      final other = fakeTheme.copyWith(
        opacity: StratumOpacityTokens.fromMap({
          'disabled': fakeTheme.opacity.disabled,
          'scrim': 0.25,
          'media-plate': 0.6,
        }),
        blur: StratumBlurTokens.fromMap({
          '1': const ImageBlurFilter(sigmaX: 9, sigmaY: 9),
          '2': blur.level2,
          '3': blur.level3,
          '4': blur.level4,
          '5': blur.level5,
          '6': blur.level6,
        }),
      );
      await _pumpApp(tester, const _Opener());
      await _open(tester);
      await tester.pumpWidget(_app(const _Opener(), theme: other));
      await tester.pumpAndSettle();
      final style = tester.widget<ContainerLayout>(_scrim).style!;
      expect(style.backgroundColor!.a, closeTo(0.25, 0.01));
      expect(style.backgroundBlur, const ImageBlurFilter(sigmaX: 9, sigmaY: 9));
    });

    testWidgets('color-only meaning: with no background the surface '
        'draws its outline', (tester) async {
      await _pumpApp(tester, const _Opener(showBackground: false));
      await _open(tester);
      expect(_surfaceOutlines(tester), isNotEmpty);
    });

    for (final reachesTop in [false, true]) {
      testWidgets('pointer and drag: in a route'
          '${reachesTop ? ' reaching the top' : ''} with dismissOnTapOutside '
          "false, a tap at the bottom of the handle's platform-size target "
          'over the first slot dismisses the sheet with null', (tester) async {
        await _pumpApp(
          tester,
          _Opener(
            type: ModalLayoutStyle.bottomSheet,
            dismissOnTapOutside: false,
            body: reachesTop ? _tall(2000) : null,
          ),
        );
        tester.view
          ..padding = const FakeViewPadding(top: 47)
          ..viewPadding = const FakeViewPadding(top: 47);
        await _open(tester);
        expect(_top(tester), reachesTop ? 0 : greaterThan(47));
        final target = _expectedHandleTarget(tester);
        expect(tester.getRect(_handle), target);
        await tester.tapAt(target.bottomCenter - const Offset(0, 1));
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
      });
    }

    testWidgets('the close button dismisses through the route', (tester) async {
      await _pumpApp(tester, const _Opener(), size: _desktop);
      await _open(tester);
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
    });

    final shows =
        <(String, Future<void> Function(BuildContext, String, WidgetBuilder))>[
          (
            'showAutoModal',
            (c, label, builder) =>
                showAutoModal<void>(c, semanticsLabel: label, builder: builder),
          ),
          (
            'showSheetModal',
            (c, label, builder) => showSheetModal<void>(
              c,
              semanticsLabel: label,
              builder: builder,
            ),
          ),
          (
            'showFloatModal',
            (c, label, builder) => showFloatModal<void>(
              c,
              semanticsLabel: label,
              builder: builder,
            ),
          ),
          (
            'showCenterModal',
            (c, label, builder) => showCenterModal<void>(
              c,
              semanticsLabel: label,
              builder: builder,
            ),
          ),
        ];
    for (final (name, show) in shows) {
      testWidgets('an empty semanticsLabel asserts in debug builds for '
          '$name', (tester) async {
        var label = 'Dialog';
        await _pumpApp(
          tester,
          Builder(
            builder: (context) => TextButton(
              onPressed: () => show(
                context,
                label,
                (_) => const ModalLayout(body: Text('Body')),
              ),
              child: const Text('Open'),
            ),
          ),
        );
        label = '';
        await tester.tap(find.text('Open'));
        expect(
          tester.takeException(),
          isAssertionNaming('$name semanticsLabel'),
        );
      });
    }

    testWidgets('an SDK ListTile in a sheet builds and takes '
        'taps', (tester) async {
      var taps = 0;
      await _pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showSheetModal<void>(
              context,
              builder: (_) => ModalLayout(
                body: ListTile(title: const Text('Tile'), onTap: () => taps++),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      );
      await _open(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Tile'));
      expect(taps, 1);
    });

    testWidgets('a short drag up snaps to the nearer resting '
        'height over the fast level', (tester) async {
      await _pumpApp(tester, _Opener(body: _tall(400)));
      await _open(tester);
      final height = tester.getSize(find.byType(ModalLayout)).height;
      final full = _top(tester);
      await _slowDrag(tester, height * 0.4);
      await tester.pumpAndSettle();
      expect(_top(tester), closeTo(full + height / 2, 1));

      await _slowDrag(tester, -height * 0.35);
      await tester.pump();
      final fast = fakeTheme.animation.fast.duration!;
      await tester.pump(fast ~/ 2);
      expect(_top(tester), lessThan(full + height / 2 - 1));
      expect(_top(tester), greaterThan(full + 1));
      await tester.pump(fast ~/ 2);
      expect(_top(tester), closeTo(full, 0.5));
    });

    testWidgets('a drag down past the closing point '
        'dismisses with null', (tester) async {
      await _pumpApp(tester, _Opener(body: _tall(400)));
      await _open(tester);
      await tester.fling(find.byType(ModalLayout), const Offset(0, 400), 3000);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
    });

    testWidgets(
      'a 77-row list body at its top hands a '
      'further drag down to the sheet, on desktop too',
      (tester) async {
        await _pumpApp(
          tester,
          _Opener(
            scrollBody: false,
            body: ListView.builder(
              itemCount: 77,
              itemBuilder: (_, i) =>
                  SizedBox(height: 40, child: Text('Row $i')),
            ),
          ),
        );
        await _open(tester);
        final full = _top(tester);
        final row0 = tester.getTopLeft(find.text('Row 0')).dy;
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Row 3')),
        );
        for (var i = 0; i < 10; i++) {
          await gesture.moveBy(const Offset(0, 20));
          await tester.pump(const Duration(milliseconds: 16));
        }
        final moved = _top(tester) - full;
        expect(moved, greaterThan(100));
        expect(
          tester.getTopLeft(find.text('Row 0')).dy - row0,
          closeTo(moved, 1),
        );
        for (var i = 0; i < 20; i++) {
          await gesture.moveBy(const Offset(0, 25));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pump(const Duration(milliseconds: 100));
        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsNothing);
        expect(_opener(tester).result, isNull);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('the keyboard lifts a sheet by its '
        'height', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(const _Opener(type: ModalLayoutStyle.bottomSheet)),
      );
      await _open(tester);
      final before = tester.getBottomLeft(find.byType(ModalLayout)).dy;
      tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.byType(ModalLayout)).dy,
        closeTo(before - 300, 1),
      );
    });

    testWidgets('a centered modal moves clear of the '
        'keyboard', (tester) async {
      await _pumpApp(tester, const _Opener(), size: _desktop);
      await _open(tester);
      final centered = tester.getRect(find.byType(ModalLayout));
      tester.view.viewInsets = const FakeViewPadding(bottom: 500);
      await tester.pumpAndSettle();
      final lifted = tester.getRect(find.byType(ModalLayout));
      expect(lifted.bottom, lessThanOrEqualTo(_desktop.height - 500));
      expect(lifted.top, lessThan(centered.top));
    });

    testWidgets('a centered modal taller than the window keeps the 4xl space '
        'above and below it, inside the system insets, and its body '
        'scrolls', (tester) async {
      await _pumpApp(tester, _Opener(body: _tall(2000)), size: _desktop);
      await _open(tester);
      var card = tester.getRect(find.byType(ModalLayout));
      expect(card.top, 40);
      expect(card.bottom, _desktop.height - 40);
      expect(_bodyScroll, findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      tester.view
        ..padding = const FakeViewPadding(top: 24, bottom: 20)
        ..viewPadding = const FakeViewPadding(top: 24, bottom: 20);
      await _open(tester);
      card = tester.getRect(find.byType(ModalLayout));
      expect(card.top, 24 + 40);
      expect(card.bottom, _desktop.height - 20 - 40);
    });

    testWidgets('a centered modal with safeArea in the route pads no top or '
        'bottom inset a second time', (tester) async {
      await _pumpApp(tester, const _Opener(safeArea: true), size: _desktop);
      tester.view
        ..padding = const FakeViewPadding(left: 10, top: 24, bottom: 20)
        ..viewPadding = const FakeViewPadding(left: 10, top: 24, bottom: 20);
      await _open(tester);
      expect(_surfaceStyle(tester).padding, const EdgeInsets.only(left: 10));
    });

    testWidgets('a bottom sheet on a 440 wide window takes the window width '
        'and the screen radius at the bottom', (tester) async {
      const corners = BorderRadius.all(Radius.circular(55));
      await _pumpApp(
        tester,
        const _Opener(type: ModalLayoutStyle.bottomSheet),
        size: const Size(440, 844),
        media: (data) => data.applyDisplayCornerRadii(corners),
      );
      await _open(tester);

      final radius = _surfaceStyle(tester).borderRadius! as BorderRadius;

      expect(_surfaceStyle(tester).width, 440);
      expect(radius.bottomLeft, const Radius.circular(55));
      expect(radius.topLeft, const Radius.circular(40));
    });

    testWidgets('a bottom sheet capped at 400 on a 441 wide window is flat at '
        'the bottom and takes the sheet radius on top', (tester) async {
      const corners = BorderRadius.all(Radius.circular(55));
      await _pumpApp(
        tester,
        const _Opener(type: ModalLayoutStyle.bottomSheet),
        size: const Size(441, 844),
        media: (data) => data.applyDisplayCornerRadii(corners),
      );
      await _open(tester);

      final radius = _surfaceStyle(tester).borderRadius! as BorderRadius;

      expect(_surfaceStyle(tester).width, 400);
      expect(radius.bottomLeft, Radius.zero);
      expect(radius.bottomRight, Radius.zero);
      expect(radius.topLeft, const Radius.circular(40));
    });

    testWidgets('no type on a 402 wide phone with 46 px screen corners opens '
        'a floating sheet 8 px in from the window edges', (tester) async {
      await _pumpApp(
        tester,
        const _Opener(),
        size: const Size(402, 874),
        media: (data) => data.applyDisplayCornerRadii(
          const BorderRadius.all(Radius.circular(46)),
        ),
      );
      await _open(tester);

      final style = _surfaceStyle(tester);
      final rect = tester.getRect(_surface);

      expect(style.margin, const EdgeInsets.all(8));
      expect(style.width, 402 - 16);
      expect(rect.left, 0);
      expect(rect.right, 402);
      expect(style.borderRadius, BorderRadius.circular(38));
    });

    testWidgets('a bottom sheet a customStyle makes 360 wide on a 390 wide '
        'window is flat at the bottom with the sheet radius on top', (
      tester,
    ) async {
      const corners = BorderRadius.all(Radius.circular(46));
      _view(tester, _phone);
      await tester.pumpWidget(
        themedHost(
          _media(
            _modal(
              type: ModalLayoutStyle.bottomSheet,
              style: const ModalLayoutCustomStyle(
                surface: WidgetStyle(width: 360),
              ),
            ),
            (data) => data.applyDisplayCornerRadii(corners),
          ),
        ),
      );

      final radius = _surfaceStyle(tester).borderRadius! as BorderRadius;

      expect(radius.bottomLeft, Radius.zero);
      expect(radius.topLeft, const Radius.circular(40));
    });

    testWidgets('a bottom sheet on a 390 wide window takes the screen radius '
        'at the bottom', (tester) async {
      const corners = BorderRadius.all(Radius.circular(46));
      await _pumpApp(
        tester,
        const _Opener(type: ModalLayoutStyle.bottomSheet),
        media: (data) => data.applyDisplayCornerRadii(corners),
      );
      await _open(tester);

      final radius = _surfaceStyle(tester).borderRadius! as BorderRadius;

      expect(radius.bottomLeft, const Radius.circular(46));
    });

    testWidgets('a sheet that reaches the '
        'status bar pads below it and takes the screen radius on top', (
      tester,
    ) async {
      const corners = BorderRadius.all(Radius.circular(46));
      MediaQueryData media(MediaQueryData data) =>
          data.applyDisplayCornerRadii(corners);
      await _pumpApp(
        tester,
        _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(2000)),
        media: media,
      );
      tester.view
        ..padding = const FakeViewPadding(top: 47)
        ..viewPadding = const FakeViewPadding(top: 47);
      await _open(tester);
      expect(_top(tester), 0);
      final radius = _surfaceStyle(tester).borderRadius! as BorderRadius;
      expect(radius.topLeft, const Radius.circular(46));
      expect(tester.getCenter(_handle).dy, greaterThanOrEqualTo(67));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await _pumpApp(
        tester,
        _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(200)),
        media: media,
      );
      await _open(tester);
      final short = _surfaceStyle(tester).borderRadius! as BorderRadius;
      expect(short.topLeft, const Radius.circular(40));
    });

    testWidgets('a floating sheet through the call draws '
        'floating corners 8 px in from the edges', (tester) async {
      await _pumpApp(
        tester,
        const _Opener(type: ModalLayoutStyle.float),
        media: (data) => data.applyDisplayCornerRadii(
          const BorderRadius.all(Radius.circular(46)),
        ),
      );
      await _open(tester);
      final radius = _surfaceStyle(tester).borderRadius! as BorderRadius;
      expect(radius.topLeft, const Radius.circular(38));
      expect(radius.bottomRight, const Radius.circular(38));
      final style = _surfaceStyle(tester);
      expect(style.margin, const EdgeInsets.all(8));
      expect(style.width, _phone.width - 16);
      expect(
        tester.getRect(_surface),
        Rect.fromLTRB(0, _top(tester), _phone.width, _phone.height),
      );
    });

    for (final (name, size, expected) in <(String, Size, double)>[
      ('390 wide window, concentric with the screen radius less 8', _phone, 54),
      (
        '500 wide window, 38 clear of the screen corners',
        const Size(500, 844),
        38,
      ),
    ]) {
      testWidgets('a floating sheet on a $name', (tester) async {
        await _pumpApp(
          tester,
          const _Opener(type: ModalLayoutStyle.float),
          size: size,
          media: (data) => data.applyDisplayCornerRadii(
            const BorderRadius.all(Radius.circular(62)),
          ),
        );
        await _open(tester);

        final radius = _surfaceStyle(tester).borderRadius! as BorderRadius;

        expect(radius.topLeft, Radius.circular(expected));
        expect(radius.bottomRight, Radius.circular(expected));
      });
    }

    testWidgets('a bottom sheet on a desktop keeps its 400 px '
        'content width, centered', (tester) async {
      await _pumpApp(
        tester,
        const _Opener(type: ModalLayoutStyle.bottomSheet),
        size: _desktop,
      );
      await _open(tester);
      final rect = tester.getRect(_surface);
      expect(rect.width, 400);
      expect(rect.center.dx, _desktop.width / 2);
      expect(rect.bottom, _desktop.height);
      expect(_handle, findsOneWidget);
    });

    testWidgets('a drag on the scrim beside a desktop bottom '
        'sheet leaves it in place; a tap there dismisses it', (tester) async {
      await _pumpApp(
        tester,
        _Opener(type: ModalLayoutStyle.bottomSheet, body: _tall(400)),
        size: _desktop,
      );
      await _open(tester);
      final rect = tester.getRect(_surface);
      final beside = Offset(rect.left - 100, rect.center.dy);
      final gesture = await tester.startGesture(beside);
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(Offset(0, rect.height / 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_opener(tester).result, 'none');
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(_surface), rect);
      expect(_opener(tester).result, 'none');

      await tester.tapAt(beside);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
    });

    testWidgets('target size: every target of a modal route is '
        'labeled and sized', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(
        tester,
        const _Opener(type: ModalLayoutStyle.modal),
        size: _desktop,
      );
      await _open(tester);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets('a drag below half that ends short of '
        'dismissal settles on half within the fast level', (tester) async {
      await _pumpApp(tester, _Opener(body: _tall(400)));
      await _open(tester);
      final height = tester.getSize(find.byType(ModalLayout)).height;
      final full = _top(tester);
      await _slowDrag(tester, height * 0.7);
      await tester.pump();
      final fast = fakeTheme.animation.fast.duration!;
      await tester.pump(fast ~/ 2);
      expect(_top(tester), greaterThan(full + height / 2 + 1));
      await tester.pump(fast ~/ 2);
      expect(_top(tester), closeTo(full + height / 2, 0.5));
    });

    testWidgets('a slow drag down past the closing point '
        'settles hidden and pops once with null', (tester) async {
      await _pumpApp(tester, _Opener(body: _tall(400)));
      await _open(tester);
      final height = tester.getSize(find.byType(ModalLayout)).height;
      await _slowDrag(tester, height * 0.85);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('a sheet held down at the bottom edge stays '
        'until the finger lifts', (tester) async {
      await _pumpApp(tester, _Opener(body: _tall(400)));
      await _open(tester);
      final height = tester.getSize(find.byType(ModalLayout)).height;
      final gesture = await tester.startGesture(
        tester.getTopLeft(find.byType(ModalLayout)) + const Offset(40, 24),
      );
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(Offset(0, height / 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_opener(tester).result, 'none');
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
    });

    final motions = <String, Future<void> Function(WidgetTester, Widget)>{
      'motion on': _pumpApp,
      'app disableAnimations': _pumpAppReduced,
    };
    for (final MapEntry(key: motion, value: pump) in motions.entries) {
      testWidgets('with $motion a sheet a pop scope keeps open '
          'returns to full height, and the scope hears one attempt', (
        tester,
      ) async {
        var attempts = 0;
        await pump(
          tester,
          _Opener(
            body: PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: (_, _) => attempts++,
              child: _tall(400),
            ),
          ),
        );
        await _open(tester);
        final height = tester.getSize(find.byType(ModalLayout)).height;
        final full = _top(tester);
        await _slowDrag(tester, height * 0.85);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_top(tester), closeTo(full, 0.5));
        expect(attempts, 1);
      });
    }

    testWidgets('a sheet a deprecated will-pop scope keeps '
        'open returns to full height, and the scope hears one attempt', (
      tester,
    ) async {
      var attempts = 0;
      await _pumpApp(
        tester,
        _Opener(
          // A dependent app may still refuse the pop through this
          // deprecated scope, which the route's pop disposition never reads.
          // ignore: deprecated_member_use
          body: WillPopScope(
            onWillPop: () async {
              attempts++;
              return false;
            },
            child: _tall(400),
          ),
        ),
      );
      await _open(tester);
      final height = tester.getSize(find.byType(ModalLayout)).height;
      final full = _top(tester);
      await _slowDrag(tester, height * 0.85);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_top(tester), closeTo(full, 0.5));
      expect(attempts, 1);
    });

    testWidgets('a sheet whose pop scope answers the refusal '
        'with a dialog is back at full height once the dialog closes', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        _Opener(
          body: Builder(
            builder: (context) => PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) return;
                Navigator.of(context).push(
                  RawDialogRoute<void>(
                    pageBuilder: (_, _, _) => const Text('Discard?'),
                  ),
                );
              },
              child: _tall(400),
            ),
          ),
        ),
      );
      await _open(tester);
      final height = tester.getSize(find.byType(ModalLayout)).height;
      final full = _top(tester);
      await _slowDrag(tester, height * 0.85);
      await tester.pumpAndSettle();
      expect(find.text('Discard?'), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.text('Discard?'), findsNothing);
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_top(tester), closeTo(full, 0.5));
      expect(_opener(tester).result, 'none');
    });

    testWidgets('a sheet whose settle to hidden ends under '
        'another route is back at full height once that route closes', (
      tester,
    ) async {
      await _pumpApp(tester, _Opener(body: _tall(400)));
      await _open(tester);
      final height = tester.getSize(find.byType(ModalLayout)).height;
      final full = _top(tester);
      await _slowDrag(tester, height * 0.85);
      await tester.pump();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator))
        ..push(
          RawDialogRoute<void>(pageBuilder: (_, _, _) => const Text('Over')),
        );
      await tester.pumpAndSettle();
      expect(find.text('Over'), findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_top(tester), closeTo(full, 0.5));
      expect(_opener(tester).result, 'none');
    });

    testWidgets('a sheet popped while it settles hidden '
        'leaves the page below it in place', (tester) async {
      await _pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(body: _Opener(body: _tall(400))),
              ),
            ),
            child: const Text('Next'),
          ),
        ),
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await _open(tester);
      final height = tester.getSize(find.byType(ModalLayout)).height;
      await _slowDrag(tester, height * 0.85);
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(find.byType(_Opener), findsOneWidget);
    });

    testWidgets('a trackpad drag past hidden that comes back '
        'up keeps the sheet', (tester) async {
      await _pumpApp(tester, _Opener(body: _tall(400)));
      await _open(tester);
      final height = tester.getSize(find.byType(ModalLayout)).height;
      final point =
          tester.getTopLeft(find.byType(ModalLayout)) + const Offset(40, 24);
      final gesture = await tester.startGesture(
        point,
        kind: PointerDeviceKind.trackpad,
      );
      for (var i = 0; i < 12; i++) {
        await gesture.panZoomUpdate(
          point,
          pan: Offset(0, height * (i + 1) / 10),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(find.byType(ModalLayout), findsOneWidget);
      for (var i = 12; i >= 0; i--) {
        await gesture.panZoomUpdate(point, pan: Offset(0, height * i / 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.panZoomEnd();
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_opener(tester).result, 'none');
    });

    testWidgets('a tap outside a sheet dismisses it with null', (tester) async {
      await _pumpApp(tester, const _Opener(type: ModalLayoutStyle.bottomSheet));
      await _open(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
    });

    testWidgets('Esc dismisses a sheet with null', (tester) async {
      await _pumpApp(
        tester,
        const _Opener(type: ModalLayoutStyle.bottomSheet),
        size: _desktop,
      );
      await _open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(_opener(tester).result, isNull);
    });

    testWidgets('a scrollBody wrapper at its top hands a further '
        'drag down to the sheet', (tester) async {
      await _pumpApp(tester, _Opener(body: _tall(2000)));
      await _open(tester);
      final full = _top(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ModalLayout)),
      );
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(_top(tester) - full, greaterThan(100));
      expect(
        tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byType(ModalLayout),
                matching: find.byType(Scrollable),
              ),
            )
            .position
            .pixels,
        0,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('two body lists on a desktop each drag their '
        'scrollbar when the second takes its own controller', (tester) async {
      final own = ScrollController();
      addTearDown(own.dispose);
      Widget list(String name, {ScrollController? controller}) => Expanded(
        child: ListView.builder(
          controller: controller,
          itemCount: 77,
          itemBuilder: (_, i) => SizedBox(height: 40, child: Text('$name $i')),
        ),
      );
      await _pumpApp(
        tester,
        _Opener(
          scrollBody: false,
          body: RowLayout(
            children: [
              list('Left'),
              list('Right', controller: own),
            ],
          ),
        ),
      );
      await _open(tester);
      for (final name in ['Left', 'Right']) {
        final rect = tester.getRect(
          find.ancestor(
            of: find.text('$name 0'),
            matching: find.byType(Scrollable),
          ),
        );
        final mouse = TestPointer(1, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(mouse.hover(rect.center));
        await tester.sendEventToBinding(mouse.scroll(const Offset(0, 40)));
        await tester.pumpAndSettle();
        await tester.dragFrom(
          Offset(rect.right - 3, rect.top + 20),
          const Offset(0, 40),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('the scrim multiplies a translucent token by '
        'opacity.scrim', (tester) async {
      final translucent = fakeTheme.copyWith(
        color: StratumColorTokens.fromMap({
          ...defaultThemeConfig.color.light,
          'background.default.normal-inverse': const Color(0x80000000),
        }),
      );
      await _pumpApp(tester, const _Opener(), theme: translucent);
      await _open(tester);
      final color = tester.widget<ContainerLayout>(_scrim).style!;
      expect(
        color.backgroundColor!.a,
        closeTo(0x80 / 0xFF * fakeTheme.opacity.scrim, 0.01),
      );
    });

    testWidgets('screen reader: an open sheet reads its built-in label '
        'in the language the app switches to', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, const _Opener());
      await _open(tester);
      expect(find.semantics.byLabel('Sheet'), findsOneWidget);
      await tester.pumpWidget(
        _app(const _Opener(), locale: const Locale('th')),
      );
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('ชีต'), findsOneWidget);
      expect(find.semantics.byLabel('Sheet'), findsNothing);
      handle.dispose();
    });

    group('useRootNavigator', () {
      var tabTaps = 0;
      setUp(() => tabTaps = 0);

      /// A nested navigator showing an opener above a tab bar it does not
      /// cover.
      Widget nested({required bool root}) => ColumnLayout(
        children: [
          Expanded(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => _Opener(useRootNavigator: root),
              ),
            ),
          ),
          TextButton(onPressed: () => tabTaps++, child: const Text('Tab bar')),
        ],
      );

      testWidgets('by default the route covers a tab bar '
          'outside a nested navigator', (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpApp(tester, nested(root: true), size: _desktop);
        await _open(tester);
        expect(find.semantics.byLabel('Tab bar'), findsNothing);
        await tester.tapAt(tester.getCenter(find.text('Tab bar')));
        await tester.pumpAndSettle();
        expect(tabTaps, 0);
        expect(find.byType(ModalLayout), findsNothing);
        handle.dispose();
      });

      testWidgets('useRootNavigator false keeps the route '
          'inside the nearest navigator', (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpApp(tester, nested(root: false), size: _desktop);
        await _open(tester);
        expect(find.semantics.byLabel('Tab bar'), findsOneWidget);
        await tester.tap(find.text('Tab bar'));
        await tester.pumpAndSettle();
        expect(tabTaps, 1);
        expect(find.byType(ModalLayout), findsOneWidget);
        handle.dispose();
      });
    });
  });
}
