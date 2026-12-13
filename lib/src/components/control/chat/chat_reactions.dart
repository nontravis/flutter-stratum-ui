import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The chips under a bubble: one per reaction with its emoji and count, and
/// the reader's own drawn with a brand fill, a brand border, and bold text.
///
/// The chat view puts them in a message's `below` slot. A chip is a button
/// only when [onPressed] is set, so none is dead; the app answers a press by
/// passing the new reactions back. A screen reader reads each chip as its
/// emoji and count, and as selected when it is the reader's own.
class StratumChatReactionChips extends StratumStatelessWidget {
  const new({
    super.key,
    required this.reactions,
    this.popIn = false,
    this.onPressed,
  });

  /// The reactions in the order drawn; empty draws nothing.
  final List<StratumChatReaction> reactions;

  /// Whether the chips of the first build pop in; false shows them at once, as
  /// for a message built with its reactions. The chat view sets it when the
  /// first reaction arrives on a message that is already on screen.
  final bool popIn;

  /// Called with the reaction whose chip is pressed; null makes each chip
  /// plain.
  final ValueChanged<StratumChatReaction>? onPressed;

  @override
  Widget build(BuildContext context) {
    if (reactions.isEmpty) return const SizedBox.shrink();
    final theme = StratumTheme.of(context);
    return _ReactionRow(
      reactions: reactions,
      popIn: popIn,
      gap: theme.space.xs3,
      chipBuilder: (context, reaction) => _chip(context, theme, reaction),
    );
  }

  Widget _chip(
    BuildContext context,
    StratumTheme theme,
    StratumChatReaction reaction,
  ) {
    final colors = theme.color;
    final press = onPressed;
    final mine = reaction.mine;
    return ContainerLayout(
      semantics: SemanticsProperties(
        button: press != null,
        selected: mine,
        label: '${reaction.emoji} ${reaction.count}',
      ),
      interaction: press == null
          ? null
          : Interaction(onTap: () => press(reaction)),
      style: WidgetStyle(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: theme.space.xs2,
          vertical: theme.space.xs5,
        ),
        backgroundColor: mine
            ? colors.background.subtle.brand
            : colors.background.defaults.surface,
        borderRadius: BorderRadius.circular(theme.radius.full),
        border: Border.all(
          color: mine
              ? colors.background.color.blue
              : colors.border.defaults.normal,
          width: mine ? _ownBorderWidth : _borderWidth,
        ),
      ),
      child: ExcludeSemantics(child: _label(context, reaction, mine)),
    );
  }

  /// The emoji and count; a new count takes the place of the old one on the
  /// theme's counter motion.
  Widget _label(BuildContext context, StratumChatReaction reaction, bool mine) {
    final motion = conversationMotion(context, ConversationMoment.counterDigit);
    return AnimatedSwitcher(
      duration: motion.duration,
      reverseDuration: motion.reverseDuration,
      switchInCurve: motion.curve,
      switchOutCurve: motion.reverseCurve,
      child: Text(
        '${reaction.emoji} ${reaction.count}',
        key: ValueKey(reaction.count),
        style:
            (mine
                    ? StratumTextStyle.body.s12.semiBold
                    : StratumTextStyle.body.s12.regular)
                .colorPrimary
                .build(context),
      ),
    );
  }
}

/// The wrapped chips. It remembers which reactions it has drawn, so a chip
/// that joins later pops in while the chips of the first build just show.
class _ReactionRow extends StatefulWidget {
  const new({
    required this.reactions,
    required this.popIn,
    required this.gap,
    required this.chipBuilder,
  });

  final List<StratumChatReaction> reactions;
  final bool popIn;
  final double gap;
  final Widget Function(BuildContext context, StratumChatReaction reaction)
  chipBuilder;

  @override
  State<_ReactionRow> createState() => _ReactionRowState();
}

class _ReactionRowState extends State<_ReactionRow> {
  final Set<String> _drawn = {};
  late bool _first = !widget.popIn;

  @override
  Widget build(BuildContext context) {
    final children = [
      for (final (index, reaction) in widget.reactions.indexed)
        KeyedSubtree(
          key: ValueKey((index, reaction.emoji)),
          child: _Pop(
            animate: !_first && !_drawn.contains(reaction.emoji),
            child: widget.chipBuilder(context, reaction),
          ),
        ),
    ];
    _drawn
      ..clear()
      ..addAll(widget.reactions.map((reaction) => reaction.emoji));
    _first = false;
    return WrapLayout(gap: widget.gap, runGap: widget.gap, children: children);
  }
}

/// Scales [child] in from [_popFrom] on the theme's reaction motion when it
/// is built with [animate], and shows it at once otherwise.
class _Pop extends StatefulWidget {
  const new({required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  State<_Pop> createState() => _PopState();
}

class _PopState extends State<_Pop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );
  Curve _curve = Curves.linear;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = conversationMotion(
      context,
      ConversationMoment.reactionAppear,
    );
    _curve = motion.curve;
    if (_started) return;
    _started = true;
    final duration = motion.duration;
    if (widget.animate && duration > Duration.zero) {
      _controller.duration = duration;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) => Transform.scale(
      scale: _popFrom + (1 - _popFrom) * _curve.transform(_controller.value),
      child: child,
    ),
  );
}

/// The size a chip starts at when it pops in, as a share of its own.
const double _popFrom = 0.8;

/// The border of a reaction chip, and of the reader's own, in logical px.
const double _borderWidth = 1;
const double _ownBorderWidth = 2;
