import 'dart:math' as math;

import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// The custom width and height a sized component draws, each null when
/// unset or invalid, and the step its inner parts read.
typedef StratumBoxSize = ({double? width, double? height, WidgetSize step});

/// The shared props every Stratum component takes, and how they resolve. A
/// component that takes an instance style declares its own `customStyle`.
///
/// Call the `resolve*` methods inside `build` only: they register
/// dependencies on the nearest [StratumThemeApplication] and
/// `WindowSizeScope`.
mixin StratumWidgetProps {
  /// Null resolves to the theme's `defaultWidgetSize`.
  WidgetSize? get size;

  /// The box width in logical px; null keeps the width the component gives.
  /// A parent with a tight width, such as a list, overrides it.
  double? get customWidth;

  /// The box height in logical px; it picks the inner step. Null keeps the
  /// step's height.
  double? get customHeight;

  /// Feedback colors go to [feedbackState] instead.
  ColorEnum? get color;

  /// Null takes the nearest given mode above, else the app's.
  ///
  /// A set mode wins over both and reaches the component's whole subtree.
  ThemeMode? get themeMode;

  /// Null resolves from the nearest `WindowSizeScope`.
  ///
  /// A given size covers the component's whole subtree: every per-window-size
  /// token and the Material text theme resolve for it. In the component's own
  /// `build` and `State.context`, tokens and `context.windowSize` follow the
  /// given size, but the Material text theme is still the app window's.
  WindowSize? get windowSize;

  /// Forces a visual state for previews and golden tests. When it is
  /// `normal`, the widget derives hovered, pressed, and focused at runtime.
  ///
  /// Holds interaction values only: `normal`, `hovered`, `pressed`,
  /// `focused`, and `dragged`. Use [disabled] and [loading], not
  /// `FullWidgetState.disabled` or `FullWidgetState.loading`.
  FullWidgetState get state;

  /// The feedback tone (`info`, `negative`, `warning`, `positive`); null
  /// shows none.
  FeedbackState? get feedbackState;

  /// Shows the disabled state: the base dims the component, refuses its
  /// pointer and focus input, and reports it disabled, and a tap surface
  /// inside shows the forbidden cursor; each component decides which look
  /// wins inside.
  bool get disabled;

  /// Shows the loading state, such as an indeterminate spinner.
  bool get loading;

  /// Returns the theme data for [themeMode], else for the nearest given mode
  /// above [context], else for the app's mode.
  ///
  /// Throws a [FlutterError] when no [StratumThemeApplication] is above
  /// [context].
  StratumThemeData resolveTheme(BuildContext context) =>
      context.themeData(themeMode);

  /// Returns [size] when set, else the default widget size of
  /// [resolveTheme] for [resolveWindowSize]; a passed [windowSize] wins, and
  /// a subclass that overrides [resolveTheme] sets its default size this
  /// way. A null [size] reads the theme, so it throws like [resolveTheme]
  /// when no theme is above [context]; a default that is the same on every
  /// window size reads no `WindowSizeScope`.
  WidgetSize resolveDefaultSize(BuildContext context) =>
      size ??
      resolveTheme(context).defaultWidgetSize
          .valueForWindow(() => resolveWindowSize(context));

  /// Each valid custom axis, clamped by [bounds]' min and max fields of that
  /// axis (the instance style, resolved for the window); with [square], both
  /// axes clamp to one side inside both axes' bounds. The `step` is the
  /// largest of [steps] (ascending) whose [boxOf], the step's own box on the
  /// height axis, is no larger than the clamped height, else the first of
  /// [steps]; with no valid [customHeight], it is [resolveDefaultSize].
  ///
  /// A release build skips the base constructor asserts, so an axis that is
  /// not finite and above 0 reaches here and reads as unset.
  StratumBoxSize resolveBoxSize(
    BuildContext context, {
    required double Function(WidgetSize step) boxOf,
    required List<WidgetSize> steps,
    WidgetStyle? bounds,
    bool square = false,
  }) {
    final limits = bounds == null || !bounds.hasWindowOverrides
        ? bounds
        : bounds.resolve(resolveWindowSize(context));
    final side = square
        ? _clamp(
            _validAxis(customHeight),
            _larger(limits?.minWidth, limits?.minHeight),
            _smaller(limits?.maxWidth, limits?.maxHeight),
          )
        : null;
    final width = square
        ? side
        : _clamp(_validAxis(customWidth), limits?.minWidth, limits?.maxWidth);
    final height = square
        ? side
        : _clamp(
            _validAxis(customHeight),
            limits?.minHeight,
            limits?.maxHeight,
          );
    if (height == null) {
      return (width: width, height: null, step: resolveDefaultSize(context));
    }
    final step = steps.lastWhere(
      (candidate) => boxOf(candidate) <= height,
      orElse: () => steps.first,
    );
    return (width: width, height: height, step: step);
  }

  /// The given [windowSize], else the nearest `WindowSizeScope`'s.
  ///
  /// Throws a [FlutterError] when [windowSize] is null and no
  /// `WindowSizeScope` is above [context].
  WindowSize resolveWindowSize(BuildContext context) =>
      windowSize ?? context.windowSize;

  /// [appWide] without the size fields of each valid custom axis: `height`,
  /// `minHeight`, and `maxHeight` for [customHeight], `width`, `minWidth`,
  /// and `maxWidth` for [customWidth], in the base and in every window
  /// override. Gives [appWide] itself when neither axis is valid.
  ///
  /// This is what makes an instance custom size win over the app-wide
  /// default on its axis; the instance style still wins over both.
  WidgetStyle? withoutCustomSizeFields(WidgetStyle? appWide) {
    final width = _validAxis(customWidth) != null;
    final height = _validAxis(customHeight) != null;
    if (appWide == null || !(width || height)) return appWide;
    return _withoutSizeFields(appWide, width: width, height: height);
  }

  /// [defaults] (the component's own style from theme tokens), then the
  /// app-wide default for this component's exact `runtimeType`, then
  /// [customStyle], the instance style the component declares itself and
  /// passes in, in that order; each layer replaces only the fields it
  /// sets. A component whose `customStyle` is a type of its own reads no
  /// entry of this styles map: it lays its own type's app-wide default and
  /// its `customStyle` over its defaults itself. A subclass default style is
  /// an app-wide default registered under the subclass's own type, so it
  /// ranks there.
  ///
  /// Each valid custom axis sits between the last two: the app-wide default
  /// loses that axis's size fields through [withoutCustomSizeFields], and
  /// [customStyle]'s own size still wins over both.
  WidgetStyle resolveStyle(
    BuildContext context,
    WidgetStyle defaults,
    WidgetStyle? customStyle,
  ) {
    final appWide = StratumComponentDefaults.styleOf(context, runtimeType);
    return defaults.merge(withoutCustomSizeFields(appWide)).merge(customStyle);
  }

  /// The token [color] reads in the `<group>.color` group that [group]
  /// picks from the resolved theme's colors, such as
  /// `(colors) => colors.icon.color`: the one of its own name, except `red`,
  /// `green`, and `amber`, which read `negative`, `positive`, and `warning`.
  /// Gives [fallback], the component's own default color of that group, when
  /// [color] is null or the group holds no such token.
  ///
  /// A null [color] reads no theme, so it never throws; a set [color]
  /// throws like [resolveTheme] when no theme is above [context].
  Color resolveColor(
    BuildContext context,
    StratumColorEnumTokens Function(StratumColorTokens colors) group,
    Color fallback,
  ) {
    final name = color;
    if (name == null) return fallback;
    return group(resolveTheme(context).color)[name] ?? fallback;
  }
}

