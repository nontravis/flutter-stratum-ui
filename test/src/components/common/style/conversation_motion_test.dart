import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';

const _chat = StratumCubicCurve(0.1, 0.2, 0.3, 0.4);
const _emphasizedOut = StratumNamedCurve('easeOutQuint');
const _overshoot = StratumCubicCurve(0.5, 1.5, 0.6, 1);
const _change = StratumNamedCurve('easeIn');
const _snap = StratumSpringConfig(stiffness: 900, dampingRatio: 0.9, mass: 2);
const _fill = StratumSpringConfig(stiffness: 300, dampingRatio: 0.4, mass: 3);

StratumAnimation _animation() {
  final config = defaultThemeConfig.animation;
  return StratumAnimation.fromConfig(
    config.copyWith(
      durations: {
        ...config.durations,
        'fast': const Duration(milliseconds: 11),
        'normal': const Duration(milliseconds: 22),
        'slow': const Duration(milliseconds: 33),
        'verySlow': const Duration(milliseconds: 44),
      },
      curves: {
        ...config.curves,
        'chat': _chat,
        'emphasizedOut': _emphasizedOut,
        'overshoot': _overshoot,
        'change': _change,
      },
      springs: {'swipeSnap': _snap, 'swipeFill': _fill},
    ),
  );
}

double _damping(StratumSpringConfig spring) =>
    spring.dampingRatio * 2 * sqrt(spring.mass * spring.stiffness);

Future<BuildContext> _context(
  WidgetTester tester, {
  StratumAnimation? animation,
}) async {
  late BuildContext context;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (inner) {
          context = inner;
          return const SizedBox();
        },
      ),
      theme: fakeTheme.copyWith(animation: animation ?? _animation()),
    ),
  );
  return context;
}

class _Row {
  const new(this.moment, this.level, this.curve);

  final ConversationMoment moment;
  final StratumMotionLevel? level;
  final Curve Function(StratumAnimation animation) curve;
}

final _rows = <_Row>[
  _Row(
    ConversationMoment.sendFlightVertical,
    StratumMotionLevel.slow,
    (a) => a.chat,
  ),
  _Row(
    ConversationMoment.sendFlightHorizontal,
    StratumMotionLevel.slow,
    (a) => a.emphasizedOut,
  ),
  _Row(
    ConversationMoment.listShift,
    StratumMotionLevel.verySlow,
    (a) => a.chat,
  ),
  _Row(
    ConversationMoment.listInsert,
    StratumMotionLevel.verySlow,
    (a) => a.chat,
  ),
  _Row(
    ConversationMoment.composerGrow,
    StratumMotionLevel.normal,
    (a) => a.chat,
  ),
  _Row(
    ConversationMoment.panelAboveComposer,
    StratumMotionLevel.normal,
    (a) => a.chat,
  ),
  _Row(
    ConversationMoment.bubbleChange,
    StratumMotionLevel.normal,
    (a) => a.chat,
  ),
  _Row(
    ConversationMoment.sendStopMorph,
    StratumMotionLevel.normal,
    (a) => a.emphasizedOut,
  ),
  _Row(
    ConversationMoment.jumpButtonAppear,
    StratumMotionLevel.normal,
    (a) => a.overshoot,
  ),
  _Row(
    ConversationMoment.badgeAppear,
    StratumMotionLevel.normal,
    (a) => a.overshoot,
  ),
  _Row(
    ConversationMoment.reactionAppear,
    StratumMotionLevel.normal,
    (a) => a.overshoot,
  ),
  _Row(ConversationMoment.statusTick, StratumMotionLevel.fast, (a) => a.change),
  _Row(
    ConversationMoment.counterDigit,
    StratumMotionLevel.fast,
    (a) => a.change,
  ),
  _Row(
    ConversationMoment.commentInsert,
    StratumMotionLevel.slow,
    (a) => a.chat,
  ),
  _Row(
    ConversationMoment.replyFormOpen,
    StratumMotionLevel.slow,
    (a) => a.chat,
  ),
  _Row(ConversationMoment.typingDots, null, (a) => Curves.linear),
];

const _typingDotsCycle = Duration(milliseconds: 700);

void main() {
  testWidgets('each conversation moment takes its theme level and curve', (
    tester,
  ) async {
    final context = await _context(tester);
    final animation = _animation();

    expect(_rows.map((row) => row.moment), ConversationMoment.values);
    for (final row in _rows) {
      final style = conversationMotion(context, row.moment);
      final level = row.level;
      expect(
        style.duration,
        level == null ? _typingDotsCycle : animation[level].duration,
        reason: '${row.moment}',
      );
      expect(
        style.reverseDuration,
        level == null ? _typingDotsCycle : animation[level].reverseDuration,
        reason: '${row.moment}',
      );
      expect(style.curve, row.curve(animation), reason: '${row.moment}');
      expect(style.reverseCurve, row.curve(animation), reason: '${row.moment}');
    }
    final snap = conversationSpring(context, ConversationSpring.swipeSnap)!;
    final fill = conversationSpring(context, ConversationSpring.swipeFill)!;
    expect(snap.stiffness, _snap.stiffness);
    expect(snap.mass, _snap.mass);
    expect(fill.stiffness, _fill.stiffness);
    expect(fill.mass, _fill.mass);
    expect(snap.damping, closeTo(_damping(_snap), 1e-9));
    expect(fill.damping, closeTo(_damping(_fill), 1e-9));
    expect(snap, isA<SpringDescription>());
  });

  testWidgets('a themed level with no duration is a gap that throws, not the '
      'typing dots cycle', (tester) async {
    final gap = StratumAnimation.packageDefault.copyWith(
      normal: const AnimationStyle(),
    );
    final context = await _context(tester, animation: gap);

    expect(
      () => conversationMotion(context, ConversationMoment.composerGrow),
      throwsStateError,
    );
    expect(
      conversationMotion(context, ConversationMoment.typingDots).duration,
      _typingDotsCycle,
    );
  });

  testWidgets('a themed level with no reverse duration is a gap that throws', (
    tester,
  ) async {
    final gap = StratumAnimation.packageDefault.copyWith(
      normal: const AnimationStyle(duration: Duration(milliseconds: 22)),
    );
    final context = await _context(tester, animation: gap);

    expect(
      () => conversationMotion(context, ConversationMoment.composerGrow),
      throwsStateError,
    );
  });

  testWidgets('every conversation moment is instant under reduced motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final context = await _context(tester);

    for (final moment in ConversationMoment.values) {
      final style = conversationMotion(context, moment);
      expect(style.duration, Duration.zero, reason: '$moment');
      expect(style.reverseDuration, Duration.zero, reason: '$moment');
    }
    for (final spring in ConversationSpring.values) {
      expect(conversationSpring(context, spring), isNull, reason: '$spring');
    }
  });
}
