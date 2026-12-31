import 'package:flutter_stratum_ui/src/components/common/brand_artwork/generated/stratum_logo_marks.g.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_view.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The state icon of a state section: a filled rounded square holding the
/// mark of a [StratumStateKind], inside a wider ring of the kind's soft color.
/// The search kind and a passed [icon] draw a neutral square and ring.
///
/// The ring draws outside the square and takes no layout space.
class StateIcon extends StatelessWidget {
  const new({
    super.key,
    this.kind = StratumStateKind.positive,
    this.brandMark,
    this.icon,
    this.glyphColor,
    this.glyphShadows,
    this.color,
    this.themeMode,
  });

  /// The side of the square.
  static const double side = 40;

  static const double _radius = 16;
  static const double _ringWidth = 8;
  static const double _customRingAlpha = 0.2;
  static const double _checkInfoGlyph = 24;
  static const double _warningGlyph = 28;
  static const double _neutralGlyph = 32;

  /// What the icon says about the state.
  final StratumStateKind kind;

  /// The square's color, which wins over the kind's colors; the mark stays the
  /// kind's.
  final Color? color;

  /// The glyph's color in place of the kind's; the brand kind draws none.
  final Color? glyphColor;

  /// The shadows the glyph casts; null casts none.
  final List<Shadow>? glyphShadows;

  /// The mark of the brand kind, in place of the theme's logo.
  final Widget? brandMark;

  /// Drawn in place of the kind's mark and the brand mark.
  final Widget? icon;

  /// The theme mode to draw in; null uses the app's.
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final custom = icon;
    final neutral = theme.color.transparent.p4Inverse;
    final fill = color ?? (custom == null ? _fill(theme.color) : neutral);
    return ExcludeSemantics(
      child: ContainerLayout(
        style: WidgetStyle(
          width: side,
          height: side,
          alignment: Alignment.center,
          backgroundColor: fill,
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(
            color:
                color?.withValues(alpha: _customRingAlpha) ??
                (custom == null ? _ring(theme.color) : neutral),
            width: _ringWidth,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: custom == null
            ? _mark(theme.color)
            : StateCustomIcon(
                icon: custom,
                size: _neutralGlyph,
                color: color == null
                    ? theme.color.icon.defaults.primary
                    : theme.color.icon.defaults.primaryInverse,
              ),
      ),
    );
  }

  Color _fill(StratumColorTokens c) => switch (kind) {
    StratumStateKind.positive => c.icon.color.positive,
    StratumStateKind.info => c.icon.color.blue,
    StratumStateKind.warning => c.icon.color.warning,
    StratumStateKind.negative => c.icon.color.negative,
    StratumStateKind.search => c.transparent.p4Inverse,
    StratumStateKind.brand => c.background.defaults.surface,
  };

  Color _ring(StratumColorTokens c) => switch (kind) {
    StratumStateKind.positive => c.background.subtle.positive,
    StratumStateKind.info => c.background.subtle.blue,
    StratumStateKind.warning => c.background.subtle.warning,
    StratumStateKind.negative => c.background.subtle.negative,
    StratumStateKind.search => c.transparent.p4Inverse,
    StratumStateKind.brand => c.background.defaults.surface,
  };

  Widget _mark(StratumColorTokens c) {
    final inverse = c.icon.defaults.primaryInverse;
    final glyph = glyphColor ?? inverse;
    return switch (kind) {
      StratumStateKind.positive => Icon(
        PhosphorIconsFill.checkFat,
        color: glyph,
        shadows: glyphShadows,
        size: _checkInfoGlyph,
      ),
      StratumStateKind.info => Icon(
        PhosphorIconsFill.info,
        color: glyph,
        shadows: glyphShadows,
        size: _checkInfoGlyph,
      ),
      StratumStateKind.warning => Icon(
        PhosphorIconsFill.warningDiamond,
        color: glyph,
        shadows: glyphShadows,
        size: _warningGlyph,
      ),
      StratumStateKind.negative => Icon(
        PhosphorIconsFill.warning,
        color: glyph,
        shadows: glyphShadows,
        size: _warningGlyph,
      ),
      StratumStateKind.search => Icon(
        PhosphorIconsRegular.magnifyingGlass,
        color:
            glyphColor ?? (color == null ? c.icon.defaults.primary : inverse),
        shadows: glyphShadows,
        size: _neutralGlyph,
      ),
      StratumStateKind.brand => StateLogo(
        brandMark: brandMark,
        placeholderColor: color == null ? c.icon.color.brand : inverse,
        size: side,
      ),
    };
  }
}

/// The app's own icon in a square of [size], hidden from a screen reader.
///
/// An [Icon] with no size or color takes [size] and [color].
class StateCustomIcon extends StatelessWidget {
  const new({
    super.key,
    required this.icon,
    required this.color,
    required this.size,
  });

  final Widget icon;

  final double size;

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: IconTheme.merge(
        data: IconThemeData(size: size, color: color),
        child: icon,
      ),
    ),
  );
}

/// The logo a state section draws wherever Figma draws its Logo: the
/// instance's [brandMark], else the theme's `logo` slot, else the Figma Logo.
///
/// Only the Figma Logo placeholder takes [placeholderColor]; a passed mark and
/// the theme's logo keep their own colors.
class StateLogo extends StatelessWidget {
  const new({
    super.key,
    this.brandMark,
    required this.placeholderColor,
    required this.size,
  });

  /// The side of the square the logo draws in.
  final double size;

  /// This instance's mark; null draws the theme's logo.
  final Widget? brandMark;

  /// The color the placeholder logo draws in, at the color's own alpha.
  final Color placeholderColor;

  @override
  Widget build(BuildContext context) {
    final mark = brandMark;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child:
            mark ??
            StratumThemeAssetView.logo(
              width: size,
              height: size,
              // The placeholder art paints opaque, so the tint keeps its alpha.
              placeholder: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  placeholderColor,
                  BlendMode.srcIn,
                ),
                child: StratumArtworkImage.decorative(
                  StratumLogoMarks.stratumLogo,
                  size: size,
                ),
              ),
            ),
      ),
    );
  }
}
