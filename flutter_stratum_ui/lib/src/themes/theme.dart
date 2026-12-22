import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/focus_tokens.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The active theme data at a context.
///
/// Read it inside `build` only: each read registers its dependencies on
/// the context that created the view. A `space`, `radius`, or `layouts`
/// token, or the `defaultWidgetSize`, that is the same on every window size
/// reads no [WindowSizeScope]; a varying one reads [WindowSizeScope.of], so
/// the reader rebuilds when the window crosses a breakpoint; a `layouts`
/// percent reads `MediaQuery.sizeOf(context).width`, so the reader
/// rebuilds on every width change.
class StratumTheme {
  const new _(this._context, this.data);

  /// The theme of [themeMode], else of the nearest given mode, else of the
  /// app's mode; throws the [FlutterError] of [StratumThemeApplication.of].
  static StratumTheme of(BuildContext context, {ThemeMode? themeMode}) =>
      StratumTheme._(
        context,
        StratumThemeApplication.of(context, themeMode: themeMode),
      );

  /// [of], but null when no [StratumThemeApplication] is above [context].
  static StratumTheme? maybeOf(BuildContext context, {ThemeMode? themeMode}) {
    final data = StratumThemeApplication.maybeOf(context, themeMode: themeMode);
    return data == null ? null : StratumTheme._(context, data);
  }

  final BuildContext _context;

  /// `StratumThemeApplication.maybeOf(context, themeMode:)`.
  final StratumThemeData data;

  StratumColorTokens get color => data.color;

  StratumPaletteTokens get palette => data.palette;

  StratumTransparentTokens get transparent => data.transparent;

  /// Logical pixels for the current window size.
  StratumSpaceTokens get space =>
      StratumSpaceTokens((name) => _resolve(data.space, 'space', name));

  /// Logical pixels of the space tokens at [size], whatever the current
  /// window size is; reads no [WindowSizeScope].
  StratumSpaceTokens spaceAt(WindowSize size) => StratumSpaceTokens(
    (name) => _resolve(data.space, 'space', name, windowSize: size),
  );

  /// Logical pixels for the current window size; write
  /// `BorderRadius.circular(theme.radius.lg)`.
  StratumRadiusTokens get radius =>
      StratumRadiusTokens((name) => _resolve(data.radius, 'radius', name));

  /// Logical pixels; a percent of the window width.
  StratumLayoutTokens get layouts =>
      StratumLayoutTokens((name) => _resolve(data.layouts, 'layouts', name));

  /// `data.component`: the skeleton shimmer and the two progress bar cycles,
  /// read as `theme.component.skeleton.shimmerDuration`; a window size never
  /// changes them.
  StratumComponentTokens get component => data.component;

  /// `data.animation`, unchanged under reduced motion too.
  StratumAnimation get animation => data.animation;

  StratumAssetTokens get assets => data.assets;

  Map<String, Object?> get extensions => data.extensions;

  StratumTypography get typography => data.typography;

  Color appColor(String name) => data.appColor(name);

  Color? maybeAppColor(String name) => data.maybeAppColor(name);

  StratumAppPalette appPalette(String name) => data.appPalette(name);

  ThemeMode get themeMode => data.themeMode;

  /// The default widget size of the current window size; a uniform one
  /// reads no [WindowSizeScope].
  WidgetSize get defaultWidgetSize =>
      data.defaultWidgetSize.valueForWindow(() => WindowSizeScope.of(_context));

  /// `data.border`: border widths in logical pixels.
  StratumBorderTokens get border => data.border;

  /// `data.shadow`: the shadows of the active color set.
  StratumShadowTokens get shadow => data.shadow;

  /// `data.blur`: background blurs.
  StratumBlurTokens get blur => data.blur;

  /// `data.systemStyle`: the theme's look of the system bars.
  SystemStyle get systemStyle => data.systemStyle;

  /// `data.focus`: the focus ring's theme look, its level 0.
  StratumFocusTokens get focus => data.focus;

  InteractiveInkFeatureFactory get splashFactory => data.splashFactory;

  ScrollBehavior get scrollBehavior => data.scrollBehavior;

  ScrollPhysics get physics => data.physics;

  /// The token [name] of [group] in logical pixels. Throws an
  /// [ArgumentError] naming `<groupName>.<name>` when the data lacks it.
  double _resolve(
    Map<String, StratumByWindowSize<StratumDimension>> group,
    String groupName,
    String name, {
    WindowSize? windowSize,
  }) {
    final token =
        group[name] ??
        (throw ArgumentError.value(
          '$groupName.$name',
          'path',
          'no token at this path in the theme data',
        ));
    final value = token.valueForWindow(
      () => windowSize ?? WindowSizeScope.of(_context),
    );
    return switch (value) {
      FixedDimension(:final px) => px,
      PercentDimension(:final ratio) =>
        ratio * MediaQuery.sizeOf(_context).width,
    };
  }
}
