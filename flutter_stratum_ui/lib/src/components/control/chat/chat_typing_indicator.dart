import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The words that join the names of several people who type.
const String _nameJoiner = ', ';

/// How many dots the indicator draws.
const int _dotCount = 3;

/// The side of one dot in logical px.
const double _dotSide = 4;

/// The share of a loop by which each dot trails the one before it: half of
/// the rise, which takes half of the loop.
const double _dotLag = 0.25;

/// The opacity of a dot at the low point of its loop, and at rest under
/// reduced motion.
const double _dotDim = 0.4;

/// The scale of a dot at the low point of its loop, and at rest under reduced
/// motion.
const double _dotSmall = 0.85;

/// How far a dot rises at the top of its loop, in logical px.
const double _dotLift = 2;

/// Names who is typing in a thread, as "Anna is typing", after three dots
/// that loop; it draws nothing while [users] is empty.
///
/// Several names read together, such as "Anna, Ben are typing". Each dot
/// rises, brightens, and grows on a sine wave, one loop every 1.2 s, each dot
/// a little behind the one before it; they stand still under reduced motion.
///
/// ## Accessibility
///
/// - The text is a polite live region, so a screen reader reads it when it
///   appears and keeps the focus where it is
/// - The dots are decoration and carry no semantics
class StratumChatTypingIndicator extends StratumStatelessWidget {
  const new({super.key, required this.users, this.label});

  /// Who is typing; empty draws nothing.
  final List<StratumChatUser> users;

  /// The text, given the names of everyone who types joined by commas; null
  /// reads the built-in "{names} is typing", or "{names} are typing" for two
  /// or more.
  final String Function(String names)? label;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const SizedBox.shrink();
    final theme = StratumTheme.of(context);
    final names = users.map((user) => user.name).join(_nameJoiner);
    final labels = builtInLabelsOf(context);
    final text =
        (label ??
        (users.length > 1 ? labels.typingManyLabel : labels.typingLabel))(
          names,
        );
    return Semantics(
      container: true,
      liveRegion: true,
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        gap: theme.space.xs2,
        children: [
          ExcludeSemantics(
            child: _TypingDots(color: theme.color.text.defaults.secondary),
          ),
          Text(
            text,
            style: StratumTextStyle.body.s12.regular.colorSecondary.build(
              context,
            ),
          ),
        ],
      ),
    );
  }
}

/// Three dots that rise, brighten, and grow in turn, one loop per typing-dots
/// cycle.
class _TypingDots extends StatefulWidget {
  const new({required this.color});

  final Color color;

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(vsync: this);
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cycle = conversationMotion(
      context,
      ConversationMoment.typingDots,
    ).duration;
    _still = cycle == Duration.zero;
    if (_still) {
      _loop.stop();
    } else {
      _loop.duration = cycle;
      if (!_loop.isAnimating) _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    return RepaintBoundary(
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        gap: theme.space.xs5,
        children: [for (var index = 0; index < _dotCount; index++) _dot(index)],
      ),
    );
  }

  Widget _dot(int index) {
    final wave = _still
        ? const AlwaysStoppedAnimation<double>(0)
        : _loop.drive(_DotWave(index));
    return FadeTransition(
      key: ValueKey('typing-dot-$index'),
      opacity: wave.drive(Tween(begin: _dotDim, end: 1)),
      child: SlideTransition(
        position: wave.drive(
          Tween(begin: Offset.zero, end: const Offset(0, -_dotLift / _dotSide)),
        ),
        child: ScaleTransition(
          scale: wave.drive(Tween(begin: _dotSmall, end: 1)),
          child: ContainerLayout(
            style: WidgetStyle(
              width: _dotSide,
              height: _dotSide,
              backgroundColor: widget.color,
              borderRadius: BorderRadius.circular(_dotSide),
            ),
          ),
        ),
      ),
    );
  }
}

/// How far along its wave dot [index] is, from 0 at the low point to 1 at the
/// top: a sine over the loop, each dot [_dotLag] behind the one before it.
class _DotWave extends Animatable<double> {
  const new(this.index);

  final int index;

  @override
  double transform(double t) {
    final phase = (t - index * _dotLag) % 1;
    return 0.5 - 0.5 * math.cos(2 * math.pi * phase);
  }
}
