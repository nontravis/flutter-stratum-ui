import 'dart:math' as math;
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/extensions/reduce_motion_scope.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../shell/catalog_themes.dart';
import 'example_scenario.dart';
import 'sample_text.dart';
import 'story_set.dart';

/// The key of the root of every scene [accessibilitySetup] draws, so a test
/// finds the scene's own widgets apart from the frame around it.
const accessibilitySceneKey = Key('accessibility scene');

/// The key of the layer that paints a stage's marks.
const accessibilityMarksKey = Key('accessibility marks');

/// The key of each case's card: its title, description, stage, and readout.
@visibleForTesting
const accessibilityCardKey = Key('accessibility card');

/// The key of each stage's box, as wide as a phone and as tall as what its
/// component draws.
@visibleForTesting
const accessibilityStageKey = Key('accessibility stage');

/// A trigger the Reduced motion scenario fires on the component.
class MotionTrigger {
  const MotionTrigger({required this.label, required this.build});

  /// Names the trigger beside its button.
  final SampleText label;

  /// Builds the component; `triggered` is true after the trigger fired.
  final Widget Function(BuildContext context, bool triggered) build;
}

/// One state the High contrast scenario shows, with the cue that tells it
/// apart without color.
class AccessibilityState {
  const AccessibilityState({
    required this.name,
    required this.cue,
    required this.build,
  });

  final SampleText name;

  /// Names the text, icon, or shape that carries the state.
  final SampleText cue;
  final WidgetBuilder build;
}

/// A gesture of the component and the tap or key action that does the same.
class GestureAlternative {
  const GestureAlternative({required this.gesture, required this.alternative});

  final SampleText gesture;
  final SampleText alternative;
}

/// The scenarios of a page's Accessibility story, one per name of
/// [StoryNames.accessibilityScenarios], in that order.
///
/// [build] draws the component; [wrap] puts one host around every stage of a
/// scene (a root the component needs once per tree). [motionTrigger],
/// [states], and [gestureAlternatives] feed the scenarios that use them.
List<SceneScenario<TWidget, TArgs>> accessibilityScenarios<
  TWidget extends Widget,
  TArgs extends StoryArgs<TWidget>
>({
  required WidgetBuilder build,
  TransitionBuilder? wrap,
  MotionTrigger? motionTrigger,
  List<AccessibilityState> states = const [],
  List<GestureAlternative> gestureAlternatives = const [],
}) {
  WidgetBuilder scene(String name) => switch (name) {
    StoryNames.textScale => (_) => _TextScaleScene(component: build),
    StoryNames.rightToLeft => (_) => _DirectionScene(component: build),
    StoryNames.everyTheme => (_) => _EveryThemeScene(component: build),
    StoryNames.contrastAndLabels => _measuredScene(
      _Readout.contrastAndLabels,
      _contrastTitle,
      _contrastNote,
      build,
    ),
    StoryNames.targetSize => _measuredScene(
      _Readout.targetSize,
      _targetTitle,
      _targetNote,
      build,
    ),
    StoryNames.screenReader => _measuredScene(
      _Readout.screenReader,
      _readerTitle,
      _readerNote,
      build,
    ),
    StoryNames.keyboardAndFocus => (_) => _KeyboardScene(
      component: build,
      gestureAlternatives: gestureAlternatives,
    ),
    StoryNames.reducedMotion => (_) => _MotionScene(
      component: build,
      trigger: motionTrigger,
    ),
    StoryNames.highContrast => (_) => _HighContrastScene(
      component: build,
      states: states,
    ),
    _ => throw ArgumentError.value(name, 'name', 'is not a scenario name'),
  };
  WidgetBuilder hosted(String name) {
    final inner = scene(name);
    return wrap == null
        ? inner
        : (context) => wrap(context, Builder(builder: inner));
  }

  return [
    for (final name in StoryNames.accessibilityScenarios)
      SceneScenario<TWidget, TArgs>(name: name, scene: hosted(name)),
  ];
}

/// The `setup:` of an Accessibility story: drops the page widget and draws
/// the scene of the open scenario, or of the story's first one, under
/// [accessibilitySceneKey].
Widget accessibilitySetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) {
  final scene = sceneOf(context);
  if (scene == null) {
    throw StateError(
      'accessibilitySetup found no scene: the story has no SceneScenario.',
    );
  }
  return KeyedSubtree(
    key: accessibilitySceneKey,
    child: Builder(builder: scene),
  );
}

WidgetBuilder _measuredScene(
  _Readout readout,
  SampleText title,
  SampleText description,
  WidgetBuilder component,
) =>
    (context) => _SideBySide(
      children: [
        _Stage(
          title: title.of(context),
          description: description.of(context),
          readout: readout,
          builder: component,
        ),
      ],
    );

/// A phone's width, the width of every stage.
const _stageWidth = 390.0;

/// The tallest a stage grows; content that sizes itself to its parent gets
/// this height.
const _stageMaxHeight = 480.0;

/// The window a stage's component reads from `MediaQuery`, whatever height
/// the stage takes.
const _stageWindow = Size(_stageWidth, _stageMaxHeight);
const _stageConstraints = BoxConstraints(
  minWidth: _stageWidth,
  maxWidth: _stageWidth,
  maxHeight: _stageMaxHeight,
);

/// The space between a stage's border and its component, on every side.
const _stagePadding = 12.0;

/// The width of a stage's box inside its border: the component's width and
/// the padding on both sides.
const _stageBoxWidth = _stageWidth + _stagePadding * 2;
const _sceneGap = 16.0;
const _labelGap = 4.0;
const _markStrokeWidth = 2.0;
const _badgeLightInk = Color(0xFFFFFFFF);
const _badgeDarkInk = Color(0xFF000000);

/// The luminance above which black ink reads better than white: the point
/// where both give the same contrast ratio.
const _darkInkAbove = 0.179;
const _badgePadding = EdgeInsets.symmetric(horizontal: 4);

/// The room a stop needs above it for its number to sit there, outside the
/// stop; with less room the number sits inside the stop's top-left corner.
const _badgeRoom = 16.0;

/// How long, by frame timestamps, the Reduced motion readout waits for the
/// component to move or repaint after a trigger, and then to settle, before
/// it prints what it has.
const _motionWindow = Duration(seconds: 1);

/// How long, by frame timestamps, the component must stay as it was after a
/// change before the readout calls it settled, so a change a component makes
/// a frame or two after the first one still counts.
const _settleSpan = Duration(milliseconds: 100);
const _overflowTolerance = 0.5;

const _contrastTitle = SampleText(
  th: 'ความต่างสีของข้อความและป้ายกำกับที่แตะได้',
  en: 'Text contrast and tap labels',
);
const _contrastNote = SampleText(
  th:
      'อัตราส่วนความต่างสีของแต่ละข้อความเทียบกับพื้นหลัง '
      'กรอบสีแดงคือเป้าหมายที่แตะได้แต่ไม่มีป้ายกำกับ',
  en:
      "Each text's contrast ratio against its background. A red outline "
      'marks a tap target with no label.',
);
const _targetTitle = SampleText(
  th: 'ขนาดเป้าหมายที่แตะได้',
  en: 'Tap target size',
);
const _targetNote = SampleText(
  th:
      'พื้นที่แตะของแต่ละเป้าหมายเป็น logical px สีแดง: เล็กกว่า 24 × 24 px '
      'สีเหลืองอำพัน: เล็กกว่าแนวทางของแพลตฟอร์ม',
  en:
      "Each target's hit area in logical px. Red: below 24 × 24 px. Amber: "
      'below the platform guideline.',
);
const _readerTitle = SampleText(
  th: 'โหนดที่โปรแกรมอ่านหน้าจออ่าน',
  en: 'Screen reader nodes',
);
const _readerNote = SampleText(
  th: 'บทบาท ป้ายกำกับ ค่า และสถานะของแต่ละโหนดความหมาย',
  en: "Each semantics node's role, label, value, and state.",
);
const _focusTitle = SampleText(th: 'ลำดับโฟกัส', en: 'Focus order');
const _focusNote = SampleText(
  th:
      'แต่ละจุดโฟกัสมีหมายเลขตามลำดับที่ปุ่ม Tab ไปถึง '
      'และ Tab วนอยู่ในพื้นที่ทดสอบ',
  en:
      'Each focus stop carries its number in the order Tab visits it. Tab '
      'stays inside the stage.',
);
const _motionTitle = SampleText(
  th: 'การเคลื่อนไหวเมื่อเปิดลดการเคลื่อนไหว',
  en: 'Motion under reduced motion',
);
const _motionNote = SampleText(
  th:
      'กดตัวกระตุ้นเพื่ออ่านระยะเลื่อนที่มากที่สุดของกล่อง '
      'และจำนวนเฟรมที่เปลี่ยนหรือวาดใหม่',
  en:
      'Fire the trigger to read the largest move of any box and how many '
      'frames changed or repainted.',
);
const _scale100 = SampleText(th: 'ตัวอักษร 100%', en: 'Text at 100%');
const _scale100Note = SampleText(
  th: 'ส่วนประกอบที่ขนาดตัวอักษรปกติ',
  en: 'The component at the default text size.',
);
const _scale200 = SampleText(th: 'ตัวอักษร 200%', en: 'Text at 200%');
const _scale200Note = SampleText(
  th: 'กรอบสีแดงคือข้อความหรือแถวที่ล้น',
  en: 'A red outline marks each text or row that overflows.',
);
const _leftToRight = SampleText(th: 'ซ้ายไปขวา', en: 'Left to right');
const _leftToRightNote = SampleText(
  th: 'ข้อความและเลย์เอาต์เรียงจากซ้ายไปขวา',
  en: 'Text and layout run left to right.',
);
const _rightToLeft = SampleText(th: 'ขวาไปซ้าย', en: 'Right to left');
const _rightToLeftNote = SampleText(
  th: 'ข้อความและเลย์เอาต์สลับด้านเรียงจากขวาไปซ้าย',
  en: 'Text and layout mirror to run right to left.',
);
const _currentTheme = SampleText(th: 'ธีมปัจจุบัน', en: 'Current theme');
const _themeNote = SampleText(
  th: 'อัตราส่วนความต่างสีของแต่ละข้อความในธีมนี้',
  en: "Each text's contrast ratio in this theme.",
);
const _highContrastTitle = SampleText(th: 'ความต่างสีสูง', en: 'High contrast');
const _highContrastNote = SampleText(
  th: 'เปิดความต่างสีสูง สิ่งที่อยู่หลังจุดบอกสถานะนี้โดยไม่ใช้สี',
  en:
      'High contrast on. The cue after the dot tells this state apart '
      'without color.',
);
const _escapeLeaves = SampleText(
  th: 'กด Escape เพื่อออกจากพื้นที่ทดสอบ',
  en: 'Escape leaves the stage',
);
const _noMotionTrigger = SampleText(
  th: 'หน้านี้ไม่ระบุตัวกระตุ้นการเคลื่อนไหว',
  en: 'The page names no motion trigger',
);
const _triggerToRead = SampleText(
  th: 'กดตัวกระตุ้นเพื่ออ่านเฟรมแรก',
  en: 'Trigger it to read the first frame',
);
const _firstFrame = SampleText(th: 'เฟรมแรก', en: 'First frame');
const _framesChanging = SampleText(
  th: 'จำนวนเฟรมที่ยังเปลี่ยน',
  en: 'Frames changing',
);
const _settled = SampleText(th: 'เมื่อนิ่งแล้ว', en: 'Settled');
const _framesRepainted = SampleText(
  th: 'จำนวนเฟรมที่วาดใหม่',
  en: 'Frames repainted',
);
const _movedWord = SampleText(th: 'เลื่อน', en: 'moved');
const _appearedWord = SampleText(th: 'ปรากฏ', en: 'appeared');
const _leftWord = SampleText(th: 'หายไป', en: 'left');
const _width = SampleText(th: 'กว้าง', en: 'width');
const _height = SampleText(th: 'สูง', en: 'height');
const _notMeasured = SampleText(
  th: 'วัดไม่ได้: ส่วนประกอบยังไม่มีกล่อง',
  en: 'Not measured: the component has no box yet',
);
const _noStates = SampleText(
  th: 'หน้านี้ไม่ระบุสถานะ',
  en: 'The page names no states',
);

