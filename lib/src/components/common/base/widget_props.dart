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

/// The shared props every Stratum component takes, and how they resolve. A
/// component that takes an instance style declares its own `customStyle`.
///
/// Call the `resolve*` methods inside `build` only: they register
/// dependencies on the nearest [StratumThemeApplication] and
/// `WindowSizeScope`.
mixin StratumWidgetProps {
  /// Null resolves to the theme's `defaultWidgetSize`.
  WidgetSize? get size;

  /// Feedback colors go to [feedbackState] instead.
  ColorEnum? get color;

  /// Null uses the app's theme mode.
  ThemeMode? get themeMode;

  /// Null resolves from the nearest `WindowSizeScope`.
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

  /// Throws a [FlutterError] when [windowSize] is null and no
  /// `WindowSizeScope` is above [context].
  WindowSize resolveWindowSize(BuildContext context) =>
      windowSize ?? context.windowSize;

  /// [defaults] (the component's own style from theme tokens), then the
  /// app-wide default for this component's exact `runtimeType`, then
  /// [customStyle], the instance style the component declares itself and
  /// passes in, in that order; each layer replaces only the fields it
  /// sets. A component whose `customStyle` is a type of its own reads no
  /// entry of this styles map: it lays its own type's app-wide default and
  /// its `customStyle` over its defaults itself. A subclass default style
  /// is not a layer yet.
  WidgetStyle resolveStyle(
    BuildContext context,
    WidgetStyle defaults,
    WidgetStyle? customStyle,
  ) => defaults
      .merge(StratumComponentDefaults.styleOf(context, runtimeType))
      .merge(customStyle);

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
