import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/keyboard_visibility_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/screen_radius_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/icons/icon_font_anchors.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style_resolver.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Publishes a theme set, or a [StratumThemeController]'s active theme
/// set, and picks the active data by theme mode and high-contrast mode.
class StratumThemeApplication
    extends InheritedNotifier<StratumThemeController> {
  /// Wraps [child] in a private body that inserts, top to bottom, a
  /// `ScreenRadiusScope` that publishes the native screen radius on iOS and
  /// macOS when none is above the application, a window size scope that
  /// republishes the size above it, else the measured one, a
  /// [KeyboardVisibilityScope] when none is above the application, a Material
  /// [Theme] of the active data, the system bar style of the active data with
  /// [systemStyle] merged over it, and [StratumComponentDefaults] built by
  /// [componentDefaults] and [componentPartDefaults] from the active theme.
  new({
    super.key,
    required StratumThemeSet themes,
    required this.themeMode,
    this.highContrast = StratumHighContrastMode.system,
    this.componentDefaults,
    this.componentPartDefaults,
    this.systemStyle,
    required Widget child,
  }) : _themes = themes,
       super(child: _StratumThemeBody(child: child));

  /// Publishes [controller]'s active theme set, with the same body as the
  /// unnamed constructor, and rebuilds every dependent once per switch of
  /// [controller].
  new controlled({
    super.key,
    required StratumThemeController controller,
    required this.themeMode,
    this.highContrast = StratumHighContrastMode.system,
    this.componentDefaults,
    this.componentPartDefaults,
    this.systemStyle,
    required Widget child,
  }) : _themes = null,
       super(
         notifier: controller,
         child: _StratumThemeBody(child: child),
       );

  final StratumThemeSet? _themes;

  /// The theme mode the active data follows.
  final ThemeMode themeMode;

  /// Whether the active data is a high-contrast one.
  final StratumHighContrastMode highContrast;

  /// The app-wide component defaults, built again whenever the active theme
  /// or a value read through it changes, or this builder changes. Never
  /// compared in [updateShouldNotify]: a closure literal differs on every
  /// build.
  final StratumComponentDefaultsBuilder? componentDefaults;

  /// The app-wide parts style per multi-part component type, built again as
  /// [componentDefaults] is. Never compared in [updateShouldNotify], for the
  /// same reason as [componentDefaults].
  final StratumComponentPartDefaultsBuilder? componentPartDefaults;

  /// The app-wide system bar style, the layer over the theme's `system` set
  /// and under every `SystemStyleScope`: any look field,
  /// and the bar mode, the rotation lock, and the app switcher label, which
  /// only code sets. The application owns the one resolver that applies the
  /// merged style to the platform after each frame, and
  /// paints the merged bar colors under the bars itself.
  final SystemStyle? systemStyle;

  /// The theme set: the one the unnamed constructor took, else the
  /// [controller]'s active set.
  StratumThemeSet get themes => _themes ?? notifier!.themes;

  /// The controller [StratumThemeApplication.controlled] took, else null.
  StratumThemeController? get controller => notifier;

  /// [maybeOf], but throws a [FlutterError] that names
  /// [StratumThemeApplication] when none is above [context].
  static StratumThemeData of(BuildContext context, {ThemeMode? themeMode}) {
    final theme = maybeOf(context, themeMode: themeMode);
    if (theme == null) {
      throw FlutterError(
        'StratumThemeApplication.of() called with a context that does not '
        'contain a StratumThemeApplication.',
      );
    }
    return theme;
  }

  /// Dark: [themeMode], else the mode of the nearest component above
  /// [context] that was given one, else the application's mode; `system`
  /// reads the platform brightness, light with no media query. High contrast:
  /// the application's [highContrast]; `system` reads
  /// `MediaQuery.maybeHighContrastOf`, off with no media query. Then
  /// `themes.pick`. Null when no application is above [context].
  ///
  /// A given mode makes [context] rebuild when it changes; an application
  /// between the component and [context] ends it with its own mode.
  static StratumThemeData? maybeOf(
    BuildContext context, {
    ThemeMode? themeMode,
  }) {
    final application = context
        .dependOnInheritedWidgetOfExactType<StratumThemeApplication>();
    if (application == null) return null;
    final dark = switch (themeMode ??
        GivenThemeMode.maybeOf(context) ??
        application.themeMode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system =>
        MediaQuery.maybePlatformBrightnessOf(context) == Brightness.dark,
    };
    return application.themes.pick(
      dark: dark,
      highContrast: _highContrastOf(context, application.highContrast),
    );
  }

  /// Whether high contrast is asked for: the application's [highContrast]
  /// mode, where `system` reads `MediaQuery.maybeHighContrastOf`; with no
  /// application above [context], the platform's setting. Off with no media
  /// query. A theme set with no high-contrast data still draws its normal
  /// data, so this reports the request, not the data in use.
  static bool isHighContrast(BuildContext context) => _highContrastOf(
    context,
    context
        .dependOnInheritedWidgetOfExactType<StratumThemeApplication>()
        ?.highContrast,
  );

  static bool _highContrastOf(
    BuildContext context,
    StratumHighContrastMode? mode,
  ) => switch (mode) {
    StratumHighContrastMode.on => true,
    StratumHighContrastMode.off => false,
    StratumHighContrastMode.system ||
    null => MediaQuery.maybeHighContrastOf(context) ?? false,
  };

  /// A new application with every parameter of the nearest one around
  /// [child], its controller included; [child] unchanged when none is
  /// above.
  static Widget wrap(BuildContext context, {required Widget child}) {
    final application = context
        .dependOnInheritedWidgetOfExactType<StratumThemeApplication>();
    if (application == null) return child;
    final controller = application.controller;
    if (controller != null) {
      return StratumThemeApplication.controlled(
        controller: controller,
        themeMode: application.themeMode,
        highContrast: application.highContrast,
        componentDefaults: application.componentDefaults,
        componentPartDefaults: application.componentPartDefaults,
        systemStyle: application.systemStyle,
        child: child,
      );
    }
    return StratumThemeApplication(
      themes: application.themes,
      themeMode: application.themeMode,
      highContrast: application.highContrast,
      componentDefaults: application.componentDefaults,
      componentPartDefaults: application.componentPartDefaults,
      systemStyle: application.systemStyle,
      child: child,
    );
  }

  /// True when [themeMode], [highContrast], [systemStyle], the controller, or
  /// any of the four data of the passed theme set differs; a switch of the same
  /// controller notifies through [InheritedNotifier].
  @override
  bool updateShouldNotify(StratumThemeApplication oldWidget) =>
      themeMode != oldWidget.themeMode ||
      highContrast != oldWidget.highContrast ||
      systemStyle != oldWidget.systemStyle ||
      notifier != oldWidget.notifier ||
      _themes != oldWidget._themes;
}

