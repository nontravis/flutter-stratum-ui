import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';

/// A motion of Chat or Comment that reads its level and curve from the theme.
enum ConversationMoment {
  sendFlightVertical,
  sendFlightHorizontal,
  listShift,
  listInsert,
  composerGrow,
  panelAboveComposer,
  bubbleChange,
  sendStopMorph,
  jumpButtonAppear,
  badgeAppear,
  reactionAppear,
  statusTick,
  counterDigit,
  commentInsert,
  replyFormOpen,

  /// The loop of the typing dots: a fixed cycle. The indicator reads the
  /// duration only and shapes the wave itself, so the curve stays linear.
  typingDots,
}

/// How long the typing dots take to run one loop.
const Duration _typingDotsCycle = Duration(milliseconds: 1200);

/// A spring of Chat that the theme names.
enum ConversationSpring { swipeSnap, swipeFill }

/// How long a conversation moment runs and on which curve, each way.
class ConversationMotion {
  const new({
    required this.duration,
    required this.reverseDuration,
    required this.curve,
    required this.reverseCurve,
  });

  /// The time the moment takes going in.
  final Duration duration;

  /// The time the moment takes going out.
  final Duration reverseDuration;

  /// The curve of the moment going in.
  final Curve curve;

  /// The curve of the moment going out.
  final Curve reverseCurve;
}

/// The duration and curve the theme gives [moment].
///
/// Both durations are [Duration.zero] when [context] reduces motion. A
/// [ConversationMoment.typingDots] loop takes no theme level: its cycle is
/// fixed. Throws a [StateError] when the theme leaves a level without a
/// duration.
ConversationMotion conversationMotion(
  BuildContext context,
  ConversationMoment moment,
) {
  final animation = StratumAnimation.of(context);
  final level = switch (moment) {
    ConversationMoment.commentInsert ||
    ConversationMoment.replyFormOpen ||
    ConversationMoment.listShift ||
    ConversationMoment.listInsert => StratumMotionLevel.slow,
    ConversationMoment.statusTick ||
    ConversationMoment.counterDigit => StratumMotionLevel.fast,
    ConversationMoment.sendFlightVertical ||
    ConversationMoment.sendFlightHorizontal ||
    ConversationMoment.composerGrow ||
    ConversationMoment.panelAboveComposer ||
    ConversationMoment.bubbleChange ||
    ConversationMoment.sendStopMorph ||
    ConversationMoment.jumpButtonAppear ||
    ConversationMoment.badgeAppear ||
    ConversationMoment.reactionAppear => StratumMotionLevel.normal,
    ConversationMoment.typingDots => null,
  };
  final curve = switch (moment) {
    ConversationMoment.typingDots => Curves.linear,
    ConversationMoment.sendFlightHorizontal ||
    ConversationMoment.sendStopMorph => animation.emphasizedOut,
    ConversationMoment.jumpButtonAppear ||
    ConversationMoment.badgeAppear ||
    ConversationMoment.reactionAppear => animation.overshoot,
    ConversationMoment.statusTick ||
    ConversationMoment.counterDigit => animation.change,
    ConversationMoment.sendFlightVertical ||
    ConversationMoment.listShift ||
    ConversationMoment.listInsert ||
    ConversationMoment.composerGrow ||
    ConversationMoment.panelAboveComposer ||
    ConversationMoment.bubbleChange ||
    ConversationMoment.commentInsert ||
    ConversationMoment.replyFormOpen => animation.chat,
  };
  final reduced = context.reducesMotion;
  final style = level == null ? null : animation[level];
  final duration = level == null ? _typingDotsCycle : style?.duration;
  final reverseDuration = level == null
      ? _typingDotsCycle
      : style?.reverseDuration;
  if (duration == null || reverseDuration == null) {
    throw StateError('The theme gives $moment no duration.');
  }
  return ConversationMotion(
    duration: reduced ? Duration.zero : duration,
    reverseDuration: reduced ? Duration.zero : reverseDuration,
    curve: curve,
    reverseCurve: curve,
  );
}

/// The theme's [spring], or null when [context] reduces motion so the caller
/// jumps to the end.
SpringDescription? conversationSpring(
  BuildContext context,
  ConversationSpring spring,
) {
  if (context.reducesMotion) return null;
  final animation = StratumAnimation.of(context);
  return switch (spring) {
    ConversationSpring.swipeSnap => animation.swipeSnap,
    ConversationSpring.swipeFill => animation.swipeFill,
  };
}
