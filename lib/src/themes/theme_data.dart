import 'package:flutter_stratum_ui/src/animations/stratum_page_transitions_builder.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';

part 'generated/theme_data.freezed.dart';

/// The size of a glyph that sets none: the Figma glyph's own frame in px.
const double _defaultIconSize = 24;

/// The theme data of one color set. Build it through
/// [StratumThemeSet.fromConfig]; change a field through [copyWith]. Every
/// `copyWith` parameter takes that field's own non-nullable type, so pass a
/// field only when changing it: there is no "pass null to keep it" form.
@valueModel
abstract class StratumThemeData with _$StratumThemeData {
  const factory({
    /// `ThemeMode.light` for the light and high-contrast light data,
    /// `ThemeMode.dark` for the other two.
    required ThemeMode themeMode,

    /// `color.<set>` without `app`.
    required StratumColorTokens color,

    /// `palette` without `app`.
    required StratumPaletteTokens palette,
    required Map<String, StratumByWindowSize<StratumDimension>> space,
    required Map<String, StratumByWindowSize<StratumDimension>> radius,
    required Map<String, StratumByWindowSize<StratumDimension>> layouts,

    /// `color.<set>.app`, by name.
    required Map<String, Color> appColors,

    /// `palette.app`, by ramp, then shade.
    required Map<String, Map<String, Color>> appPalettes,
    required StratumAssetTokens assets,
    required Map<String, Object?> extensions,
    required StratumTypography typography,

    /// The yaml values; `StratumTheme.animation` returns them unchanged,
    /// reduced motion included.
    required StratumAnimation animation,

    /// `opacity`: `disabled`, the opacity of a disabled component, which the
    /// component base's disabled wrapper paints.
    required StratumOpacityTokens opacity,

    /// `border`: `sm`, `md`, `lg`, each a width in logical pixels from the
    /// theme file; a widget that needs the usual width reads `md`.
    required StratumBorderTokens border,

    /// `shadow`: `level1` to `level6`, each a list of `BoxShadow` in Figma
    /// order, colored from this data's own color set, and `text`, the two
    /// layers under on-color text, whose fixed colors are the same in every
    /// set.
    required StratumShadowTokens shadow,

    /// `blur`: `level1` to `level6`, each a background blur at sigma half
    /// the Figma radius.
    required StratumBlurTokens blur,

    /// `system`: the look of the system bars from the theme file's `system`
    /// set for this data's mode, a high-contrast set laid over its base; the
    /// one system bar style the theme exposes and the lowest layer of the
    /// system style merge. Its bar mode, rotation lock, and app switcher
    /// label stay null: an app sets those in code.
    required SystemStyle systemStyle,

    /// `focus`: the focus ring's level 0 from the theme file's `focus` set
    /// for this data's mode, a high-contrast set laid over its base, each
    /// color from this data's own color set.
    required StratumFocusTokens focus,

    /// `component`: the widget-size ladders by `<component>.<property>`,
    /// such as `caret.side`, each holding the [WidgetSize] steps its Figma
    /// set draws; read them through [component].
    required Map<String, Map<WidgetSize, double>> ladders,

    /// `component`: the ladders keyed by font size step, by
    /// `<component>.<property>`, such as `text-skeleton.row-height`; read
    /// them through [component].
    @Default(<String, Map<FontSize, double>>{})
    Map<String, Map<FontSize, double>> fontLadders,

    /// `component`: the scalar durations by `<component>.<property>`, such as
    /// `skeleton.shimmer-duration`; read them through [component].
    @Default(<String, Duration>{}) Map<String, Duration> componentDurations,

    /// `component`: the scalar percents as fractions from 0.0 to 1.0 by
    /// `<component>.<property>`, such as `skeleton.shimmer-band`; read them
    /// through [component].
    @Default(<String, double>{}) Map<String, double> componentFractions,

    /// The 64 built-in transparent steps.
    @Default(StratumTransparentTokens.builtIn)
    StratumTransparentTokens transparent,
    @Default(StratumByWindowSize<WidgetSize>.all(WidgetSize.medium))
    StratumByWindowSize<WidgetSize> defaultWidgetSize,
    @Default(NoSplash.splashFactory) InteractiveInkFeatureFactory splashFactory,
    @Default(StratumScrollBehavior()) ScrollBehavior scrollBehavior,
    @Default(ClampingScrollPhysics()) ScrollPhysics physics,

    /// The colors an illustration paints in, from `illustrations.roles`
    /// resolved in this data's own color set.
    @internal
    @Default(StratumIllustrationRoles.none)
    StratumIllustrationRoles illustrationRoles,

    /// The merged `illustrations.files`: each illustration name to the file
    /// or the light and dark pair its theme names.
    @internal
    @Default(<String, StratumIllustrationFile>{})
    Map<String, StratumIllustrationFile> illustrationFiles,
  }) = _StratumThemeData;