/// The component at 100% and at 200% text, side by side, with a mark on each
/// overflow at 200%.
class _TextScaleScene extends StatelessWidget {
  const _TextScaleScene({required this.component});

  final WidgetBuilder component;

  @override
  Widget build(BuildContext context) => _SideBySide(
    children: [
      _Stage(
        title: _scale100.of(context),
        description: _scale100Note.of(context),
        textScaler: const TextScaler.linear(1),
        builder: component,
      ),
      _Stage(
        title: _scale200.of(context),
        description: _scale200Note.of(context),
        textScaler: const TextScaler.linear(2),
        markOverflow: true,
        builder: component,
      ),
    ],
  );
}

/// The component left to right and right to left, side by side.
class _DirectionScene extends StatelessWidget {
  const _DirectionScene({required this.component});

  final WidgetBuilder component;

  @override
  Widget build(BuildContext context) => _SideBySide(
    children: [
      _Stage(
        title: _leftToRight.of(context),
        description: _leftToRightNote.of(context),
        textDirection: TextDirection.ltr,
        builder: component,
      ),
      _Stage(
        title: _rightToLeft.of(context),
        description: _rightToLeftNote.of(context),
        textDirection: TextDirection.rtl,
        builder: component,
      ),
    ],
  );
}

/// The component with each focus stop numbered in traversal order, Tab kept
/// inside the stage, and under it the Escape key that leaves the stage and
/// each gesture alternative.
class _KeyboardScene extends StatelessWidget {
  const _KeyboardScene({
    required this.component,
    required this.gestureAlternatives,
  });

  final WidgetBuilder component;
  final List<GestureAlternative> gestureAlternatives;

  @override
  Widget build(BuildContext context) => _SideBySide(
    children: [
      _Stage(
        title: _focusTitle.of(context),
        description: _focusNote.of(context),
        readout: _Readout.focusOrder,
        below: [
          Text(_escapeLeaves.of(context)),
          for (final item in gestureAlternatives)
            Text(
              '${item.gesture.of(context)}: '
              '${item.alternative.of(context)}',
            ),
        ],
        builder: component,
      ),
    ],
  );
}

/// How far one painted box moved and how much its size changed, and how many
/// boxes appeared or left where no move of theirs can be measured.
@immutable
class _Move {
  const _Move({
    required this.distance,
    required this.widthChange,
    required this.heightChange,
    this.appeared = 0,
    this.left = 0,
  });

  /// The change of one box from [before] to [after], measured on the rect's
  /// center.
  _Move.between(Rect before, Rect after)
    : distance = (after.center - before.center).distance,
      widthChange = (after.width - before.width).abs(),
      heightChange = (after.height - before.height).abs(),
      appeared = 0,
      left = 0;

  /// The largest change of any single box from [before] to [after], each
  /// box keyed by its render object and placed in the coordinates of a stage
  /// of [stage] size.
  ///
  /// A box only one side holds moved from or to its nearest spot past an
  /// edge of the stage; one wholly outside the stage counts in [appeared] or
  /// [left] instead, and one with no area, which shows nothing, counts not.
  factory _Move.across(
    Map<RenderBox, Rect> before,
    Map<RenderBox, Rect> after,
    Size stage,
  ) {
    var largest = none;
    var appeared = 0;
    var left = 0;
    void consider(_Move move) {
      if (move._extent > largest._extent) largest = move;
    }

    for (final MapEntry(key: box, value: rect) in after.entries) {
      final was = before[box];
      if (was != null) {
        if (was != rect) consider(_Move.between(was, rect));
      } else if (rect.isEmpty) {
        continue;
      } else if (_offStageDistance(rect, stage) case final away?) {
        consider(_Move(distance: away, widthChange: 0, heightChange: 0));
      } else {
        appeared++;
      }
    }
    for (final MapEntry(key: box, value: rect) in before.entries) {
      if (after.containsKey(box) || rect.isEmpty) continue;
      if (_offStageDistance(rect, stage) case final away?) {
        consider(_Move(distance: away, widthChange: 0, heightChange: 0));
      } else {
        left++;
      }
    }
    return _Move(
      distance: largest.distance,
      widthChange: largest.widthChange,
      heightChange: largest.heightChange,
      appeared: appeared,
      left: left,
    );
  }

  static const none = _Move(distance: 0, widthChange: 0, heightChange: 0);

  final double distance;
  final double widthChange;
  final double heightChange;
  final int appeared;
  final int left;

  bool get isNone => _extent == 0 && appeared == 0 && left == 0;

  double get _extent => math.max(distance, math.max(widthChange, heightChange));
}

/// How far [rect] must move to lie wholly past the edge nearest to it of a
/// stage of [stage] size; null when it lies wholly outside the stage.
double? _offStageDistance(Rect rect, Size stage) {
  if (!rect.overlaps(Offset.zero & stage)) return null;
  return [
    rect.right,
    rect.bottom,
    stage.width - rect.left,
    stage.height - rect.top,
  ].reduce(math.min);
}

/// What the Reduced motion readout prints after a trigger: the change at the
/// first frame in which the geometry differs, how many frames it kept
/// changing, the change once it settled, and how many frames the stage
/// repainted.
@immutable
class _Motion {
  const _Motion({
    required this.first,
    required this.frames,
    required this.total,
    required this.repaints,
  }) : isMeasured = true;

  /// The readout of a trigger fired before the component had a box.
  const _Motion.unmeasured()
    : first = _Move.none,
      frames = 0,
      total = _Move.none,
      repaints = 0,
      isMeasured = false;

  final _Move first;
  final int frames;
  final _Move total;
  final int repaints;
  final bool isMeasured;
}

/// The state of one watch of the frames that follow a trigger.
class _MotionWatch {
  _MotionWatch({
    required this.before,
    required this.painted,
    required this.sample,
  });

  final Map<RenderBox, Rect>? before;
  final int sample;

  /// The boxes of the last frame whose geometry differed, else [before].
  Map<RenderBox, Rect>? last;

  /// What the stage's layers drew in the last frame that repainted.
  List<Object?> painted;

  /// The timestamp the current phase began: the first frame read, then the
  /// first frame that changed.
  Duration? since;

  /// The timestamp of the first frame since the last change that left the
  /// component as it was; null while it changes.
  Duration? quietSince;
  _Move? first;
  var frames = 0;
  var repaints = 0;

  bool get isStill => frames == 0 && repaints == 0;
}

/// The component under reduced motion, with a button that fires its trigger
/// and a readout of the frames after each firing: the largest move of any
/// one painted box, and how many frames the stage repainted, which catches
/// a turn, a fade, or a color change that moves no box.
class _MotionScene extends StatefulWidget {
  const _MotionScene({required this.component, required this.trigger});

  final WidgetBuilder component;
  final MotionTrigger? trigger;

  @override
  State<_MotionScene> createState() => _MotionSceneState();
}

class _MotionSceneState extends State<_MotionScene> {
  final _stageKey = GlobalKey();
  final _componentKey = GlobalKey();
  final _paintKey = GlobalKey();

