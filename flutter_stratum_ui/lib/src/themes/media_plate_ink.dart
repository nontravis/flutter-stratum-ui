import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:material_ui/material_ui.dart' hide Badge;

/// What the engine paints text in that has no color at all.
const _engineTextColor = Color(0xFFFFFFFF);

/// The instances [MediaPlateInk.yielding] made.
final _yielding = Expando<bool>();

/// A new instance equal to [color].
Color _copyOf(Color color) => Color.from(
  alpha: color.a,
  red: color.r,
  green: color.g,
  blue: color.b,
  colorSpace: color.colorSpace,
);

/// The color a plate gives the text and icons in it, and the colors around
/// that plate.
///
/// A plain [InheritedWidget], not an [InheritedTheme]: a dialog or another
/// route that captures the themes around its opener leaves it behind, and
/// [_CapturedInkEnd] gives that route the colors around the plate. A flight
/// takes the plate's by [carry].
///
/// Internal: not exported.
class MediaPlateInk extends InheritedWidget {
  const new _({
    required this.color,
    required this.isEnded,
    required this.textAround,
    required this.iconsAround,
    required super.child,
  });

  /// The plate's own instance, which every copy and merge of a style keeps: a
  /// color the app sets may be equal, and is never identical.
  final Color color;

  /// Whether an opaque surface or a route ended the plate's color. The color
  /// can still come back, in a theme captured above that end.
  final bool isEnded;

  final Color textAround;
  final Color? iconsAround;

  /// The content color of the nearest plate; null with none.
  static Color? maybeOf(BuildContext context) {
    final ink = _of(context);
    return ink == null || ink.isEnded ? null : ink.color;
  }

  /// A new instance equal to [color] that gives way to a plate: a text in a
  /// plate whose style holds this instance draws in the plate's color.
  static Color yielding(Color color) {
    final own = _copyOf(color);
    _yielding[own] = true;
    return own;
  }

  /// [color] for a style that names it: a [yielding] one, taken from a built
  /// style, as an equal instance that stays in a plate.
  static Color named(Color color) =>
      _yielding[color] == null ? color : _copyOf(color);

  /// [child] with its text and icons in [color].
  static Widget cover({required Color color, required Widget child}) =>
      _PlateCover(color: color, child: child);

  /// [child] with the plate's text color again, below a widget at [context]
  /// that sets a default text style anew, such as Flutter's [Material]; [child]
  /// alone where the text at [context] is no longer the plate's.
  static Widget resume(BuildContext context, {required Widget child}) {
    final ink = _of(context);
    if (ink == null || ink.isEnded) return child;
    if (DefaultTextStyle.of(context).style is! _PlateTextStyle) return child;
    return Builder(
      builder: (context) => _inked(
        color: ink.color,
        textAround: _textAround(context) ?? _engineTextColor,
        iconsAround: ink.iconsAround,
        icons: null,
        child: child,
      ),
    );
  }

  /// [child] with the text and icon colors that lay around the plate; a color
  /// set between the plate and [context] stays, and so does every size.
  static Widget end(BuildContext context, {required Widget child}) {
    final ink = _of(context);
    if (ink == null) return child;
    return MediaPlateInk._(
      color: ink.color,
      isEnded: true,
      textAround: ink.textAround,
      iconsAround: ink.iconsAround,
      child: _colored(
        ink: null,
        text: _textAround(context),
        icons: _iconsAround(context),
        child: child,
      ),
    );
  }

  /// [captured] with the plate's color ended inside every theme it starts with,
  /// since one of them may set a size alone and hold that color too.
  static Widget endInside(BuildContext context, Widget captured) {
    // A captured theme has no key; one the content sets itself may.
    if (captured.key == null) {
      if (captured is InheritedTheme) {
        return captured.wrap(context, endInside(context, captured.child));
      }
      if (captured is Theme) {
        return Theme(
          data: captured.data,
          child: endInside(context, captured.child),
        );
      }
      if (captured is CupertinoTheme) {
        return CupertinoTheme(
          data: captured.data,
          child: endInside(context, captured.child),
        );
      }
    }
    return Builder(builder: (context) => end(context, child: captured));
  }

  /// [child] with the plate's color and the text and icon colors at [context],
  /// for a flight that draws it away from the plate, in the captured themes.
  static Widget carry(BuildContext context, {required Widget child}) {
    final ink = context.getInheritedWidgetOfExactType<MediaPlateInk>();
    if (ink == null) return child;
    final style = context
        .getInheritedWidgetOfExactType<DefaultTextStyle>()
        ?.style;
    return MediaPlateInk._(
      color: ink.color,
      isEnded: ink.isEnded,
      textAround: ink.textAround,
      iconsAround: ink.iconsAround,
      child: _colored(
        ink: style is _PlateTextStyle ? style.ink : null,
        text: style?.color,
        icons: context.getInheritedWidgetOfExactType<IconTheme>()?.data.color,
        child: child,
      ),
    );
  }

  /// The text color at [context], or the one around the plate where the
  /// plate's own is in reach.
  static Color? _textAround(BuildContext context) {
    final ink = _of(context);
    final color = DefaultTextStyle.of(context).style.color;
    return ink != null && identical(color, ink.color) ? ink.textAround : color;
  }

  static Color? _iconsAround(BuildContext context) {
    final ink = _of(context);
    final color = IconTheme.of(context).color;
    return ink != null && identical(color, ink.color) ? ink.iconsAround : color;
  }