extension AppStratumThemeApplicationExtensions on ThemeMode {
  /// `StratumTheme.of(context, themeMode: this)`.
  StratumTheme theme(BuildContext context) =>
      StratumTheme.of(context, themeMode: this);
}

/// What the application inserts below itself, top to bottom: a
/// [ScreenRadiusScope] when none is above it, so a tree publishes the screen
/// radius once, a fallback window size scope that republishes the size above
/// it, else the measured one, so a varying token always finds a window size
/// and the shape below never changes with what sits above, a
/// [KeyboardVisibilityScope] when none is above it, so a screen reads the
/// keyboard flag with no setup, then the Material theme. A [GivenThemeMode]
/// of null sits outermost, so a component's given mode above the application
/// never reaches the body, whose reads take the application's own mode.
class _StratumThemeBody extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The key names each weight's anchor glyph so a release build subsets
    // every icon font (see the workaround in the anchors file). A const key
    // keeps the list in a web release build, where a read of the list is
    // folded away.
    final themed = _StratumMaterialTheme(
      key: const ObjectKey(stratumIconFontAnchors),
      child: child,
    );
    final keyboarded = KeyboardVisibilityScope.hasScope(context)
        ? themed
        : KeyboardVisibilityScope(child: themed);
    final sized = FallbackWindowSizeScope(child: keyboarded);
    final radiused = ScreenRadiusScope.hasScope(context)
        ? sized
        : ScreenRadiusScope(child: sized);
    return GivenThemeMode(mode: null, child: radiused);
  }
}

