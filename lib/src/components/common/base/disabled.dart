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

/// Fades its subtree as disabled, blocks input to it, and reports it disabled.
///
/// Wrap any subtree to disable it as one; the component bases wrap every
/// component in it, driven by the component's own `disabled` prop. Toggling
/// [disabled] keeps the subtree's elements and `State`. Inside it, read
/// [StratumDisabled.fadesOf] to skip a custom disabled look.
class StratumDisabled extends StatelessWidget {
  const new({
    super.key,
    this.dims = true,
    this.opacity,
    this.contributesSemantics = true,
    required this.child,
    required this.disabled,
  }) : assert(
         opacity == null || (opacity >= 0 && opacity <= 1),
         'opacity must be between 0 and 1.',
       );

  /// Whether the subtree is disabled: true fades it, refuses pointer input,
  /// and removes it from focus and Tab order.
  final bool disabled;

  /// Whether a disabled subtree fades (to [opacity] or the theme's
  /// `opacity.disabled`); defaults to true. False keeps full opacity while
  /// every other rule holds.
  final bool dims;

  /// The opacity of a disabled subtree, from 0 to 1; null takes the theme's
  /// `opacity.disabled`. Ignored while [dims] is false; a value outside the
  /// range fails a debug assertion.
  final double? opacity;

  /// Whether a disabled subtree adds a disabled node for a screen reader;
  /// defaults to true. False adds none while every other rule holds.
  final bool contributesSemantics;

  /// The subtree this widget disables.
  final Widget child;

  /// Whether a disabled [StratumDisabled] above [context] fades its subtree.
  ///
  /// Returns false with none above, or when its opacity is 1. A component
  /// with `dimsWhenDisabled` false reads it to skip its own disabled look, so
  /// only the ancestor's fade shows. Rebuilds [context] when the answer
  /// changes.
  static bool fadesOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<StratumDisabledScope>()
          ?.fades ??
      false;

  /// Reports the disabled node from [disabled] and [contributesSemantics]
  /// alone, never from what the child builds, so the node is right in every
  /// frame; at a `ReorderableListViewLayout` item root the item's marker joins
  /// it to the item's node. It sets no cursor itself: a tap surface inside asks
  /// for `SystemMouseCursors.forbidden` while disabled, and a tap on a disabled
  /// part reaches an ancestor's gesture detector, as on a Flutter button with
  /// no `onPressed`. Its `StratumDisabledScope` lets a tap surface cancel a
  /// press already down, while a gesture an ancestor already won, such as an
  /// enclosing scroll, goes on. It extends no component base, so the bases
  /// never wrap it in itself.
  ///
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
    final shown = disabled && dims
        ? opacity ?? StratumThemeApplication.of(context).opacity.disabled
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
            // A component draws no disabled look of its own under a fade.
            fades: shown < 1 || StratumDisabled.fadesOf(context),
            child: ExcludeFocus(
              excluding: disabled,
              child: AnimatedOpacity(
                opacity: shown,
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
/// Not exported: `base.dart` exports only [StratumDisabled] from this file.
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
/// Not exported: `base.dart` exports only [StratumDisabled] from this file,
/// and the tap surface imports it by path.
class StratumDisabledScope extends InheritedWidget {
  const new({
    super.key,
    this.fades = false,
    required super.child,
    required this.disabled,
  });

  /// True inside a disabled component, also inside an enabled one nested
  /// in a disabled one.
  final bool disabled;

  /// True inside a disabled component that dims its subtree, so the
  /// subtree already shows one disabled look.
  final bool fades;

  /// Whether [context] sits inside a disabled component; false outside
  /// every component. Rebuilds [context] when the answer changes.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<StratumDisabledScope>()
          ?.disabled ??
      false;

  @override
  bool updateShouldNotify(StratumDisabledScope oldWidget) =>
      disabled != oldWidget.disabled || fades != oldWidget.fades;
}

/// The message a base element's debug assertion raises when [built], what
/// [component] built at its root, is a `ParentDataWidget`.
///
/// Public, not private, so both base elements' libraries can call it;
/// `base.dart` exports only [StratumDisabled] from this file, so it stays
/// out of the package's public API.
String boxRootAssertionMessage(Type component, Widget built) =>
    'Incorrect use of ParentDataWidget: $component builds a '
    '${built.runtimeType} at its root.\n'
    'A component on either base builds one box widget at its root, never a '
    'ParentDataWidget (Expanded, Flexible, Positioned) or a sliver.\n'
    "Move the ${built.runtimeType} to $component's call site instead.";
