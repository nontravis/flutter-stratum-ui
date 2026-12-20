import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Reports the corner radius and the crop fit [child] draws with to the
/// [SharedElement] above it, so that element's flight starts from the
/// picture's own values.
///
/// A picture component places this where it resolves its radius; with no
/// [SharedElement] above, it only builds [child].
@internal
class SharedElementLook extends StatefulWidget {
  const new({
    super.key,
    required this.borderRadius,
    required this.fit,
    this.alignment = Alignment.center,
    this.showsPicture = true,
    this.carriesNestedPicture = false,
    required this.child,
  });

  /// The radius of the clip [child] draws inside.
  final BorderRadiusGeometry borderRadius;

  /// How [child]'s picture crops to its box.
  final BoxFit fit;

  /// Where [child]'s picture sits in its box when [fit] leaves room.
  final AlignmentGeometry alignment;

  /// Whether the component shows a picture now; false for one with no
  /// picture to load, such as initials or a skeleton, which a flight fades
  /// rather than flies.
  final bool showsPicture;

  /// Whether the picture this component shows is drawn by a picture
  /// component inside it, so that component's load is this one's; false for a
  /// component that merely holds another, such as a video over an avatar.
  final bool carriesNestedPicture;

  final Widget child;

  /// Whether a flight carries the opener's decoded picture over the element
  /// above the look that sits above [context], or the element holds that copy
  /// until its own picture shows; false with no look or element above.
  static bool isCarriedAt(BuildContext context) {
    final look = _nearestLookOf(context);
    return look != null && look._isCarried;
  }

  @override
  State<SharedElementLook> createState() => _SharedElementLookState();
}

class _SharedElementLookState extends State<SharedElementLook> {
  SharedElementState? _element;
  _SharedElementLookState? _parent;

  @override
  void initState() {
    super.initState();
    _parent = _nearestLookOf(context);
    _element = _outermostElement();
    _report();
  }

  @override
  void didUpdateWidget(SharedElementLook oldWidget) {
    super.didUpdateWidget(oldWidget);
    _report();
  }

  @override
  void dispose() {
    _element?.releaseLook(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  void _report() => _element?.reportLook(this, widget);

  /// Passes a load report to the element, or up to the look above when this
  /// look sits inside it and that look draws its picture through this one.
  void _reportLoad(Object owner, SharedElementLoad load, RenderObject? box) {
    final element = _element;
    if (element != null) return element.reportLoad(owner, load, box);
    final parent = _parent;
    if (parent != null && parent.widget.carriesNestedPicture) {
      parent._reportLoad(owner, load, box);
    }
  }

  void _releaseLoad(Object owner) {
    final element = _element;
    if (element != null) return element.releaseLoad(owner);
    final parent = _parent;
    if (parent != null && parent.widget.carriesNestedPicture) {
      parent._releaseLoad(owner);
    }
  }

  /// Whether the element this look reports to, or the look above it that
  /// draws this look's picture through it, is carrying a picture.
  bool get _isCarried {
    final element = _element;
    if (element != null) return element.isCarryingPicture;
    final parent = _parent;
    return parent != null &&
        parent.widget.carriesNestedPicture &&
        parent._isCarried;
  }

  /// The element above this look, or null when another look sits between
  /// them, since only the outermost look reports.
  SharedElementState? _outermostElement() {
    SharedElementState? found;
    var isInner = false;
    context.visitAncestorElements((ancestor) {
      if (ancestor is StatefulElement) {
        final state = ancestor.state;
        if (state is SharedElementState) {
          found = state;
          return false;
        }
        if (state is _SharedElementLookState) isInner = true;
      }
      return true;
    });
    return isInner ? null : found;
  }
}

/// The nearest look above [context], or null when none is.
_SharedElementLookState? _nearestLookOf(BuildContext context) {
  _SharedElementLookState? found;
  context.visitAncestorElements((ancestor) {
    if (ancestor is StatefulElement &&
        ancestor.state is _SharedElementLookState) {
      found = ancestor.state as _SharedElementLookState;
      return false;
    }
    return true;
  });
  return found;
}

/// How a picture component's load stands, as it tells the [SharedElement]
/// above it.
@internal
enum SharedElementLoad {
  /// No decode has landed yet.
  pending,

  /// The picture decoded and shows.
  loaded,

  /// The load failed and the component shows its failed look.
  failed,
}

/// Tells the look above it that the picture [child] holds has [load]ed or
/// failed, once, from the load state the picture component already
/// has, so a flight never polls the element's render tree for the decode.
///
/// With no look above, it only builds [child].
@internal
class SharedElementLoadReport extends StatefulWidget {
  const new({super.key, required this.load, required this.child});

  final SharedElementLoad load;

  final Widget child;

  @override
  State<SharedElementLoadReport> createState() =>
      _SharedElementLoadReportState();
}

class _SharedElementLoadReportState extends State<SharedElementLoadReport> {
  _SharedElementLookState? _look;

  @override
  void initState() {
    super.initState();
    _look = _nearestLookOf(context);
    _report();
  }

  @override
  void didUpdateWidget(SharedElementLoadReport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.load != widget.load) _report();
  }

  @override
  void dispose() {
    _look?._releaseLoad(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  /// Reports once the frame has laid the picture out, so the element can read
  /// the decode's size from it. Only the nearest look takes it, and only the
  /// outermost look passes it on, so a picture a component holds never speaks
  /// for the element.
  void _report() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    _look?._reportLoad(this, widget.load, context.findRenderObject());
  });
}
