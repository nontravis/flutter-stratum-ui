import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/focus_group.dart'
    show firstTabStopIn, requestFocusInViewports;
import 'package:flutter_stratum_ui/src/components/common/layout/modal_content.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_focus_gate.dart';
import 'package:meta/meta.dart';

/// Places the focus once on the content of a dialog, after its first ready
/// frame and while its route is current.
///
/// The first [preferred] node that can take focus wins, else the first
/// traversal stop of [child] outside [skipped]; with neither, focus stays
/// where the route put it. The one that takes focus is scrolled into view,
/// unless that would scroll [keptInView] out of it: then the focus rests on
/// [child] itself, nothing scrolls, and Tab goes on in reading order.
///
/// In a modal route that is loading, the focus is placed once loading ends,
/// and the same order picks a control when the one that held focus is gone.
///
/// Internal: the package's barrels do not export it.
@internal
class ModalFirstFocus extends StatefulWidget {
  const new({
    super.key,
    required this.preferred,
    this.isReady = true,
    this.skipped = const [],
    this.keptInView,
    required this.child,
  });

  /// In order of preference; a node no widget holds is passed over.
  final List<FocusNode> preferred;

  /// False waits; focus is placed once it turns true.
  final bool isReady;

  /// Never picked by the search in [child].
  final List<FocusNode> skipped;

  /// The key of what the user must see first, such as the title; null, or a
  /// key no widget holds, lets the content scroll to the focused control.
  final GlobalKey? keptInView;

  /// The content and the actions, without the close button.
  final Widget child;

  @override
  State<ModalFirstFocus> createState() => _ModalFirstFocusState();
}

class _ModalFirstFocusState extends State<ModalFirstFocus> {
  /// Marks [ModalFirstFocus.child] in the focus tree; no Tab stop of its own.
  final FocusNode _content = FocusNode(
    debugLabel: 'ModalFirstFocus',
    skipTraversal: true,
  );

  /// Null outside a modal route.
  ModalFocusGate? _gate;

  bool _isCurrent = true;
  bool _scheduled = false;
  bool _placed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    final gate = ModalContentScope.maybeOf(context)?.focus;
    if (gate != _gate) {
      _gate?.detachRank(this);
      _gate = gate?..attachRank(this, _takeByRank, isRanked: _isRanked);
    }
    _schedule();
  }

  @override
  void didUpdateWidget(ModalFirstFocus oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  @override
  void dispose() {
    _gate?.detachRank(this);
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
        final gate = _gate;
        gate == null ? _takeFirst() : gate.request(_takeFirst);
      })
      ..ensureVisualUpdate();
  }

  /// With no control to focus, the focus rests where it is, unless another
  /// page covers this content.
  bool _takeFirst() {
    if (!mounted) return false;
    final target = _target();
    if (target == null) return _content.canRequestFocus;
    if (_showingHidesStart(target)) {
      _content.requestFocus();
    } else {
      requestFocusInViewports(target);
    }
    return true;
  }

  /// Whether scrolling [target] into view moves the top of
  /// [ModalFirstFocus.keptInView] out of it.
  bool _showingHidesStart(FocusNode target) {
    final start = widget.keptInView?.currentContext;
    final control = target.context;
    if (start == null || control == null) return false;
    final viewport = Scrollable.maybeOf(start)?.context.findRenderObject();
    if (viewport is! RenderBox) return false;
    final distance = math.max(
      0,
      _rectIn(viewport, control).bottom - viewport.size.height,
    );
    return distance > 0 && _rectIn(viewport, start).top < distance;
  }

  static Rect _rectIn(RenderBox viewport, BuildContext context) {
    final box = context.findRenderObject()!;
    return MatrixUtils.transformRect(
      box.getTransformTo(viewport),
      box.paintBounds,
    );
  }

  bool _takeByRank() {
    final target = _target();
    if (target != null) requestFocusInViewports(target);
    return target != null;
  }

  bool _isRanked(FocusNode node) =>
      node == _content || widget.preferred.contains(node);

  FocusNode? _target() {
    for (final node in widget.preferred) {
      // A node that left the tree keeps its context, never its parent.
      if (node.parent != null && node.canRequestFocus) return node;
    }
    return firstTabStopIn(_content, reveal: false, skipped: widget.skipped);
  }
}
