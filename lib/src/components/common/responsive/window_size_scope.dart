import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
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
/// `windowSize` opens it, what the overlay it mounts in sees: that overlay's
/// window size, and the Material theme, icon theme, and selection style
/// found above the given-size component.
///
/// An overlay child is an element descendant of its opener, so without this
/// it would inherit the opener's given size. The size is the overlay's own;
/// with no scope above the overlay it is the one found above the outermost
/// given-size component, and null when none sits there either, so a reader
/// raises [WindowSizeScope.of]'s error. With no given-size component between
/// the opener and the overlay it adds nothing. Place it directly in what the
/// portal's overlay builder returns.
@internal
class OverlayWindowSizeScope extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final overlay = Overlay.of(context).context;
    final here = context
        .getElementForInheritedWidgetOfExactType<_OuterThemes>();
    final above = overlay
        .getElementForInheritedWidgetOfExactType<_OuterThemes>();
    if (here == null || identical(here, above)) return child;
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
    return _WindowSizeInherited(
      windowSize: windowSize,
      child: outer.restore(child),
    );
  }
}

/// The Material theme, icon theme, and selection style above the outermost
/// [GivenWindowSizeScope], placed innermost in its subtree.
///
/// Content that `InheritedTheme.capture` carries from inside the subtree to
/// a route or overlay is wrapped with the closest theme innermost, so [wrap]
/// puts these values over the given-size ones the capture also carries.
class _OuterThemes extends InheritedTheme {
  const new({
    required this.themeElement,
    required this.windowSizeScope,
    required this.theme,
    required this.iconTheme,
    required this.cursorColor,
    required this.selectionColor,
    required this.mouseCursor,
    required super.child,
  });

  /// The element of the nearest `Theme` above the outermost given size, null
  /// when none is above.
  final Element? themeElement;

  /// The element of the nearest window size scope above the outermost given
  /// size, null when none is above.
  final InheritedElement? windowSizeScope;

  /// The values as they were when the given-size subtree last built, for
  /// content mounted below a `Theme` of its own.
  final ThemeData theme;
  final IconThemeData iconTheme;
  final Color? cursorColor;
  final Color? selectionColor;
  final MouseCursor? mouseCursor;

  /// [child] under the values as they were when this marker was built, as the
  /// context above the outermost given size saw them.
  Widget restore(Widget child) => _restored(
    child,
    theme: theme,
    iconTheme: iconTheme,
    cursorColor: cursorColor,
    selectionColor: selectionColor,
    mouseCursor: mouseCursor,
  );

  /// [child] under the values the mount point [context] sees now when its
  /// nearest `Theme` is the one above the outermost given size, so a theme
  /// or window size change reaches content already open; else [restore],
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
      !identical(themeElement, oldWidget.themeElement) ||
      !identical(windowSizeScope, oldWidget.windowSizeScope) ||
      theme != oldWidget.theme ||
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

/// [child] under a [GivenWindowSizeScope] when [windowSize] is given, else
/// [child] itself, so the scope and the Material theme above reach it
/// untouched.
///
/// The base elements key the box inside [child] with a `GlobalKey`, so a
/// change of the prop moves that box and recreates no descendant state.
@internal
Widget windowSizeSubtree({
  required WindowSize? windowSize,
  required Widget child,
}) => windowSize == null
    ? child
    : GivenWindowSizeScope(windowSize: windowSize, child: child);

/// Gives a component's whole subtree the component's own `windowSize`: every
/// per-window-size value and the Material text theme resolve for it.
///
/// The icon theme and selection style above reach the subtree unchanged.
@internal
class GivenWindowSizeScope extends StatelessWidget {
  const new({super.key, required this.windowSize, required this.child});

  final WindowSize windowSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final selection = DefaultSelectionStyle.of(context);
    // A nested given size passes the values above the outermost one down.
    final outer = context.dependOnInheritedWidgetOfExactType<_OuterThemes>();
    final nearestTheme = _nearestTheme(context);
    final aboveTheme = (nearestTheme?.widget as Theme?)?.data;
    return _WindowSizeInherited(
      windowSize: windowSize,
      child: Theme(
        data: _themeFor(context, aboveTheme),
        // `Theme` replaces the icon theme and the selection colors below it
        // with its own; put back the ones read above so only the text theme
        // can differ from what a component without this widget sees.
        child: IconTheme(
          data: iconTheme,
          child: DefaultSelectionStyle(
            cursorColor: selection.cursorColor,
            selectionColor: selection.selectionColor,
            mouseCursor: selection.mouseCursor,
            child: _OuterThemes(
              themeElement: outer?.themeElement ?? nearestTheme,
              windowSizeScope:
                  outer?.windowSizeScope ??
                  context
                      .getElementForInheritedWidgetOfExactType<
                        _WindowSizeInherited
                      >(),
              theme: outer?.theme ?? aboveTheme ?? Theme.of(context),
              iconTheme: outer?.iconTheme ?? iconTheme,
              cursorColor: outer == null
                  ? selection.cursorColor
                  : outer.cursorColor,
              selectionColor: outer == null
                  ? selection.selectionColor
                  : outer.selectionColor,
              mouseCursor: outer == null
                  ? selection.mouseCursor
                  : outer.mouseCursor,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  /// The Material theme above with only its text theme resolved for
  /// [windowSize]; the theme above itself when no `StratumThemeApplication`
  /// is above.
  ///
  /// Starts from [aboveTheme], the nearest `Theme` widget's data, not
  /// `Theme.of`, which returns a localized copy: a copy of a copy defeats
  /// the localize cache. `Theme.of` still registers the dependency.
  ThemeData _themeFor(BuildContext context, ThemeData? aboveTheme) {
    final localized = Theme.of(context);
    final base = aboveTheme ?? localized;
    final application = StratumThemeApplication.maybeOf(context);
    if (application == null) return base;
    return _textThemed.derive(
      base: base,
      theme: application,
      windowSize: windowSize,
      locale:
          Localizations.maybeLocaleOf(context) ??
          View.of(context).platformDispatcher.locale,
      textScaler: MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
    );
  }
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
    return entry.byInputs.putIfAbsent(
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

class _TextThemedEntry {
  new(this.theme);

  final StratumThemeData theme;
  final Map<(WindowSize, Locale, TextScaler), ThemeData> byInputs = {};
}