  /// The readout of the last firing; null before the first. Held apart from
  /// this State, so printing it never rebuilds the component.
  final _motion = ValueNotifier<_Motion?>(null);
  var _triggered = false;
  var _sample = 0;

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trigger = widget.trigger;
    return _SideBySide(
      children: [
        ReduceMotionScope(
          reduceMotion: true,
          child: _Stage(
            title: _motionTitle.of(context),
            description: _motionNote.of(context),
            stageKey: _stageKey,
            paintKey: _paintKey,
            below: [
              if (trigger != null) _triggerButton(context, trigger),
              ValueListenableBuilder(
                valueListenable: _motion,
                builder: (context, motion, _) => ColumnLayout(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in _lines(context, trigger, motion))
                      Text(line),
                  ],
                ),
              ),
            ],
            builder: (context) => KeyedSubtree(
              key: _componentKey,
              child: trigger == null
                  ? widget.component(context)
                  : trigger.build(context, _triggered),
            ),
          ),
        ),
      ],
    );
  }

  Widget _triggerButton(BuildContext context, MotionTrigger trigger) {
    final label = trigger.label.of(context);
    return StratumInkWell(
      onTap: _fire,
      semantics: SemanticsProperties(button: true, label: label),
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.all(context.theme.space.md),
          child: Text(
            label,
            style: TextStyle(color: context.theme.color.text.color.brand),
          ),
        ),
      ),
    );
  }

  List<String> _lines(
    BuildContext context,
    MotionTrigger? trigger,
    _Motion? motion,
  ) {
    if (trigger == null) return [_noMotionTrigger.of(context)];
    if (motion == null) return [_triggerToRead.of(context)];
    if (!motion.isMeasured) return [_notMeasured.of(context)];
    return [
      '${_firstFrame.of(context)}: ${_describe(context, motion.first)}',
      '${_framesChanging.of(context)}: ${motion.frames}',
      '${_settled.of(context)}: ${_describe(context, motion.total)}',
      '${_framesRepainted.of(context)}: ${motion.repaints}',
    ];
  }

  String _describe(BuildContext context, _Move move) => [
    '${_movedWord.of(context)} ${_px(move.distance)} px',
    '${_width.of(context)} ${_px(move.widthChange)} px',
    '${_height.of(context)} ${_px(move.heightChange)} px',
    if (move.appeared > 0) '${_appearedWord.of(context)} ${move.appeared}',
    if (move.left > 0) '${_leftWord.of(context)} ${move.left}',
  ].join(', ');

  /// Stores the component's boxes and the stage's layers, flips the
  /// trigger, and watches the frames that follow.
  void _fire() {
    final watch = _MotionWatch(
      before: _componentBoxes(),
      painted: _painted(),
      sample: ++_sample,
    );
    _motion.value = null;
    setState(() => _triggered = !_triggered);
    _watchFrames(watch);
  }

  /// Reads the boxes and the layers once the next frame ended. The first
  /// frame in which either differs from the frame before prints at once; the
  /// watch then counts the frames that keep changing them and prints the
  /// settled total, until both stay as they were for [_settleSpan] or
  /// [_motionWindow] has passed in either phase. A newer firing ends the
  /// watch of an older one.
  void _watchFrames(_MotionWatch watch) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || watch.sample != _sample) return;
      final now = WidgetsBinding.instance.currentSystemFrameTimeStamp;
      final before = watch.before;
      final after = _componentBoxes();
      if (before == null || after == null) {
        _motion.value = const _Motion.unmeasured();
        return;
      }
      final stage = _stageBoxSize();
      final moved = !_Move.across(watch.last ?? before, after, stage).isNone;
      final painted = _painted();
      final repainted = !listEquals(painted, watch.painted);
      watch.since ??= now;
      if (watch.isStill && (moved || repainted)) watch.since = now;
      if (moved) {
        watch.frames++;
        watch.last = after;
        watch.first ??= _Move.across(before, after, stage);
      }
      if (repainted) {
        watch.repaints++;
        watch.painted = painted;
      }
      final quietSince = moved || repainted || watch.isStill
          ? null
          : watch.quietSince ?? now;
      watch.quietSince = quietSince;
      final settled = quietSince != null && now - quietSince >= _settleSpan;
      final isOver = settled || now - watch.since! >= _motionWindow;
      if (moved || repainted || isOver) _motion.value = _motionOf(watch);
      if (!isOver) _watchFrames(watch);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  _Motion _motionOf(_MotionWatch watch) {
    final last = watch.last;
    return _Motion(
      first: watch.first ?? _Move.none,
      frames: watch.frames,
      total: last == null
          ? _Move.none
          : _Move.across(watch.before!, last, _stageBoxSize()),
      repaints: watch.repaints,
    );
  }

  /// The size the stage measured last, which follows its component's height.
  Size _stageBoxSize() =>
      switch (_stageKey.currentContext?.findRenderObject()) {
        RenderBox(hasSize: true, :final size) => size,
        _ => Size.zero,
      };

  /// What the stage's layers drew last; empty before the stage painted.
  List<Object?> _painted() =>
      switch (_paintKey.currentContext?.findRenderObject()) {
        final _RenderPaintWatch watch => watch.painted(),
        _ => const [],
      };

  /// The component's own painted boxes and the boxes of the overlay entries
  /// it opened, each with its rect in the stage's coordinates; null before
  /// the component has a box.
  Map<RenderBox, Rect>? _componentBoxes() {
    final stage = _stageKey.currentContext?.findRenderObject();
    final root = _componentKey.currentContext?.findRenderObject();
    if (stage is! RenderBox || root is! RenderBox) return null;
    if (!stage.attached || !root.attached || !root.hasSize) return null;
    return {
      for (final box in [
        root,
        ..._descendantBoxes(root),
        ..._openedBoxes(root),
      ])
        box: MatrixUtils.transformRect(
          box.getTransformTo(stage),
          Offset.zero & box.size,
        ),
    };
  }

  /// The boxes of every overlay entry of the stage other than the one that
  /// holds [root], leaving out a box that covers the whole overlay, which
  /// only lays its entry out.
  Iterable<RenderBox> _openedBoxes(RenderBox root) sync* {
    final overlay = _componentKey.currentContext
        ?.findAncestorStateOfType<OverlayState>();
    final entries = <RenderObject>[];
    overlay?.context.findRenderObject()?.visitChildren(entries.add);
    for (final entry in entries) {
      if (entry is! RenderBox || !entry.hasSize || _holds(entry, root)) {
        continue;
      }
      for (final box in [entry, ..._descendantBoxes(entry)]) {
        if (box.size.width < _stageWindow.width ||
            box.size.height < _stageWindow.height) {
          yield box;
        }
      }
    }
  }

  bool _holds(RenderObject ancestor, RenderObject node) {
    for (RenderObject? n = node; n != null; n = n.parent) {
      if (identical(n, ancestor)) return true;
    }
    return false;
  }
}

/// [child] on a layer of its own, so the Reduced motion readout can tell the
/// frames in which anything under it drew anew, with no semantics walk.
class _PaintWatch extends SingleChildRenderObjectWidget {
  const _PaintWatch({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPaintWatch();
}

class _RenderPaintWatch extends RenderProxyBox {
  @override
  bool get isRepaintBoundary => true;

  /// The layers under this box in paint order, each by identity, since a
  /// repaint records new picture layers, with the offset, opacity, and
  /// transform a layer can change in place without a repaint.
  List<Object?> painted() {
    final painted = <Object?>[];
    void visit(Layer? first) {
      for (var layer = first; layer != null; layer = layer.nextSibling) {
        painted.add(layer);
        if (layer is OffsetLayer) painted.add(layer.offset);
        if (layer is OpacityLayer) painted.add(layer.alpha);
        if (layer is TransformLayer) painted.add(layer.transform);
        if (layer is ContainerLayer) visit(layer.firstChild);
      }
    }

    final root = layer;
    if (root is ContainerLayer) visit(root.firstChild);
    return painted;
  }
}

String _px(double value) {
  final tenths = (value * 10).round() / 10;
  return tenths == tenths.roundToDouble()
      ? '${tenths.round()}'
      : tenths.toStringAsFixed(1);
}

/// The component once per state with high contrast on, each under its name
/// and the cue that tells it apart without color.
class _HighContrastScene extends StatelessWidget {
  const _HighContrastScene({required this.component, required this.states});

  final WidgetBuilder component;
  final List<AccessibilityState> states;

  @override
  Widget build(BuildContext context) {
    if (states.isEmpty) {
      return _SideBySide(
        children: [
          _Stage(
            title: _highContrastTitle.of(context),
            description: _noStates.of(context),
            highContrast: true,
            builder: component,
          ),
        ],
      );
    }
    return _SideBySide(
      children: [
        for (final state in states)
          _Stage(
            title: '${state.name.of(context)} · ${state.cue.of(context)}',
            description: _highContrastNote.of(context),
            highContrast: true,
            builder: state.build,
          ),
      ],
    );
  }
}

/// The component once per bundled theme and mode of the toolbar's list, or
/// in the ambient theme alone when no list is above.
class _EveryThemeScene extends StatelessWidget {
  const _EveryThemeScene({required this.component});

  final WidgetBuilder component;

  @override
  Widget build(BuildContext context) {
    final themes = CatalogThemesScope.maybeOf(context);
    if (themes == null || themes.isEmpty) {
      return _SideBySide(
        children: [
          _Stage(
            title: _currentTheme.of(context),
            description: _themeNote.of(context),
            builder: component,
          ),
        ],
      );
    }
    return _SideBySide(
      children: [
        for (final MapEntry(:key, :value) in themes.entries)
          _Stage(
            title: key,
            description: _themeNote.of(context),
            themes: value.themes,
            themeMode: value.mode,
            readout: _Readout.ratios,
            builder: component,
          ),
      ],
    );
  }
}

/// Cards in a row that wraps, so a narrow window stacks them.
class _SideBySide extends StatelessWidget {
  const _SideBySide({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => WrapLayout(
    scroll: const Scroll(),
    gap: _sceneGap,
    runGap: _sceneGap,
    children: children,
  );
}

/// The recipe of a card's title.
final _cardTitleStyle = StratumTextStyle.header.s18;

/// The recipe of a card's description, the kit's muted caption.
final _cardCaptionStyle = StratumTextStyle.body.s12.colorTertiary;

/// The recipe of what prints under a card's stage.
final _cardBodyStyle = StratumTextStyle.body.s14;
const _fallbackBorder = Color(0xFFBDBDBD);
const _fallbackBorderWidth = 1.0;
const _fallbackHeaderFill = Colors.black12;

/// One Accessibility case as a card: its title, a muted description, the
/// stage in a border, then [below] under the stage in the body text style.
/// With no Stratum theme above, the texts take the ambient style and the
/// border a fixed gray.
class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({
    required this.title,
    required this.description,
    required this.stage,
    this.below = const [],
  });

  final String title;
  final String description;
  final Widget stage;

  /// The readout table, the Escape and gesture lines, or the motion values.
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final theme = StratumThemeApplication.maybeOf(context);
    final borderWidth = theme?.border.sm ?? _fallbackBorderWidth;
    final body = theme == null ? null : _cardBodyStyle.build(context);
    return ContainerLayout(
      key: accessibilityCardKey,
      style: WidgetStyle(width: _stageBoxWidth + borderWidth * 2),
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: _labelGap,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme == null ? null : _cardTitleStyle.build(context),
            ),
          ),
          Text(
            description,
            style: theme == null ? null : _cardCaptionStyle.build(context),
          ),
          ContainerLayout(
            style: WidgetStyle(
              border: Border.all(
                color: theme?.color.border.defaults.normal ?? _fallbackBorder,
                width: borderWidth,
              ),
              padding: EdgeInsets.all(borderWidth),
            ),
            child: stage,
          ),
          for (final item in below)
            body == null ? item : DefaultTextStyle(style: body, child: item),
        ],
      ),
    );
  }
}

