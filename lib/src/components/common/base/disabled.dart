import 'package:flutter/gestures.dart'
    show HitTestEntry, HitTestTarget, PointerEvent;
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ColorFilterLayer,
        PaintingContext,
        RenderIgnorePointer,
        RenderProxyBox;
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
/// Inside another fading [StratumDisabled] it adds no fade of its own, so
/// nesting shows one fade; it still blocks input and reports disabled.
///
/// With [grayscale] true it also draws the disabled subtree desaturated by
/// luminance, moving with the fade.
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
    this.grayscale,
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

  /// Whether a disabled subtree draws in grayscale, by luminance, together
  /// with its fade; null takes the theme's `component.disabled-grayscale`.
  /// Ignored while [dims] is false.
  final bool? grayscale;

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
  /// cursor, pointer, disabled scope, focus, opacity, and grayscale layers.
  /// The opacity and the grayscale move together on the theme's default
  /// animation level, never on a first build; the opacity is one animated
  /// value whether or not the grayscale shows, and while the grayscale is off
  /// its layer pushes none.
  /// It reads the opacity value only while it dims, so a widget on either
  /// base with no theme above it builds while enabled.
  @override
  Widget build(BuildContext context) {
    final reports = disabled && contributesSemantics;
    final ancestorFades = StratumDisabled.fadesOf(context);
    final ancestorGrays = StratumDisabledScope.graysOf(context);
    final shown = disabled && dims && !ancestorFades
        ? opacity ?? StratumThemeApplication.of(context).opacity.disabled
        : 1.0;
    final ownGray =
        disabled &&
        dims &&
        (grayscale ??
            StratumThemeApplication.maybeOf(context)?.disabledGrayscale ??
            false);
    final grays = ownGray && !ancestorGrays;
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
            fades: shown < 1 || ancestorFades,
            grays: ownGray || ancestorGrays,
            child: ExcludeFocus(
              excluding: disabled,
              child: AnimatedOpacity(
                opacity: shown,
                duration: durationOf(style),
                curve: curveOf(style),
                alwaysIncludeSemantics: true,
                child: _DisabledGray(
                  gray: grays ? 1.0 : 0.0,
                  duration: durationOf(style),
                  curve: curveOf(style),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tweens the grayscale of its child.
///
/// Always in the tree, so the child's `State` survives a toggle.
class _DisabledGray extends ImplicitlyAnimatedWidget {
  const new({
    required this.gray,
    required super.duration,
    super.curve,
    required this.child,
  });

  final double gray;
  final Widget child;

  @override
  ImplicitlyAnimatedWidgetState<_DisabledGray> createState() =>
      _DisabledGrayState();
}

class _DisabledGrayState extends AnimatedWidgetBaseState<_DisabledGray> {
  Tween<double>? _gray;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _gray = visitor(
      _gray,
      widget.gray,
      (value) => Tween<double>(begin: value as double),
    ) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) =>
      _GrayLook(gray: _gray!.evaluate(animation), child: widget.child);
}

class _GrayLook extends SingleChildRenderObjectWidget {
  const new({required this.gray, super.child});

  final double gray;

  @override
  RenderGrayLook createRenderObject(BuildContext context) =>
      RenderGrayLook(gray: gray);

  @override
  void updateRenderObject(BuildContext context, RenderGrayLook renderObject) {
    renderObject.gray = gray;
  }
}

/// Paints its child in grayscale by luminance in one color filter layer, and
/// pushes no layer while [gray] is 0.
///
/// Not exported: `base.dart` exports only [StratumDisabled] from this file.
class RenderGrayLook extends RenderProxyBox {
  new({required double gray}) : _gray = gray;

  static const _redWeight = 0.3;
  static const _greenWeight = 0.59;
  static const _blueWeight = 0.11;

  double _gray;

  /// How far the child is desaturated, from 0 to 1.
  double get gray => _gray;

  set gray(double value) {
    if (value == _gray) return;
    final flips = (value > 0) != (_gray > 0);
    _gray = value;
    if (flips) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _gray > 0;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_gray <= 0) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final old = layer;
    layer = context.pushColorFilter(
      offset,
      _filter(),
      super.paint,
      oldLayer: old is ColorFilterLayer ? old : null,
    );
  }

  ColorFilter _filter() {
    final g = _gray;
    final r = _redWeight * g;
    final gr = _greenWeight * g;
    final b = _blueWeight * g;
    final keep = 1 - g;
    return ColorFilter.matrix(<double>[
      keep + r, gr, b, 0, 0, //
      r, keep + gr, b, 0, 0, //
      r, gr, keep + b, 0, 0, //
      0, 0, 0, 1, 0,
    ]);
  }
}

/// An [IgnorePointer] that, while ignoring, still lets a mouse region inside
/// that asks for `SystemMouseCursors.forbidden` set the cursor, and lets a
/// [PassesDisabledBlock] region inside see the pointer enter, rest, press,
/// and leave.
///
/// It reports no hit to its ancestors and lets no gesture detector or other
/// hover handler inside see the pointer; only the cursor and those regions
/// reach the mouse tracker.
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
    final passing = <HitTestEntry>[];
    var asksForbidden = false;
    for (final entry in probe.path) {
      // Typed Object so the tests below promote: the annotation is not a
      // subtype of the hit target type.
      final Object target = entry.target;
      if (target is PassesDisabledBlock) {
        passing.add(entry);
      } else if (target is MouseTrackerAnnotation &&
          target.cursor == SystemMouseCursors.forbidden) {
        asksForbidden = true;
      }
    }
    if (asksForbidden) result.add(HitTestEntry(_forbiddenCursor));
    for (final entry in passing) {
      // A new entry, since one joins only one result, under the transform
      // the probe found the region at, so its events land in its own space.
      result.addWithRawTransform(
        transform: entry.transform,
        position: position,
        hitTest: (result, _) {
          result.add(HitTestEntry(entry.target));
          return false;
        },
      );
    }
    return false;
  }
}

/// A region that a disabled [StratumDisabled] above still lets the pointer
/// reach: it sees the pointer enter, rest, press, and leave, while every
/// other handler inside, taps and long presses included, and focus stay
/// blocked.
///
/// The pointer region of a tooltip trigger implements it, so a disabled
/// control still shows its tooltip on a rest or a long press.
abstract interface class PassesDisabledBlock implements MouseTrackerAnnotation;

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
    this.grays = false,
    required super.child,
    required this.disabled,
  });

  /// True inside a disabled component, also inside an enabled one nested
  /// in a disabled one.
  final bool disabled;

  /// True inside a disabled component that dims its subtree, so the
  /// subtree already shows one disabled look.
  final bool fades;

  /// True inside a disabled component that draws its subtree in grayscale,
  /// so a nested one owes no second gray.
  final bool grays;

  /// Whether [context] sits inside a disabled component; false outside
  /// every component. Rebuilds [context] when the answer changes.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<StratumDisabledScope>()
          ?.disabled ??
      false;

  /// Whether a disabled component above [context] draws its subtree in
  /// grayscale; false with none above. Rebuilds [context] when the answer
  /// changes.
  static bool graysOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<StratumDisabledScope>()
          ?.grays ??
      false;

  @override
  bool updateShouldNotify(StratumDisabledScope oldWidget) =>
      disabled != oldWidget.disabled ||
      fades != oldWidget.fades ||
      grays != oldWidget.grays;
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
