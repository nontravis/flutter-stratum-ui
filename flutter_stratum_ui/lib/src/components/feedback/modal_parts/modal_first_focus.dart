import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/focus_group.dart'
    show firstTabStopIn, requestFocusInViewports;
import 'package:meta/meta.dart';

/// Places the focus once on the content of a dialog, after its first ready
/// frame and while its route is current.
///
/// The first [preferred] node that can take focus wins, else the first
/// traversal stop of [child] outside [skipped]; with neither, focus stays
/// where the route put it. The one that takes focus is scrolled into view.
///
/// Internal: the package's barrels do not export it.
@internal
class ModalFirstFocus extends StatefulWidget {
  const new({
    super.key,
    required this.preferred,
    this.isReady = true,
    this.skipped = const [],
    required this.child,
  });

  /// In order of preference; a node no widget holds is passed over.
  final List<FocusNode> preferred;

  /// False waits; focus is placed once it turns true.
  final bool isReady;

  /// Never picked by the search in [child].
  final List<FocusNode> skipped;

  /// The content and the actions, without the close button.
  final Widget child;

  @override
  State<ModalFirstFocus> createState() => _ModalFirstFocusState();
}

class _ModalFirstFocusState extends State<ModalFirstFocus> {
  /// Marks [ModalFirstFocus.child] in the focus tree; no stop of its own.
  final FocusNode _content = FocusNode(
    debugLabel: 'ModalFirstFocus',
    canRequestFocus: false,
    skipTraversal: true,
  );

  bool _isCurrent = true;
  bool _scheduled = false;
  bool _placed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _schedule();
  }

  @override
  void didUpdateWidget(ModalFirstFocus oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _content, includeSemantics: false, child: widget.child);

  bool get _canPlace => !_placed && widget.isReady && _isCurrent;

  void _schedule() {
    if (_scheduled || !_canPlace) return;
    _scheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _scheduled = false;
        if (!mounted || !_canPlace) return;
        _placed = true;
        final target = _target();
        if (target != null) requestFocusInViewports(target);
      })
      ..ensureVisualUpdate();
  }

  FocusNode? _target() {
    for (final node in widget.preferred) {
      // A node that left the tree keeps its context, never its parent.
      if (node.parent != null && node.canRequestFocus) return node;
    }
    return firstTabStopIn(_content, reveal: false, skipped: widget.skipped);
  }
}
