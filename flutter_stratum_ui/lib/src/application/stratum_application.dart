/// @docImport 'package:flutter_stratum_ui/src/components/common/utility/web_zoom.dart';
library;

import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/application/app_config.dart';
import 'package:flutter_stratum_ui/src/application/browser_context_menu.dart';
import 'package:flutter_stratum_ui/src/components/common/deep_link/route_link_keeper.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_preloader.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';

/// Wraps the app in Stratum's layers, outer to inner: the theme runtime
/// (or [controller]), the shortcut setup holding [shortcutOverrides] and
/// [shortcutHintVisibility], then,
/// inside [StratumAppConfig.builder], `StratumThemeApplication`,
/// [updateGate], the notice host, and [webZoom], around the app widget
/// [appBuilder] returns.
///
/// - Mount ONE per process with [notices] true, since toastification under
///   the notice host is process-wide; every other view's
///   wrapper passes `notices: false`.
/// - With no [controller], the loading frame also holds for the widget
///   settings load; with one, no settings controller preloads, and
///   a settings controller this app uses must already be loaded.
/// - A rebuild that flips [controller] from null to non-null, or that
///   adds or removes [updateGate], [webZoom], or [notices], keeps the app
///   widget [appBuilder] returns mounted, and so what it hands
///   [StratumAppConfig.builder]: its navigator, or its router with the pages
///   shown. From non-null to null, a fresh theme preload starts, showing
///   its loading frame, and the app remounts fresh once it settles. State
///   inside a removed layer goes with it. The notice host and [StratumWebZoom]
///   carry no key of their own, so that rebuild remounts them fresh: an open
///   notice or a zoom scale does not survive it.
class StratumApplication extends StatefulWidget {
  const new({
    super.key,
    this.controller,
    this.initialThemeId,
    this.onThemeChanged,
    this.googleFontsTimeout = const Duration(seconds: 3),
    this.remoteThemes = const [],
    this.onRemoteThemeError,
    this.error,
    this.loadingBuilder,
    this.themeMode = ThemeMode.system,
    this.highContrast = StratumHighContrastMode.system,
    this.componentDefaults,
    this.componentPartDefaults,
    this.systemStyle,
    this.webZoom,
    this.notices = true,
    this.noticeHost,
    this.updateGate,
    this.widgetSettings,
    this.shortcutOverrides = const {},
    this.shortcutHintVisibility = .auto,
    required this.appBuilder,
  });

  /// The app's own theme controller, never disposed by the wrapper; with
  /// none, the theme runtime preloads its own.
  ///
  /// With one, every preload input is ignored: [initialThemeId],
  /// [onThemeChanged], [googleFontsTimeout], [remoteThemes],
  /// [onRemoteThemeError], [error], and [loadingBuilder]. One exception:
  /// a rebuild that flips [controller] from null to non-null while the
  /// widget settings load the null branch started is still pending shows
  /// [loadingBuilder], else the no-splash background, until that load
  /// ends.
  final StratumThemeController? controller;

  /// The theme id the app saved; a preload input, read once at the first
  /// build.
  final String? initialThemeId;

  /// Called with each new active theme id; a preload input, read once at
  /// the first build.
  final ValueChanged<String>? onThemeChanged;

  /// How long preload and every switch wait for Google fonts; a preload
  /// input, read once at the first build.
  final Duration googleFontsTimeout;

  /// The theme zips the app kept; a preload input,
  /// read once at the first build.
  final List<StratumRemoteTheme> remoteThemes;

  /// Called once for each kept zip that fails to install; a preload
  /// input, read once at the first build. With none, the failure instead
  /// goes to [FlutterError.reportError].
  final void Function(String id, StratumRemoteThemeException error)?
  onRemoteThemeError;

  /// The frame for a start theme preload could not read; a preload input.
  ///
  /// - The failure reaches only this frame, so log it here; with none, it
  ///   goes to [FlutterError.reportError] and the no-splash background
  ///   stays.
  /// - Builds above the app widget, with no `Directionality` or theme.
  final Widget Function(BuildContext context, Object error)? error;

  /// The frames until the start theme is active, in place of the
  /// no-splash background; a preload input. Builds above the
  /// app widget, with no `Directionality` or theme.
  final WidgetBuilder? loadingBuilder;

