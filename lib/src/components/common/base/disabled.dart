import 'package:flutter/gestures.dart'
    show HitTestEntry, HitTestTarget, PointerEvent;
import 'package:flutter/rendering.dart'
    show BoxHitTestResult, RenderIgnorePointer;
import 'package:flutter/services.dart' show MouseTrackerAnnotation;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show ItemRootPassSemantics;
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart';

/// The disabled look and behavior the component bases wrap around every
/// component.
///
/// It stays in the tree whether [disabled] is true or false: a toggle
/// changes only its values, so the component keeps its elements and its
/// `State`. While [disabled] and [contributesSemantics] are both true, it
/// reports the component disabled on one container node of its own; it
/// forms no node while either is false. It decides that node from these
/// two values alone, never from what the component builds, so the node
/// is right in every frame, outside a reorder item root. At a
/// `ReorderableListViewLayout` item root the item's marker joins this
/// node to the item's node instead, whether or not a `StratumInkWell`
/// sits below it.
///
/// It extends no component base, so the bases never wrap it in itself.
///
/// While [disabled] is true it paints the component at the theme's
/// `opacity.disabled` unless [dims] is false, lets no pointer event reach
/// the component, and keeps the component and every node inside it out of
/// focus and Tab order. It sets no cursor itself: a mouse over a part that
/// takes no input, such as a badge's label, shows the normal cursor, and
/// over a tap surface inside, which asks for `SystemMouseCursors.forbidden`
/// while disabled, the forbidden one. A tap on the component then reaches an
/// ancestor's gesture detector, as a tap on a Flutter button with no
/// `onPressed` does; enabled,
/// it reports exactly the hit its child reports. It also gives the component a
/// [StratumDisabledScope], so a tap surface inside cancels a press already
/// down through its own recognizers, while a gesture an ancestor already
/// won, such as an enclosing scroll, goes on. A gesture detector the
/// app writes inside the component finishes a gesture already under way.
class StratumDisabled extends StatelessWidget {
  const new({
    super.key,
    required this.disabled,
    this.dims = true,
    this.contributesSemantics = true,
    required this.child,
  });

  /// The component's `disabled` prop.
  final bool disabled;

  /// The component's `dimsWhenDisabled` hook: false keeps full opacity
  /// while every other disabled rule holds.
  final bool dims;

  /// The component's `contributesSemantics` declaration: false, as a
  /// caret declares, forms no disabled node while every other disabled
  /// rule holds.
  final bool contributesSemantics;

  final Widget child;

  /// The same layers in every build: the pass node ([ItemRootPassSemantics],
  /// a `Semantics` subclass), which while it reports is a container node
  /// with `enabled` false and otherwise adds no node and no flag, then the
  /// cursor, pointer, disabled scope, focus, and opacity layers. The opacity
  /// fades on the theme's default animation level, never on a first build.
  /// It reads the opacity value only while it dims, so a widget on either
  /// base with no theme above it builds while enabled.
  @override
  Widget build(BuildContext context) {
    final reports = disabled && contributesSemantics;
    final opacity = disabled && dims
        ? StratumThemeApplication.of(context).opacity.disabled
        : 1.0;
    final style =
        (StratumThemeApplication.maybeOf(context)?.animation ??
                StratumAnimation.packageDefault)
            .defaultStyle;
    return ItemRootPassSemantics(
      container: reports,
      enabled: reports ? !disabled : null,
      // A non-opaque region reports no hit to its ancestors
      // (rendering/proxy_box.dart:3339-3341@3.47.7). Enabled, it reports
      // its child's hit; disabled, it is hit across its bounds, so an
      // ancestor's detector gets the tap. It sets no cursor: where the
      // component can be interacted with, its tap surface asks for the
      // forbidden one.
      child: MouseRegion(
        hitTestBehavior: disabled
            ? HitTestBehavior.opaque
            : HitTestBehavior.deferToChild,
        child: StratumPointerBlock(
          ignoring: disabled,
          child: StratumDisabledScope(
            // An enabled component inside a disabled one is disabled too.
            disabled: disabled || StratumDisabledScope.of(context),
            child: ExcludeFocus(
              excluding: disabled,
              child: AnimatedOpacity(
                opacity: opacity,
                duration: durationOf(style),
                curve: curveOf(style),
                alwaysIncludeSemantics: true,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An [IgnorePointer] that, while ignoring, still lets a mouse region inside
/// that asks for `SystemMouseCursors.forbidden` set the cursor.
///
/// It reports no hit to its ancestors and lets no gesture detector or
/// hover handler inside see the pointer; only the cursor reaches the mouse
/// tracker.
///
/// Not exported: `base.dart` does not export this file.
class StratumPointerBlock extends IgnorePointer {
  const new({super.key, required super.ignoring, super.child});

  @override
  RenderIgnorePointer createRenderObject(BuildContext context) =>
      RenderPointerBlock(ignoring: ignoring);
}

/// The render object of [StratumPointerBlock].
class RenderPointerBlock extends RenderIgnorePointer {
  new({required super.ignoring});

  final _forbiddenCursor = const _ForbiddenCursor();

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!ignoring) return super.hitTest(result, position: position);
    final probe = BoxHitTestResult();
    child?.hitTest(probe, position: position);
    final asksForbidden = probe.path.any((entry) {
      // Typed Object so the test below promotes: the annotation is not a
      // subtype of the hit target type.
      final Object target = entry.target;
      return target is MouseTrackerAnnotation &&
          target.cursor == SystemMouseCursors.forbidden;
    });
    if (asksForbidden) result.add(HitTestEntry(_forbiddenCursor));
    return false;
  }
}

/// The hit target that carries only the forbidden cursor to the mouse
/// tracker, with no enter or exit handler.
final class _ForbiddenCursor extends MouseTrackerAnnotation
    implements HitTestTarget {
  const new() : super(cursor: SystemMouseCursors.forbidden);

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {}
}

/// Tells a tap surface whether it sits inside a disabled component.
///
/// [IgnorePointer] refuses only a new pointer: Flutter routes a pointer
/// already down along the path it hit at its down
/// (`gestures/binding.dart:438@3.47.7`). A tap surface that depends on this
/// scope turns its handlers off when it reads true, so Flutter disposes its
/// recognizers and the press already down on it runs no action.
///
/// Not exported: `base.dart` does not export this file, and the tap
/// surface imports it by path.
class StratumDisabledScope extends InheritedWidget {
  const new({super.key, required this.disabled, required super.child});

  /// True inside a disabled component, also inside an enabled one nested
  /// in a disabled one.
  final bool disabled;

  /// Whether [context] sits inside a disabled component; false outside
  /// every component. Rebuilds [context] when the answer changes.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<StratumDisabledScope>()
          ?.disabled ??
      false;

  @override
  bool updateShouldNotify(StratumDisabledScope oldWidget) =>
      disabled != oldWidget.disabled;
}

/// The message a base element's debug assertion raises when [built], what
/// [component] built at its root, is a `ParentDataWidget`.
///
/// Public, not private, so both base elements' libraries can call it;
/// `base.dart` does not export this file, so it stays out of the package's
/// public API.
String boxRootAssertionMessage(Type component, Widget built) =>
    'Incorrect use of ParentDataWidget: $component builds a '
    '${built.runtimeType} at its root.\n'
    'A component on either base builds one box widget at its root, never a '
    'ParentDataWidget (Expanded, Flexible, Positioned) or a sliver.\n'
    "Move the ${built.runtimeType} to $component's call site instead.";
