import 'dart:async';

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show RenderParagraph, RenderRepaintBoundary;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/accessibility_scenarios.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/sample_text.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_themes.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

const _probeKey = ValueKey('probe');

/// The component every scenario shows: a button that overflows its box when
/// the text grows.
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'probe',
    button: true,
    excludeSemantics: true,
    child: ContainerLayout(
      key: _probeKey,
      style: WidgetStyle(width: 120, height: 40),
      child: const Text(
        'A long probe label that cannot fit',
        maxLines: 1,
        overflow: TextOverflow.clip,
      ),
    ),
  );
}

Widget _probe(BuildContext context) => const _Probe();

class _NoArgs extends StoryArgs<Widget> {
  const _NoArgs();

  @override
  List<Arg?> get list => const [];
}

/// A story that draws its scenarios' scenes and never its own builder.
class _AccessibilityStory extends Story<Widget, _NoArgs> {
  _AccessibilityStory({List<Scenario<Widget, _NoArgs>>? scenarios})
    : super(
        name: StoryNames.accessibility,
        args: const _NoArgs(),
        setup: accessibilitySetup,
        builder: (_, _) => const SizedBox(),
        scenarios: scenarios ?? accessibilityScenarios(build: _probe),
      );
}

Component _page([_AccessibilityStory? story]) => Component(
  name: 'Stub',
  path: 'Foundation',
  stories: [story ?? _AccessibilityStory()],
);

SceneScenario<Widget, _NoArgs> _scenario(String name) =>
    accessibilityScenarios<Widget, _NoArgs>(build: _probe)
        .singleWhere((scenario) => scenario.name == name);

/// A stand-in the measured scenarios draw, so a test finds the scene by type.
class _Stand extends StatelessWidget {
  const _Stand(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Draws [scenario] of a page whose component is [component] in a plain
/// application, one frame after the readout measured.
Future<void> _pumpScene(
  WidgetTester tester,
  String scenario,
  Widget component, {
  List<AccessibilityState> states = const [],
}) async {
  final built = accessibilityScenarios<Widget, _NoArgs>(
    build: (_) => _Stand(component),
    states: states,
  ).singleWhere((s) => s.name == scenario);
  await tester.pumpWidget(MaterialApp(home: Builder(builder: built.scene)));
  await tester.pump();
}

/// Draws [scenario] in a bare application under the default theme, inside a
/// keyed root like the one [accessibilitySetup] draws, one frame after the
/// readout measured.
Future<void> _pumpThemed(
  WidgetTester tester,
  String scenario,
  Widget component, {
  Widget above = const SizedBox(),
  Widget below = const SizedBox(),
  List<GestureAlternative> gestureAlternatives = const [],
}) async {
  final set = await loadDefaultThemeSet();
  final built = accessibilityScenarios<Widget, _NoArgs>(
    build: (_) => _Stand(component),
    gestureAlternatives: gestureAlternatives,
  ).singleWhere((s) => s.name == scenario);
  await tester.pumpWidget(
    MaterialApp(
      home: StratumThemeApplication(
        themes: set,
        themeMode: ThemeMode.light,
        child: Column(
          children: [
            above,
            KeyedSubtree(
              key: accessibilitySceneKey,
              child: Builder(builder: built.scene),
            ),
            below,
          ],
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Opens [scenario] of a stub page whose component is [component] in the
/// whole catalog, under a theme.
Future<void> _openMeasured(
  WidgetTester tester,
  String scenario,
  Widget component, {
  MotionTrigger? motionTrigger,
}) async {
  final page = _page(
    _AccessibilityStory(
      scenarios: accessibilityScenarios<Widget, _NoArgs>(
        build: (_) => _Stand(component),
        motionTrigger: motionTrigger,
      ),
    ),
  );
  await openAccessibilityScenario<_Stand>(
    tester,
    page,
    scenario,
    catalog: [page],
  );
  await tester.pumpAndSettle();
}

StratumColorBorderColorTokens _borderColors(WidgetTester tester) =>
    StratumThemeApplication.of(
      tester.element(find.byKey(accessibilitySceneKey)),
    ).color.border.color;

Widget _target(double size, {String? label}) => Semantics(
  onTap: () {},
  label: label,
  child: SizedBox.square(dimension: size),
);

/// A button whose label is a sibling text, merged up into one node.
Widget _mergedButton() => MergeSemantics(
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        container: true,
        button: true,
        onTap: () {},
        child: const SizedBox.square(dimension: 48),
      ),
      const Text('Add'),
    ],
  ),
);

const _flexKey = ValueKey('flex');
const _fillKey = ValueKey('fill');
const _openedKey = ValueKey('opened');
const _noticeKey = ValueKey('notice');

/// A component that grows and shrinks its own text when tapped, so its
/// layout changes with no rebuild above it.
class _Grow extends StatefulWidget {
  const _Grow();

  @override
  State<_Grow> createState() => _GrowState();
}

class _GrowState extends State<_Grow> {
  var _long = true;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'probe',
    button: true,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: () => setState(() => _long = !_long),
      child: SizedBox(
        key: _probeKey,
        width: 120,
        child: Text(
          _long ? 'A long probe label that cannot fit' : 'Hi',
          maxLines: 1,
          overflow: TextOverflow.clip,
        ),
      ),
    ),
  );
}

/// A component that opens an overlay entry holding a text that overflows.
class _Notice extends StatefulWidget {
  const _Notice();

  @override
  State<_Notice> createState() => _NoticeState();
}

class _NoticeState extends State<_Notice> {
  OverlayEntry? _entry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _entry = OverlayEntry(
        builder: (_) => const Positioned(
          left: 0,
          top: 200,
          width: 120,
          child: Text(
            'A long notice that cannot fit',
            key: _noticeKey,
            maxLines: 1,
          ),
        ),
      );
      Overlay.of(context).insert(_entry!);
    });
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

/// Matches [count] stroked rects painted by a mark layer, each of [color] and
/// [rect] when given, apart from the fills the component under it paints.
PaintPattern _marked({int count = 1, Color? color, Rect? rect}) {
  final pattern = paints;
  for (var i = 0; i < count; i++) {
    pattern.something((method, arguments) {
      if (method != #drawRect) return false;
      final paint = arguments[1] as Paint;
      final drawn = arguments[0] as Rect;
      return paint.style == PaintingStyle.stroke &&
          (color == null || paint.color.toARGB32() == color.toARGB32()) &&
          (rect == null ||
              ((drawn.topLeft - rect.topLeft).distance < 0.01 &&
                  (drawn.bottomRight - rect.bottomRight).distance < 0.01));
    });
  }
  return pattern;
}

/// [global] in the logical px of the open mark layer, which is the stage,
/// whatever scale the stage is drawn at.
Rect _inStage(WidgetTester tester, Rect global) {
  final layer = tester.renderObject<RenderBox>(
    find.byKey(accessibilityMarksKey),
  );
  final toStage = Matrix4.tryInvert(layer.getTransformTo(null))!;
  return MatrixUtils.transformRect(toStage, global);
}

/// A text button with no focus stop whose width follows its constraints.
class _Flowing extends StatelessWidget {
  const _Flowing();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'probe',
    button: true,
    onTap: () {},
    child: const Text('$_wideText, and wraps again at the stage edge'),
  );
}

/// What a stage holds as a layer would change it: the stage's size, the rect
/// of [component] and of each semantics node inside the stage, in the
/// stage's own coordinates, with each node's label, value, actions, and
/// flags.
List<String> _stageView(WidgetTester tester, Finder component) {
  final stage = tester.renderObject<RenderBox>(
    find
        .ancestor(of: component, matching: find.byKey(accessibilityStageKey))
        .first,
  );
  final toStage = Matrix4.tryInvert(stage.getTransformTo(null))!;
  final area = MatrixUtils.transformRect(
    stage.getTransformTo(null),
    Offset.zero & stage.size,
  );
  String local(Rect global) {
    final rect = MatrixUtils.transformRect(toStage, global);
    return [
      rect.left,
      rect.top,
      rect.right,
      rect.bottom,
    ].map((value) => value.toStringAsFixed(1)).join(',');
  }

  final view = [
    'stage ${stage.size}',
    'component ${local(tester.getRect(component))}',
  ];
  void visit(SemanticsNode node, Matrix4 parent) {
    final transform = node.transform;
    final matrix = transform == null ? parent : parent.multiplied(transform);
    final rect = MatrixUtils.transformRect(matrix, node.rect);
    if (!node.isMergedIntoParent &&
        area.inflate(0.5).contains(rect.topLeft) &&
        area.inflate(0.5).contains(rect.bottomRight)) {
      final data = node.getSemanticsData();
      view.add(
        '${data.label}|${data.value}|${data.actions}|'
        '${data.flagsCollection.toStrings().join(',')}|${local(rect)}',
      );
    }
    node.visitChildren((child) {
      visit(child, matrix);
      return true;
    });
  }

  visit(stage.owner!.semanticsOwner!.rootSemanticsNode!, Matrix4.identity());
  return view;
}

/// Checks that the one widget [entry] finds lies wholly inside the stage that
/// holds it.
void _expectOnStage(WidgetTester tester, Finder entry) {
  final stage = tester.getRect(
    find.ancestor(of: entry, matching: find.byKey(accessibilityStageKey)),
  );
  final rect = tester.getRect(entry);
  expect(stage.inflate(0.01).contains(rect.topLeft), isTrue);
  expect(
    stage.inflate(0.01).contains(rect.bottomRight),
    isTrue,
    reason: '$rect lies past the stage $stage',
  );
}

/// The bordered box that holds the stage.
Finder _stageFrame() => find
    .ancestor(
      of: find.byKey(accessibilityStageKey),
      matching: find.byWidgetPredicate(
        (widget) => widget is ContainerLayout && widget.style?.border != null,
      ),
    )
    .first;

/// The weight a text draws with; a text that sets none draws at 400.
int _weightOf(WidgetTester tester, Finder text) =>
    (tester.renderObject<RenderParagraph>(text).text.style?.fontWeight ??
            FontWeight.w400)
        .value;

/// The card that holds the one widget [part] finds.
Element _cardOf(WidgetTester tester, Finder part) => tester.element(
  find.ancestor(of: part, matching: find.byKey(accessibilityCardKey)),
);

/// Whether [node] is the focus scope of an accessibility stage or sits
/// inside one.
bool _focusInStage(FocusNode? node) =>
    node != null &&
    [
      node,
      ...node.ancestors,
    ].any((ancestor) => ancestor.debugLabel == 'accessibility stage');

/// The ratio cells a contrast readout prints, one per text row.
Finder _ratioLines() {
  final ratio = RegExp(r'^\d+\.\d\d:1$');
  return find.byWidgetPredicate(
    (widget) =>
        widget is Text &&
        (ratio.hasMatch(widget.data ?? '') ||
            widget.data == 'Background not solid'),
  );
}

const _targetKey = ValueKey('target');
const _titleKey = ValueKey('title');

/// A text at 4.48:1 on a white fill, whatever the surroundings.
final _grayOnWhite = ContainerLayout(
  style: WidgetStyle(backgroundColor: const Color(0xFFFFFFFF)),
  child: const Text('Hi', style: TextStyle(color: Color(0xFF777777))),
);
const _payKey = ValueKey('pay');
const _wideText = 'A long wide label that wraps';

/// A component whose own tap flips a flag and rebuilds [builder], with no
/// rebuild above it.
class _Flip extends StatefulWidget {
  const _Flip(this.builder);