  const new _();

  /// The widget-size ladders of every component, read as
  /// `component.caret.side(size)`. A widget size the ladder lacks takes the
  /// nearest step it holds, the smaller on a tie. A ladder this data lacks
  /// makes the read throw an [ArgumentError] naming `component.<path>`.
  StratumComponentTokens get component => StratumComponentTokens(
    _ladderStep,
    _fontLadderStep,
    _componentDuration,
    _componentFraction,
  );

  Duration _componentDuration(String path) =>
      componentDurations[path] ??
      (throw ArgumentError.value(
        'component.$path',
        'path',
        'no duration at this path in the theme data',
      ));

  double _componentFraction(String path) =>
      componentFractions[path] ??
      (throw ArgumentError.value(
        'component.$path',
        'path',
        'no percent at this path in the theme data',
      ));

  double _ladderStep(String path, WidgetSize size) {
    final ladder = ladders[path];
    if (ladder == null || ladder.isEmpty) {
      throw ArgumentError.value(
        'component.$path',
        'path',
        'no ladder at this path in the theme data',
      );
    }
    return ladder[size] ?? ladder[_nearestStep(ladder, size)]!;
  }

  /// The font-size ladder read like [_ladderStep]: a font size the ladder
  /// lacks takes the step nearest in px, the smaller on a tie.
  double _fontLadderStep(String path, FontSize size) {
    final ladder = fontLadders[path];
    if (ladder == null || ladder.isEmpty) {
      throw ArgumentError.value(
        'component.$path',
        'path',
        'no ladder at this path in the theme data',
      );
    }
    return ladder[size] ?? ladder[_nearestFontStep(ladder, size)]!;
  }

  static FontSize _nearestFontStep(
    Map<FontSize, double> ladder,
    FontSize size,
  ) {
    var nearest = ladder.keys.first;
    for (final step in ladder.keys) {
      final gap = (step.value - size.value).abs();
      final best = (nearest.value - size.value).abs();
      if (gap < best || (gap == best && step.value < nearest.value)) {
        nearest = step;
      }
    }
    return nearest;
  }

  static WidgetSize _nearestStep(
    Map<WidgetSize, double> ladder,
    WidgetSize size,
  ) {
    var nearest = ladder.keys.first;
    for (final step in ladder.keys) {
      final gap = (step.index - size.index).abs();
      final best = (nearest.index - size.index).abs();
      if (gap < best || (gap == best && step.index < nearest.index)) {
        nearest = step;
      }
    }
    return nearest;
  }

  /// The app color [name]. Throws an [ArgumentError] that lists the names
  /// in [appColors].
  Color appColor(String name) =>
      appColors[name] ??
      (throw ArgumentError(
        'no app color "$name"; this theme has: ${_names(appColors.keys)}',
      ));

  /// The app color [name], or null.
  Color? maybeAppColor(String name) => appColors[name];

  /// The app ramp [name]. Throws an [ArgumentError] that lists the ramp
  /// names in [appPalettes].
  StratumAppPalette appPalette(String name) {
    final shades = appPalettes[name];
    if (shades == null) {
      throw ArgumentError(
        'no app palette "$name"; this theme has: ${_names(appPalettes.keys)}',
      );
    }
    return StratumAppPalette(name, shades);
  }

