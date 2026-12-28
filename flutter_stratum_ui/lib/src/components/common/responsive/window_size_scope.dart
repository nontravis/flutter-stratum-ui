import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/button_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_end.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

/// Publishes the [WindowSize] of the app window to its descendants.
///
/// Place it once near the root, e.g.
/// `MaterialApp(builder: (context, child) => WindowSizeScope(child: child!))`.
/// Dependents rebuild only when the window crosses a breakpoint, not on every
/// pixel of a window resize or when a phone rotates.
class WindowSizeScope extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  static WindowSize of(BuildContext context) {
    final windowSize = maybeOf(context);
    if (windowSize == null) {
      throw FlutterError(
        'No WindowSizeScope found in context.\n'
        'Wrap the app with WindowSizeScope, e.g. '
        'MaterialApp(builder: (context, child) => '
        'WindowSizeScope(child: child!)).',
      );
    }
    return windowSize;
  }

  /// The [WindowSize] of the nearest [WindowSizeScope], or null when none is
  /// above [context].
  ///
  /// Registers the same dependency as [of]: the caller rebuilds only when
  /// the window crosses a breakpoint.
  static WindowSize? maybeOf(BuildContext context) =>
      _givenBy(context) ??
      context
          .dependOnInheritedWidgetOfExactType<_WindowSizeInherited>()
          ?.windowSize;

  /// Whether a [WindowSizeScope] is above [context], or [context] belongs to
  /// a component given a `windowSize`; registers no dependency.
  static bool hasScope(BuildContext context) =>
      _givenBy(context) != null ||
      context
              .getInheritedWidgetOfExactType<_WindowSizeInherited>()
              ?.windowSize !=
          null;

  /// The `windowSize` of the component that owns [context], else null.
  ///
  /// A component's own `build` and `State.context` sit above anything its
  /// element inserts, so they read the given size here, not from a scope.
  static WindowSize? _givenBy(BuildContext context) {
    // `Element.widget` is null once unmounted; a lazy read from a retained
    // context must reach the framework's own lookup error, not a null check.
    if (!context.mounted) return null;
    return switch (context.widget) {
      final StratumWidgetProps props => props.windowSize,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) => _WindowSizeInherited(
    windowSize: WindowSize.fromSize(MediaQuery.sizeOf(context)),
    child: child,
  );
}

/// Resolves a [WidgetStyle]'s `.at()` overrides for the window size that
/// the nearest [WindowSizeScope] publishes.
extension WindowSizeStyleExtension on WidgetStyle {
  /// This style resolved for the nearest [WindowSizeScope]'s size when it
  /// carries overrides, else this style itself.
  ///
  /// Call it before reading or rewriting any field: an override replaces a
  /// whole field, so a field read or copied from the unresolved style is
  /// wrong at every size an override sets. A style with no override reads
  /// no scope, so it registers no dependency and never throws; one with
  /// overrides depends on the scope, rebuilding [context] only when the
  /// window crosses a breakpoint, and throws [WindowSizeScope.of]'s error
  /// with none above.
  WidgetStyle resolvedIn(BuildContext context) =>
      hasWindowOverrides ? resolve(WindowSizeScope.of(context)) : this;
}

class _WindowSizeInherited extends InheritedWidget {
  const new({required this.windowSize, required super.child});

  /// Null when [OverlayWindowSizeScope] hides a given size above its overlay
  /// and no scope sits there.
  final WindowSize? windowSize;

  @override
  bool updateShouldNotify(_WindowSizeInherited oldWidget) =>
      windowSize != oldWidget.windowSize;

  @override
  InheritedElement createElement() => _WindowSizeInheritedElement(this);
}

class _WindowSizeInheritedElement extends InheritedElement {
  new(_WindowSizeInherited super.widget);

  /// Skips a component given a `windowSize`: it reads the given size, so a
  /// dependency left over from a time its `windowSize` was null must not
  /// rebuild it on a breakpoint crossing.
  @override
  void notifyDependent(InheritedWidget oldWidget, Element dependent) {
    if (dependent.widget case final StratumWidgetProps props
        when props.windowSize != null) {
      return;
    }
    super.notifyDependent(oldWidget, dependent);
  }
}

