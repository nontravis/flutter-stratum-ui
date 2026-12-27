import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:material_ui/material_ui.dart' hide Badge;

/// What the engine paints text in that has no color at all.
const _engineTextColor = Color(0xFFFFFFFF);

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

  /// [child] with its text and icons in [color].
  static Widget cover({required Color color, required Widget child}) =>
      _PlateCover(color: color, child: child);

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
    return MediaPlateInk._(
      color: ink.color,
      isEnded: ink.isEnded,
      textAround: ink.textAround,
      iconsAround: ink.iconsAround,
      child: _colored(
        text: context
            .getInheritedWidgetOfExactType<DefaultTextStyle>()
            ?.style
            .color,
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

  static Widget _colored({
    required Color? text,
    required Color? icons,
    required Widget child,
  }) => DefaultTextStyle.merge(
    style: TextStyle(color: text),
    child: IconTheme.merge(
      data: IconThemeData(color: icons),
      child: child,
    ),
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

  static Color _copyOf(Color color) => Color.from(
    alpha: color.a,
    red: color.r,
    green: color.g,
    blue: color.b,
    colorSpace: color.colorSpace,
  );

  @override
  void didUpdateWidget(_PlateCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.color != oldWidget.color) _own = _copyOf(widget.color);
  }

  @override
  Widget build(BuildContext context) {
    final textAround = MediaPlateInk._textAround(context) ?? _engineTextColor;
    final iconsAround = MediaPlateInk._iconsAround(context);
    return MediaPlateInk._(
      color: _own,
      isEnded: false,
      textAround: textAround,
      iconsAround: iconsAround,
      child: MediaPlateInk._colored(
        text: _own,
        icons: _own,
        child: _CapturedInkEnd(
          color: _own,
          textAround: textAround,
          iconsAround: iconsAround,
          child: widget.child,
        ),
      ),
    );
  }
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