  final Widget Function(bool on) builder;

  @override
  State<_Flip> createState() => _FlipState();
}

class _FlipState extends State<_Flip> {
  var _on = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    behavior: HitTestBehavior.opaque,
    onTap: () => setState(() => _on = !_on),
    child: widget.builder(_on),
  );
}

/// A target that repaints on every tick of [tick] and never relayouts.
class _Loop extends StatelessWidget {
  const _Loop(this.tick);

  final ValueNotifier<int> tick;

  @override
  Widget build(BuildContext context) => Semantics(
    onTap: () {},
    label: 'Go',
    child: CustomPaint(
      size: const Size.square(48),
      painter: _TickPainter(tick),
    ),
  );
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.tick) : super(repaint: tick);

  final ValueNotifier<int> tick;

  static var paints = 0;

  @override
  void paint(Canvas canvas, Size size) {
    paints++;
    canvas.drawCircle(size.center(Offset.zero), 4.0 + tick.value % 8, Paint());
  }

  @override
  bool shouldRepaint(_TickPainter oldDelegate) => false;
}

/// A component whose width follows its constraints, drawn with no text scale
/// of its own so it is the same at every stage scale.
class _Wide extends StatelessWidget {
  const _Wide();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 120),
    child: Text(
      _wideText,
      style: const TextStyle(fontSize: 14, height: 1.5),
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    ),
  );
}

/// A component that counts how often its State is created.
class _Born extends StatefulWidget {
  const _Born(this.onInit);

  final VoidCallback onInit;

  @override
  State<_Born> createState() => _BornState();
}

class _BornState extends State<_Born> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

/// A 10 by 10 component that opens an overlay entry of 50 by 50 at (200,
/// [top]) when [open] turns true.
class _Opener extends StatefulWidget {
  const _Opener({required this.open, this.top = 300});

  final bool open;
  final double top;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  OverlayEntry? _entry;

  @override
  void didUpdateWidget(_Opener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.open || oldWidget.open) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _entry = OverlayEntry(
        builder: (_) => Positioned(
          left: 200,
          top: widget.top,
          width: 50,
          height: 50,
          child: const ColoredBox(key: _openedKey, color: Color(0xFF123456)),
        ),
      );
      Overlay.of(context).insert(_entry!);
    });
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

/// A 100 by 40 component that grows to 100 by 80, 300 ms after [grow] turns
/// true.
class _Late extends StatefulWidget {
  const _Late({required this.grow});

  final bool grow;

  @override
  State<_Late> createState() => _LateState();
}

class _LateState extends State<_Late> {
  Timer? _timer;
  var _tall = false;

  @override
  void didUpdateWidget(_Late oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.grow || oldWidget.grow) return;
    _timer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _tall = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 100, height: _tall ? 80 : 40);
}

/// A 100 by 40 component that grows to 60 in the frame [grow] turns true,
/// then to 80 two frames later, with one quiet frame between.
class _TwoStep extends StatefulWidget {
  const _TwoStep({required this.grow});

  final bool grow;

  @override
  State<_TwoStep> createState() => _TwoStepState();
}

class _TwoStepState extends State<_TwoStep> {
  var _height = 40.0;

  @override
  void didUpdateWidget(_TwoStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.grow || oldWidget.grow) return;
    _height = 60;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _height = 80);
      });
      WidgetsBinding.instance.scheduleFrame();
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox(width: 100, height: _height);
}

void _forgetCreators(RenderObject node) {
  node.debugCreator = null;
  node.visitChildren(_forgetCreators);
}

/// A decoration the readout cannot reduce to one color.
class _OpaqueDecoration extends Decoration {
  const _OpaqueDecoration();

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _NoPainter();
}

class _NoPainter extends BoxPainter {
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {}
}

class _FillPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(_FillPainter oldDelegate) => false;
}

const _outsideInk = Color(0xFFFF0000);

/// Paints a square that reaches 20 px past the top-left of its own box.
class _OutsidePainter extends CustomPainter {
  const _OutsidePainter();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    const Rect.fromLTWH(-20, -20, 40, 40),
    Paint()..color = _outsideInk,
  );

  @override
  bool shouldRepaint(_OutsidePainter oldDelegate) => false;
}

/// The color of the pixel at [local] in the layer found by [layer], read from
/// what the nearest repaint boundary last drew.
Future<Color> _pixelAt(WidgetTester tester, Finder layer, Offset local) async {
  final box = tester.renderObject<RenderBox>(layer);
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.ancestor(of: layer, matching: find.byType(RepaintBoundary)).first,
  );
  final at = box.localToGlobal(local, ancestor: boundary);
  final image = (await tester.runAsync(boundary.toImage))!;
  final bytes = (await tester.runAsync(image.toByteData))!;
  final index = (at.dy.floor() * image.width + at.dx.floor()) * 4;
  return Color.fromARGB(
    bytes.getUint8(index + 3),
    bytes.getUint8(index),
    bytes.getUint8(index + 1),
    bytes.getUint8(index + 2),
  );
}