  /// The Material theme: the [ColorScheme], its fields, and the text theme,
  /// resolved for [locale], [windowSize], and [textScaler]. No slot sets a
  /// weight, so each draws its type's yaml weight. A null [windowSize] adds
  /// no window scale to the text theme.
  /// Its page transitions install one `StratumPageTransitionsBuilder` of
  /// [animation] for every [TargetPlatform], so every plain Material page
  /// takes the theme's transition. It sets no
  /// system bar style for the app bar, so a Material `AppBar` declares the
  /// style of its own fill, which the system style resolver reads as one
  /// fill layer.
  ThemeData toThemeData({
    required Locale locale,
    required WindowSize? windowSize,
    required TextScaler textScaler,
  }) {
    final brightness = themeMode == ThemeMode.dark
        ? Brightness.dark
        : Brightness.light;
    final brand = color.brand.normal;
    final text = color.text;
    final background = color.background;
    TextStyle resolve(StratumTextStyle recipe) => TypographyResolver.resolve(
      recipe,
      theme: this,
      locale: locale,
      windowSize: windowSize,
      textScaler: textScaler,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: brand,
        onPrimary: text.defaults.primaryOnColor,
        primaryContainer: background.muted.brand,
        onPrimaryContainer: text.color.brand,
        secondary: brand,
        onSecondary: text.defaults.primaryOnColor,
        error: background.color.negative,
        onError: text.defaults.primaryOnColor,
        errorContainer: background.muted.negative,
        onErrorContainer: text.color.negative,
        surface: background.defaults.normal,
        onSurface: text.defaults.primary,
        surfaceDim: background.defaults.surface,
        onSurfaceVariant: text.defaults.secondary,
        outline: color.border.color.gray,
        outlineVariant: color.border.defaults.normal,
        inverseSurface: background.defaults.normalInverse,
        onInverseSurface: text.defaults.primaryInverse,
      ),
      splashFactory: splashFactory,
      primaryColor: brand,
      primaryColorLight: brand.lighten(10),
      primaryColorDark: brand.darken(10),
      hoverColor: color.state.hover,
      focusColor: color.state.hover,
      splashColor: color.state.press,
      highlightColor: brand.withValues(alpha: 0.15),
      canvasColor: background.defaults.normal,
      scaffoldBackgroundColor: background.defaults.normal,
      cardColor: background.control.popover,
      iconTheme: IconThemeData(
        color: color.icon.defaults.primary,
        size: _defaultIconSize,
        applyTextScaling: false,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: text.defaults.primary,
        selectionHandleColor: brand,
      ),
      dividerTheme: DividerThemeData(
        thickness: border.md,
        color: color.border.defaults.normal,
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: StratumPageTransitionsBuilder(
              motion: animation,
              platform: platform,
            ),
        },
      ),
      textTheme: TextTheme(
        displayLarge: resolve(StratumTextStyle.header.s56),
        displayMedium: resolve(StratumTextStyle.header.s36),
        displaySmall: resolve(StratumTextStyle.header.s24),
        headlineLarge: resolve(StratumTextStyle.header.s24),
        headlineMedium: resolve(StratumTextStyle.header.s20),
        headlineSmall: resolve(StratumTextStyle.header.s18),
        titleLarge: resolve(StratumTextStyle.body.s18),
        titleMedium: resolve(StratumTextStyle.body.s16),
        titleSmall: resolve(StratumTextStyle.body.s14),
        bodyLarge: resolve(StratumTextStyle.body.s16),
        bodyMedium: resolve(StratumTextStyle.body.s14),
        bodySmall: resolve(StratumTextStyle.body.s12),
        labelLarge: resolve(StratumTextStyle.body.s14),
        labelMedium: resolve(StratumTextStyle.body.s12),
        labelSmall: resolve(StratumTextStyle.body.s10),
      ),
    );
  }
}

/// One app ramp of `palette.app`.
@valueModel
abstract class StratumAppPalette with _$StratumAppPalette {
  const factory(
    String name,

    /// Shade name to color, as `palette.app.<name>` writes them.
    Map<String, Color> shades,
  ) = _StratumAppPalette;

  const new _();

  /// Throws an [ArgumentError] that lists the shade names.
  Color shade(String shade) =>
      shades[shade] ??
      (throw ArgumentError(
        'no shade "$shade" in app palette "$name"; it has: '
        '${_names(shades.keys)}',
      ));
}

/// [names] sorted and joined by `, `; `none` when empty.
String _names(Iterable<String> names) {
  final sorted = names.toList()..sort();
  return sorted.isEmpty ? 'none' : sorted.join(', ');
}
