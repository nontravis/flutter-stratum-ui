import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Below this much, a width is zero.
const double _tolerance = 0.5;

/// A row that lays parts out and clips them at its own bounds when they reach
/// past it, and tells listeners after each layout.
abstract interface class TopNavigationClippingRow {
  /// The row's rect on screen while it clips, else null.
  Rect? get clipOnScreen;

  /// Calls [listener] after the frame of each layout.
  void addLaidOutListener(VoidCallback listener);

  /// Stops calling [listener].
  void removeLaidOutListener(VoidCallback listener);
}

/// Takes [child] out of every focus path, Tab, arrow keys, and a focus
/// request, while none of its focus stops shows, and releases the focus a
/// stop holds then; a stop that shows in part keeps its place.
///
/// A stop shows the part of its focus rect inside the room the row's layout
/// gives [child] and inside every row above that clips, measured after the
/// frame of each such row's layout: a box wider than its stops never keeps
/// them, and a part squeezed to nothing hides its stops even where the row
/// does not clip. Library-internal: the barrel never exports it.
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
    if (probe is! _RenderRowListener) return true;
    if (probe.rows.isEmpty) return true;
    final clips = [
      for (final row in probe.rows) ?row.clipOnScreen,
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
  /// one the rows clip.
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
    child: _RowListener(onRowLaidOut: _measure, child: widget.child),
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

class _RowListener extends SingleChildRenderObjectWidget {
  const new({required this.onRowLaidOut, super.child});

  final VoidCallback onRowLaidOut;

  @override
  _RenderRowListener createRenderObject(BuildContext context) =>
      _RenderRowListener(onRowLaidOut: onRowLaidOut);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRowListener renderObject,
  ) {
    renderObject.onRowLaidOut = onRowLaidOut;
  }
}

/// Listens to every [TopNavigationClippingRow] above it while attached.
class _RenderRowListener extends RenderProxyBox {
  new({required VoidCallback onRowLaidOut}) : _onRowLaidOut = onRowLaidOut;

  VoidCallback _onRowLaidOut;
  set onRowLaidOut(VoidCallback value) {
    if (_onRowLaidOut == value) return;
    for (final row in _rows) {
      row
        ..removeLaidOutListener(_onRowLaidOut)
        ..addLaidOutListener(value);
    }
    _onRowLaidOut = value;
  }

  final List<TopNavigationClippingRow> _rows = [];

  /// The rows above this one, nearest first.
  List<TopNavigationClippingRow> get rows => _rows;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (var node = parent; node != null; node = node.parent) {
      if (node case final TopNavigationClippingRow row) {
        _rows.add(row);
        row.addLaidOutListener(_onRowLaidOut);
      }
    }
  }

  @override
  void detach() {
    for (final row in _rows) {
      row.removeLaidOutListener(_onRowLaidOut);
    }
    _rows.clear();
    super.detach();
  }
}
