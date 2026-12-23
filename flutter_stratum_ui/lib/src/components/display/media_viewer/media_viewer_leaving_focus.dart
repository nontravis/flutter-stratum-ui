import 'package:flutter/widgets.dart';

/// Calls [onLeave] when [child] leaves the tree while focus sits in it, so
/// the owner names who takes focus.
///
/// Without it Flutter returns focus to the control that held it before, which
/// a next key press would then run.
class MediaViewerLeavingFocus extends StatefulWidget {
  const new({super.key, required this.child, required this.onLeave});

  /// Moves focus on; runs before the focused control detaches.
  final VoidCallback onLeave;

  /// The control that may leave.
  final Widget child;

  @override
  State<MediaViewerLeavingFocus> createState() =>
      _MediaViewerLeavingFocusState();
}

class _MediaViewerLeavingFocusState extends State<MediaViewerLeavingFocus> {
  final _node = FocusNode(canRequestFocus: false, skipTraversal: true);

  @override
  void deactivate() {
    if (_node.hasFocus) widget.onLeave();
    super.deactivate();
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _node, includeSemantics: false, child: widget.child);
}
