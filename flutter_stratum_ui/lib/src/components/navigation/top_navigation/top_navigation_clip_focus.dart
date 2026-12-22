import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:material_ui/material_ui.dart';

/// Below this much, a width is zero.
const double _tolerance = 0.5;

/// A box that lays parts out, may clip each of them, and tells the
/// [TopNavigationClipFocus] guards below it after each layout.
mixin TopNavigationClipper on RenderBox {
  final List<VoidCallback> _laidOutListeners = [];
  bool _isLaidOutReportDue = false;

  /// The rect on screen that [child], one of this box's children, shows in
  /// while this box clips it, else null.
  Rect? clipOnScreenOf(RenderBox child);

  /// Calls [listener] after the frame of each layout.
  void addLaidOutListener(VoidCallback listener) =>
      _laidOutListeners.add(listener);

  /// Stops calling [listener].
  void removeLaidOutListener(VoidCallback listener) =>
      _laidOutListeners.remove(listener);

  /// Tells every listener after this frame; call it at the end of each layout.
  @protected
  void reportLaidOut() {
    if (_laidOutListeners.isEmpty || _isLaidOutReportDue) return;
    _isLaidOutReportDue = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isLaidOutReportDue = false;
      for (final listener in List.of(_laidOutListeners)) {
        listener();
      }
    });
  }

  /// [rect], in this box's coordinates, on screen.
  @protected
  Rect onScreen(Rect rect) =>
      MatrixUtils.transformRect(getTransformTo(null), rect);
}

/// Takes [child] out of every focus path, Tab, arrow keys, and a focus
/// request, while none of its focus stops shows, and releases the focus a
/// stop holds then; a stop that shows in part keeps its place.
///
/// A stop shows the part of its focus rect inside the room the layout gives
/// [child] and inside every clip of each [TopNavigationClipper] above it,
/// measured after the frame of each such box's layout: a box wider than its
/// stops never keeps them, and a part squeezed or clipped to nothing hides
/// its stops. The unit is the part: while one stop shows, every stop of the
/// part keeps its place. Library-internal: the barrel never exports it.
class TopNavigationClipFocus extends StatefulWidget {
  /// Creates the guard around [child].
  const new({super.key, required this.child});

  /// The part, with any number of focus stops.
  final Widget child;

  /// Each of [children] in a guard of its own.
  static List<Widget> each(List<Widget> children) => [
    for (final child in children) TopNavigationClipFocus(child: child),
  ];

  @override
  State<TopNavigationClipFocus> createState() => _TopNavigationClipFocusState();
}

class _TopNavigationClipFocusState extends State<TopNavigationClipFocus> {
  final _ClipFocusNode _node = _ClipFocusNode();
  bool _isShown = true;

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  void _measure() {
    if (!mounted) return;
    final isShown = _showsAnyStop();
    if (isShown == _isShown) return;
    setState(() => _isShown = isShown);
  }

  bool _showsAnyStop() {
    final probe = context.findRenderObject();
    if (probe is! _RenderClipperListener) return true;
    if (probe.paths.isEmpty) return true;
    final clips = [
      for (final path in probe.paths) ?path.clipper.clipOnScreenOf(path.child),
      _onScreen(probe, Offset.zero & probe.size),
    ];
    var hasStop = false;
    for (final node in _node.descendants) {
      final rect = node is _ClipFocusNode ? null : _focusRectOf(node, probe);
      if (rect == null) continue;
      hasStop = true;
      final shown = clips.fold(rect, (shown, clip) => shown.intersect(clip));
      if (shown.width > _tolerance) return true;
    }
    return !hasStop;
  }

  /// [node]'s focus rect on screen, or null when its box is not laid out
  /// under [probe]; a stop drawn elsewhere, such as in an overlay, is not
  /// one the clippers clip.
  Rect? _focusRectOf(FocusNode node, RenderBox probe) {
    final box = node.context?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !_isUnder(box, probe)) {
      return null;
    }
    return _onScreen(box, box.semanticBounds);
  }

  bool _isUnder(RenderObject box, RenderObject ancestor) {
    for (RenderObject? node = box; node != null; node = node.parent) {
      if (identical(node, ancestor)) return true;
    }
    return false;
  }

  Rect _onScreen(RenderBox box, Rect rect) =>
      MatrixUtils.transformRect(box.getTransformTo(null), rect);

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    includeSemantics: false,
    descendantsAreFocusable: _isShown,
    child: _ClipperListener(onLaidOut: _measure, child: widget.child),
  );
}

/// The node of a guard, which never takes focus itself.
class _ClipFocusNode extends FocusNode {
  new()
    : super(
        debugLabel: 'TopNavigationClipFocus',
        canRequestFocus: false,
        skipTraversal: true,
      );
}

/// A [TopNavigationClipper] above a guard, and its child on the way down to
/// the guard.
class _ClipperPath {
  const new({required this.clipper, required this.child});

  final TopNavigationClipper clipper;
  final RenderBox child;
}

class _ClipperListener extends SingleChildRenderObjectWidget {
  const new({required this.onLaidOut, super.child});

  final VoidCallback onLaidOut;

  @override
  _RenderClipperListener createRenderObject(BuildContext context) =>
      _RenderClipperListener(onLaidOut: onLaidOut);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderClipperListener renderObject,
  ) {
    renderObject.onLaidOut = onLaidOut;
  }
}

/// Listens to every [TopNavigationClipper] above it while attached.
class _RenderClipperListener extends RenderProxyBox {
  new({required VoidCallback onLaidOut}) : _onLaidOut = onLaidOut;

  VoidCallback _onLaidOut;
  set onLaidOut(VoidCallback value) {
    if (_onLaidOut == value) return;
    for (final path in _paths) {
      path.clipper
        ..removeLaidOutListener(_onLaidOut)
        ..addLaidOutListener(value);
    }
    _onLaidOut = value;
  }

  final List<_ClipperPath> _paths = [];

  /// The clippers above this box, nearest first.
  List<_ClipperPath> get paths => _paths;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    RenderObject child = this;
    for (var node = parent; node != null; node = node.parent) {
      if (node case final TopNavigationClipper clipper
          when child is RenderBox) {
        _paths.add(_ClipperPath(clipper: clipper, child: child));
        clipper.addLaidOutListener(_onLaidOut);
      }
      child = node;
    }
  }

  @override
  void detach() {
    for (final path in _paths) {
      path.clipper.removeLaidOutListener(_onLaidOut);
    }
    _paths.clear();
    super.detach();
  }
}