/// [value] when it is finite and above 0, else null.
double? _validAxis(double? value) =>
    value != null && value.isFinite && value > 0 ? value : null;

/// [value] capped at [max], then raised to [min]; a null bound is no bound,
/// and [min] wins over a smaller [max].
double? _clamp(double? value, double? min, double? max) {
  if (value == null) return null;
  final capped = max == null ? value : math.min(value, max);
  return min == null ? capped : math.max(capped, min);
}

/// The larger of two optional bounds, or the one that is set.
double? _larger(double? a, double? b) =>
    a == null || b == null ? a ?? b : math.max(a, b);

/// The smaller of two optional bounds, or the one that is set.
double? _smaller(double? a, double? b) =>
    a == null || b == null ? a ?? b : math.min(a, b);

WidgetStyle _withoutSizeFields(
  WidgetStyle style, {
  required bool width,
  required bool height,
}) {
  final overrides = style.windowOverrides;
  return style.copyWith(
    height: height ? null : style.height,
    minHeight: height ? null : style.minHeight,
    maxHeight: height ? null : style.maxHeight,
    width: width ? null : style.width,
    minWidth: width ? null : style.minWidth,
    maxWidth: width ? null : style.maxWidth,
    windowOverrides: overrides == null
        ? null
        : {
            for (final entry in overrides.entries)
              entry.key: _withoutSizeFields(
                entry.value,
                width: width,
                height: height,
              ),
          },
  );
}