/// Publishes the window size the application needs when it is the outermost
/// scope: the size published above it, else the one measured from the media
/// query.
///
/// The application inserts it at one fixed place whether a scope or a given
/// `windowSize` sits above it or not, so a change of what sits above never
/// changes the shape of the subtree below.
@internal
class FallbackWindowSizeScope extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _WindowSizeInherited(
    windowSize:
        WindowSizeScope.maybeOf(context) ??
        WindowSize.fromSize(MediaQuery.sizeOf(context)),
    child: child,
  );
}

/// Gives the content an `OverlayPortal` draws, when a component given a
/// `windowSize` or a `themeMode` opens it, what the overlay it mounts in
/// sees: that overlay's window size, and the Material theme, icon theme, and
/// selection style found above the given component, or, when the opener has
/// a given mode, that mode's whole Material theme and app-wide component
/// defaults resolved for that size.
///
/// An overlay child is an element descendant of its opener, so without this
/// it would inherit the opener's given size, while it keeps the opener's
/// given mode. The size is the overlay's own; with no scope above the overlay
/// it is the one found above the outermost given component, and null when
/// none sits there either, so a reader raises [WindowSizeScope.of]'s error.
/// With no given component between the opener and the overlay, or none in
/// the opener's nearest `StratumThemeApplication`, it adds no window size.
/// It always stops the button size a bar around the opener sets, so the
/// overlay's buttons keep the theme's size. It always ends the media ground
/// around the opener too, inside the themes it restores, since those hold the
/// color of a plate around the given component. Place it directly in what the
/// portal's overlay builder returns.
@internal
class OverlayWindowSizeScope extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ButtonSizeScope(size: null, child: _withWindowSize(context));

  Widget _withWindowSize(BuildContext context) {
    final content = MediaGroundEnd(child: child);
    final overlay = Overlay.of(context).context;
    final here = _markerOf(context);
    final above = overlay
        .getElementForInheritedWidgetOfExactType<_OuterThemes>();
    if (here == null || identical(here, above)) return content;
    final outer = context.dependOnInheritedElement(here) as _OuterThemes;
    final scope =
        overlay
            .getElementForInheritedWidgetOfExactType<_WindowSizeInherited>() ??
        outer.windowSizeScope;
    final windowSize = scope == null
        ? null
        : (context.dependOnInheritedElement(
            scope,
          ) as _WindowSizeInherited).windowSize;
    // The theme above the outermost given component is one no given mode
    // reaches, so a mode given here replaces it with its own whole theme.
    final modeTheme = GivenThemeMode.maybeOf(context) == null
        ? null
        : _modeThemeFor(context, windowSize);
    // The opener's defaults were built at its given size; build them again
    // here, so a default read from a window-varying token takes this size.
    return _WindowSizeInherited(
      windowSize: windowSize,
      child: modeTheme == null
          ? outer.restore(content)
          : Theme(
              data: modeTheme,
              child: StratumComponentDefaultsLayer(child: content),
            ),
    );
  }
}

/// The Material theme, icon theme, and selection style above the outermost
/// [GivenSubtreeScope] of one `StratumThemeApplication`, placed innermost in
/// its subtree.
///
/// Content that `InheritedTheme.capture` carries from inside the subtree to
/// a route or overlay is wrapped with the closest theme innermost, so [wrap]
/// puts these values over the given-size ones the capture also carries.
class _OuterThemes extends InheritedTheme {
  const new({
    required this.application,
    required this.themeElement,
    required this.windowSizeScope,
    required this.theme,
    required this.iconTheme,
    required this.cursorColor,
    required this.selectionColor,
    required this.mouseCursor,
    required super.child,
  });

  /// The element of the `StratumThemeApplication` the marked components sit
  /// in, null when none is above.
  final InheritedElement? application;

  /// The element of the nearest `Theme` above the outermost given component,
  /// null when none is above.
  final Element? themeElement;

  /// The element of the nearest window size scope above the outermost given
  /// component, null when none is above.
  final InheritedElement? windowSizeScope;

