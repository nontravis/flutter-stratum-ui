import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart';

const String _customAxisMessage =
    'customWidth and customHeight must each be null or a finite, positive '
    "number of logical pixels; a square component's customSize sets both.";

/// Base class for a Stratum component with state, such as the hovered,
/// pressed, and focused states it derives at runtime.
///
/// Holds the props of [StratumWidgetProps]; the `State` reads them through
/// `widget`, for example `widget.resolveDefaultSize(context)`. The
/// `State`'s `build` returns one box widget at its root, never a
/// `ParentDataWidget` (`Expanded`, `Flexible`, `Positioned`); the base's
/// element asserts this in debug builds. A sliver root is not caught by
/// this assertion; it fails Flutter's own box-child assertion instead.
abstract class StratumStatefulWidget extends StatefulWidget
    with StratumWidgetProps {
  const new({
    super.key,
    this.windowSize,
    this.feedbackState,
    this.color,
    this.size,
    this.customWidth,
    this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.themeMode,
  }) : assert(
         // `isFinite` is not const-evaluable; comparisons are, and a NaN
         // comparison is false either way (IEEE 754), which rejects it along
         // with a zero, negative, or infinite value.
         customWidth == null ||
             (customWidth > 0 && customWidth < double.infinity),
         _customAxisMessage,
       ),
       assert(
         customHeight == null ||
             (customHeight > 0 && customHeight < double.infinity),
         _customAxisMessage,
       );

  @override
  final WidgetSize? size;
  @override
  final double? customWidth;
  @override
  final double? customHeight;
  @override
  final ColorEnum? color;
  @override
  final ThemeMode? themeMode;
  @override
  final WindowSize? windowSize;
  @override
  final FullWidgetState state;
  @override
  final FeedbackState? feedbackState;
  @override
  final bool disabled;
  @override
  final bool loading;

  /// Whether the base dims this component while [disabled] is true;
  /// override with `false` when the component draws its own disabled
  /// look. The refused input, focus, and screen-reader rules hold either
  /// way, and a tap surface inside shows the forbidden cursor. A change to
  /// its name or type is a breaking change to a protected hook.
  @protected
  bool get dimsWhenDisabled => true;

  /// Whether this component gives a screen reader something to read; the
  /// base reads it at build time. Override with `false` for a decorative
  /// component, such as a caret: while [disabled] is true it then gets no
  /// disabled semantics node, and the dimming, cursor, pointer, and focus
  /// rules still hold. A change to its name or type is a breaking change
  /// to a protected hook.
  @protected
  bool get contributesSemantics => true;

  /// Wraps what the base builds, the disabled wrapper included, so a
  /// component can place a box above every inner box; the default adds
  /// nothing. A change to its name or type is a breaking change to a
  /// protected hook.
  @protected
  Widget wrapOutside(Widget child) => child;

  /// An element that wraps what the `State`'s `build` returns in the
  /// disabled wrapper, so no component changes its own `build`.
  @override
  StatefulElement createElement() => _StratumStatefulElement(this);
}

class _StratumStatefulElement extends StatefulElement {
  new(StratumStatefulWidget super.widget);

  /// Keeps the disabled wrapper and everything below it alive when a change
  /// of `windowSize` or `themeMode` adds or removes a scope above.
  final GlobalKey _subtreeKey = GlobalKey();

  @override
  Widget build() {
    final component = widget as StratumStatefulWidget;
    final built = super.build();
    assert(
      built is! ParentDataWidget,
      boxRootAssertionMessage(component.runtimeType, built),
    );
    return givenSubtree(
      windowSize: component.windowSize,
      themeMode: component.themeMode,
      child: component.wrapOutside(
        StratumDisabled(
          key: _subtreeKey,
          disabled: component.disabled,
          dims: component.dimsWhenDisabled,
          contributesSemantics: component.contributesSemantics,
          child: built,
        ),
      ),
    );
  }
}