void main() {
  test('accessibilityScenarios gives the nine scenario names in order', () {
    final names = [
      for (final s in accessibilityScenarios<Widget, _NoArgs>(build: _probe))
        s.name,
    ];

    expect(names, StoryNames.accessibilityScenarios);
    expect(names, hasLength(9));
  });

  for (final name in StoryNames.accessibilityScenarios) {
    testWidgets('the "$name" scenario draws its own scene under the '
        'accessibility scene key', (tester) async {
      final page = _page();

      await openAccessibilityScenario<_Probe>(
        tester,
        page,
        name,
        catalog: [page],
      );

      expect(
        find.descendant(
          of: find.byKey(accessibilitySceneKey),
          matching: find.byKey(_probeKey),
        ),
        findsWidgets,
      );
    });
  }

  for (final scenario in [
    StoryNames.contrastAndLabels,
    StoryNames.targetSize,
    StoryNames.screenReader,
    StoryNames.keyboardAndFocus,
  ]) {
    testWidgets('the marks and readouts of $scenario keep the stage\'s size, '
        'the component where a layer-free stage draws it, and the stage\'s '
        'semantics as they are', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await _openMeasured(tester, StoryNames.rightToLeft, const _Flowing());
        expect(find.byKey(accessibilityMarksKey), findsNothing);
        final layerFree = _stageView(tester, find.byType(_Flowing).first);
        expect(layerFree, contains(startsWith('probe')));

        await _openMeasured(tester, scenario, const _Flowing());

        expect(find.byKey(accessibilityMarksKey), findsOneWidget);
        expect(_stageView(tester, find.byType(_Flowing)), layerFree);
      } finally {
        handle.dispose();
      }
    });
  }

  testWidgets('the mark layer changes neither the component size nor its '
      'semantics, lets a tap through, and follows a relayout inside the '
      'component', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await _openMeasured(tester, StoryNames.textScale, const _Grow());
      final probe = find.byKey(_probeKey).at(1);
      final layer = find.byKey(accessibilityMarksKey);

      final withMarks = tester.getSize(probe);
      expect(withMarks.width, 120);
      expect(
        tester.getSize(
          find.ancestor(of: layer, matching: find.byKey(accessibilityStageKey)),
        ),
        Size(390, withMarks.height),
      );
      expect(tester.renderObject(layer), _marked());
      expect(
        tester.getSemantics(probe),
        matchesSemantics(label: 'probe', isButton: true),
      );

      await tester.tap(probe);
      await tester.pumpAndSettle();

      expect(find.text('Hi'), findsOneWidget);
      expect(tester.renderObject(layer), isNot(_marked()));
      expect(tester.getSize(probe), withMarks);
      expect(
        tester.getSemantics(probe),
        matchesSemantics(label: 'probe', isButton: true),
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets('a stage is 390 wide and as tall as its component', (
    tester,
  ) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      const SizedBox(width: 100, height: 120),
    );

    expect(
      tester.getSize(find.byKey(accessibilityStageKey)),
      const Size(390, 120),
    );
  });

  testWidgets('a stage stops at 480 and gives content that fills its parent '
      '480', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      ContainerLayout(
        key: _fillKey,
        style: WidgetStyle(height: double.infinity),
      ),
    );

    expect(
      tester.getSize(find.byKey(accessibilityStageKey)),
      const Size(390, 480),
    );
    expect(tester.getSize(find.byKey(_fillKey)).height, 480);
  });

  testWidgets('a stage keeps 12 px between its border and the component on '
      'every side while the component stays 390 wide', (tester) async {
    await _pumpThemed(
      tester,
      StoryNames.contrastAndLabels,
      const SizedBox(width: 100, height: 120),
    );

    final stage = tester.getRect(find.byKey(accessibilityStageKey));
    final frame = tester.getRect(_stageFrame());
    final border = StratumThemeApplication.of(
      tester.element(find.byKey(accessibilityCardKey)),
    ).border.sm;
    expect(stage.size, const Size(390, 120));
    expect(stage.left - frame.left, border + 12);
    expect(stage.top - frame.top, border + 12);
    expect(frame.right - stage.right, border + 12);
    expect(frame.bottom - stage.bottom, border + 12);
  });

  testWidgets('a stage shows what a component paints within its padding and '
      'cuts it at the stage border', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      const SizedBox(
        width: 100,
        height: 120,
        child: CustomPaint(painter: _OutsidePainter()),
      ),
    );
    final frame = _stageFrame();
    final corner =
        tester.getTopLeft(find.byKey(accessibilityStageKey)) -
        tester.getTopLeft(frame);

    expect(
      await _pixelAt(tester, frame, corner + const Offset(-6, -6)),
      _outsideInk,
    );
    expect(
      await _pixelAt(tester, frame, corner + const Offset(-16, -16)),
      isNot(_outsideInk),
    );
  });

  testWidgets('the card title draws at a size the default theme defines', (
    tester,
  ) async {
    await _pumpThemed(tester, StoryNames.contrastAndLabels, const Text('Hi'));

    final card = tester.element(find.byKey(accessibilityCardKey));
    expect(
      tester.widget<Text>(find.text('Text contrast and tap labels')).style,
      StratumTextStyle.header.s18.build(card),
    );
  });

  testWidgets('each case shows a title, a muted description, the bordered '
      'stage, then its readout', (tester) async {
    await _pumpThemed(
      tester,
      StoryNames.contrastAndLabels,
      const Text('Hi', style: TextStyle(color: Color(0xFF777777))),
    );
    final title = find.text('Text contrast and tap labels');
    final description = find.text(
      "Each text's contrast ratio against its background. A red outline "
      'marks a tap target with no label.',
    );
    final stage = find.byKey(accessibilityStageKey);
    final readout = _ratioLines();

    for (final part in [title, description, stage, readout]) {
      expect(_cardOf(tester, part), _cardOf(tester, stage));
    }
    expect(
      tester.getRect(title).bottom,
      lessThanOrEqualTo(tester.getRect(description).top),
    );
    expect(
      tester.getRect(description).bottom,
      lessThanOrEqualTo(tester.getRect(stage).top),
    );
    expect(
      tester.getRect(stage).bottom,
      lessThanOrEqualTo(tester.getRect(readout).top),
    );
    final card = tester.element(find.byKey(accessibilityCardKey));
    expect(
      tester.widget<Text>(description).style,
      StratumTextStyle.body.s12.colorTertiary.build(card),
    );
    final theme = StratumThemeApplication.of(card);
    final frame = tester.widget<ContainerLayout>(
      find
          .ancestor(
            of: stage,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is ContainerLayout && widget.style?.border != null,
            ),
          )
          .first,
    );
    expect(
      frame.style?.border,
      Border.all(
        color: theme.color.border.defaults.normal,
        width: theme.border.sm,
      ),
    );
  });

  testWidgets('the Escape exit and gesture alternatives sit in the Keyboard '
      'and focus card under its stage', (tester) async {
    await _pumpThemed(
      tester,
      StoryNames.keyboardAndFocus,
      const SizedBox.square(dimension: 48),
      gestureAlternatives: const [
        GestureAlternative(
          gesture: SampleText(th: 'ปัด', en: 'Swipe'),
          alternative: SampleText(th: 'กดปุ่มปิด', en: 'Press the close key'),
        ),
      ],
    );
    final stage = find.byKey(accessibilityStageKey);

    for (final line in [
      find.text('Escape leaves the stage'),
      find.text('Swipe: Press the close key'),
    ]) {
      expect(_cardOf(tester, line), _cardOf(tester, stage));
      expect(
        tester.getRect(line).top,
        greaterThanOrEqualTo(tester.getRect(stage).bottom),
      );
    }
  });

  testWidgets('the Reduced motion values sit in its card under the stage', (
    tester,
  ) async {
    await _openMeasured(
      tester,
      StoryNames.reducedMotion,
      const SizedBox(),
      motionTrigger: MotionTrigger(
        label: const SampleText(th: 'กด', en: 'Press'),
        build: (context, triggered) =>
            const _Stand(SizedBox(width: 100, height: 40)),
      ),
    );
    await tester.tap(find.text('Press'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final stage = find.byKey(accessibilityStageKey);

    for (final line in [
      find.text('First frame: moved 0 px, width 0 px, height 0 px'),
      find.text('Frames changing: 0'),
      find.text('Settled: moved 0 px, width 0 px, height 0 px'),
      find.text('Frames repainted: 0'),
    ]) {
      expect(_cardOf(tester, line), _cardOf(tester, stage));
      expect(
        tester.getRect(line).top,
        greaterThanOrEqualTo(tester.getRect(stage).bottom),
      );
    }
  });

  testWidgets('Text scale outlines a text that overflows at 200% with its own '
      'rect and nothing at 100%', (tester) async {
    await _openMeasured(tester, StoryNames.textScale, const _Probe());

    final text = find.descendant(
      of: find.byType(_Stand).last,
      matching: find.byType(RichText),
    );
    expect(
      tester.renderObject(find.byKey(accessibilityMarksKey)),
      _marked(rect: _inStage(tester, tester.getRect(text)), count: 1),
    );
    expect(find.byKey(accessibilityMarksKey), findsOneWidget);
  });

  testWidgets('Text scale outlines a flex whose children run past it with its '
      'own rect', (tester) async {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      if (!details.exceptionAsString().contains('overflowed')) {
        previous?.call(details);
      }
    };
    addTearDown(() => FlutterError.onError = previous);
    await _openMeasured(
      tester,
      StoryNames.textScale,
      SizedBox(
        width: 120,
        child: Row(
          key: _flexKey,
          children: const [
            SizedBox(width: 100, height: 20),
            SizedBox(width: 100, height: 20),
          ],
        ),
      ),
    );

    expect(
      tester.renderObject(find.byKey(accessibilityMarksKey)),
      _marked(
        rect: _inStage(tester, tester.getRect(find.byKey(_flexKey).last)),
        count: 1,
      ),
    );
  });

  testWidgets('Text scale draws no mark for a component that fits at '
      '200%', (tester) async {
    await _openMeasured(
      tester,
      StoryNames.textScale,
      const SizedBox(
        width: 120,
        child: Row(children: [SizedBox(width: 20, height: 20), Text('Hi')]),
      ),
    );

    expect(
      tester.renderObject(find.byKey(accessibilityMarksKey)),
      isNot(_marked()),
    );
  });

  testWidgets('Text scale outlines text in an overlay entry the component '
      'opens', (tester) async {
    await _openMeasured(tester, StoryNames.textScale, const _Notice());

    _expectOnStage(tester, find.byKey(_noticeKey).last);
    expect(
      tester.renderObject(find.byKey(accessibilityMarksKey)),
      _marked(
        rect: _inStage(tester, tester.getRect(find.byKey(_noticeKey).last)),
        count: 1,
      ),
    );
  });

  testWidgets('Text scale shows the component at scale 1 and at scale 2 side '
      'by side', (tester) async {
    final page = _page();
    await openAccessibilityScenario<_Probe>(
      tester,
      page,
      StoryNames.textScale,
      catalog: [page],
    );

    final probes = find.byType(_Probe);
    expect(probes, findsNWidgets(2));
    expect(
      MediaQuery.textScalerOf(tester.element(probes.at(0))),
      const TextScaler.linear(1),
    );
    expect(
      MediaQuery.textScalerOf(tester.element(probes.at(1))),
      const TextScaler.linear(2),
    );
  });

  testWidgets('Right to left shows the component left to right and right to '
      'left side by side', (tester) async {
    final page = _page();
    await openAccessibilityScenario<_Probe>(
      tester,
      page,
      StoryNames.rightToLeft,
      catalog: [page],
    );

    final probes = find.byType(_Probe);
    expect(probes, findsNWidgets(2));
    expect(Directionality.of(tester.element(probes.at(0))), TextDirection.ltr);
    expect(Directionality.of(tester.element(probes.at(1))), TextDirection.rtl);
  });

  testWidgets('Every theme shows the component once per bundled theme and '
      'mode', (tester) async {
    final set = await loadDefaultThemeSet();
    final themes = catalogThemes({'default': set, 'other': set});
    final scenario = _scenario(StoryNames.everyTheme);

    await tester.pumpWidget(
      MaterialApp(
        home: CatalogThemesScope(
          themes: themes,
          child: Builder(builder: scenario.scene),
        ),
      ),
    );

    for (final key in themes.keys) {
      expect(find.text(key), findsOneWidget);
    }
    final probes = find.byType(_Probe);
    expect(probes, findsNWidgets(4));
    expect(StratumThemeApplication.of(tester.element(probes.at(0))), set.light);
    expect(StratumThemeApplication.of(tester.element(probes.at(1))), set.dark);
  });

  testWidgets('Every theme with no theme list above shows the ambient theme '
      'alone', (tester) async {
    final scenario = _scenario(StoryNames.everyTheme);

    await tester.pumpWidget(
      MaterialApp(home: Builder(builder: scenario.scene)),
    );

    expect(find.byType(_Probe), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Every theme with an empty theme list shows the ambient theme '
      'alone', (tester) async {
    final scenario = _scenario(StoryNames.everyTheme);

    await tester.pumpWidget(
      MaterialApp(
        home: CatalogThemesScope(
          themes: const {},
          child: Builder(builder: scenario.scene),
        ),
      ),
    );

    expect(find.byType(_Probe), findsOneWidget);
  });

  testWidgets('accessibilitySetup throws a state error for a story with no '
      'scene scenario', (tester) async {
    final story = _AccessibilityStory(scenarios: [Scenario(name: 'Plain')]);
    _page(story);

    await tester.pumpWidget(
      Builder(
        builder: (context) =>
            story.scenarios.first.buildWithConfig(context, const Config()),
      ),
    );

    expect(tester.takeException(), isA<StateError>());
  });

  testWidgets('Contrast and labels prints each text\'s ratio against its '
      'painted fill', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      ContainerLayout(
        style: WidgetStyle(backgroundColor: const Color(0xFFFFFFFF)),
        child: const Text('A', style: TextStyle(color: Color(0xFF777777))),
      ),
    );

    expect(find.text('4.48:1'), findsOneWidget);
  });

  testWidgets('Contrast and labels marks a tap target with no semantics '
      'label', (tester) async {
    const icon = Icon(IconData(0xe047));
    await _openMeasured(
      tester,
      StoryNames.contrastAndLabels,
      StratumInkWell(onTap: () {}, child: icon),
    );
    final marks = find.byKey(accessibilityMarksKey);
    final inkWell = find.byType(StratumInkWell);

    expect(
      tester.renderObject(marks),
      _marked(
        rect: _inStage(tester, tester.getRect(inkWell)),
        color: _borderColors(tester).negative,
      ),
    );
    expect(tester.renderObject(marks), isNot(_marked(count: 2)));

    await _openMeasured(
      tester,
      StoryNames.contrastAndLabels,
      StratumInkWell(
        onTap: () {},
        semantics: const SemanticsProperties(label: 'Add'),
        child: icon,
      ),
    );

    expect(tester.renderObject(marks), isNot(_marked()));
  });

  testWidgets('Contrast and labels marks no tap target whose label merges up '
      'from a child', (tester) async {
    await _openMeasured(tester, StoryNames.contrastAndLabels, _mergedButton());

    expect(
      tester.renderObject(find.byKey(accessibilityMarksKey)),
      isNot(_marked()),
    );
  });

  testWidgets(
    'Contrast and labels prints the ratio against a ColoredBox fill',
    (tester) async {
      await _pumpScene(
        tester,
        StoryNames.contrastAndLabels,
        const ColoredBox(
          color: Color(0xFF000000),
          child: Text('A', style: TextStyle(color: Color(0xFFFFFFFF))),
        ),
      );

      expect(find.text('21.00:1'), findsOneWidget);
    },
  );

  testWidgets('Contrast and labels prints a line when text sits under a '
      'translucent layer', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      const Opacity(
        opacity: 0.5,
        child: Text('A', style: TextStyle(color: Color(0xFF777777))),
      ),
    );

    expect(find.text('Background not solid'), findsOneWidget);
  });

  testWidgets('Contrast and labels prints a line when the component draws no '
      'text', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      const SizedBox(width: 40, height: 40),
    );

    expect(find.text('This component draws no text'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Contrast and labels reads an icon glyph as no text', (
    tester,
  ) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      const Icon(IconData(0xe047)),
    );

    expect(find.text('This component draws no text'), findsOneWidget);
    expect(_ratioLines(), findsNothing);
  });

  testWidgets('Contrast and labels prints one row for a text beside an '
      'icon', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      ContainerLayout(
        style: WidgetStyle(backgroundColor: const Color(0xFFFFFFFF)),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(IconData(0xe047)),
            Text('A', style: TextStyle(color: Color(0xFF777777))),
          ],
        ),
      ),
    );

    expect(_ratioLines(), findsOneWidget);
    expect(find.text('4.48:1'), findsOneWidget);
  });

  testWidgets('Every theme prints a row for a text beside an icon and none '
      'for the icon glyph', (tester) async {
    final set = await loadDefaultThemeSet();
    final scenario = accessibilityScenarios<Widget, _NoArgs>(
      build: (_) => const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(IconData(0xe047)),
          Text('A', style: TextStyle(color: Color(0xFF777777))),
        ],
      ),
    ).singleWhere((s) => s.name == StoryNames.everyTheme);

    await tester.pumpWidget(
      MaterialApp(
        home: CatalogThemesScope(
          themes: catalogThemes({'default': set}),
          child: Builder(builder: scenario.scene),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(accessibilityMarksKey), findsWidgets);
    expect(
      _ratioLines(),
      findsNWidgets(find.byKey(accessibilityMarksKey).evaluate().length),
      reason: 'one row per stage: the text, never the glyph',
    );
  });

  for (final (name, component) in [
    (
      'an IndexedStack shows',
      const IndexedStack(
        children: [
          Text('A', style: TextStyle(color: Color(0xFF777777))),
          Text('B', style: TextStyle(color: Color(0xFF777777))),
        ],
      ),
    ),
    (
      'a list view shows in its viewport',
      SizedBox(
        width: 200,
        height: 40,
        child: ListView(
          children: const [
            Text('A', style: TextStyle(color: Color(0xFF777777))),
            SizedBox(height: 100),
            Text('B', style: TextStyle(color: Color(0xFF777777))),
          ],
        ),
      ),
    ),
  ]) {
    testWidgets('Contrast and labels reads only the text $name', (
      tester,
    ) async {
      await _pumpScene(
        tester,
        StoryNames.contrastAndLabels,
        ContainerLayout(
          style: WidgetStyle(backgroundColor: const Color(0xFFFFFFFF)),
          child: component,
        ),
      );

      expect(find.text('A'), findsWidgets);
      expect(_ratioLines(), findsOneWidget);
    });
  }

  testWidgets('Text scale outlines a text that runs past its width with no '
      'wrap at 200%', (tester) async {
    await _openMeasured(
      tester,
      StoryNames.textScale,
      const SizedBox(
        width: 60,
        child: Text('A label too wide', softWrap: false),
      ),
    );

    final text = find.descendant(
      of: find.byType(_Stand).last,
      matching: find.byType(RichText),
    );
    expect(
      tester.renderObject(find.byKey(accessibilityMarksKey)),
      _marked(rect: _inStage(tester, tester.getRect(text)), count: 1),
    );
  });

  testWidgets('Contrast and labels prints a line when the background is not '
      'solid', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      ContainerLayout(
        style: WidgetStyle(
          backgroundGradient: const LinearGradient(
            colors: [Color(0xFF000000), Color(0xFFFFFFFF)],
          ),
        ),
        child: const Text('A', style: TextStyle(color: Color(0xFF777777))),
      ),
    );

    expect(find.text('Background not solid'), findsOneWidget);
  });

  testWidgets('Target size outlines each target with its size and marks one '
      'below the minimum red', (tester) async {
    await _openMeasured(tester, StoryNames.targetSize, _target(20));

    expect(find.text('20 × 20 px'), findsOneWidget);
    expect(
      tester.renderObject(find.byKey(accessibilityMarksKey)),
      _marked(color: _borderColors(tester).negative),
    );
  });

  testWidgets('Target size reads a target in logical px on a stage below the '
      'top of a view of any pixel ratio', (tester) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpThemed(
      tester,
      StoryNames.targetSize,
      _target(20, label: 'Add'),
      above: const SizedBox(height: 100),
    );

    expect(find.text('20 × 20 px'), findsOneWidget);
    expect(
      tester.renderObject(find.byKey(accessibilityMarksKey)),
      _marked(
        rect: _inStage(tester, tester.getRect(find.byType(_Stand))),
        color: _borderColors(tester).negative,
      ),
    );
  });

  for (final (platform, size, marked) in [
    (TargetPlatform.android, 40.0, true),
    (TargetPlatform.iOS, 46.0, false),
  ]) {
    testWidgets('Target size marks a target below the platform size amber '
        '(${marked ? 'marked' : 'unmarked'} on $platform)', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await _openMeasured(tester, StoryNames.targetSize, _target(size));

      final amber = _borderColors(tester).warning;
      final marks = tester.renderObject(find.byKey(accessibilityMarksKey));
      final amberMark = _marked(color: amber);
      expect(marks, marked ? amberMark : isNot(amberMark));
      expect(marks, _marked());
    });
  }

  testWidgets('Screen reader lists each node\'s role, label, value, and state '
      'flags', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.screenReader,
      Semantics(
        button: true,
        enabled: false,
        label: 'Pay',
        value: '฿1,250',
        child: const SizedBox.square(dimension: 48),
      ),
    );

    expect(find.text('button'), findsOneWidget);
    expect(find.text('Pay'), findsOneWidget);
    expect(find.text('฿1,250'), findsOneWidget);
    expect(find.text('disabled'), findsOneWidget);
  });

  testWidgets('Target size prints a line when the component has no tap '
      'target', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.targetSize,
      const SizedBox.square(dimension: 40),
    );

    expect(find.text('No tap targets'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Target size lists a target whose label merges up once', (
    tester,
  ) async {
    await _openMeasured(tester, StoryNames.targetSize, _mergedButton());

    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsNothing);
  });

  for (final (platform, size) in [
    (TargetPlatform.android, 24.0),
    (TargetPlatform.android, 48.0),
    (TargetPlatform.iOS, 44.0),
  ]) {
    testWidgets('Target size marks a $size px target on exactly the floor '
        'only above it ($platform)', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await _openMeasured(tester, StoryNames.targetSize, _target(size));

      final colors = _borderColors(tester);
      final marks = tester.renderObject(find.byKey(accessibilityMarksKey));
      expect(find.text('${size.round()} × ${size.round()} px'), findsOneWidget);
      expect(marks, isNot(_marked(color: colors.negative)));
      if (size >= 44) expect(marks, isNot(_marked(color: colors.warning)));
    });
  }

  testWidgets('Screen reader prints a line when the component has no '
      'semantics node', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.screenReader,
      const SizedBox.square(dimension: 40),
    );

    expect(find.text('No semantics nodes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Screen reader lists a node whose label merges up once', (
    tester,
  ) async {
    await _pumpScene(tester, StoryNames.screenReader, _mergedButton());

    expect(find.text('button'), findsOneWidget);
  });

  testWidgets('the readout is a table with an outer border and a line between '
      'every row and column, its header row on a tinted surface', (
    tester,
  ) async {
    await _pumpThemed(
      tester,
      StoryNames.contrastAndLabels,
      const Text('Hi', style: TextStyle(color: Color(0xFF777777))),
    );

    final theme = StratumThemeApplication.of(
      tester.element(find.byKey(accessibilityCardKey)),
    );
    final table = tester.widget<Table>(find.byType(Table));
    expect(
      table.border,
      TableBorder.all(
        color: theme.color.border.defaults.normal,
        width: theme.border.sm,
      ),
    );
    expect(table.children, hasLength(2));
    final header = table.children.first.decoration as BoxDecoration;
    expect(header.color, theme.color.background.defaults.surface);
    expect(table.children.last.decoration, isNull);
  });

  testWidgets('the readout header row is bold and a body cell is regular', (
    tester,
  ) async {
    await _pumpThemed(tester, StoryNames.contrastAndLabels, _grayOnWhite);

    final header = _weightOf(tester, find.text('Contrast ratio'));
    final body = _weightOf(tester, find.text('4.48:1'));
    expect(header, greaterThanOrEqualTo(600));
    expect(body, lessThan(600));
  });

  testWidgets('the readout shows a dash in an empty cell', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.screenReader,
      Semantics(
        button: true,
        label: 'Pay',
        onTap: () {},
        child: const SizedBox.square(dimension: 48),
      ),
    );

    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('Pay'), findsOneWidget);
  });

  testWidgets('the readout keeps a long label wrapped inside its row', (
    tester,
  ) async {
    await _pumpScene(
      tester,
      StoryNames.screenReader,
      Semantics(
        button: true,
        label: List.filled(12, 'A long label').join(' '),
        onTap: () {},
        child: const SizedBox.square(dimension: 48),
      ),
    );

    final table = find.byType(Table);
    final label = find.descendant(
      of: table,
      matching: find.textContaining('A long label'),
    );
    final role = find.descendant(of: table, matching: find.text('button'));
    expect(tester.widget<Table>(table).children, hasLength(2));
    expect(
      tester.getSize(label).height,
      greaterThan(tester.getSize(role).height * 1.5),
    );
    expect(
      tester.getRect(table).contains(tester.getRect(label).bottomRight),
      isTrue,
    );
    expect(tester.getTopLeft(label).dy, tester.getTopLeft(role).dy);
  });

  testWidgets('Screen reader numbers each node in a # column that matches the '
      'number painted on the node, and names a node with no role text', (
    tester,
  ) async {
    await _pumpScene(
      tester,
      StoryNames.screenReader,
      Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: 'Title',
              child: const SizedBox(key: _titleKey, width: 100, height: 20),
            ),
            Semantics(
              button: true,
              label: 'Pay',
              onTap: () {},
              child: const SizedBox(key: _payKey, width: 100, height: 48),
            ),
          ],
        ),
      ),
    );

    final table = find.byType(Table);
    Finder cell(String text) =>
        find.descendant(of: table, matching: find.text(text));
    expect(cell('#'), findsOneWidget);
    expect(cell('text'), findsOneWidget);
    expect(cell('button'), findsOneWidget);
    for (final (number, label, key) in [
      ('1', 'Title', _titleKey),
      ('2', 'Pay', _payKey),
    ]) {
      expect(
        tester.getTopLeft(cell(number)).dy,
        tester.getTopLeft(cell(label)).dy,
      );
      expect(
        tester.getTopLeft(cell(number)).dx,
        lessThan(tester.getTopLeft(cell(label)).dx),
      );
      final badge = tester.getRect(
        find
            .ancestor(
              of: find.descendant(
                of: find.byKey(accessibilityStageKey),
                matching: find.text(number),
              ),
              matching: find.byType(ContainerLayout),
            )
            .first,
      );
      final node = tester.getRect(find.byKey(key));
      expect(badge.left, node.left, reason: 'node $number');
      expect(badge.top, lessThanOrEqualTo(node.top), reason: 'node $number');
    }
  });

  testWidgets('Screen reader paints one badge for nodes that share a top-left '
      'corner, reading each of their numbers', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.screenReader,
      Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: 'Group',
          child: Semantics(
            button: true,
            label: 'Pay',
            onTap: () {},
            child: const SizedBox(width: 100, height: 20),
          ),
        ),
      ),
    );

    final table = find.byType(Table);
    final stage = find.byKey(accessibilityStageKey);
    expect(
      find.descendant(of: table, matching: find.text('1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: table, matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: stage, matching: find.text('1, 2')),
      findsOneWidget,
    );
    expect(find.descendant(of: stage, matching: find.text('1')), findsNothing);
    expect(find.descendant(of: stage, matching: find.text('2')), findsNothing);
  });

  for (final (gap, labels) in [
    (8.0, ['1, 2']),
    (100.0, ['1', '2']),
  ]) {
    testWidgets('Screen reader paints ${labels.length} badge(s) for two nodes '
        'at the same top $gap px apart', (tester) async {
      await _pumpScene(
        tester,
        StoryNames.screenReader,
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: 'A',
                child: SizedBox(width: gap, height: 20),
              ),
              Semantics(
                label: 'B',
                child: const SizedBox(width: 20, height: 20),
              ),
            ],
          ),
        ),
      );

      final stage = find.byKey(accessibilityStageKey);
      final badges = find.descendant(
        of: stage,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Text && RegExp(r'^\d+(, \d+)*$').hasMatch(widget.data!),
        ),
      );
      expect(badges, findsNWidgets(labels.length));
      for (final label in labels) {
        expect(
          find.descendant(of: stage, matching: find.text(label)),
          findsOneWidget,
        );
      }
    });
  }

  testWidgets('Target size outlines a target with its own rect inside the '
      'padded stage', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.targetSize,
      Padding(
        padding: const EdgeInsets.only(left: 30, top: 10),
        child: Semantics(
          onTap: () {},
          label: 'Add',
          child: const SizedBox(key: _targetKey, width: 20, height: 20),
        ),
      ),
    );

    final target = tester.getRect(find.byKey(_targetKey));
    final stage = tester.getTopLeft(find.byKey(accessibilityStageKey));
    expect(target.topLeft - stage, const Offset(30, 10));
    expect(
      tester.renderObject(find.byKey(accessibilityMarksKey)),
      _marked(rect: const Rect.fromLTWH(30, 10, 20, 20)),
    );
  });

  testWidgets('an Every theme stage paints its own background in the 12 px '
      'band around the component', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final set = await loadDefaultThemeSet();
    final themes = catalogThemes({'default': set});
    final scenario = accessibilityScenarios<Widget, _NoArgs>(
      build: (_) => const SizedBox(width: 100, height: 40),
    ).singleWhere((s) => s.name == StoryNames.everyTheme);
    await tester.pumpWidget(
      MaterialApp(
        home: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: CatalogThemesScope(
            themes: themes,
            child: Builder(builder: scenario.scene),
          ),
        ),
      ),
    );
    await tester.pump();

    final dark = find.byKey(accessibilityStageKey).at(1);
    final background = StratumThemeApplication.of(tester.element(dark))
        .color
        .background
        .defaults
        .normal;
    expect(background, isNot(const Color(0xFFFFFFFF)));
    for (final band in const [
      Offset(-6, 20),
      Offset(396, 20),
      Offset(200, -6),
      Offset(200, 46),
    ]) {
      final pixel = await _pixelAt(tester, dark, band);
      expect(pixel.toARGB32(), background.toARGB32(), reason: '$band');
    }
  });

  for (final scenario in [
    StoryNames.contrastAndLabels,
    StoryNames.targetSize,
    StoryNames.screenReader,
  ]) {
    testWidgets('$scenario releases semantics when the scenario closes', (
      tester,
    ) async {
      final binding = SemanticsBinding.instance;
      final before = binding.debugOutstandingSemanticsHandles;

      await _pumpScene(tester, scenario, const SizedBox());

      expect(binding.debugOutstandingSemanticsHandles, before + 1);

      await tester.pumpWidget(const SizedBox());

      expect(binding.debugOutstandingSemanticsHandles, before);
    });
  }

  testWidgets('Switching between scenarios that read semantics keeps one '
      'handle', (tester) async {
    final binding = SemanticsBinding.instance;
    final before = binding.debugOutstandingSemanticsHandles;
    final scenarios = accessibilityScenarios<Widget, _NoArgs>(
      build: (_) => const SizedBox(),
    );
    WidgetBuilder scene(String name) =>
        scenarios.singleWhere((s) => s.name == name).scene;

    for (final name in [
      StoryNames.contrastAndLabels,
      StoryNames.targetSize,
      StoryNames.screenReader,
      StoryNames.contrastAndLabels,
    ]) {
      await tester.pumpWidget(MaterialApp(home: Builder(builder: scene(name))));
      await tester.pump();

      expect(
        binding.debugOutstandingSemanticsHandles,
        before + 1,
        reason: name,
      );
    }

    await tester.pumpWidget(const SizedBox());

    expect(binding.debugOutstandingSemanticsHandles, before);
  });

  testWidgets('Every theme prints the text ratios under each stage', (
    tester,
  ) async {
    final set = await loadDefaultThemeSet();
    final themes = catalogThemes({'default': set});
    expect(themes, hasLength(2));
    final scenario = accessibilityScenarios<Widget, _NoArgs>(
      build: (_) => const Text('A'),
    ).singleWhere((s) => s.name == StoryNames.everyTheme);

    await tester.pumpWidget(
      MaterialApp(
        home: CatalogThemesScope(
          themes: themes,
          child: Builder(builder: scenario.scene),
        ),
      ),
    );
    await tester.pump();

    final ratio = RegExp(r'^\d+\.\d\d:1$');
    expect(
      find.byWidgetPredicate((w) => w is Text && ratio.hasMatch(w.data ?? '')),
      findsNWidgets(themes.length),
    );
  });

  testWidgets('Screen reader rows follow the component\'s own setState', (
    tester,
  ) async {
    await _openMeasured(
      tester,
      StoryNames.screenReader,
      _Flip(
        (on) => Semantics(
          label: 'Agree',
          checked: on,
          child: const SizedBox.square(dimension: 48),
        ),
      ),
    );
    expect(find.text('unchecked'), findsOneWidget);

    await tester.tap(find.byType(_Flip));
    await tester.pumpAndSettle();

    expect(find.text('checked'), findsOneWidget);
    expect(find.text('unchecked'), findsNothing);
  });

  testWidgets('Target size mark follows the component\'s own setState that '
      'resizes its target', (tester) async {
    await _openMeasured(
      tester,
      StoryNames.targetSize,
      _Flip(
        (on) => Semantics(
          onTap: () {},
          label: 'Add',
          child: SizedBox.square(dimension: on ? 60 : 20),
        ),
      ),
    );
    final layer = find.byKey(accessibilityMarksKey);
    final colors = _borderColors(tester);
    expect(tester.renderObject(layer), _marked(color: colors.negative));

    await tester.tap(find.byType(_Flip));
    await tester.pumpAndSettle();

    expect(tester.renderObject(layer), _marked(color: colors.brand));
    expect(tester.renderObject(layer), isNot(_marked(color: colors.negative)));
    expect(find.text('60 × 60 px'), findsOneWidget);
  });

  testWidgets('Contrast and labels mark follows a label that only the '
      'semantics tree shows', (tester) async {
    await _openMeasured(
      tester,
      StoryNames.contrastAndLabels,
      _Flip(
        (on) => Semantics(
          onTap: () {},
          label: on ? 'Add' : null,
          child: const SizedBox.square(dimension: 48),
        ),
      ),
    );
    final layer = find.byKey(accessibilityMarksKey);
    expect(tester.renderObject(layer), _marked());

    await tester.tap(find.byType(_Flip));
    await tester.pumpAndSettle();

    expect(tester.renderObject(layer), isNot(_marked()));
  });

  for (final (name, fill) in [
    (
      'a decorated box',
      (Widget child) => ContainerLayout(
        style: WidgetStyle(backgroundColor: const Color(0xFFFFFFFF)),
        child: child,
      ),
    ),
    (
      'a ColoredBox with no creator recorded',
      (Widget child) =>
          ColoredBox(color: const Color(0xFFFFFFFF), child: child),
    ),
  ]) {
    testWidgets('Contrast and labels ratio follows a text color the component '
        'changes by itself on $name', (tester) async {
      await _openMeasured(
        tester,
        StoryNames.contrastAndLabels,
        _Flip(
          (on) => fill(
            Text(
              'A',
              style: TextStyle(
                color: on ? const Color(0xFF000000) : const Color(0xFF777777),
              ),
            ),
          ),
        ),
      );
      _forgetCreators(tester.renderObject(find.byType(_Flip)));
      expect(find.text('4.48:1'), findsOneWidget);

      await tester.tap(find.byType(_Flip));
      await tester.pumpAndSettle();

      expect(find.text('21.00:1'), findsOneWidget);
      expect(find.text('Background not solid'), findsNothing);
    });
  }

  testWidgets('Target size walks no semantics under a paint-only loop', (
    tester,
  ) async {
    final tick = ValueNotifier(0);
    addTearDown(tick.dispose);
    await _openMeasured(tester, StoryNames.targetSize, _Loop(tick));
    final walks = accessibilitySemanticsWalks;
    final paints = _TickPainter.paints;

    for (var i = 0; i < 60; i++) {
      tick.value++;
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(_TickPainter.paints - paints, greaterThanOrEqualTo(60));
    expect(accessibilitySemanticsWalks, walks);
    expect(tester.renderObject(find.byKey(accessibilityMarksKey)), _marked());
  });

  testWidgets('Target size mark follows a target that moves', (tester) async {
    await _openMeasured(
      tester,
      StoryNames.targetSize,
      _Flip(
        (on) => Transform.translate(
          offset: Offset(on ? 100 : 0, 0),
          child: Semantics(
            onTap: () {},
            label: 'Go',
            child: const SizedBox.square(key: _targetKey, dimension: 48),
          ),
        ),
      ),
    );
    final layer = find.byKey(accessibilityMarksKey);
    final first = _inStage(tester, tester.getRect(find.byKey(_targetKey)));
    expect(tester.renderObject(layer), _marked(rect: first));

    await tester.tap(find.byType(_Flip));
    await tester.pumpAndSettle();

    final moved = _inStage(tester, tester.getRect(find.byKey(_targetKey)));
    expect(moved, isNot(first));
    expect(tester.renderObject(layer), _marked(rect: moved));
    expect(tester.renderObject(layer), isNot(_marked(rect: first)));
  });

  testWidgets('Screen reader listens to semantics only while it is open', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await _openMeasured(
        tester,
        StoryNames.screenReader,
        const SizedBox.square(dimension: 48),
      );
      final owner = tester
          .renderObject(find.byType(_Stand))
          .owner!
          .semanticsOwner!;
      // ignore: invalid_use_of_protected_member, a leaked listener shows nowhere else
      expect(owner.hasListeners, isTrue);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        Semantics(
          label: 'a',
          textDirection: TextDirection.ltr,
          child: const SizedBox(),
        ),
      );

      // ignore: invalid_use_of_protected_member, a leaked listener shows nowhere else
      expect(owner.hasListeners, isFalse);
      expect(tester.takeException(), isNull);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('the mark layer keeps the size and semantics of a component of '
      'flexible width that a layer-free stage draws', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await _openMeasured(tester, StoryNames.rightToLeft, const _Wide());
      expect(find.byKey(accessibilityMarksKey), findsNothing);
      final baseline = tester.getSize(find.byType(_Wide).first);
      final baselineSemantics = tester.getSemantics(find.text(_wideText).first);

      await _openMeasured(tester, StoryNames.textScale, const _Wide());
      final marked = find.text(_wideText).last;

      expect(find.byKey(accessibilityMarksKey), findsOneWidget);
      expect(tester.renderObject(find.byKey(accessibilityMarksKey)), _marked());
      expect(tester.getSize(find.byType(_Wide).last), baseline);
      expect(
        tester.getSemantics(marked),
        matchesSemantics(label: baselineSemantics.label),
      );
      expect(baselineSemantics.label, _wideText);
    } finally {
      handle.dispose();
    }
  });

  group('Keyboard and focus', () {
    late FocusNode first;
    late FocusNode second;

    setUp(() {
      first = FocusNode();
      second = FocusNode();
    });

    tearDown(() {
      first.dispose();
      second.dispose();
    });

    Widget stops() => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StratumInkWell(
          key: _firstStop,
          focusNode: first,
          onTap: () {},
          child: const SizedBox.square(dimension: 48),
        ),
        StratumInkWell(
          key: _secondStop,
          focusNode: second,
          onTap: () {},
          child: const SizedBox.square(dimension: 48),
        ),
      ],
    );

    Future<void> tab(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }

    bool ringAt(WidgetTester tester, Key stop) =>
        tester
            .widget<StratumFocusBorder>(
              find.descendant(
                of: find.byKey(stop),
                matching: find.byType(StratumFocusBorder),
              ),
            )
            .state ==
        FullWidgetState.focused;

    testWidgets('keyboard and focus: shows the ring of the stop Tab reaches, '
        'hides it on a mouse press, and shows it again on Tab', (tester) async {
      await _pumpThemed(tester, StoryNames.keyboardAndFocus, stops());

      await tab(tester);
      expect(FocusManager.instance.primaryFocus, first);
      expect(ringAt(tester, _firstStop), isTrue);

      await tester.tapAt(const Offset(2, 2), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, first);
      expect(ringAt(tester, _firstStop), isFalse);
      expect(ringAt(tester, _secondStop), isFalse);

      await tab(tester);
      expect(FocusManager.instance.primaryFocus, second);
      expect(ringAt(tester, _secondStop), isTrue);
      expect(ringAt(tester, _firstStop), isFalse);
    });

    testWidgets('numbers every focus stop in traversal order at once', (
      tester,
    ) async {
      await _pumpThemed(tester, StoryNames.keyboardAndFocus, stops());

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(
        tester
            .getRect(find.byKey(_firstStop))
            .contains(tester.getCenter(find.text('1'))),
        isTrue,
      );
      expect(
        tester
            .getRect(find.byKey(_secondStop))
            .contains(tester.getCenter(find.text('2'))),
        isTrue,
      );
    });

    testWidgets('numbers stops in the order Tab visits them inside a group '
        'with its own order', (tester) async {
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FocusTraversalOrder(
                order: const NumericFocusOrder(2),
                child: StratumInkWell(
                  key: _firstStop,
                  focusNode: first,
                  onTap: () {},
                  child: const SizedBox.square(dimension: 48),
                ),
              ),
              FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: StratumInkWell(
                  key: _secondStop,
                  focusNode: second,
                  onTap: () {},
                  child: const SizedBox.square(dimension: 48),
                ),
              ),
            ],
          ),
        ),
      );

      expect(
        tester
            .getRect(find.byKey(_secondStop))
            .contains(tester.getCenter(find.text('1'))),
        isTrue,
      );
      expect(
        tester
            .getRect(find.byKey(_firstStop))
            .contains(tester.getCenter(find.text('2'))),
        isTrue,
      );
      await tab(tester);
      expect(FocusManager.instance.primaryFocus, second);
      await tab(tester);
      expect(FocusManager.instance.primaryFocus, first);
    });

    testWidgets('numbers no stop past a nested scope that holds Tab in a '
        'closed loop', (tester) async {
      final inner = FocusNode();
      final last = FocusNode();
      addTearDown(inner.dispose);
      addTearDown(last.dispose);
      Widget stop(Key key, FocusNode node) => StratumInkWell(
        key: key,
        focusNode: node,
        onTap: () {},
        child: const SizedBox.square(dimension: 48),
      );
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            stop(_firstStop, first),
            FocusScope(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  stop(_secondStop, second),
                  stop(const ValueKey('inner'), inner),
                ],
              ),
            ),
            stop(const ValueKey('last'), last),
          ],
        ),
      );

      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsNothing, reason: 'Tab never reaches it');
      final trail = <FocusNode?>[];
      for (var i = 0; i < 4; i++) {
        await tab(tester);
        trail.add(FocusManager.instance.primaryFocus);
      }
      expect(trail, [first, second, inner, second]);
    });

    testWidgets('moves a roving group\'s number to the stop an arrow key '
        'focused, where Tab now enters the group', (tester) async {
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        RowLayout(
          mainAxisSize: MainAxisSize.min,
          focusGroup: const FocusGroup(),
          children: [
            StratumInkWell(
              key: _firstStop,
              focusNode: first,
              onTap: () {},
              child: const SizedBox.square(dimension: 48),
            ),
            StratumInkWell(
              key: _secondStop,
              focusNode: second,
              onTap: () {},
              child: const SizedBox.square(dimension: 48),
            ),
          ],
        ),
      );
      bool numberOneOn(Key stop) => tester
          .getRect(find.byKey(stop))
          .contains(tester.getCenter(find.text('1')));
      expect(numberOneOn(_firstStop), isTrue);

      await tab(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump();

      expect(FocusManager.instance.primaryFocus, second);
      expect(numberOneOn(_secondStop), isTrue);
    });

    testWidgets('leaves focus where it was when the stage has no stop', (
      tester,
    ) async {
      final outside = FocusNode();
      addTearDown(outside.dispose);
      tester.view.physicalSize = tester.view.physicalSize * 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        const SizedBox.square(dimension: 48),
        above: TextButton(
          focusNode: outside,
          autofocus: true,
          onPressed: () {},
          child: const Text('outside'),
        ),
      );
      await tester.pump();

      expect(FocusManager.instance.primaryFocus, outside);
    });

    testWidgets('lets Tab from outside pass over a stage with no stop', (
      tester,
    ) async {
      final outside = FocusNode();
      final after = FocusNode();
      addTearDown(outside.dispose);
      addTearDown(after.dispose);
      tester.view.physicalSize = tester.view.physicalSize * 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        const SizedBox.square(dimension: 48),
        above: TextButton(
          focusNode: outside,
          autofocus: true,
          onPressed: () {},
          child: const Text('outside'),
        ),
        below: TextButton(
          focusNode: after,
          onPressed: () {},
          child: const Text('after'),
        ),
      );
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, outside);

      await tab(tester);

      expect(FocusManager.instance.primaryFocus, after);
    });

    testWidgets('hands focus back on Escape to the node outside that held it '
        'before the stage took it', (tester) async {
      final outside = FocusNode();
      final shown = ValueNotifier(false);
      addTearDown(outside.dispose);
      addTearDown(shown.dispose);
      tester.view.physicalSize = tester.view.physicalSize * 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        ValueListenableBuilder(
          valueListenable: shown,
          builder: (_, isShown, _) => isShown ? stops() : const SizedBox(),
        ),
        above: TextButton(
          focusNode: outside,
          autofocus: true,
          onPressed: () {},
          child: const Text('outside'),
        ),
      );
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, outside);

      shown.value = true;
      await tester.pump();
      await tester.pump();
      await tab(tester);
      expect(FocusManager.instance.primaryFocus, first);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(FocusManager.instance.primaryFocus, outside);
    });

    testWidgets('names the Escape exit beside the stage', (tester) async {
      await _pumpThemed(tester, StoryNames.keyboardAndFocus, stops());

      expect(find.text('Escape leaves the stage'), findsOneWidget);
    });

    testWidgets('hands focus back out of the stage on Escape', (tester) async {
      await _pumpThemed(tester, StoryNames.keyboardAndFocus, stops());
      await tab(tester);
      expect(FocusManager.instance.primaryFocus, first);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(_focusInStage(FocusManager.instance.primaryFocus), isFalse);
    });

    testWidgets('numbers a reading-order stage\'s stops by their place on '
        'screen, as Tab visits them, not by their order in the tree', (
      tester,
    ) async {
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        SizedBox(
          width: 200,
          height: 48,
          child: Stack(
            children: [
              Positioned(
                left: 100,
                child: StratumInkWell(
                  key: _firstStop,
                  focusNode: first,
                  onTap: () {},
                  child: const SizedBox.square(dimension: 48),
                ),
              ),
              Positioned(
                left: 0,
                child: StratumInkWell(
                  key: _secondStop,
                  focusNode: second,
                  onTap: () {},
                  child: const SizedBox.square(dimension: 48),
                ),
              ),
            ],
          ),
        ),
      );

      expect(
        tester
            .getRect(find.byKey(_secondStop))
            .contains(tester.getCenter(find.text('1'))),
        isTrue,
      );
      expect(
        tester
            .getRect(find.byKey(_firstStop))
            .contains(tester.getCenter(find.text('2'))),
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, second);
    });

    testWidgets('draws numbers only, with no outline over a stop', (
      tester,
    ) async {
      await _pumpThemed(tester, StoryNames.keyboardAndFocus, stops());

      expect(find.text('1'), findsOneWidget);
      expect(
        tester.renderObject(find.byKey(accessibilityMarksKey)),
        isNot(_marked()),
      );
    });

    testWidgets('puts a number above its stop when there is room, so it hides '
        'nothing of the stop', (tester) async {
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        Padding(
          padding: const EdgeInsets.only(top: 60),
          child: StratumInkWell(
            key: _firstStop,
            focusNode: first,
            onTap: () {},
            child: const SizedBox.square(dimension: 48),
          ),
        ),
      );

      expect(
        tester.getRect(find.text('1')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(_firstStop)).top + 0.01),
      );
    });

    testWidgets('puts a number inside its own stop when the room above would '
        'cover another stop', (tester) async {
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumInkWell(
                key: _firstStop,
                focusNode: first,
                onTap: () {},
                child: const SizedBox.square(dimension: 48),
              ),
              const SizedBox(height: 4),
              StratumInkWell(
                key: _secondStop,
                focusNode: second,
                onTap: () {},
                child: const SizedBox.square(dimension: 48),
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getRect(find.text('1')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(_firstStop)).top + 0.01),
      );
      expect(
        tester
            .getRect(find.byKey(_secondStop))
            .contains(tester.getCenter(find.text('2'))),
        isTrue,
      );
      expect(
        tester
            .getRect(find.byKey(_firstStop))
            .overlaps(tester.getRect(find.text('2'))),
        isFalse,
      );
    });

    testWidgets('draws a number in an ink that contrasts with its fill', (
      tester,
    ) async {
      await _pumpThemed(tester, StoryNames.keyboardAndFocus, stops());
      final fill = StratumThemeApplication.of(
        tester.element(find.byKey(accessibilitySceneKey)),
      ).color.border.color.brand;
      final ink = tester.widget<Text>(find.text('1')).style!.color!;
      final lighter = ink.computeLuminance() > fill.computeLuminance()
          ? ink
          : fill;
      final darker = identical(lighter, ink) ? fill : ink;

      expect(
        (lighter.computeLuminance() + 0.05) /
            (darker.computeLuminance() + 0.05),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets('moves focus into the stage when it opens, so the first Tab '
        'lands on stop 1 even with a stop above the stage', (tester) async {
      final outside = FocusNode();
      addTearDown(outside.dispose);
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        stops(),
        above: TextButton(
          focusNode: outside,
          onPressed: () {},
          child: const Text('outside'),
        ),
      );

      await tab(tester);

      expect(FocusManager.instance.primaryFocus, first);
    });

    testWidgets('keeps the component State when its first stops are found', (
      tester,
    ) async {
      var born = 0;
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [_Born(() => born++), stops()],
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(born, 1);
    });

    testWidgets('sorts no focus stops under a paint-only loop', (tester) async {
      final tick = ValueNotifier(0);
      addTearDown(tick.dispose);
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        Row(mainAxisSize: MainAxisSize.min, children: [stops(), _Loop(tick)]),
      );
      final sorts = accessibilityFocusSorts;

      for (var i = 0; i < 60; i++) {
        tick.value++;
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(accessibilityFocusSorts, sorts);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('keeps Tab inside the stage', (tester) async {
      final outside = FocusNode();
      addTearDown(outside.dispose);
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        stops(),
        below: TextButton(
          focusNode: outside,
          onPressed: () {},
          child: const Text('outside'),
        ),
      );

      await tab(tester);
      expect(FocusManager.instance.primaryFocus, first);
      await tab(tester);
      expect(FocusManager.instance.primaryFocus, second);
      await tab(tester);

      expect(FocusManager.instance.primaryFocus, first);
      expect(
        find.descendant(
          of: find.byKey(accessibilitySceneKey),
          matching: find.byKey(_firstStop),
        ),
        findsOneWidget,
      );
    });

    testWidgets('numbers a stop that appears after the scenario opened', (
      tester,
    ) async {
      final more = ValueNotifier(false);
      addTearDown(more.dispose);
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        ValueListenableBuilder(
          valueListenable: more,
          builder: (_, on, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumInkWell(
                focusNode: first,
                onTap: () {},
                child: const SizedBox.square(dimension: 48),
              ),
              if (on)
                StratumInkWell(
                  focusNode: second,
                  onTap: () {},
                  child: const SizedBox.square(dimension: 48),
                ),
            ],
          ),
        ),
      );
      expect(find.text('2'), findsNothing);

      more.value = true;
      await tester.pump();
      await tester.pump();

      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('lists each gesture alternative beside the component', (
      tester,
    ) async {
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        stops(),
        gestureAlternatives: const [
          GestureAlternative(
            gesture: SampleText(th: 'ปัด', en: 'Swipe'),
            alternative: SampleText(th: 'กดปุ่มปิด', en: 'Press the close key'),
          ),
        ],
      );

      expect(find.text('Swipe: Press the close key'), findsOneWidget);
    });

    testWidgets('prints a line when the component has no focus stop', (
      tester,
    ) async {
      await _pumpThemed(
        tester,
        StoryNames.keyboardAndFocus,
        const SizedBox.square(dimension: 48),
      );

      expect(find.text('No focus stops'), findsOneWidget);
      expect(find.text('1'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('changes neither the stop size nor the semantics tree, and '
        'adds no node for a number', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await _pumpThemed(
          tester,
          StoryNames.keyboardAndFocus,
          StratumInkWell(
            key: _firstStop,
            focusNode: first,
            onTap: () {},
            semantics: const SemanticsProperties(label: 'Go', button: true),
            child: const SizedBox.square(dimension: 48),
          ),
        );

        expect(find.text('1'), findsOneWidget);
        expect(tester.getSize(find.byKey(_firstStop)), const Size(48, 48));
        expect(find.bySemanticsLabel('1'), findsNothing);
        expect(
          tester.getSemantics(find.byKey(_firstStop)),
          matchesSemantics(
            label: 'Go',
            isButton: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('lets a scenario switch to and from it without an error', (
      tester,
    ) async {
      final set = await loadDefaultThemeSet();
      Widget app(String scenario) => MaterialApp(
        home: StratumThemeApplication(
          themes: set,
          themeMode: ThemeMode.light,
          child: Builder(
            builder: accessibilityScenarios<Widget, _NoArgs>(
              build: (_) => _Stand(stops()),
            ).singleWhere((s) => s.name == scenario).scene,
          ),
        ),
      );

      await tester.pumpWidget(app(StoryNames.keyboardAndFocus));
      await tester.pump();
      await tester.pumpWidget(app(StoryNames.textScale));
      await tester.pump();
      await tester.pumpWidget(app(StoryNames.keyboardAndFocus));
      await tester.pump();

      expect(find.text('1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Reduced motion', () {
    testWidgets('runs the component under the reduced-motion scope', (
      tester,
    ) async {
      bool? reduced;
      await _pumpScene(
        tester,
        StoryNames.reducedMotion,
        Builder(
          builder: (context) {
            reduced = context.reducesMotion;
            return const SizedBox();
          },
        ),
      );

      expect(reduced, isTrue);
    });

    testWidgets('prints a line when the page names no trigger', (tester) async {
      await _pumpScene(
        tester,
        StoryNames.reducedMotion,
        const SizedBox.square(dimension: 48),
      );

      expect(find.text('The page names no motion trigger'), findsOneWidget);
    });

    testWidgets('prints the move and size change in the frame after the '
        'trigger', (tester) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'ขยาย', en: 'Grow'),
          build: (context, triggered) => _Stand(
            AnimatedStyledBox(
              style: WidgetStyle(
                width: 100,
                height: triggered ? 80 : 40,
                animationStyle: const AnimationStyle(
                  duration: Duration(milliseconds: 200),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Trigger it to read the first frame'), findsOneWidget);

      await tester.tap(find.text('Grow'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text('First frame: moved 20 px, width 0 px, height 40 px'),
        findsOneWidget,
      );
      expect(find.text('Frames changing: 1'), findsOneWidget);
      expect(
        find.text('Settled: moved 20 px, width 0 px, height 40 px'),
        findsOneWidget,
      );
      expect(find.text('Trigger it to read the first frame'), findsNothing);
    });

    testWidgets('tells an ease from a jump by the frames it kept changing and '
        'its settled total', (tester) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'ขยาย', en: 'Grow'),
          build: (context, triggered) => _Stand(
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 100,
              height: triggered ? 80 : 40,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Grow'));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('Frames changing: 1'), findsNothing);
      expect(find.text('Frames changing: 0'), findsNothing);
      expect(
        find.text('Settled: moved 20 px, width 0 px, height 40 px'),
        findsOneWidget,
      );
      expect(
        find.text('First frame: moved 20 px, width 0 px, height 40 px'),
        findsNothing,
      );
    });

    testWidgets('waits by time, not by frame count, for a change that lands '
        'late', (tester) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'ขยาย', en: 'Grow'),
          build: (context, triggered) => _Stand(_Late(grow: triggered)),
        ),
      );

      await tester.tap(find.text('Grow'));
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 5));
      }

      expect(
        find.text('First frame: moved 20 px, width 0 px, height 40 px'),
        findsOneWidget,
      );
    });

    testWidgets('measures an overlay entry the component opens, in the frame '
        'it first draws', (tester) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'เปิด', en: 'Open'),
          build: (context, triggered) => _Stand(_Opener(open: triggered)),
        ),
      );

      await tester.tap(find.text('Open'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      _expectOnStage(tester, find.byKey(_openedKey));
      expect(
        find.text('First frame: moved 50 px, width 0 px, height 0 px'),
        findsOneWidget,
        reason: 'the stage grows to the entry\'s bottom, 50 px below its top',
      );
    });

    testWidgets('stops the stage at 480 when the entry the component opens '
        'ends below it', (tester) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'เปิด', en: 'Open'),
          build: (context, triggered) =>
              _Stand(_Opener(open: triggered, top: 460)),
        ),
      );

      await tester.tap(find.text('Open'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(
        tester.getSize(find.byKey(accessibilityStageKey)),
        const Size(390, 480),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('measures a box that moves inside a box of fixed size', (
      tester,
    ) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'ย้าย', en: 'Move'),
          build: (context, triggered) => _Stand(
            SizedBox(
              width: 100,
              height: 40,
              child: Align(
                alignment: triggered
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: const SizedBox.square(dimension: 20),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Move'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text('First frame: moved 80 px, width 0 px, height 0 px'),
        findsOneWidget,
      );
      expect(find.text('Frames changing: 1'), findsOneWidget);
    });

    testWidgets('prints a box that appears past the stage edge as appeared', (
      tester,
    ) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'เปิด', en: 'Open'),
          build: (context, triggered) => _Stand(
            SizedBox(
              width: 100,
              height: 40,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (triggered)
                    const Positioned(
                      left: 500,
                      top: 0,
                      width: 10,
                      height: 10,
                      child: ColoredBox(color: Color(0xFF123456)),
                    ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text(
          'First frame: moved 0 px, width 0 px, height 0 px, appeared 1',
        ),
        findsOneWidget,
      );
    });

    testWidgets('prints nothing for a box with no area that appears', (
      tester,
    ) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'เปิด', en: 'Open'),
          build: (context, triggered) => _Stand(
            SizedBox(
              width: 100,
              height: 40,
              child: Stack(children: [if (triggered) const SizedBox.shrink()]),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(
        find.text('First frame: moved 0 px, width 0 px, height 0 px'),
        findsOneWidget,
      );
      expect(find.text('Frames changing: 0'), findsOneWidget);
    });

    testWidgets('keeps counting a change that lands after a quiet frame', (
      tester,
    ) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'ขยาย', en: 'Grow'),
          build: (context, triggered) => _Stand(_TwoStep(grow: triggered)),
        ),
      );

      await tester.tap(find.text('Grow'));
      for (var i = 0; i < 4; i++) {
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Frames changing: 2'), findsOneWidget);
      expect(
        find.text('Settled: moved 20 px, width 0 px, height 40 px'),
        findsOneWidget,
      );
    });

    for (final (name, from, to) in [
      ('a color change', 0xFF000000, 0xFFFFFFFF),
      ('a fade that only updates its layer', 0x80000000, 0x40000000),
    ]) {
      testWidgets('counts the frames the component repainted for $name that '
          'moves nothing', (tester) async {
        await _openMeasured(
          tester,
          StoryNames.reducedMotion,
          const SizedBox(),
          motionTrigger: MotionTrigger(
            label: const SampleText(th: 'เปลี่ยน', en: 'Change'),
            build: (context, triggered) {
              final color = Color(triggered ? to : from);
              return _Stand(
                Opacity(
                  opacity: color.a,
                  child: ColoredBox(
                    color: color.withValues(alpha: 1),
                    child: const SizedBox(width: 100, height: 40),
                  ),
                ),
              );
            },
          ),
        );

        await tester.tap(find.text('Change'));
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(
          find.text('First frame: moved 0 px, width 0 px, height 0 px'),
          findsOneWidget,
        );
        expect(find.text('Frames changing: 0'), findsOneWidget);
        expect(find.text('Frames repainted: 1'), findsOneWidget);
      });
    }

    testWidgets('prints no change when nothing moved within the frames that '
        'follow the trigger', (tester) async {
      await _openMeasured(
        tester,
        StoryNames.reducedMotion,
        const SizedBox(),
        motionTrigger: MotionTrigger(
          label: const SampleText(th: 'กด', en: 'Press'),
          build: (context, triggered) =>
              const _Stand(SizedBox(width: 100, height: 40)),
        ),
      );

      await tester.tap(find.text('Press'));
      expect(find.textContaining('moved 0 px'), findsNothing);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(
        find.text('First frame: moved 0 px, width 0 px, height 0 px'),
        findsOneWidget,
      );
      expect(find.text('Frames changing: 0'), findsOneWidget);
      expect(find.text('Frames repainted: 0'), findsOneWidget);
    });
  });

  group('High contrast', () {
    testWidgets('shows each state with high contrast on and its cue beside '
        'it', (tester) async {
      await _pumpScene(
        tester,
        StoryNames.highContrast,
        const SizedBox(),
        states: const [
          AccessibilityState(
            name: SampleText(th: 'ผิดพลาด', en: 'Error'),
            cue: SampleText(th: 'ไอคอนกากบาท', en: 'A cross icon'),
            build: _failedState,
          ),
          AccessibilityState(
            name: SampleText(th: 'สำเร็จ', en: 'Done'),
            cue: SampleText(th: 'ไอคอนถูก', en: 'A tick icon'),
            build: _doneState,
          ),
        ],
      );

      expect(find.text('Error · A cross icon'), findsOneWidget);
      expect(find.text('Done · A tick icon'), findsOneWidget);
      for (final key in [_failedKey, _doneKey]) {
        expect(
          MediaQuery.highContrastOf(tester.element(find.byKey(key))),
          isTrue,
        );
      }
      expect(find.byKey(_failedKey), findsOneWidget);
      expect(find.byKey(_doneKey), findsOneWidget);
    });

    testWidgets('shows the component once with a line when the page names no '
        'states', (tester) async {
      await _pumpScene(
        tester,
        StoryNames.highContrast,
        const SizedBox.square(dimension: 48),
      );

      expect(find.text('The page names no states'), findsOneWidget);
      expect(find.byType(_Stand), findsOneWidget);
      expect(
        MediaQuery.highContrastOf(tester.element(find.byType(_Stand))),
        isTrue,
      );
    });

    testWidgets('turns the theme to its high-contrast data', (tester) async {
      final set = await loadDefaultThemeSet();
      final built = accessibilityScenarios<Widget, _NoArgs>(
        build: (_) => const _Stand(SizedBox()),
      ).singleWhere((s) => s.name == StoryNames.highContrast);

      await tester.pumpWidget(
        MaterialApp(
          home: StratumThemeApplication(
            themes: set,
            themeMode: ThemeMode.light,
            highContrast: StratumHighContrastMode.off,
            child: Builder(builder: built.scene),
          ),
        ),
      );
      await tester.pump();

      final shown = StratumThemeApplication.of(
        tester.element(find.byType(_Stand)),
      );
      expect(shown, set.pick(dark: false, highContrast: true));
      expect(shown, isNot(set.light));
    });
  });

  testWidgets('the wrapper holds once above every stage of a scene', (
    tester,
  ) async {
    final built = accessibilityScenarios<Widget, _NoArgs>(
      build: _probe,
      wrap: (context, child) => KeyedSubtree(key: _wrapKey, child: child!),
    ).singleWhere((s) => s.name == StoryNames.textScale);

    await tester.pumpWidget(MaterialApp(home: Builder(builder: built.scene)));
    await tester.pump();

    expect(find.byKey(_wrapKey), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(_wrapKey), matching: find.byType(_Probe)),
      findsNWidgets(2),
    );
  });

  testWidgets(
    'Switching to a readout with no marks clears the old outlines from '
    'the screen',
    (tester) async {
      await _pumpThemed(
        tester,
        StoryNames.targetSize,
        _target(20, label: 'Add'),
      );
      await tester.pumpAndSettle();
      final layer = find.byKey(accessibilityMarksKey);
      final outlined = await _pixelAt(tester, layer, const Offset(0.5, 10));
      final plain = await _pixelAt(tester, layer, const Offset(200, 10));
      expect(outlined, isNot(plain));

      await _pumpThemed(
        tester,
        StoryNames.contrastAndLabels,
        _target(20, label: 'Add'),
      );
      await tester.pumpAndSettle();

      expect(await _pixelAt(tester, layer, const Offset(0.5, 10)), plain);
    },
  );

  testWidgets('Contrast and labels reads a ShapeDecoration fill', (
    tester,
  ) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      DecoratedBox(
        decoration: const ShapeDecoration(
          color: Color(0xFFFFFFFF),
          shape: RoundedRectangleBorder(),
        ),
        child: const Text('A', style: TextStyle(color: Color(0xFF777777))),
      ),
    );

    expect(find.text('4.48:1'), findsOneWidget);
  });

  testWidgets('Contrast and labels prints the not-solid line for a '
      'decoration or painter it cannot read', (tester) async {
    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      DecoratedBox(
        decoration: const _OpaqueDecoration(),
        child: const Text('A', style: TextStyle(color: Color(0xFF777777))),
      ),
    );
    expect(find.text('Background not solid'), findsOneWidget);
    expect(find.text('4.48:1'), findsNothing);

    await _pumpScene(
      tester,
      StoryNames.contrastAndLabels,
      CustomPaint(
        painter: _FillPainter(),
        child: const Text('A', style: TextStyle(color: Color(0xFF777777))),
      ),
    );
    expect(find.text('Background not solid'), findsOneWidget);
  });

  testWidgets('Marks take the colors of the theme the stage is under after a '
      'theme change with the same layout', (tester) async {
    final set = await loadDefaultThemeSet();
    final light = set.pick(dark: false, highContrast: false);
    final dark = set.pick(dark: true, highContrast: false);
    expect(
      light.color.border.color.brand.toARGB32(),
      isNot(dark.color.border.color.brand.toARGB32()),
    );
    final built = accessibilityScenarios<Widget, _NoArgs>(
      build: (_) => _Stand(_target(48)),
    ).singleWhere((s) => s.name == StoryNames.targetSize);
    Widget app(ThemeMode mode) => MaterialApp(
      home: StratumThemeApplication(
        themes: set,
        themeMode: mode,
        child: Builder(builder: built.scene),
      ),
    );

    await tester.pumpWidget(app(ThemeMode.light));
    await tester.pumpAndSettle();
    final layer = find.byKey(accessibilityMarksKey);
    expect(
      tester.renderObject(layer),
      _marked(color: light.color.border.color.brand),
    );

    await tester.pumpWidget(app(ThemeMode.dark));
    await tester.pumpAndSettle();

    expect(
      tester.renderObject(layer),
      _marked(color: dark.color.border.color.brand),
    );
  });
}

const _firstStop = ValueKey('first stop');
const _secondStop = ValueKey('second stop');
const _failedKey = ValueKey('failed state');
const _doneKey = ValueKey('done state');
const _wrapKey = ValueKey('wrapper');

Widget _failedState(BuildContext context) =>
    const SizedBox(key: _failedKey, width: 40, height: 40);

Widget _doneState(BuildContext context) =>
    const SizedBox(key: _doneKey, width: 40, height: 40);