  /// The theme mode the active data follows.
  final ThemeMode themeMode;

  /// Whether the active data is a high-contrast one, forwarded to the
  /// theme application.
  final StratumHighContrastMode highContrast;

  /// The app-wide component defaults, forwarded to the theme
  /// application.
  final StratumComponentDefaultsBuilder? componentDefaults;

  /// The app-wide parts style per multi-part component type, forwarded
  /// to the theme application.
  final StratumComponentPartDefaultsBuilder? componentPartDefaults;

  /// The app-wide system bar style, forwarded to the theme application.
  final SystemStyle? systemStyle;

  /// Wraps the app widget in the EndUser's web pinch zoom; absent leaves the
  /// layer out.
  final Widget Function(Widget child)? webZoom;

  /// Whether the notice host sits in the layers; false leaves it out
  /// whatever [noticeHost] holds.
  final bool notices;

  /// Replaces the plain `StratumToastHost(child:)` the layers build when
  /// [notices] is true.
  final StratumToastHost Function(Widget child)? noticeHost;

  /// Wraps the inner layers in the update gate; absent leaves
  /// the layer out.
  final Widget Function(Widget child)? updateGate;

  /// The widget settings this app loads beside the start theme, under its
  /// own loading frame: with [controller], the one passed, else the
  /// scope above, asserted loaded; with none, the one passed, else the
  /// scope above, else one of its own, read once at the first
  /// build.
  final StratumWidgetSettingsController? widgetSettings;

  /// The keys that replace those of every keyboard shortcut with the id, or
  /// turn it off; an id no shortcut declares waits until one does.
  final Map<String, StratumShortcutOverride> shortcutOverrides;

  /// Where the key caps of keyboard shortcuts show; a shortcut's keys run it
  /// either way.
  final StratumShortcutHintVisibility shortcutHintVisibility;

  /// Builds the app's own Material, iOS-style, or plain app widget from
  /// the [StratumAppConfig] it is handed.
  final StratumAppBuilder appBuilder;

  /// The no-splash background under a light [themeMode]: the default
  /// theme's `background.default.normal` in its light set
  /// (`color.light` of `assets/themes/default/theme.yaml`, alias
  /// `transparent.white.100`).
  @visibleForTesting
  static const Color noSplashLightBackground = Color(0xFFFFFFFF);

  /// The no-splash background under a dark [themeMode]:
  /// the default theme's `background.default.normal` in its dark set
  /// (`color.dark` of `assets/themes/default/theme.yaml`, alias
  /// `palette.gray.900`).
  @visibleForTesting
  static const Color noSplashDarkBackground = Color(0xFF101828);

  @override
  State<StratumApplication> createState() => _StratumApplicationState();

  /// The no-splash background, picked by [themeMode]; platform brightness
  /// only for `system`.
  Widget _background(BuildContext context) {
    final dark = switch (themeMode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    };
    return ColoredBox(
      color: dark ? noSplashDarkBackground : noSplashLightBackground,
    );
  }

  /// The frame for a start theme that failed with no [error] frame: the
  /// no-splash background, with [failure] reported once.
  Widget _failedStart(BuildContext context, Object failure) =>
      _ReportedStartFailure(failure: failure, child: _background(context));

  static Widget _plainNoticeHost(Widget child) =>
      StratumToastHost(child: child);
}

/// Builds the app widget and the navigator's wrapping layers, each kept
/// mounted under its own [GlobalKey] (class dartdoc's rebuild bullet).
class _StratumApplicationState extends State<StratumApplication> {
  /// Keys the app widget for this State's whole life, so a controller
  /// flip from null to non-null reparents it instead of unmounting it.
  final GlobalKey _appKey = GlobalKey();

  /// Whether [didChangeDependencies] already resolved the widget settings
  /// controller: resolved once, whatever `widget.controller`
  /// does afterwards.
  bool _settingsStarted = false;

  /// The widget settings controller this app uses, resolved once.
  StratumWidgetSettingsController? _settingsController;

  /// Whether this app disposes [_settingsController] with itself: true
  /// only for one it made over the default store.
  bool _ownsSettings = false;