  /// The values as they were when the given subtree last built, for content
  /// mounted below a `Theme` of its own.
  final ThemeData theme;
  final IconThemeData iconTheme;
  final Color? cursorColor;
  final Color? selectionColor;
  final MouseCursor? mouseCursor;

  /// [child] under the values as they were when this marker was built, as the
  /// context above the outermost given component saw them.
  Widget restore(Widget child) => _restored(
    child,
    theme: theme,
    iconTheme: iconTheme,
    cursorColor: cursorColor,
    selectionColor: selectionColor,
    mouseCursor: mouseCursor,
  );

  /// [child] under the values the mount point [context] sees now when its
  /// nearest `Theme` is the one above the outermost given component, so a
  /// theme or window size change reaches content already open; else [restore],
  /// since a `Theme` set between the navigator and the component, which
  /// Flutter's own capture keeps as it was, ranks above these values.
  @override
  Widget wrap(BuildContext context, Widget child) {
    final outerTheme = themeElement;
    if (outerTheme == null || !identical(_nearestTheme(context), outerTheme)) {
      return restore(child);
    }
    // Registers the dependency that rebuilds this wrap with the theme; the
    // data itself comes from the `Theme` widget, which is not localized.
    Theme.of(context);
    final selection = DefaultSelectionStyle.of(context);
    return _restored(
      child,
      theme: (outerTheme.widget as Theme).data,
      iconTheme: IconTheme.of(context),
      cursorColor: selection.cursorColor,
      selectionColor: selection.selectionColor,
      mouseCursor: selection.mouseCursor,
    );
  }

  @override
  bool updateShouldNotify(_OuterThemes oldWidget) =>
      !identical(application, oldWidget.application) ||
      !identical(themeElement, oldWidget.themeElement) ||
      !identical(windowSizeScope, oldWidget.windowSizeScope) ||
      // `ThemeData ==` walks every field even for the same instance.
      (!identical(theme, oldWidget.theme) && theme != oldWidget.theme) ||
      iconTheme != oldWidget.iconTheme ||
      cursorColor != oldWidget.cursorColor ||
      selectionColor != oldWidget.selectionColor ||
      mouseCursor != oldWidget.mouseCursor;
}

Widget _restored(
  Widget child, {
  required ThemeData theme,
  required IconThemeData iconTheme,
  required Color? cursorColor,
  required Color? selectionColor,
  required MouseCursor? mouseCursor,
}) => Theme(
  data: theme,
  // `Theme` replaces the icon theme and the selection colors below it with
  // its own; put back the ones read above.
  child: IconTheme(
    data: iconTheme,
    child: DefaultSelectionStyle(
      cursorColor: cursorColor,
      selectionColor: selectionColor,
      mouseCursor: mouseCursor,
      child: child,
    ),
  ),
);

/// The element of the nearest marker above [context], else null; a marker
/// outside the nearest `StratumThemeApplication` belongs to another app's
/// components, so it counts as none.
InheritedElement? _markerOf(BuildContext context) {
  final marker = context
      .getElementForInheritedWidgetOfExactType<_OuterThemes>();
  if (marker == null) return null;
  final application = context
      .getElementForInheritedWidgetOfExactType<StratumThemeApplication>();
  return identical((marker.widget as _OuterThemes).application, application)
      ? marker
      : null;
}

/// The element of the nearest `Theme` above [context], else null.
Element? _nearestTheme(BuildContext context) {
  Element? found;
  context.visitAncestorElements((ancestor) {
    if (ancestor.widget is! Theme) return true;
    found = ancestor;
    return false;
  });
  return found;
}

/// [child] under the scopes of the values a component is given: a
/// [GivenThemeMode] when [themeMode] is given, with a [GivenSubtreeScope]
/// inside it, else [child] itself, so the scopes and the Material theme above
/// reach it untouched.
///
/// The mode sits outermost so the scope's Material theme reads the mode's
/// data below it. The base elements key the box inside [child] with a
/// `GlobalKey`, so a change of either prop moves that box and recreates no
/// descendant state.
@internal
Widget givenSubtree({
  required WindowSize? windowSize,
  required ThemeMode? themeMode,
  required Widget child,
}) {
  if (windowSize == null && themeMode == null) return child;
  final scoped = GivenSubtreeScope(
    windowSize: windowSize,
    themeMode: themeMode,
    child: child,
  );
  return themeMode == null
      ? scoped
      : GivenThemeMode(mode: themeMode, child: scoped);
}

