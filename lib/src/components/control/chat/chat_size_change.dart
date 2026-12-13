import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Moves a change of [child]'s size on [motion], or draws [child] bare while
/// [motion] has no duration.
///
/// Internal to the chat. [AnimatedSize] cannot run a zero duration, since it
/// would finish while it lays out, so reduced motion drops the wrapper. A
/// [GlobalKey] on [child] re-parents it across that swap, so its state
/// survives a toggle of reduced motion.
class ChatSizeChange extends StatefulWidget {
  const new({super.key, required this.motion, required this.child});

  /// The duration and curve of the move.
  final ConversationMotion motion;

  final Widget child;

  @override
  State<ChatSizeChange> createState() => _ChatSizeChangeState();
}

class _ChatSizeChangeState extends State<ChatSizeChange> {
  final GlobalKey _slot = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final content = KeyedSubtree(key: _slot, child: widget.child);
    final duration = widget.motion.duration;
    if (duration == Duration.zero) return content;
    return AnimatedSize(
      duration: duration,
      curve: widget.motion.curve,
      alignment: AlignmentDirectional.topStart,
      child: content,
    );
  }
}