  /// [child] in a plate's [color], ended in a route that captures the themes;
  /// null [icons] leave the icon color as it is.
  static Widget _inked({
    required Color color,
    required Color textAround,
    required Color? iconsAround,
    required Color? icons,
    required Widget child,
  }) => MediaPlateInk._(
    color: color,
    isEnded: false,
    textAround: textAround,
    iconsAround: iconsAround,
    child: _colored(
      ink: color,
      text: color,
      icons: icons,
      child: _CapturedInkEnd(
        color: color,
        textAround: textAround,
        iconsAround: iconsAround,
        child: child,
      ),
    ),
  );

  /// [child] with its text in [text] and its icons in [icons]; a style whose
  /// color yields draws in [ink], or keeps that color when [ink] is null.
  static Widget _colored({
    required Color? ink,
    required Color? text,
    required Color? icons,
    required Widget child,
  }) => Builder(
    builder: (context) {
      final around = DefaultTextStyle.of(context);
      final style = _PlateTextStyle.plainOf(around.style)
          .merge(TextStyle(color: text));
      return DefaultTextStyle(
        style: ink == null ? style : _PlateTextStyle(style, ink: ink),
        textAlign: around.textAlign,
        softWrap: around.softWrap,
        overflow: around.overflow,
        maxLines: around.maxLines,
        textWidthBasis: around.textWidthBasis,
        textHeightBehavior: around.textHeightBehavior,
        child: IconTheme.merge(
          data: IconThemeData(color: icons),
          child: child,
        ),
      );
    },
  );

  static MediaPlateInk? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MediaPlateInk>();

  @override
  bool updateShouldNotify(MediaPlateInk oldWidget) =>
      !identical(color, oldWidget.color) ||
      isEnded != oldWidget.isEnded ||
      textAround != oldWidget.textAround ||
      iconsAround != oldWidget.iconsAround;
}

/// The default text style in a plate: [plain], and [ink] in place of a
/// [MediaPlateInk.yielding] color of the style a text merges into it.
///
/// Overrides [merge] alone, the one call a [Text] makes: an override of
/// [copyWith] would not compile on a Flutter that adds a parameter to it.
class _PlateTextStyle extends TextStyle {
  new(this.plain, {required this.ink})
    : super(
        inherit: plain.inherit,
        color: plain.color,
        backgroundColor: plain.backgroundColor,
        fontSize: plain.fontSize,
        fontWeight: plain.fontWeight,
        fontStyle: plain.fontStyle,
        letterSpacing: plain.letterSpacing,
        wordSpacing: plain.wordSpacing,
        textBaseline: plain.textBaseline,
        height: plain.height,
        leadingDistribution: plain.leadingDistribution,
        locale: plain.locale,
        foreground: plain.foreground,
        background: plain.background,
        shadows: plain.shadows,
        fontFeatures: plain.fontFeatures,
        fontVariations: plain.fontVariations,
        decoration: plain.decoration,
        decorationColor: plain.decorationColor,
        decorationStyle: plain.decorationStyle,
        decorationThickness: plain.decorationThickness,
        debugLabel: plain.debugLabel,
        fontFamily: plain.fontFamily,
        fontFamilyFallback: plain.fontFamilyFallback,
        overflow: plain.overflow,
      );

  final TextStyle plain;
  final Color ink;

  static TextStyle plainOf(TextStyle style) =>
      style is _PlateTextStyle ? style.plain : style;

  @override
  TextStyle merge(TextStyle? other) {
    if (other == null) return this;
    final color = other.color;
    final yields = color != null && _yielding[color] != null;
    return _PlateTextStyle(
      plain.merge(yields ? other.copyWith(color: ink) : plainOf(other)),
      ink: ink,
    );
  }

  @override
  bool operator ==(Object other) =>
      super == other && other is _PlateTextStyle && ink == other.ink;

  @override
  int get hashCode => Object.hash(super.hashCode, ink);
}

/// Holds the plate's instance of [color] for as long as the color is equal: a
/// style below that merged it hears of no equal one that follows.
class _PlateCover extends StatefulWidget {
  const new({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  State<_PlateCover> createState() => _PlateCoverState();
}

class _PlateCoverState extends State<_PlateCover> {
  late Color _own = _copyOf(widget.color);

  @override
  void didUpdateWidget(_PlateCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.color != oldWidget.color) _own = _copyOf(widget.color);
  }

  @override
  Widget build(BuildContext context) => MediaPlateInk._inked(
    color: _own,
    textAround: MediaPlateInk._textAround(context) ?? _engineTextColor,
    iconsAround: MediaPlateInk._iconsAround(context),
    icons: _own,
    child: widget.child,
  );
}

/// Gives a route that captures the themes in a plate the text and icon colors
/// from around that plate; draws nothing where it is.
///
/// Right inside the plate's own colors, so a capture wraps it around whatever
/// the app set further in.
class _CapturedInkEnd extends InheritedTheme {
  const new({
    required this.color,
    required this.textAround,
    required this.iconsAround,
    required super.child,
  });

  /// The plate's.
  final Color color;

  final Color textAround;
  final Color? iconsAround;

  @override
  Widget wrap(BuildContext context, Widget child) => MediaPlateInk._(
    color: color,
    isEnded: true,
    textAround: textAround,
    iconsAround: iconsAround,
    child: MediaPlateInk.endInside(context, child),
  );

  // Nothing depends on it.
  @override
  bool updateShouldNotify(_CapturedInkEnd oldWidget) => false;
}
