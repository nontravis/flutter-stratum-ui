import 'dart:ui' show lerpDouble;

import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The share of the flight, from its end, over which the bubble fades out as
/// the sent message takes its place.
const double _fadeShare = 0.25;

/// The share of the list's width a flying bubble may take.
const double _bubbleShare = 0.75;

/// Draws a bubble with [text] that flies from [from] to [to] when a message is
/// sent, then calls [onDone].
///
/// Internal to the chat view, which puts it in an overlay that can sit above
/// the theme and the text direction of the chat. So the view resolves every
/// theme value and passes it in: the flight reads none from its own context.
/// The bubble starts at the start edge and top of [from] and lands at the end
/// edge and bottom of [to]. Its vertical move follows [vertical] and its
/// horizontal move [horizontal]. It ignores pointers and has no semantics,
/// since the sent message is announced by the list. A [vertical] of zero
/// duration draws nothing and calls [onDone] at once.
class ChatSendFlight extends StatefulWidget {
  const new({
    super.key,
    required this.text,
    required this.from,
    required this.to,
    required this.vertical,
    required this.horizontal,
    required this.direction,
    required this.fill,
    required this.textStyle,
    required this.padding,
    required this.radius,
    required this.onDone,
  });

  /// The words the bubble carries.
  final String text;

  /// Where the bubble starts, in the coordinates of the flight's box.
  final Rect from;

  /// Where the bubble lands, in the coordinates of the flight's box.
  final Rect to;

  /// The duration and curve of the vertical move.
  final ConversationMotion vertical;

  /// The curve of the horizontal move; it shares the vertical duration.
  final ConversationMotion horizontal;

  /// The text direction of the chat, which sets the start and end edges.
  final TextDirection direction;

  /// The bubble fill.
  final Color fill;

  /// The text style, color included.
  final TextStyle textStyle;

  /// The space between the bubble edge and its text.
  final EdgeInsetsGeometry padding;

  /// The corner radius of the bubble.
  final double radius;

  /// Called once the flight is over, or at once when motion is reduced.
  final VoidCallback onDone;

  @override
  State<ChatSendFlight> createState() => _ChatSendFlightState();
}

class _ChatSendFlightState extends State<ChatSendFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    final duration = widget.vertical.duration;
    if (duration == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone());
      return;
    }
    _controller
      ..duration = duration
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onDone();
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.duration == null) return const SizedBox.shrink();
    final vertical = widget.vertical.curve;
    final horizontal = widget.horizontal.curve;
    final bubble = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.fill,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
      child: Padding(
        padding: widget.padding,
        child: Text(
          widget.text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: widget.textStyle,
        ),
      ),
    );
    return Directionality(
      textDirection: widget.direction,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _controller,
            child: bubble,
            builder: (context, child) {
              final t = _controller.value;
              final fade = ((1 - t) / _fadeShare).clamp(0.0, 1.0);
              return Opacity(
                opacity: fade,
                child: CustomSingleChildLayout(
                  delegate: _FlightLayout(
                    from: widget.from,
                    to: widget.to,
                    vertical: vertical.transform(t),
                    horizontal: horizontal.transform(t),
                    direction: widget.direction,
                  ),
                  child: child,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Puts the bubble [vertical] of the way down its path and [horizontal] of
/// the way along it.
class _FlightLayout extends SingleChildLayoutDelegate {
  const new({
    required this.from,
    required this.to,
    required this.vertical,
    required this.horizontal,
    required this.direction,
  });

  final Rect from;
  final Rect to;
  final double vertical;
  final double horizontal;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: to.width * _bubbleShare);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final rtl = direction == TextDirection.rtl;
    final startX = rtl ? from.right - childSize.width : from.left;
    final endX = rtl ? to.left : to.right - childSize.width;
    return Offset(
      lerpDouble(startX, endX, horizontal)!,
      lerpDouble(from.top, to.bottom - childSize.height, vertical)!,
    );
  }

  @override
  bool shouldRelayout(_FlightLayout old) =>
      from != old.from ||
      to != old.to ||
      vertical != old.vertical ||
      horizontal != old.horizontal ||
      direction != old.direction;
}