/// [builder] on a stage 390 wide and as tall as the component and the
/// entries it opens, at most 480, with 12 px of padding inside the card's
/// border on every side, shown as a card under [title] and [description]. The stage has its own
/// window size, [textScaler], [textDirection], theme, and [highContrast],
/// and an [Overlay] of its own so a notice the component opens draws inside
/// the stage. The stage has no `Navigator`, so a route draws outside it.
///
/// Each setting falls back to the ambient value. With [markOverflow], a mark
/// outlines each text and each flex that overflows. With a [readout], the
/// stage's measured values print under it and its marks paint above it;
/// [below] prints after them. [stageKey] sits on the stage's box when no
/// [readout] owns that key; with [paintKey], the stage paints on a layer of
/// its own under that key.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.title,
    required this.description,
    this.below = const [],
    this.textScaler,
    this.textDirection,
    this.themes,
    this.themeMode,
    this.highContrast = false,
    this.markOverflow = false,
    this.readout,
    this.stageKey,
    this.paintKey,
    required this.builder,
  });

  final String title;
  final String description;
  final List<Widget> below;
  final TextScaler? textScaler;
  final TextDirection? textDirection;
  final StratumThemeSet? themes;
  final ThemeMode? themeMode;
  final bool highContrast;
  final bool markOverflow;
  final _Readout? readout;
  final Key? stageKey;
  final Key? paintKey;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final readout = this.readout;
    return readout == null
        ? _card(_frame(context, null), const [])
        : _MeasuredStage(readout: readout, frame: _frame, card: _card);
  }

  Widget _card(Widget stage, List<Widget> readout) => _ScenarioCard(
    title: title,
    description: description,
    stage: stage,
    below: [...readout, ...below],
  );

  /// The overlay lays out at 390 by 480, so content that fills its parent,
  /// the component or an entry it opens, takes 480; the [_HugStage] around
  /// it takes the height of what the component and its entries draw. The
  /// stage's window, theme, and background sit above the padding, so the
  /// padding takes the stage's own background.
  Widget _frame(BuildContext context, _StageParts? parts) {
    final marksOf = parts?.marksOf ?? (markOverflow ? _overflowMarks : null);
    final focus = parts?.focus;
    final overlay = Overlay.wrap(
      alwaysSizeToContent: true,
      clipBehavior: Clip.none,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: _HugContent(child: Builder(builder: builder)),
      ),
    );
    final marked = marksOf == null
        ? overlay
        : _MarkLayer(
            marksOf: marksOf,
            palette: _MarkPalette(context),
            child: overlay,
          );
    final badges = parts?.badges ?? const <_Badge>[];
    final fitted = ContainerLayout(
      fit: BoxFit.contain,
      style: WidgetStyle(width: _stageWidth),
      child: KeyedSubtree(
        key: parts?.stageKey ?? stageKey,
        child: _HugStage(
          key: accessibilityStageKey,
          child: parts == null
              ? marked
              : _BadgeLayer(
                  badges: badges,
                  color: _MarkPalette(context).outline,
                  child: marked,
                ),
        ),
      ),
    );
    final paintKey = this.paintKey;
    final padded = ContainerLayout(
      style: WidgetStyle(
        padding: const EdgeInsets.all(_stagePadding),
        clipBehavior: Clip.hardEdge,
      ),
      child: paintKey == null
          ? fitted
          : _PaintWatch(key: paintKey, child: fitted),
    );
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        size: _stageWindow,
        textScaler: textScaler ?? MediaQuery.textScalerOf(context),
        highContrast: highContrast || MediaQuery.highContrastOf(context),
      ),
      child: WindowSizeScope(
        child: _StageTheme(
          themes: themes,
          themeMode: themeMode,
          highContrast: highContrast,
          child: Directionality(
            textDirection: textDirection ?? Directionality.of(context),
            child: focus == null
                ? padded
                : FocusScope(
                    node: focus.scope,
                    child: FocusTraversalGroup(
                      policy: focus.policy,
                      child: padded,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// A stage box 390 wide that lays [child], the stage's overlay, out at 390
/// by 480 and takes the height of what it draws: the larger of the bottom of
/// the component under its [_HugContent] and the bottom of every box of an
/// entry the component opened, at most 480. It hit tests and reports
/// semantics within that height but does not clip: the stage's padded box
/// does, so paint just outside the component shows inside the padding.
///
/// The overlay reaches the box with no relayout boundary between, so a
/// component that resizes, or an entry it inserts or removes, resizes the
/// stage in the same frame. An entry that relayouts on its own resizes it at
/// the stage's next layout. Positions are layout offsets with paint
/// transforms left out, so an entry that slides in counts where it lands.
class _HugStage extends SingleChildRenderObjectWidget {
  const _HugStage({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHugStage();
}

class _RenderHugStage extends RenderProxyBox {
  _RenderHugContent? _content;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size.zero);
      return;
    }
    child.layout(_stageConstraints, parentUsesSize: true);
    var bottom = 0.0;
    // Only a parent may read a child's size during layout; a layout callback
    // lets this box read the sizes further down, which it only reads.
    invokeLayoutCallback<BoxConstraints>((_) => bottom = _drawnBottom());
    size = constraints.constrain(
      Size(_stageWidth, math.min(bottom, _stageMaxHeight)),
    );
  }

  /// The bottom, in this box's coordinates, of the component and of every
  /// box the entries it opened lay out, leaving out a box that covers the
  /// whole overlay, which only lays its entry out.
  double _drawnBottom() {
    final content = _content;
    if (content == null || !content.hasSize) return 0;
    final at = _layoutOffset(content);
    if (at == null) return 0;
    var bottom = at.dy + content.size.height;
    // The content's parent is the Align that roots its entry in the overlay.
    final entry = content.parent;
    final theater = entry?.parent;
    final theaterAt = theater == null ? null : _layoutOffset(theater);
    if (theater == null || theaterAt == null) return bottom;
    void visit(RenderObject node, Offset offset) {
      if (node is RenderOffstage && node.offstage) return;
      if (node is RenderBox && node.hasSize) {
        final coversOverlay =
            node.size.width >= _stageWidth &&
            node.size.height >= _stageMaxHeight;
        if (!coversOverlay && !node.size.isEmpty) {
          bottom = math.max(bottom, offset.dy + node.size.height);
        }
      }
      node.visitChildren((child) {
        if (child is RenderSliver) return;
        final data = child.parentData;
        visit(child, data is BoxParentData ? offset + data.offset : offset);
      });
    }

    theater.visitChildren((other) {
      if (identical(other, entry)) return;
      final data = other.parentData;
      visit(other, data is BoxParentData ? theaterAt + data.offset : theaterAt);
    });
    return bottom;
  }

  /// Where [node] lies in this box by layout offsets alone; null when it is
  /// not a descendant.
  Offset? _layoutOffset(RenderObject node) {
    var offset = Offset.zero;
    for (RenderObject? n = node; n != null; n = n.parent) {
      if (identical(n, this)) return offset;
      final data = n.parentData;
      if (data is BoxParentData) offset += data.offset;
    }
    return null;
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) => Offset.zero & size;
}

/// Marks the component inside its stage's overlay, so the [_HugStage] above
/// reads its size and finds the entries beside it.
class _HugContent extends SingleChildRenderObjectWidget {
  const _HugContent({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHugContent();
}

class _RenderHugContent extends RenderProxyBox {
  _RenderHugStage? _stage;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (var node = parent; node != null; node = node.parent) {
      if (node is _RenderHugStage) {
        _stage = node.._content = this;
        return;
      }
    }
  }

  @override
  void detach() {
    final stage = _stage;
    if (stage != null && identical(stage._content, this)) {
      stage._content = null;
    }
    _stage = null;
    super.detach();
  }
}

/// A [StratumThemeApplication] of the stage's own [themes] and [themeMode], else of
/// the ambient application's, inside the stage, so
/// the Material theme resolves under the stage's window size and text scale.
/// The stage paints the active background and default text style itself, as
/// the toolbar's theme setting does for the page. Without an application
/// above or a theme set given, the stage has none either.
class _StageTheme extends StatelessWidget {
  const _StageTheme({
    required this.themes,
    required this.themeMode,
    required this.highContrast,
    required this.child,
  });

  final StratumThemeSet? themes;
  final ThemeMode? themeMode;

  /// Whether the stage forces the high-contrast data, whatever the toolbar's
  /// own high-contrast setting says.
  final bool highContrast;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final outer = context
        .dependOnInheritedWidgetOfExactType<StratumThemeApplication>();
    final set = themes ?? outer?.themes;
    if (set == null) return child;
    return StratumThemeApplication(
      themes: set,
      themeMode: themeMode ?? outer?.themeMode ?? ThemeMode.system,
      highContrast: highContrast
          ? StratumHighContrastMode.on
          : outer?.highContrast ?? StratumHighContrastMode.system,
      child: Builder(
        builder: (context) => ContainerLayout(
          style: WidgetStyle(
            backgroundColor: StratumThemeApplication.of(context)
                .color
                .background
                .defaults
                .normal,
          ),
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.bodyMedium!,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// What a [_Mark] says; the layer colors it from the theme at paint time, so
/// a theme change recolors marks with no new measure.
enum _MarkKind { negative, warning, outline }

/// One outline a [_MarkLayer] paints over the component.
@immutable
class _Mark {
  const _Mark({required this.rect, required this.kind});

  final Rect rect;
  final _MarkKind kind;

  @override
  bool operator ==(Object other) =>
      other is _Mark && other.rect == rect && other.kind == kind;

  @override
  int get hashCode => Object.hash(rect, kind);
}

/// Finds the marks to paint over [layer], in the layer's own coordinates.
typedef _MarksOf = List<_Mark> Function(RenderBox layer);

/// [child] with the marks [marksOf] finds painted above it in the colors of
/// [palette], found again at every paint, so they follow whatever the
/// component lays out last.
///
/// The layer takes the child's size and passes pointers and semantics
/// through, so the marks change neither layout, hit testing, nor the
/// semantics tree.
class _MarkLayer extends SingleChildRenderObjectWidget {
  const _MarkLayer({
    required this.marksOf,
    required this.palette,
    required Widget super.child,
  }) : super(key: accessibilityMarksKey);

  final _MarksOf marksOf;
  final _MarkPalette palette;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMarkLayer(marksOf, palette);

  @override
  void updateRenderObject(BuildContext context, _RenderMarkLayer renderObject) {
    renderObject
      ..marksOf = marksOf
      ..palette = palette;
  }
}

class _RenderMarkLayer extends RenderProxyBox {
  _RenderMarkLayer(this._marksOf, this._palette);

  _MarksOf _marksOf;
  _MarkPalette _palette;

  set marksOf(_MarksOf value) {
    if (_marksOf == value) return;
    _marksOf = value;
    markNeedsPaint();
  }

  set palette(_MarkPalette value) {
    if (_palette == value) return;
    _palette = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    for (final mark in _marksOf(this)) {
      context.canvas.drawRect(
        mark.rect.shift(offset),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _markStrokeWidth
          ..color = _palette.of(mark.kind),
      );
    }
  }
}

/// The focus scope of a stage that numbers its focus stops, the policy that
/// moves Tab among them, and the way back out on Escape.
class _StageFocus {
  /// Skips traversal until [hasStops] turns true, so Tab from outside passes
  /// over a stage with no stop instead of landing on the empty scope.
  late final scope = FocusScopeNode(
    debugLabel: 'accessibility stage',
    onKeyEvent: _onKey,
    skipTraversal: true,
  );

  set hasStops(bool value) => scope.skipTraversal = !value;
  final policy = _StagePolicy();
  var _entered = false;
  FocusNode? _outside;

  void dispose() => scope.dispose();

  /// Puts focus on the scope once, so the first Tab lands on its first stop
  /// and Tab stays inside the stage, and keeps the node that held focus
  /// before, for Escape to hand focus back to.
  void enter() {
    if (_entered) return;
    _entered = true;
    _outside = FocusManager.instance.primaryFocus;
    scope.requestScopeFocus();
  }

  /// Escape that no stop inside handled hands focus back out of the stage.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !scope.hasFocus) {
      return KeyEventResult.ignored;
    }
    _leave();
    return KeyEventResult.handled;
  }

  /// Focuses the node that held focus before the stage took it, when it is
  /// still mounted and outside the stage; else moves focus to the scope
  /// around the stage.
  void _leave() {
    final outside = _outside;
    final isBack =
        outside != null &&
        (outside.context?.mounted ?? false) &&
        outside.canRequestFocus &&
        !scope.ancestors.contains(outside) &&
        !outside.ancestors.contains(scope);
    if (isBack) {
      outside.requestFocus();
    } else {
      scope.unfocus();
    }
  }
}

/// The stage's Tab policy, which also lists the stage's stops in the order
/// Tab visits them.
class _StagePolicy extends ReadingOrderTraversalPolicy {
  /// The stops of [scope] in the order Tab visits them, as Flutter's Tab
  /// sorts them: the stops of each [FocusTraversalGroup] by that group's
  /// own policy, nested as the groups nest, and the stops of a nested scope
  /// in place of the scope. A nested scope that keeps Tab inside itself ends
  /// the order, since Tab never reaches a stop past it. [groups] maps the
  /// focus node of each group under [scope] to its policy; [fallback] sorts
  /// the stops in no group.
  List<FocusNode> tabOrder(
    FocusScopeNode scope,
    Map<FocusNode, FocusTraversalPolicy> groups, {
    required FocusTraversalPolicy fallback,
  }) {
    final order = <FocusNode>[];
    _visitScope(scope, groups, fallback, order);
    return order;
  }

  /// Adds the stops of [scope] to [order] in Tab order; true when Tab, once
  /// inside [scope], never leaves it.
  bool _visitScope(
    FocusScopeNode scope,
    Map<FocusNode, FocusTraversalPolicy> groups,
    FocusTraversalPolicy fallback,
    List<FocusNode> order,
  ) {
    final members = <FocusNode?, List<FocusNode>>{};
    for (final node in _ownDescendants(scope)) {
      if (groups.containsKey(node) ||
          (node.canRequestFocus && !node.skipTraversal)) {
        (members[_groupOf(node, scope, groups)] ??= []).add(node);
      }
    }
    bool visit(FocusNode? group) {
      final policy = group == null ? fallback : groups[group]!;
      for (final node in policy.sortDescendants(members[group] ?? [], scope)) {
        if (groups.containsKey(node)) {
          if (visit(node)) return true;
        } else if (node is FocusScopeNode) {
          if (_visitNested(node, groups, policy, order)) return true;
        } else {
          order.add(node);
        }
      }
      return false;
    }

    return visit(null);
  }

  /// Adds the stops of the nested [scope], or the scope itself when it has
  /// none, to [order]; true when Tab stays inside it: its edge behavior keeps
  /// Tab in, or a scope nested in it does.
  bool _visitNested(
    FocusScopeNode scope,
    Map<FocusNode, FocusTraversalPolicy> groups,
    FocusTraversalPolicy fallback,
    List<FocusNode> order,
  ) {
    final start = order.length;
    final holdsInside = _visitScope(scope, groups, fallback, order);
    if (order.length == start) order.add(scope);
    return holdsInside ||
        scope.traversalEdgeBehavior != TraversalEdgeBehavior.parentScope;
  }

  /// The nearest group node above [node] inside [scope], else null.
  FocusNode? _groupOf(
    FocusNode node,
    FocusScopeNode scope,
    Map<FocusNode, FocusTraversalPolicy> groups,
  ) {
    for (var n = node.parent; n != null && n != scope; n = n.parent) {
      if (groups.containsKey(n)) return n;
    }
    return null;
  }

  /// The nodes under [node], leaving out what sits inside a nested scope.
  Iterable<FocusNode> _ownDescendants(FocusNode node) sync* {
    for (final child in node.children) {
      yield child;
      if (child is! FocusScopeNode) yield* _ownDescendants(child);
    }
  }
}

/// What a [_MeasuredStage] hands the frame it draws.
class _StageParts {
  const _StageParts({
    required this.marksOf,
    required this.stageKey,
    required this.badges,
    required this.focus,
  });

  final _MarksOf marksOf;
  final Key stageKey;
  final List<_Badge> badges;

  /// Set when the stage keeps Tab inside itself and numbers its stops.
  final _StageFocus? focus;
}

/// A focus stop and where it sits in the stage's coordinates.
@immutable
class _SeenStop {
  const _SeenStop({required this.node, required this.rect});

  final FocusNode node;
  final Rect rect;

  @override
  bool operator ==(Object other) =>
      other is _SeenStop && other.node == node && other.rect == rect;

  @override
  int get hashCode => Object.hash(node, rect);
}

/// The [label] of one focus stop or node, its number or the numbers of the
/// nodes that share a corner, drawn at [at] in the stage's coordinates, above
/// the stop when [above] and inside its top-left corner otherwise.
@immutable
class _Badge {
  const _Badge({required this.at, required this.label, required this.above});

  final Offset at;
  final String label;
  final bool above;

  @override
  bool operator ==(Object other) =>
      other is _Badge &&
      other.at == at &&
      other.label == label &&
      other.above == above;

  @override
  int get hashCode => Object.hash(at, label, above);
}

/// The numbers of the nodes that share one badge, and the node the badge
/// sits on: the one whose top-left corner is the leftmost, then the highest.
@immutable
class _BadgeGroup {
  const _BadgeGroup({required this.numbers, required this.stop});

  final List<int> numbers;
  final Rect stop;

  String get label => numbers.join(', ');

  _BadgeGroup mergedWith(_BadgeGroup other) {
    final otherFirst =
        other.stop.left < stop.left ||
        (other.stop.left == stop.left && other.stop.top < stop.top);
    return _BadgeGroup(
      numbers: [...numbers, ...other.numbers]..sort(),
      stop: otherFirst ? other.stop : stop,
    );
  }
}

/// [child] with each [badges] number drawn above it, in an ink that reads on
/// [color]. A stop with room above it gets its number there, outside the stop,
/// so the number hides nothing of the stop's own look.
///
/// A number takes no pointer and no semantics node, and the stack takes the
/// child's size, so the numbers change neither layout, hit testing, nor the
/// semantics tree. The stack stays in place with no badge, so the component
/// under it keeps its State when the first stops appear.
class _BadgeLayer extends StatelessWidget {
  const _BadgeLayer({
    required this.badges,
    required this.color,
    required this.child,
  });

  final List<_Badge> badges;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ink = color.computeLuminance() > _darkInkAbove
        ? _badgeDarkInk
        : _badgeLightInk;
    final base = Theme.of(context).textTheme.labelSmall ?? const TextStyle();
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child,
        for (final badge in badges)
          Positioned(
            left: badge.at.dx,
            top: badge.at.dy,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: FractionalTranslation(
                  translation: Offset(0, badge.above ? -1 : 0),
                  child: ContainerLayout(
                    style: WidgetStyle(
                      backgroundColor: color,
                      padding: _badgePadding,
                    ),
                    child: Text(
                      badge.label,
                      textScaler: TextScaler.noScaling,
                      style: base.copyWith(color: ink),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The marks of [layer]'s subtree that overflow: each text that exceeds its
/// lines or, with no wrap, its width, and each flex whose children run past
/// its own size on the main axis.
List<_Mark> _overflowMarks(RenderBox layer) => [
  for (final box in _descendantBoxes(layer))
    if (switch (box) {
      RenderParagraph() => _textOverflows(box),
      RenderFlex() => _runsPastMainAxis(box),
      _ => false,
    })
      _Mark(
        rect: MatrixUtils.transformRect(
          box.getTransformTo(layer),
          Offset.zero & box.size,
        ),
        kind: _MarkKind.negative,
      ),
];

bool _textOverflows(RenderParagraph paragraph) =>
    paragraph.didExceedMaxLines ||
    (!paragraph.softWrap &&
        paragraph.getMaxIntrinsicWidth(double.infinity) >
            paragraph.size.width + _overflowTolerance);

/// The painted boxes below [root], in no order.
Iterable<RenderBox> _descendantBoxes(RenderObject root) sync* {
  final pending = [..._paintedChildren(root)];
  while (pending.isNotEmpty) {
    final node = pending.removeLast();
    if (node is RenderBox && node.hasSize) yield node;
    pending.addAll(_paintedChildren(node));
  }
}

/// The children [node] paints: none of an offstage box, the shown child of
/// an indexed stack, the slivers a viewport shows, and the children of a
/// sliver list inside its paint extent; every child otherwise.
List<RenderObject> _paintedChildren(RenderObject node) {
  if (node is RenderOffstage && node.offstage) return const [];
  final children = <RenderObject>[];
  node.visitChildren(children.add);
  return switch (node) {
    RenderIndexedStack(:final index) => [
      if (index != null && index < children.length) children[index],
    ],
    RenderSliverMultiBoxAdaptor() => [
      for (
        var child = node.firstChild;
        child != null;
        child = node.childAfter(child)
      )
        if (child.hasSize && _paintsInSliver(node, child)) child,
    ],
    _ => [
      for (final child in children)
        if (child is! RenderSliver || (child.geometry?.visible ?? false)) child,
    ],
  };
}

/// Whether [child] lies in [sliver]'s paint extent, as the sliver's own
/// paint decides.
bool _paintsInSliver(RenderSliverMultiBoxAdaptor sliver, RenderBox child) {
  final from = sliver.childMainAxisPosition(child);
  final extent = sliver.constraints.axis == Axis.horizontal
      ? child.size.width
      : child.size.height;
  return from < sliver.constraints.remainingPaintExtent && from + extent > 0;
}

bool _runsPastMainAxis(RenderFlex flex) {
  final horizontal = flex.direction == Axis.horizontal;
  final extent = horizontal ? flex.size.width : flex.size.height;
  var start = 0.0;
  var end = 0.0;
  for (
    var child = flex.firstChild;
    child != null;
    child = (child.parentData! as FlexParentData).nextSibling
  ) {
    final offset = (child.parentData! as FlexParentData).offset;
    final from = horizontal ? offset.dx : offset.dy;
    final size = horizontal ? child.size.width : child.size.height;
    start = math.min(start, from);
    end = math.max(end, from + size);
  }
  return start < -_overflowTolerance || end > extent + _overflowTolerance;
}

const _snippetLength = 24;
const _ratioDigits = 2;
const _fallbackNegative = Color(0xFFD32F2F);
const _fallbackWarning = Color(0xFFFFA000);
const _fallbackOutline = Color(0xFF1976D2);

const _noText = SampleText(
  th: 'ส่วนประกอบนี้ไม่แสดงข้อความ',
  en: 'This component draws no text',
);
const _backgroundNotSolid = SampleText(
  th: 'พื้นหลังไม่ใช่สีเรียบ',
  en: 'Background not solid',
);
const _noTargets = SampleText(
  th: 'ไม่มีเป้าหมายที่แตะได้',
  en: 'No tap targets',
);
const _noNodes = SampleText(th: 'ไม่มีโหนดความหมาย', en: 'No semantics nodes');
const _noFocusStops = SampleText(th: 'ไม่มีจุดโฟกัส', en: 'No focus stops');
const _numberHeader = SampleText(th: '#', en: '#');
const _textHeader = SampleText(th: 'ข้อความ', en: 'Text');
const _ratioHeader = SampleText(th: 'ความต่างสี', en: 'Contrast ratio');
const _sizeHeader = SampleText(th: 'ขนาด', en: 'Size');
const _roleHeader = SampleText(th: 'บทบาท', en: 'Role');
const _labelHeader = SampleText(th: 'ป้ายกำกับ', en: 'Label');
const _valueHeader = SampleText(th: 'ค่า', en: 'Value');
const _stateHeader = SampleText(th: 'สถานะ', en: 'State');

const _roleText = SampleText(th: 'ข้อความ', en: 'text');
const _roleButton = SampleText(th: 'ปุ่ม', en: 'button');
const _roleLink = SampleText(th: 'ลิงก์', en: 'link');
const _roleTextField = SampleText(th: 'ช่องข้อความ', en: 'text field');
const _roleSlider = SampleText(th: 'แถบเลื่อน', en: 'slider');
const _roleHeading = SampleText(th: 'หัวข้อ', en: 'heading');
const _roleImage = SampleText(th: 'รูปภาพ', en: 'image');
const _roleCheckbox = SampleText(th: 'ช่องกาเครื่องหมาย', en: 'checkbox');
const _roleRadio = SampleText(th: 'ปุ่มตัวเลือก', en: 'radio');
const _roleSwitch = SampleText(th: 'สวิตช์', en: 'switch');

const _stateDisabled = SampleText(th: 'ปิดใช้งาน', en: 'disabled');
const _stateSelected = SampleText(th: 'เลือกอยู่', en: 'selected');
const _stateChecked = SampleText(th: 'ติ๊กแล้ว', en: 'checked');
const _stateUnchecked = SampleText(th: 'ยังไม่ติ๊ก', en: 'unchecked');
const _stateMixed = SampleText(th: 'ติ๊กบางส่วน', en: 'mixed');
const _stateOn = SampleText(th: 'เปิด', en: 'on');
const _stateOff = SampleText(th: 'ปิด', en: 'off');
const _stateExpanded = SampleText(th: 'ขยายอยู่', en: 'expanded');
const _stateCollapsed = SampleText(th: 'ย่ออยู่', en: 'collapsed');
const _stateFocused = SampleText(th: 'โฟกัสอยู่', en: 'focused');
const _stateRequired = SampleText(th: 'จำเป็น', en: 'required');
const _stateReadOnly = SampleText(th: 'อ่านอย่างเดียว', en: 'read only');

/// What a stage measures and prints beside its component.
enum _Readout {
  ratios,
  contrastAndLabels,
  targetSize,
  screenReader,
  focusOrder;

  bool get isRenderDerived => this == ratios || this == contrastAndLabels;

  /// Whether the readout follows the focus stops of the stage, which move
  /// with layout and with the focus tree.
  bool get followsFocus => this == focusOrder;

  bool get needsSemantics =>
      this == contrastAndLabels || this == targetSize || this == screenReader;

  /// Whether the first column of the readout numbers its rows.
  bool get hasNumberColumn => this == targetSize || this == screenReader;
}

/// The hit size a target needs: [minimum] everywhere, and the platform's own
/// guideline above it.
abstract final class _TargetFloor {
  static const minimum = Size(24, 24);

  static Size platform(TargetPlatform platform) => switch (platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => const Size(44, 44),
    _ => const Size(48, 48),
  };

  static bool isBelow(Size size, Size floor) =>
      size.width < floor.width || size.height < floor.height;
}

/// The mark colors of the active theme, or fixed ones with no theme above.
class _MarkPalette {
  _MarkPalette(BuildContext context)
    : _border = StratumThemeApplication.maybeOf(context)?.color.border.color;

  final StratumColorBorderColorTokens? _border;

  Color get negative => _border?.negative ?? _fallbackNegative;
  Color get warning => _border?.warning ?? _fallbackWarning;
  Color get outline => _border?.brand ?? _fallbackOutline;

  Color of(_MarkKind kind) => switch (kind) {
    _MarkKind.negative => negative,
    _MarkKind.warning => warning,
    _MarkKind.outline => outline,
  };

  @override
  bool operator ==(Object other) =>
      other is _MarkPalette && other._border == _border;

  @override
  int get hashCode => _border.hashCode;
}

/// One cell of a readout row: a text of its own or labels read in the
/// toolbar's language.
@immutable
class _Cell {
  const _Cell.text(String this.value) : labels = const [];
  const _Cell.labels(this.labels) : value = null;

  final String? value;
  final List<SampleText> labels;

  String of(BuildContext context) =>
      value ?? labels.map((label) => label.of(context)).join(', ');

  @override
  bool operator ==(Object other) =>
      other is _Cell &&
      other.value == value &&
      listEquals(other.labels, labels);

  @override
  int get hashCode => Object.hash(value, Object.hashAll(labels));
}

/// One row of a readout; a header row names the columns under it.
@immutable
class _Row {
  const _Row(this.cells) : isHeader = false;
  const _Row.header(this.cells) : isHeader = true;

  final List<_Cell> cells;
  final bool isHeader;

  @override
  bool operator ==(Object other) =>
      other is _Row &&
      other.isHeader == isHeader &&
      listEquals(other.cells, cells);

  @override
  int get hashCode => Object.hash(isHeader, Object.hashAll(cells));
}

/// Holds a semantics handle while a scenario is mounted, so the semantics
/// tree exists although the catalog runs with it off, and reads that tree.
class _SemanticsWalk {
  _SemanticsWalk() : _handle = SemanticsBinding.instance.ensureSemantics();

  final SemanticsHandle _handle;

  void dispose() => _handle.dispose();

  /// The nodes of the semantics tree of [box]'s own view whose center lies
  /// in [box], in one pass over the tree. A node merged into its parent is
  /// left out, since a screen reader reads the parent alone.
  ///
  /// The tree's rects carry the view's device pixel ratio; the walk starts
  /// from its inverse, so each node's rect is in logical px, as [box]'s is.
  List<_SeenNode> nodesIn(RenderBox box) {
    _semanticsWalks++;
    final root = box.owner?.semanticsOwner?.rootSemanticsNode;
    if (root == null) return const [];
    final view = box.owner?.rootNode;
    final toLogical = view is RenderView
        ? Matrix4.tryInvert(view.configuration.toMatrix())
        : null;
    final area = _globalRect(box);
    final found = <_SeenNode>[];
    void visit(SemanticsNode node, Matrix4 parent) {
      final transform = node.transform;
      final matrix = transform == null ? parent : parent.multiplied(transform);
      final rect = MatrixUtils.transformRect(matrix, node.rect);
      if (!node.isMergedIntoParent &&
          !node.isInvisible &&
          area.contains(rect.center)) {
        found.add(_SeenNode(data: node.getSemanticsData(), rect: rect));
      }
      node.visitChildren((child) {
        visit(child, matrix);
        return true;
      });
    }

    visit(root, toLogical ?? Matrix4.identity());
    return found;
  }
}

var _semanticsWalks = 0;

/// How many times the semantics tree was walked since the process began.
@visibleForTesting
int get accessibilitySemanticsWalks => _semanticsWalks;

var _focusSorts = 0;

/// How many times the focus stops of a stage were sorted since the process
/// began.
@visibleForTesting
int get accessibilityFocusSorts => _focusSorts;

/// A semantics node read once, with its rect in the coordinates of the view.
class _SeenNode {
  const _SeenNode({required this.data, required this.rect});

  final SemanticsData data;
  final Rect rect;
}

Rect _globalRect(RenderBox box) =>
    MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// A tap or key target found in the semantics tree, in the stage's own
/// logical px.
class _Target {
  const _Target({required this.label, required this.rect});

  final String label;
  final Rect rect;

  /// The size the readout prints, so a mark and its line always agree.
  Size get printedSize =>
      Size(rect.width.roundToDouble(), rect.height.roundToDouble());
}

/// A stage with its measured values printed under it, and its marks painted
/// above it by a [_MarkLayer] from the last measure.
///
/// One post-frame measure reads what the readout needs, queued once per
/// frame from three sources: the first build, the view's semantics owner
/// whenever the semantics tree changes, and the layer's paint for a readout
/// drawn from the render tree. A paint-only loop therefore walks no
/// semantics tree.
class _MeasuredStage extends StatefulWidget {
  const _MeasuredStage({
    required this.readout,
    required this.frame,
    required this.card,
  });

  final _Readout readout;

  /// Builds the stage from the [_StageParts] the measure keeps current.
  final Widget Function(BuildContext context, _StageParts parts) frame;

  /// Builds the card that shows the stage with the readout under it.
  final Widget Function(Widget stage, List<Widget> readout) card;

  @override
  State<_MeasuredStage> createState() => _MeasuredStageState();
}

class _MeasuredStageState extends State<_MeasuredStage> {
  final _stageKey = GlobalKey();
  _SemanticsWalk? _walk;
  SemanticsOwner? _owner;
  List<_Row> _rows = const [];
  List<_Mark> _marks = const [];
  List<_Badge> _badges = const [];
  _StageFocus? _focus;
  List<_SeenStop>? _seenStops;
  late Color _canvas;
  var _semanticsDirty = true;
  var _renderDirty = true;
  var _queued = false;

  @override
  void initState() {
    super.initState();
    _walk = _newWalk();
    _attachFocus();
    _queue();
  }

  @override
  void didUpdateWidget(_MeasuredStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.readout == widget.readout) return;
    _unsubscribe();
    _walk?.dispose();
    _walk = _newWalk();
    _detachFocus();
    _attachFocus();
    _rows = const [];
    _marks = const [];
    _badges = const [];
    _repaintLayer();
    _queue(semantics: true, render: true);
  }

  @override
  void dispose() {
    _unsubscribe();
    _walk?.dispose();
    _detachFocus();
    super.dispose();
  }

  _SemanticsWalk? _newWalk() =>
      widget.readout.needsSemantics ? _SemanticsWalk() : null;

  void _attachFocus() {
    if (!widget.readout.followsFocus) return;
    _focus = _StageFocus();
    _seenStops = null;
    FocusManager.instance.addListener(_onFocus);
  }

  void _detachFocus() {
    final focus = _focus;
    if (focus == null) return;
    FocusManager.instance.removeListener(_onFocus);
    focus.dispose();
    _focus = null;
  }

  /// The focus tree changed, which no frame may follow: asks for one so the
  /// measure runs, and forgets the seen stops so it sorts them again, since
  /// a roving group's place in Tab order follows its last-focused stop.
  void _onFocus() {
    _seenStops = null;
    _queue(render: true);
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    _canvas = Theme.of(context).canvasColor;
    return widget.card(
      widget.frame(
        context,
        _StageParts(
          marksOf: _marksOf,
          stageKey: _stageKey,
          badges: _badges,
          focus: _focus,
        ),
      ),
      [
        if (_rows.isNotEmpty)
          _ReadoutTable(
            rows: _rows,
            hasNumberColumn: widget.readout.hasNumberColumn,
          ),
      ],
    );
  }

  /// Asks for one measure after this frame. The semantics owner's listener
  /// and the layer's paint only call this: neither may rebuild or repaint at
  /// that point, since no frame is scheduled from there.
  void _queue({bool semantics = false, bool render = false}) {
    _semanticsDirty |= semantics;
    _renderDirty |= render;
    if (_queued) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      _measure();
    });
  }

  void _subscribe(RenderBox stage) {
    final owner = stage.owner?.semanticsOwner;
    if (identical(owner, _owner)) return;
    _unsubscribe();
    _owner = owner?..addListener(_onSemantics);
  }

  void _unsubscribe() {
    _owner?.removeListener(_onSemantics);
    _owner = null;
  }

  void _onSemantics() => _queue(semantics: true);

  void _repaintLayer() => _stageKey.currentContext
      ?.findRenderObject()
      ?.visitChildren((layer) => layer.markNeedsPaint());

  void _measure() {
    final stage = mounted ? _stageKey.currentContext?.findRenderObject() : null;
    if (stage is! RenderBox || !stage.attached || !stage.hasSize) return;
    var rows = _rows;
    var marks = _marks;
    var badges = _badges;
    if (_renderDirty && widget.readout.isRenderDerived) {
      rows = _ratioRows(stage, _stageCanvas(), _widgetFacts());
    }
    if (_renderDirty && widget.readout.followsFocus) {
      final seen = _seenStopsIn(stage);
      _focus?.hasStops = seen.isNotEmpty;
      if (seen.isNotEmpty) _focus?.enter();
      if (!listEquals(seen, _seenStops)) {
        _seenStops = seen;
        final stops = _inTabOrder(seen);
        rows = stops.isEmpty ? _noFocusStopRows : const [];
        badges = [
          for (final (index, stop) in stops.indexed)
            _Badge(
              at: stop.topLeft,
              label: '${index + 1}',
              above: _hasRoomAbove(stop, stops),
            ),
        ];
      }
    }
    final walk = _walk;
    if (_semanticsDirty && walk != null) {
      _subscribe(stage);
      final nodes = walk.nodesIn(stage);
      final toStage = Matrix4.tryInvert(stage.getTransformTo(null));
      final targets = toStage == null
          ? const <_Target>[]
          : _targetsOf(nodes, toStage);
      switch (widget.readout) {
        case _Readout.contrastAndLabels:
          marks = _unlabeledMarks(targets);
        case _Readout.targetSize:
          rows = _targetRows(targets);
          marks = _targetMarks(targets);
        case _Readout.screenReader:
          final readable = _readableNodes(nodes);
          rows = _nodeRows(readable);
          badges = toStage == null ? const [] : _nodeBadges(readable, toStage);
        case _Readout.ratios || _Readout.focusOrder:
          break;
      }
    }
    _renderDirty = false;
    _semanticsDirty = false;
    if (!listEquals(rows, _rows) || !listEquals(badges, _badges)) {
      setState(() {
        _rows = rows;
        _badges = badges;
      });
    }
    if (!listEquals(marks, _marks)) {
      _marks = marks;
      _repaintLayer();
    }
  }

  /// What a text with no fill of its own sits on: the background the stage's
  /// theme paints, over the page's canvas, or the canvas alone with no theme.
  Color _stageCanvas() {
    final context = _stageKey.currentContext;
    final background = context == null
        ? null
        : StratumThemeApplication.maybeOf(context)
              ?.color
              .background
              .defaults
              .normal;
    return background == null ? _canvas : Color.alphaBlend(background, _canvas);
  }

  /// The marks of the last measure; a render-derived readout also asks for a
  /// fresh measure, since its sources move without a semantics update.
  List<_Mark> _marksOf(RenderBox layer) {
    if (widget.readout.isRenderDerived || widget.readout.followsFocus) {
      _queue(render: true);
    }
    return _marks;
  }

  /// The number of each of [readable]'s nodes, the one its readout row
  /// carries, at the node's top-left corner in the stage's coordinates. Nodes
  /// whose badges would overlap share one badge that reads each of their
  /// numbers.
  List<_Badge> _nodeBadges(List<_SeenNode> readable, Matrix4 toStage) {
    final rects = [
      for (final node in readable)
        MatrixUtils.transformRect(toStage, node.rect),
    ];
    final groups = [
      for (final (index, rect) in rects.indexed)
        _BadgeGroup(numbers: [index + 1], stop: rect),
    ];
    while (_mergeOverlapping(groups, rects)) {}
    return [
      for (final group in groups)
        _Badge(
          at: group.stop.topLeft,
          label: group.label,
          above: _hasRoomAbove(group.stop, rects),
        ),
    ];
  }

  /// Merges the first two of [groups] whose badges overlap once laid out;
  /// false when none do.
  bool _mergeOverlapping(List<_BadgeGroup> groups, List<Rect> stops) {
    final placed = [for (final group in groups) _badgeRect(group, stops)];
    for (var i = 0; i < groups.length; i++) {
      for (var j = i + 1; j < groups.length; j++) {
        if (!placed[i].overlaps(placed[j])) continue;
        groups[i] = groups[i].mergedWith(groups[j]);
        groups.removeAt(j);
        return true;
      }
    }
    return false;
  }

  /// Where the badge of [group] lies in the stage, as the badge layer lays it
  /// out.
  Rect _badgeRect(_BadgeGroup group, List<Rect> stops) {
    final size = _badgeSize(group.label);
    final top = _hasRoomAbove(group.stop, stops)
        ? group.stop.top - size.height
        : group.stop.top;
    return Offset(group.stop.left, top) & size;
  }

  /// The size of a badge that reads [label], in the text style the badge
  /// layer draws it in.
  Size _badgeSize(String label) {
    final context = _stageKey.currentContext;
    if (context == null) return Size(_badgeRoom * 2, _badgeRoom);
    final style = DefaultTextStyle.of(context).style
        .merge(Theme.of(context).textTheme.labelSmall);
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return Size(
      size.width + _badgePadding.horizontal,
      size.height + _badgePadding.vertical,
    );
  }

  /// Whether a number fits above [stop] without covering another stop: there
  /// is [_badgeRoom] of stage above it, and no other stop reaches into the
  /// strip where the number would sit.
  bool _hasRoomAbove(Rect stop, List<Rect> stops) {
    if (stop.top < _badgeRoom) return false;
    final strip = Rect.fromLTWH(
      stop.left,
      stop.top - _badgeRoom,
      _badgeRoom * 2,
      _badgeRoom,
    );
    return !stops.any((other) => other != stop && other.overlaps(strip));
  }

  /// Each focus stop of the stage's scope with its rect in the stage's own
  /// coordinates, in no order; cheap, so a measure can tell whether the stops
  /// changed before it sorts them.
  List<_SeenStop> _seenStopsIn(RenderBox stage) {
    final scope = _focus?.scope;
    if (scope == null) return const [];
    return [
      for (final node in scope.traversalDescendants)
        if (node.context case final BuildContext context when context.mounted)
          if (context.findRenderObject() case final RenderBox box
              when box.attached && box.hasSize)
            _SeenStop(
              node: node,
              rect: MatrixUtils.transformRect(
                box.getTransformTo(stage),
                Offset.zero & box.size,
              ),
            ),
    ];
  }

  /// The rects of [seen] in the order Tab visits their stops, each group of
  /// stops sorted by its own group's policy.
  List<Rect> _inTabOrder(List<_SeenStop> seen) {
    final focus = _focus;
    if (focus == null) return const [];
    _focusSorts++;
    final rectOf = {for (final stop in seen) stop.node: stop.rect};
    final order = focus.policy.tabOrder(
      focus.scope,
      _groupPolicies(),
      fallback: focus.policy,
    );
    return [for (final node in order) ?rectOf[node]];
  }

  /// The policy of each [FocusTraversalGroup] under the stage, by the focus
  /// node the group puts in the focus tree, read from the element tree
  /// because that node's type is private to Flutter.
  Map<FocusNode, FocusTraversalPolicy> _groupPolicies() {
    final policies = <FocusNode, FocusTraversalPolicy>{};
    void visit(Element element) {
      final widget = element.widget;
      if (widget is FocusTraversalGroup) {
        element.visitChildren((child) {
          if (child.widget case Focus(:final focusNode?)) {
            policies[focusNode] = widget.policy;
          }
        });
      }
      element.visitChildren(visit);
    }

    (_stageKey.currentContext as Element?)?.visitChildren(visit);
    return policies;
  }

  /// What the widgets under the stage say of their render objects, read from
  /// the element tree because the render object of a `ColoredBox` is private
  /// to Flutter, an icon's text is a plain paragraph, and both widgets are
  /// public in every build mode.
  _WidgetFacts _widgetFacts() {
    final facts = _WidgetFacts();
    void visit(Element element, {required bool inIcon}) {
      final widget = element.widget;
      if (element is RenderObjectElement) {
        if (widget is ColoredBox) {
          facts.fills[element.renderObject] = widget.color;
        }
        if (inIcon && element.renderObject is RenderParagraph) {
          facts.glyphs.add(element.renderObject);
        }
      }
      final childInIcon = inIcon || widget is Icon;
      element.visitChildren((child) => visit(child, inIcon: childInIcon));
    }

    (_stageKey.currentContext as Element?)?.visitChildren(
      (child) => visit(child, inIcon: false),
    );
    return facts;
  }

  List<_Target> _targetsOf(List<_SeenNode> nodes, Matrix4 toStage) => [
    for (final node in nodes)
      if (_isTarget(node.data))
        _Target(
          label: node.data.label,
          rect: MatrixUtils.transformRect(toStage, node.rect),
        ),
  ];

  List<_Mark> _unlabeledMarks(List<_Target> targets) => [
    for (final target in targets)
      if (target.label.isEmpty)
        _Mark(rect: target.rect, kind: _MarkKind.negative),
  ];

  List<_Mark> _targetMarks(List<_Target> targets) => [
    for (final target in targets)
      _Mark(rect: target.rect, kind: _targetKind(target.printedSize)),
  ];

  _MarkKind _targetKind(Size size) {
    if (_TargetFloor.isBelow(size, _TargetFloor.minimum)) {
      return _MarkKind.negative;
    }
    if (_TargetFloor.isBelow(
      size,
      _TargetFloor.platform(defaultTargetPlatform),
    )) {
      return _MarkKind.warning;
    }
    return _MarkKind.outline;
  }

  List<_Row> _targetRows(List<_Target> targets) => targets.isEmpty
      ? const [
          _Row([
            _Cell.labels([_noTargets]),
          ]),
        ]
      : [
          const _Row.header([
            _Cell.labels([_numberHeader]),
            _Cell.labels([_sizeHeader]),
            _Cell.labels([_labelHeader]),
          ]),
          for (final (index, target) in targets.indexed)
            _Row([
              _Cell.text('${index + 1}'),
              _Cell.text(
                '${target.printedSize.width.round()} × '
                '${target.printedSize.height.round()} px',
              ),
              _Cell.text(target.label),
            ]),
        ];
}

bool _isTarget(SemanticsData data) =>
    data.flagsCollection.isTextField ||
    data.hasAction(SemanticsAction.tap) ||
    data.hasAction(SemanticsAction.longPress) ||
    data.hasAction(SemanticsAction.increase) ||
    data.hasAction(SemanticsAction.decrease);

SampleText? _roleOf(SemanticsFlags flags) {
  if (flags.isButton) return _roleButton;
  if (flags.isLink) return _roleLink;
  if (flags.isTextField) return _roleTextField;
  if (flags.isSlider) return _roleSlider;
  if (flags.isHeader) return _roleHeading;
  if (flags.isImage) return _roleImage;
  if (flags.isChecked != CheckedState.none) {
    return flags.isInMutuallyExclusiveGroup ? _roleRadio : _roleCheckbox;
  }
  if (flags.isToggled != Tristate.none) return _roleSwitch;
  return null;
}

List<SampleText> _statesOf(SemanticsFlags flags) => [
  if (flags.isEnabled == Tristate.isFalse) _stateDisabled,
  if (flags.isSelected == Tristate.isTrue) _stateSelected,
  ?switch (flags.isChecked) {
    CheckedState.isTrue => _stateChecked,
    CheckedState.isFalse => _stateUnchecked,
    CheckedState.mixed => _stateMixed,
    CheckedState.none => null,
  },
  ?switch (flags.isToggled) {
    Tristate.isTrue => _stateOn,
    Tristate.isFalse => _stateOff,
    Tristate.none => null,
  },
  ?switch (flags.isExpanded) {
    Tristate.isTrue => _stateExpanded,
    Tristate.isFalse => _stateCollapsed,
    Tristate.none => null,
  },
  if (flags.isFocused == Tristate.isTrue) _stateFocused,
  if (flags.isRequired == Tristate.isTrue) _stateRequired,
  if (flags.isReadOnly) _stateReadOnly,
];

/// The nodes a screen reader reads: one with a label, a value, a role, a
/// state, or a tap or key action.
List<_SeenNode> _readableNodes(List<_SeenNode> nodes) => [
  for (final node in nodes)
    if (node.data.label.isNotEmpty ||
        node.data.value.isNotEmpty ||
        _roleOf(node.data.flagsCollection) != null ||
        _statesOf(node.data.flagsCollection).isNotEmpty ||
        _isTarget(node.data))
      node,
];

/// One numbered row per node of [readable], the number the stage paints on
/// that node, under a header row.
List<_Row> _nodeRows(List<_SeenNode> readable) {
  if (readable.isEmpty) {
    return const [
      _Row([
        _Cell.labels([_noNodes]),
      ]),
    ];
  }
  return [
    const _Row.header([
      _Cell.labels([_numberHeader]),
      _Cell.labels([_roleHeader]),
      _Cell.labels([_labelHeader]),
      _Cell.labels([_valueHeader]),
      _Cell.labels([_stateHeader]),
    ]),
    for (final (index, node) in readable.indexed)
      _Row([
        _Cell.text('${index + 1}'),
        _Cell.labels([_roleOf(node.data.flagsCollection) ?? _roleText]),
        _Cell.text(node.data.label),
        _Cell.text(node.data.value),
        _Cell.labels(_statesOf(node.data.flagsCollection)),
      ]),
  ];
}

/// What the widgets under a stage say of their render objects.
class _WidgetFacts {
  /// The fill of each `ColoredBox`, by its render object.
  final fills = <RenderObject, Color>{};

  /// The paragraphs an `Icon` builds to draw its glyph, which are no text.
  final glyphs = <RenderObject>{};
}

/// One row per painted text of [stage], in paint order; an icon's glyph is
/// no text.
List<_Row> _ratioRows(RenderBox stage, Color canvas, _WidgetFacts facts) {
  final rows = <_Row>[];
  void visit(RenderObject node) {
    if (node is RenderParagraph && !facts.glyphs.contains(node)) {
      final row = _ratioRow(node, stage, canvas, facts.fills);
      if (row != null) rows.add(row);
    }
    _paintedChildren(node).forEach(visit);
  }

  visit(stage);
  if (rows.isEmpty) {
    return const [
      _Row([
        _Cell.labels([_noText]),
      ]),
    ];
  }
  return [
    const _Row.header([
      _Cell.labels([_textHeader]),
      _Cell.labels([_ratioHeader]),
    ]),
    ...rows,
  ];
}

_Row? _ratioRow(
  RenderParagraph paragraph,
  RenderBox stage,
  Color canvas,
  Map<RenderObject, Color> coloredBoxes,
) {
  final text = paragraph.text.toPlainText().trim();
  final color = paragraph.text.style?.color;
  if (text.isEmpty || color == null) return null;
  final snippet = text.length > _snippetLength
      ? '${text.substring(0, _snippetLength)}…'
      : text;
  final background = _solidBackground(paragraph, stage, canvas, coloredBoxes);
  return _Row([
    _Cell.text(snippet),
    background == null
        ? const _Cell.labels([_backgroundNotSolid])
        : _Cell.text(
            '${_contrastRatio(Color.alphaBlend(color, background), background).toStringAsFixed(_ratioDigits)}:1',
          ),
  ]);
}

/// The color a [paragraph] sits on: the fills of its ancestors up to [stage],
/// blended down to the first opaque one or to [canvas]. Null when a gradient,
/// an image, or a translucent or masking layer sits between, since none of
/// them gives one color to read.
Color? _solidBackground(
  RenderObject paragraph,
  RenderObject stage,
  Color canvas,
  Map<RenderObject, Color> coloredBoxes,
) {
  var base = canvas;
  final over = <Color>[];
  for (RenderObject? n = paragraph.parent; n != null; n = n.parent) {
    if (_blursBackground(n)) return null;
    final fill = _fillOf(n, coloredBoxes);
    if (fill != null) {
      if (fill.a >= 1) {
        base = fill;
        break;
      }
      over.add(fill);
    }
    if (n == stage) break;
  }
  for (final fill in over.reversed) {
    base = Color.alphaBlend(fill, base);
  }
  return base;
}

/// Whether [node] paints something over what is behind it that the readout
/// cannot reduce to one color: a gradient, an image, a translucent or masking
/// layer, a decoration or painter whose fill it cannot read.
bool _blursBackground(RenderObject node) => switch (node) {
  RenderDecoratedBox(:final decoration) => switch (decoration) {
    StyleDecoration(:final gradient, :final image) ||
    BoxDecoration(:final gradient, :final image) ||
    ShapeDecoration(
      :final gradient,
      :final image,
    ) => gradient != null || image != null,
    _ => true,
  },
  RenderCustomPaint(:final painter, :final foregroundPainter) =>
    painter != null || foregroundPainter != null,
  RenderOpacity(:final opacity) => opacity < 1,
  RenderAnimatedOpacity(:final opacity) => opacity.value < 1,
  RenderShaderMask() || RenderBackdropFilter() => true,
  _ => false,
};

Color? _fillOf(RenderObject node, Map<RenderObject, Color> coloredBoxes) =>
    switch (node) {
      RenderDecoratedBox(:final decoration, :final position)
          when position == DecorationPosition.background =>
        switch (decoration) {
          StyleDecoration(:final color) ||
          BoxDecoration(:final color) ||
          ShapeDecoration(:final color) => color,
          _ => null,
        },
      RenderPhysicalModel(:final color) ||
      RenderPhysicalShape(:final color) => color,
      _ when coloredBoxes.containsKey(node) => coloredBoxes[node],
      _ => null,
    };

const _noFocusStopRows = [
  _Row([
    _Cell.labels([_noFocusStops]),
  ]),
];

/// What an empty cell of a readout shows.
const _emptyCell = '—';
const _cellPadding = EdgeInsets.symmetric(horizontal: 8, vertical: 4);

/// The rows of a readout as a table with a line around it and between every
/// row and column. A header row is bold on a tinted surface; a cell that
/// wraps stays in its row. With [hasNumberColumn], the first column takes
/// only the width of its numbers.
class _ReadoutTable extends StatelessWidget {
  const _ReadoutTable({required this.rows, this.hasNumberColumn = false});

  final List<_Row> rows;
  final bool hasNumberColumn;

  @override
  Widget build(BuildContext context) {
    final theme = StratumThemeApplication.maybeOf(context);
    final line = theme?.color.border.defaults.normal ?? _fallbackBorder;
    final lineWidth = theme?.border.sm ?? _fallbackBorderWidth;
    final headerFill =
        theme?.color.background.defaults.surface ?? _fallbackHeaderFill;
    final headerStyle = theme == null
        ? DefaultTextStyle.of(context).style
              .copyWith(fontWeight: FontWeight.bold)
        : _cardBodyStyle.bold.build(context);
    final columns = rows.first.cells.length;
    return Table(
      border: TableBorder.all(color: line, width: lineWidth),
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      columnWidths: {
        if (hasNumberColumn && columns > 1) 0: const IntrinsicColumnWidth(),
      },
      children: [
        for (final row in rows)
          TableRow(
            decoration: row.isHeader ? BoxDecoration(color: headerFill) : null,
            children: [
              for (final cell in row.cells)
                Padding(
                  padding: _cellPadding,
                  child: Text(
                    _textOf(context, cell),
                    style: row.isHeader ? headerStyle : null,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  String _textOf(BuildContext context, _Cell cell) {
    final text = cell.of(context);
    return text.isEmpty ? _emptyCell : text;
  }
}