/// Gives a component's whole subtree the component's own `windowSize` and
/// `themeMode`: every per-window-size value resolves for the given size, and
/// the Material theme and the app-wide component defaults are the given
/// mode's, else the Material theme above with its text theme resolved for the
/// given size.
///
/// With a size alone, the icon theme and selection style above reach the
/// subtree unchanged; a given mode's theme sets its own. A mode alone
/// publishes no window size, and with no `StratumThemeApplication` above it
/// adds no Material theme and no defaults.
@internal
class GivenSubtreeScope extends StatelessWidget {
  const new({
    super.key,
    required this.windowSize,
    required this.child,
    required this.themeMode,
  });

  final WindowSize? windowSize;
  final Widget child;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final givenSize = windowSize;
    final modeTheme = themeMode == null
        ? null
        : _modeThemeFor(context, givenSize ?? WindowSizeScope.maybeOf(context));
    if (modeTheme == null && givenSize == null) return child;
    final nearestTheme = _nearestTheme(context);
    // Registers the dependency on every path, so the marker follows a
    // `Theme` above that changes. `Theme.of` returns a localized copy, and a
    // copy of a copy defeats the localize cache, so the nearest `Theme`
    // widget's own data comes first.
    final localized = Theme.of(context);
    final aboveTheme = (nearestTheme?.widget as Theme?)?.data ?? localized;
    final iconTheme = IconTheme.of(context);
    final selection = DefaultSelectionStyle.of(context);
    final marked = _marked(
      context,
      nearestTheme,
      aboveTheme,
      iconTheme,
      selection,
    );
    final themed = modeTheme == null
        ? Theme(
            data: _themeFor(context, aboveTheme, givenSize!),
            // `Theme` replaces the icon theme and the selection colors below
            // it with its own; put back the ones read above so only the text
            // theme can differ from what a component without this widget sees.
            child: IconTheme(
              data: iconTheme,
              child: DefaultSelectionStyle(
                cursorColor: selection.cursorColor,
                selectionColor: selection.selectionColor,
                mouseCursor: selection.mouseCursor,
                child: marked,
              ),
            ),
          )
        : Theme(
            data: modeTheme,
            child: StratumComponentDefaultsLayer(child: marked),
          );
    return givenSize == null
        ? themed
        : _WindowSizeInherited(windowSize: givenSize, child: themed);
  }

  /// [child] under the marker of the values above the outermost given
  /// component; a nested given component passes the outer ones down.
  Widget _marked(
    BuildContext context,
    Element? nearestTheme,
    ThemeData aboveTheme,
    IconThemeData iconTheme,
    DefaultSelectionStyle selection,
  ) {
    final outerMarker = _markerOf(context);
    final outer = outerMarker == null
        ? null
        : context.dependOnInheritedElement(outerMarker) as _OuterThemes;
    return _OuterThemes(
      application: context
          .getElementForInheritedWidgetOfExactType<StratumThemeApplication>(),
      themeElement: outer?.themeElement ?? nearestTheme,
      windowSizeScope:
          outer?.windowSizeScope ??
          context
              .getElementForInheritedWidgetOfExactType<_WindowSizeInherited>(),
      theme: outer?.theme ?? aboveTheme,
      iconTheme: outer?.iconTheme ?? iconTheme,
      cursorColor: outer == null ? selection.cursorColor : outer.cursorColor,
      selectionColor: outer == null
          ? selection.selectionColor
          : outer.selectionColor,
      mouseCursor: outer == null ? selection.mouseCursor : outer.mouseCursor,
      child: child,
    );
  }

  /// [aboveTheme] with only its text theme resolved for [windowSize]; the
  /// theme above itself when no `StratumThemeApplication` is above.
  ThemeData _themeFor(
    BuildContext context,
    ThemeData aboveTheme,
    WindowSize windowSize,
  ) {
    final application = StratumThemeApplication.maybeOf(context);
    if (application == null) return aboveTheme;
    return _textThemed.derive(
      base: aboveTheme,
      theme: application,
      windowSize: windowSize,
      locale: _localeOf(context),
      textScaler: _textScalerOf(context),
    );
  }
}

