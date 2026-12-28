import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:material_ui/material_ui.dart' hide Badge;

/// What the engine paints text in that has no color at all.
const _engineTextColor = Color(0xFFFFFFFF);

/// The instances the plates gave their text and icons.
final _inks = Expando<bool>();

/// The color off a plate of each instance that a recipe without a color made.
final _offPlate = Expando<Color>();

/// A new instance equal to [color].
Color _copyOf(Color color) => Color.from(
  alpha: color.a,
  red: color.r,
  green: color.g,
  blue: color.b,
  colorSpace: color.colorSpace,
);

/// [color] as an instance of its own whose color off a plate is [offPlate].
Color _unnamed(Color color, {required Color offPlate}) {
  final own = _copyOf(color);
  _offPlate[own] = offPlate;
  return own;
}

/// [color] of a plate as an instance of its own.
Color _inkOf(Color color) {
  final own = _copyOf(color);
  _inks[own] = true;
  return own;
}

Color _wholeOf(Color color) =>
    color.a == 0 ? const Color(0xFFFFFFFF) : color.withValues(alpha: 1);

/// What [color] is where a plate's color has ended: [around] in place of the
/// plate's own, and what a recipe without a color draws off a plate.
Color? _pastEnd(Color? color, {required Color? around}) {
  if (color == null) return null;
  return _inks[color] == null ? _offPlate[color] ?? color : around;
}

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
  static Color yielding(Color color) => _unnamed(color, offPlate: color);

  /// [style], whose recipe names no color, in the plate's color where
  /// [context] lies in a plate; past the plate's end its own color returns.
  static TextStyle inked(BuildContext context, TextStyle style) {
    final ink = maybeOf(context);
    return ink == null
        ? style
        : style.copyWith(color: _unnamed(ink, offPlate: style.color!));
  }

  /// [color] for a style that names it: one taken from a built style, as an
  /// equal instance that stays in a plate and past its end.
  static Color named(Color color) =>
      _inks[color] == null && _offPlate[color] == null ? color : _copyOf(color);

  /// [child] with its text and icons in [color].
  static Widget cover({required Color color, required Widget child}) =>
      _PlateCover(color: color, child: child);

  /// [child] with the plate's text color, or its end, again, below a widget at
  /// [context] that sets a default text style anew, such as Flutter's
  /// [Material]; [child] alone where neither reaches the text at [context].
  static Widget resume(BuildContext context, {required Widget child}) {
    final ink = _of(context);
    if (ink == null) return child;
    if (DefaultTextStyle.of(context).style is! _PlateTextStyle) return child;
    return Builder(
      builder: (context) => ink.isEnded
          ? end(context, child: child)
          : _inked(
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
        content: ink.textAround,
        isEnded: true,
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
  ///
  /// The flight holds the color it starts with, so one that still fades in
  /// flies whole, and one not known yet as the strong look's white.
  static Widget carry(BuildContext context, {required Widget child}) {
    final ink = context.getInheritedWidgetOfExactType<MediaPlateInk>();
    if (ink == null) return child;
    final style = context
        .getInheritedWidgetOfExactType<DefaultTextStyle>()
        ?.style;
    final whole = ink.color.a == 1 ? ink.color : _inkOf(_wholeOf(ink.color));
    Color? flown(Color? color) => identical(color, ink.color) ? whole : color;
    return MediaPlateInk._(
      color: whole,
      isEnded: ink.isEnded,
      textAround: ink.textAround,
      iconsAround: ink.iconsAround,
      child: _colored(
        content: style is _PlateTextStyle ? flown(style.content) : null,
        isEnded: style is _PlateTextStyle && style.isEnded,
        text: flown(style?.color),
        icons: flown(
          context.getInheritedWidgetOfExactType<IconTheme>()?.data.color,
        ),
        child: child,
      ),
    );
  }

  /// The text color at [context], or the one around the plate where the
  /// plate's own is in reach.
  static Color? _textAround(BuildContext context) {
    final ink = _of(context);
    final color = DefaultTextStyle.of(context).style.color;
    return ink == null ? color : _pastEnd(color, around: ink.textAround);
  }

  static Color? _iconsAround(BuildContext context) {
    final ink = _of(context);
    final color = IconTheme.of(context).color;
    return ink == null ? color : _pastEnd(color, around: ink.iconsAround);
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
      content: color,
      isEnded: false,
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

  /// [child] with its text in [text] and its icons in [icons], and its text
  /// styles as [_PlateTextStyle] takes them; null [content] takes them plain.
  static Widget _colored({
    required Color? content,
    required bool isEnded,
    required Color? text,
    required Color? icons,
    required Widget child,
  }) => Builder(
    builder: (context) {
      final around = DefaultTextStyle.of(context);
      final style = _PlateTextStyle.plainOf(around.style)
          .merge(TextStyle(color: text));
      return DefaultTextStyle(
        style: content == null
            ? style
            : _PlateTextStyle(style, content: content, isEnded: isEnded),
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

/// The default text style in a plate and past its end: [plain], and for the
/// style a text merges into it the color that holds there.
///
/// In a plate, [content] is the plate's color and takes the place of the color
/// of a recipe without one. Past the plate's end, [content] is the color around
/// the plate and takes the place of the plate's own.
///
/// Overrides [merge] alone, the one call a [Text] makes: an override of
/// [copyWith] would not compile on a Flutter that adds a parameter to it.
class _PlateTextStyle extends TextStyle {
  new(this.plain, {required this.content, required this.isEnded})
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
  final Color content;
  final bool isEnded;

  static TextStyle plainOf(TextStyle style) =>
      style is _PlateTextStyle ? style.plain : style;

  @override
  TextStyle merge(TextStyle? other) {
    if (other == null) return this;
    final color = _colorHere(other.color);
    final style = plainOf(other);
    return _PlateTextStyle(
      plain.merge(
        identical(color, style.color) ? style : style.copyWith(color: color),
      ),
      content: content,
      isEnded: isEnded,
    );
  }

  Color? _colorHere(Color? color) {
    if (isEnded) return _pastEnd(color, around: content);
    if (color == null || color == content) return color;
    final offPlate = _offPlate[color];
    return offPlate == null ? color : _unnamed(content, offPlate: offPlate);
  }

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _PlateTextStyle &&
      content == other.content &&
      isEnded == other.isEnded;

  @override
  int get hashCode => Object.hash(super.hashCode, content, isEnded);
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
  late Color _own = _inkOf(widget.color);

  @override
  void didUpdateWidget(_PlateCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.color != oldWidget.color) _own = _inkOf(widget.color);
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
