import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/keyboard_visibility_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/screen_radius_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/icons/icon_font_anchors.g.dart';
import 'package:flutter_stratum_ui/src/themes/media_plate_ink.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style_resolver.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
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
  /// between the component and [context] ends it with its own mode. [context]
  /// also rebuilds when a Google font's patched metrics or plain face
  /// arrive, since text it resolved earlier may now draw in the other face.
  static StratumThemeData? maybeOf(
    BuildContext context, {
    ThemeMode? themeMode,
  }) {
    final application = context
        .dependOnInheritedWidgetOfExactType<StratumThemeApplication>();
    if (application == null) return null;
    context.dependOnInheritedWidgetOfExactType<_FontChoiceScope>();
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
    return application == null ? child : application._copyAround(child);
  }

  Widget _copyAround(Widget child) {
    final controller = this.controller;
    if (controller != null) {
      return StratumThemeApplication.controlled(
        controller: controller,
        themeMode: themeMode,
        highContrast: highContrast,
        componentDefaults: componentDefaults,
        componentPartDefaults: componentPartDefaults,
        systemStyle: systemStyle,
        child: child,
      );
    }
    return StratumThemeApplication(
      themes: themes,
      themeMode: themeMode,
      highContrast: highContrast,
      componentDefaults: componentDefaults,
      componentPartDefaults: componentPartDefaults,
      systemStyle: systemStyle,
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

  /// Whether a copy of this application differs from one of [oldWidget]:
  /// [updateShouldNotify], or a defaults builder that differs by `==`, as the
  /// defaults layer compares them.
  bool _changesCopy(StratumThemeApplication oldWidget) =>
      updateShouldNotify(oldWidget) ||
      componentDefaults != oldWidget.componentDefaults ||
      componentPartDefaults != oldWidget.componentPartDefaults;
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
/// never reaches the body, whose reads take the application's own mode, and
/// a [_FontChoiceScope] just inside it.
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
      ownsSystemStyle: child is! _CarriedContent,
      child: _ApplicationPublisher(
        application: context
            .getInheritedWidgetOfExactType<StratumThemeApplication>()!,
        child: child,
      ),
    );
    final keyboarded = KeyboardVisibilityScope.hasScope(context)
        ? themed
        : KeyboardVisibilityScope(child: themed);
    final sized = FallbackWindowSizeScope(child: keyboarded);
    final radiused = ScreenRadiusScope.hasScope(context)
        ? sized
        : ScreenRadiusScope(child: sized);
    return GivenThemeMode(mode: null, child: _FontChoiceScope(child: radiused));
  }
}

/// Rebuilds every reader of [StratumThemeApplication.maybeOf] below it when
/// `PatchedFontMetrics` learns a Google font's patched metrics or plain
/// face, so text resolved before either arrived picks its face again.
class _FontChoiceScope extends InheritedNotifier<Listenable> {
  new({required super.child}) : super(notifier: PatchedFontMetrics.changes);
}

/// Carries the application to a route or overlay that `InheritedTheme.capture`
/// builds on a navigator or overlay above the application: [wrap] puts a copy
/// of the application around the captured content, as
/// [StratumThemeApplication.wrap] does. Capture stops at the target context, so
/// a route that lands below the application takes no copy.
///
/// The copy follows the application while it stays mounted, one frame after
/// each change, and keeps the last application once it is gone.
class _ApplicationTheme extends InheritedTheme {
  const new({required this.latest, required super.child});

  final ValueListenable<StratumThemeApplication> latest;

  @override
  Widget wrap(BuildContext context, Widget child) {
    // The end a plate further out puts in its capture cannot see past the
    // builder.
    final content = MediaPlateInk.endInside(context, child);
    return ValueListenableBuilder<StratumThemeApplication>(
      valueListenable: latest,
      builder: (_, application, _) =>
          application._copyAround(_CarriedContent(child: content)),
    );
  }

  @override
  bool updateShouldNotify(_ApplicationTheme oldWidget) =>
      !identical(latest, oldWidget.latest);
}

/// Holds the application the nearest [_ApplicationTheme] hands to its
/// copies, and publishes a newer one after the frame that built it, since a
/// copy in another part of the tree cannot be marked dirty while this one
/// builds.
class _ApplicationPublisher extends StatefulWidget {
  const new({required this.application, required this.child});

  final StratumThemeApplication application;
  final Widget child;

  @override
  State<_ApplicationPublisher> createState() => _ApplicationPublisherState();
}

class _ApplicationPublisherState extends State<_ApplicationPublisher> {
  late final ValueNotifier<StratumThemeApplication> _latest = ValueNotifier(
    widget.application,
  );

  @override
  void didUpdateWidget(_ApplicationPublisher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.application._changesCopy(oldWidget.application)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _latest.value = widget.application;
    });
  }

  @override
  void dispose() {
    _latest.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ApplicationTheme(latest: _latest, child: widget.child);
}

/// Marks the content of a copy of the application that [_ApplicationTheme]
/// carries to a route, so the copy keeps the Material theme and the defaults
/// but adds no system style root: the original application's root stays the
/// view's outermost one, with the page's own style and bar strips.
class _CarriedContent extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// A Material [Theme] of the active data, rebuilt when the data, the locale,
/// the window size, or the text scaler changes, and the base layer of the
/// system bar style. The application belongs in `MaterialApp.builder`, below
/// `MaterialApp`'s own theme, so this theme reaches every route.
class _StratumMaterialTheme extends StatelessWidget {
  const new({super.key, required this.ownsSystemStyle, required this.child});

  /// Whether this theme places the application's system style root.
  final bool ownsSystemStyle;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = StratumThemeApplication.of(context);
    final application = context
        .getInheritedWidgetOfExactType<StratumThemeApplication>()!;
    final defaults = _ComponentDefaultsBuilders(
      styles: application.componentDefaults,
      parts: application.componentPartDefaults,
      child: StratumComponentDefaultsLayer(child: child),
    );
    return Theme(
      data: data.toThemeData(
        locale:
            Localizations.maybeLocaleOf(context) ??
            View.of(context).platformDispatcher.locale,
        windowSize: WindowSizeScope.maybeOf(context),
        textScaler:
            MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
      ),
      child: ownsSystemStyle
          ? SystemStyleRoot(
              style: data.systemStyle.merge(application.systemStyle),
              background: data.color.background.defaults.normal,
              child: defaults,
            )
          : defaults,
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