/// The Material theme of the Stratum data [context] reads, for [windowSize],
/// null when no `StratumThemeApplication` is above.
ThemeData? _modeThemeFor(BuildContext context, WindowSize? windowSize) {
  final data = StratumThemeApplication.maybeOf(context);
  if (data == null) return null;
  return _modeThemed.derive(
    theme: data,
    windowSize: windowSize,
    locale: _localeOf(context),
    textScaler: _textScalerOf(context),
  );
}

Locale _localeOf(BuildContext context) =>
    Localizations.maybeLocaleOf(context) ??
    View.of(context).platformDispatcher.locale;

TextScaler _textScalerOf(BuildContext context) =>
    MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;

/// A Material theme per Stratum data, kept so the same inputs give the same
/// instance on every rebuild; the entry dies with its data.
final _ModeThemedCache _modeThemed = _ModeThemedCache();

class _ModeThemedCache {
  final Expando<_ThemesByInputs<(WindowSize?, Locale, TextScaler)>> _entries =
      Expando('modeThemed');

  ThemeData derive({
    required StratumThemeData theme,
    required WindowSize? windowSize,
    required Locale locale,
    required TextScaler textScaler,
  }) => (_entries[theme] ??= _ThemesByInputs()).themeFor(
    (windowSize, locale, textScaler),
    () => theme.toThemeData(
      locale: locale,
      windowSize: windowSize,
      textScaler: textScaler,
    ),
  );
}

/// A Material theme per base theme, kept so the same inputs give the same
/// instance on every rebuild; the entry dies with its base theme.
final _TextThemedCache _textThemed = _TextThemedCache();

class _TextThemedCache {
  final Expando<_TextThemedEntry> _entries = Expando('textThemed');

  ThemeData derive({
    required ThemeData base,
    required StratumThemeData theme,
    required WindowSize windowSize,
    required Locale locale,
    required TextScaler textScaler,
  }) {
    var entry = _entries[base];
    if (entry == null || !identical(entry.theme, theme)) {
      entry = _entries[base] = _TextThemedEntry(theme);
    }
    return entry.byInputs.themeFor(
      (windowSize, locale, textScaler),
      // The `ThemeData` factory merges the text theme over the typography
      // defaults; merging over the base, which holds them, gives the text
      // theme the app path builds for the same size.
      () => base.copyWith(
        textTheme: base.textTheme.merge(
          theme.toTextTheme(
            locale: locale,
            windowSize: windowSize,
            textScaler: textScaler,
          ),
        ),
      ),
    );
  }
}

/// The most Material themes one cache entry keeps; a few window sizes times
/// a few locales and text scales fit, a continuous text scale does not.
const int _maxThemesPerEntry = 16;

/// The Material themes of one cache entry by their inputs.
///
/// Starts over when a Google font face registers
/// ([PatchedFontMetrics.generation]), since each theme names the faces its
/// text was resolved in.
class _ThemesByInputs<K> {
  final Map<K, ThemeData> _themes = {};
  int _generation = PatchedFontMetrics.generation;

  /// The theme for [key], else [build]'s, kept so the same inputs give the
  /// same instance; a full map starts over, so a continuous input, such as a
  /// text-scale slider, cannot grow it without end.
  ThemeData themeFor(K key, ThemeData Function() build) {
    if (_generation != PatchedFontMetrics.generation) {
      _themes.clear();
      _generation = PatchedFontMetrics.generation;
    }
    final hit = _themes[key];
    if (hit != null) return hit;
    if (_themes.length >= _maxThemesPerEntry) _themes.clear();
    return _themes[key] = build();
  }
}

class _TextThemedEntry {
  new(this.theme);

  final StratumThemeData theme;
  final _ThemesByInputs<(WindowSize, Locale, TextScaler)> byInputs =
      _ThemesByInputs();
}