  /// Whether [_assemble] places a [StratumWidgetSettings] scope around its
  /// result: true for a controller this app made or was passed directly,
  /// false for one it found through the scope above.
  bool _placesSettingsScope = false;

  /// Whether [_settingsController] is ready to read: true at once for an
  /// app-held theme controller (that path preloads nothing), else
  /// once its `load()` ends. Sticky for this State's whole life, so a
  /// later `widget.controller` flip, either way, never re-gates the first
  /// app frame on it and never hangs on a load that path never starts.
  bool _settingsReady = false;

  /// Keeps a pushed route link while a loading or error frame hides the
  /// app's routes; null while the routes show.
  RouteLinkHold? _linkHold;

  @override
  void initState() {
    super.initState();
    // On the web, Flutter builds no context menu while the browser's is on.
    unawaited(disableBrowserContextMenu());
    // Hooks the focus ring rule now, so it sees a press that comes before
    // the first focusable component mounts.
    FocusVisibility.instance;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_settingsStarted) return;
    _settingsStarted = true;
    if (widget.controller == null) {
      _hideRoutes();
      final (controller, owned) = resolveWidgetSettings(
        context,
        widget.widgetSettings,
      );
      _settingsController = controller;
      _ownsSettings = owned;
      _placesSettingsScope = owned || widget.widgetSettings != null;
      unawaited(
        controller.load().whenComplete(() {
          if (!mounted) return;
          setState(() => _settingsReady = true);
        }),
      );
      return;
    }
    final controller =
        widget.widgetSettings ??
        StratumWidgetSettings.maybeControllerOf(context);
    _settingsController = controller;
    _placesSettingsScope = widget.widgetSettings != null;
    assert(
      controller == null || controller.isLoaded,
      'StratumApplication was given a controller, so it never preloads '
      'the widget settings controller it uses: await '
      'StratumWidgetSettingsController.preload() in main() first.',
    );
    _settingsReady = true;
  }

  @override
  void didUpdateWidget(StratumApplication oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Dropping the controller makes the preloader load the theme again.
    if (oldWidget.controller != null && widget.controller == null) {
      _hideRoutes();
    }
  }

  @override
  void dispose() {
    final hold = _linkHold;
    if (hold != null) unawaited(hold.release(handOver: false));
    if (_ownsSettings) _settingsController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (controller != null) {
      return _settingsReady
          ? _assemble(context, controller)
          : _loadingFrame(context);
    }
    return StratumThemePreloader(
      initialThemeId: widget.initialThemeId,
      onThemeChanged: widget.onThemeChanged,
      googleFontsTimeout: widget.googleFontsTimeout,
      remoteThemes: widget.remoteThemes,
      onRemoteThemeError: widget.onRemoteThemeError,
      error: widget.error ?? widget._failedStart,
      loading: _loadingFrame,
      builder: _assembleIfSettingsReady,
    );
  }

  /// Places this app's hold on pushed route links when none stands: a
  /// preloader that shows a loading frame, then maybe an error frame, hides the
  /// routes until [_assemble] builds them.
  void _hideRoutes() => _linkHold ??= RouteLinkKeeper.instance.hold();

  /// Hands the kept link to the routes once the frame that shows them is
  /// drawn.
  void _showingRoutes() {
    if (_linkHold == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hold = _linkHold;
      _linkHold = null;
      if (hold != null) unawaited(hold.release(handOver: true));
    });
  }

  /// [_assemble] once [_settingsReady] is true, else [_loadingFrame]: the
  /// held first frame covers both the theme preload (above, inside
  /// [StratumThemePreloader]) and the settings load, and stays
  /// correct across a `widget.controller` flip either way.
  Widget _assembleIfSettingsReady(
    BuildContext context,
    StratumThemeController controller,
  ) => _settingsReady ? _assemble(context, controller) : _loadingFrame(context);

  /// `widget.loadingBuilder`, else the no-splash background.
  Widget _loadingFrame(BuildContext context) =>
      (widget.loadingBuilder ?? widget._background)(context);

  /// Builds the config for [controller]'s active theme, again when the
  /// theme, the window size class, the text scale, or the platform locale
  /// changes, or a Google font face registers; under a
  /// [StratumWidgetSettings] scope only for a controller this app placed
  /// itself.
  Widget _assemble(BuildContext context, StratumThemeController controller) {
    _showingRoutes();
    final windowSized = WindowSizeScope(
      child: _PlatformLocaleBuilder(
        builder: (context, locale) => ListenableBuilder(
          listenable: Listenable.merge([
            controller,
            PatchedFontMetrics.changes,
          ]),
          builder: (context, _) => KeyedSubtree(
            key: _appKey,
            child: ShortcutSetup(
              overrides: widget.shortcutOverrides,
              hintVisibility: widget.shortcutHintVisibility,
              child: widget.appBuilder(
                context,
                _config(context, controller, locale),
              ),
            ),
          ),
        ),
      ),
    );
    if (!_placesSettingsScope) return windowSized;
    return StratumWidgetSettings(
      controller: _settingsController!,
      child: windowSized,
    );
  }

  /// The config for [controller]'s active theme under [locale] and the
  /// window size class and text scale of [context].
  StratumAppConfig _config(
    BuildContext context,
    StratumThemeController controller,
    Locale locale,
  ) {
    final themes = controller.themes;
    final windowSize = WindowSizeScope.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    return StratumAppConfig(
      theme: themes.light.toThemeData(
        locale: locale,
        windowSize: windowSize,
        textScaler: textScaler,
      ),
      darkTheme: themes.dark?.toThemeData(
        locale: locale,
        windowSize: windowSize,
        textScaler: textScaler,
      ),
      themeMode: widget.themeMode,
      builder: _inner(controller),
    );
  }

  /// The layers inside the app widget's builder, outer to inner:
  /// `StratumThemeApplication`, [StratumApplication.updateGate], the
  /// notice host, [StratumApplication.webZoom], the modal page header scope
  /// (always, whatever [StratumApplication.notices] says), the root
  /// [HitOnlyRegion], then the navigator or router `stratum.builder` is
  /// given, keyed so it moves when a layer above it comes or goes: Flutter
  /// keys a navigator itself, but no router.
  TransitionBuilder _inner(StratumThemeController controller) {
    return (context, child) {
      Widget w = ModalPageHeaderScope(
        builder: buildModalPageHeader,
        child: HitOnlyRegion(
          child: KeyedSubtree(
            key: GlobalObjectKey(context),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      );
      final zoom = widget.webZoom;
      if (zoom != null) w = zoom(w);
      if (widget.notices) {
        w = (widget.noticeHost ?? StratumApplication._plainNoticeHost)(w);
      }
      final gate = widget.updateGate;
      if (gate != null) w = gate(w);
      return StratumThemeApplication.controlled(
        controller: controller,
        themeMode: widget.themeMode,
        highContrast: widget.highContrast,
        componentDefaults: widget.componentDefaults,
        componentPartDefaults: widget.componentPartDefaults,
        systemStyle: widget.systemStyle,
        child: w,
      );
    };
  }
}

/// Builds [builder] with the platform locale, again on each platform
/// locale change: nothing above the app widget notifies one.
class _PlatformLocaleBuilder extends StatefulWidget {
  const new({required this.builder});

  final Widget Function(BuildContext context, Locale locale) builder;

  @override
  State<_PlatformLocaleBuilder> createState() => _PlatformLocaleBuilderState();
}

class _PlatformLocaleBuilderState extends State<_PlatformLocaleBuilder>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => setState(() {});

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, View.of(context).platformDispatcher.locale);
}

/// Shows [child] and reports [failure] to [FlutterError.reportError] once,
/// when first built, however often the frame rebuilds.
class _ReportedStartFailure extends StatefulWidget {
  const new({required this.failure, required this.child});

  final Object failure;

  final Widget child;

  @override
  State<_ReportedStartFailure> createState() => _ReportedStartFailureState();
}

class _ReportedStartFailureState extends State<_ReportedStartFailure> {
  @override
  void initState() {
    super.initState();
    final failure = widget.failure;
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: failure,
        stack: failure is Error ? failure.stackTrace : null,
        library: 'flutter_stratum_ui',
        context: ErrorDescription('while preloading the start theme'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