/// A Material [Theme] of the active data, rebuilt when the data, the locale,
/// the window size, or the text scaler changes, and the base layer of the
/// system bar style. The application belongs in `MaterialApp.builder`, below
/// `MaterialApp`'s own theme, so this theme reaches every route.
class _StratumMaterialTheme extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = StratumThemeApplication.of(context);
    final application = context
        .getInheritedWidgetOfExactType<StratumThemeApplication>()!;
    return Theme(
      data: data.toThemeData(
        locale:
            Localizations.maybeLocaleOf(context) ??
            View.of(context).platformDispatcher.locale,
        windowSize: WindowSizeScope.maybeOf(context),
        textScaler:
            MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
      ),
      child: SystemStyleRoot(
        style: data.systemStyle.merge(application.systemStyle),
        background: data.color.background.defaults.normal,
        child: _ComponentDefaultsBuilders(
          styles: application.componentDefaults,
          parts: application.componentPartDefaults,
          child: StratumComponentDefaultsLayer(child: child),
        ),
      ),
    );
  }
}

/// The application's component defaults builders, published so a defaults
/// layer below a component given a mode rebuilds when a builder changes,
/// though nothing between rebuilds it.
class _ComponentDefaultsBuilders extends InheritedWidget {
  const new({required this.styles, required this.parts, required super.child});

  final StratumComponentDefaultsBuilder? styles;
  final StratumComponentPartDefaultsBuilder? parts;

  /// Compares by `==`, so a tear-off of the same method on the same object,
  /// a new closure on every build, notifies no layer.
  @override
  bool updateShouldNotify(_ComponentDefaultsBuilders oldWidget) =>
      styles != oldWidget.styles || parts != oldWidget.parts;
}

/// Publishes the nearest application's component defaults, built from the
/// theme [StratumTheme.of] reads here: the application's below its body, a
/// given mode's below a component given one.
///
/// Builds the maps again only when a value the builders read changes (the
/// theme, the mode, a window size or width read through the theme), when a
/// builder changes, or on a hot reload; a rebuild from above reuses them.
@internal
class StratumComponentDefaultsLayer extends StatefulWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  State<StratumComponentDefaultsLayer> createState() =>
      _StratumComponentDefaultsLayerState();
}

class _StratumComponentDefaultsLayerState
    extends State<StratumComponentDefaultsLayer> {
  Map<Type, WidgetStyle> _styles = const {};
  Map<Type, Object> _parts = const {};
  bool _isStale = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isStale = true;
  }

  @override
  void reassemble() {
    super.reassemble();
    _isStale = true;
  }

  @override
  Widget build(BuildContext context) {
    if (_isStale) _buildMaps();
    return StratumComponentDefaults(
      styles: _styles,
      parts: _parts,
      child: widget.child,
    );
  }

  /// Calls the builders here, so every read they make through the theme
  /// registers on this element and a change of it builds the maps again.
  void _buildMaps() {
    final builders = context
        .dependOnInheritedWidgetOfExactType<_ComponentDefaultsBuilders>();
    final theme = StratumTheme.of(context);
    _styles = builders?.styles?.call(theme) ?? const {};
    _parts = builders?.parts?.call(theme) ?? const {};
    _isStale = false;
  }
}
