import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Tells the tooltips below whether their host control holds keyboard focus,
/// and opens only the first cut label below, in reading order, on that focus.
///
/// A host publishes true only while it holds keyboard focus, never after a
/// pointer press, so a tooltip below opens on a Tab stop and not on a click.
/// A host that takes no focus passes on the host around it.
@internal
class TooltipHostFocus extends StatefulWidget {
  const new({super.key, required this.hasKeyboardFocus, required this.child});

  /// Whether the host holds keyboard focus; null for a host that takes no
  /// focus, which passes on the keyboard focus and labels of the host around
  /// it.
  final bool? hasKeyboardFocus;

  final Widget child;

  /// The nearest host above [context], else null; [context] rebuilds when the
  /// host's keyboard focus changes.
  static TooltipHostScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TooltipHostScope>();

  @override
  State<TooltipHostFocus> createState() => _TooltipHostFocusState();
}

class _TooltipHostFocusState extends State<TooltipHostFocus> {
  final TooltipHostLabels _labels = TooltipHostLabels();

  @override
  void dispose() {
    _labels.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _labels.direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final outer = TooltipHostFocus.maybeOf(context);
    final ownFocus = widget.hasKeyboardFocus;
    return TooltipHostScope._(
      hasKeyboardFocus: ownFocus ?? outer?.hasKeyboardFocus ?? false,
      labels: ownFocus != null || outer == null ? _labels : outer.labels,
      child: widget.child,
    );
  }
}

/// Cuts the cut labels below off from every host above: they read no host
/// keyboard focus and join no host's labels.
///
/// It suits content built in one control's context but shown apart from it,
/// such as an overlay's.
@internal
class TooltipHostBoundary extends StatefulWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  State<TooltipHostBoundary> createState() => _TooltipHostBoundaryState();
}

class _TooltipHostBoundaryState extends State<TooltipHostBoundary> {
  final TooltipHostLabels _labels = TooltipHostLabels();

  @override
  void dispose() {
    _labels.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TooltipHostScope._(
    hasKeyboardFocus: false,
    labels: _labels,
    child: widget.child,
  );
}

/// What a [TooltipHostFocus] publishes to the cut labels below it.
@internal
class TooltipHostScope extends InheritedWidget {
  const new _({
    required this.hasKeyboardFocus,
    required this.labels,
    required super.child,
  });

  /// Whether the host holds keyboard focus.
  final bool hasKeyboardFocus;

  /// The host's cut labels, which picks the one its keyboard focus opens.
  final TooltipHostLabels labels;

  /// Whether the host's keyboard focus opens the cut label at [label].
  bool opensOnFocus(BuildContext label) =>
      hasKeyboardFocus && labels.isFirst(label);

  @override
  bool updateShouldNotify(TooltipHostScope oldWidget) =>
      hasKeyboardFocus != oldWidget.hasKeyboardFocus ||
      labels != oldWidget.labels;
}

/// The cut labels below one host; it notifies when the first of them in
/// reading order changes.
///
/// It picks after the frame, once every label has laid out, so the order on
/// screen decides, never the order the labels build in.
@internal
class TooltipHostLabels extends ChangeNotifier {
  final Set<BuildContext> _cut = {};
  BuildContext? _first;
  bool _isPickScheduled = false;
  bool _isDisposed = false;

  /// The reading direction of the host, which orders labels on one line.
  TextDirection direction = TextDirection.ltr;

  /// Whether [label] is the first cut label in reading order.
  bool isFirst(BuildContext label) => identical(_first, label);

  /// Records whether the label at [label] is cut short.
  void report(BuildContext label, {required bool isCut}) {
    final changed = isCut ? _cut.add(label) : _cut.remove(label);
    if (changed) _pickAfterFrame();
  }

  /// Forgets the label at [label], which leaves the tree.
  void remove(BuildContext label) => report(label, isCut: false);

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _pickAfterFrame() {
    if (_isPickScheduled) return;
    _isPickScheduled = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => _pick())
      ..ensureVisualUpdate();
  }

  void _pick() {
    _isPickScheduled = false;
    if (_isDisposed) return;
    BuildContext? first;
    Offset? firstAt;
    for (final label in _cut) {
      final at = _originOf(label);
      if (at == null) continue;
      if (firstAt == null || _readsBefore(at, firstAt)) {
        first = label;
        firstAt = at;
      }
    }
    if (identical(first, _first)) return;
    _first = first;
    notifyListeners();
  }

  /// The top start corner of [label] on screen; null while it is not laid
  /// out.
  Offset? _originOf(BuildContext label) {
    final box = label.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    return Offset(
      direction == TextDirection.rtl ? -rect.right : rect.left,
      rect.top,
    );
  }

  /// Whether a label at [a] reads before one at [b]: the higher line first,
  /// then the one nearer the line's start.
  static bool _readsBefore(Offset a, Offset b) {
    final rowGap = a.dy - b.dy;
    if (rowGap.abs() > 1) return rowGap < 0;
    return a.dx < b.dx;
  }
}
