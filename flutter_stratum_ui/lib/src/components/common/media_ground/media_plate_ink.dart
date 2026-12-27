import 'package:flutter/widgets.dart';

/// What the engine paints text in that has no color at all.
const _engineTextColor = Color(0xFFFFFFFF);

/// The color a plate gives the text and icons in it, and the colors around
/// that plate.
///
/// An [InheritedTheme], so it goes with the text and icon defaults wherever a
/// flight or a route carries them; an opaque surface there ends all three.
///
/// Internal: not exported. The theme layer reaches this file through the text
/// style, so it imports Flutter alone.
class MediaPlateInk extends InheritedTheme {
  const new _({
    required this.color,
    required this.textAround,
    required this.iconsAround,
    required super.child,
  });

  /// Null where the plate's color has ended.
  final Color? color;

  final Color textAround;
  final Color? iconsAround;

  /// The content color of the nearest plate; null with none.
  static Color? maybeOf(BuildContext context) => _of(context)?.color;

  /// [child] with its text and icons in [color].
  static Widget cover(
    BuildContext context, {
    required Color color,
    required Widget child,
  }) => MediaPlateInk._(
    color: color,
    textAround: _textAround(context) ?? _engineTextColor,
    iconsAround: _iconsAround(context),
    child: _colored(text: color, icons: color, child: child),
  );

  /// [child] with the text and icon colors that lay around the plate; a color
  /// set between the plate and [context] stays, and so does every size.
  static Widget end(BuildContext context, {required Widget child}) {
    final ink = _of(context);
    if (ink == null || ink.color == null) return child;
    return MediaPlateInk._(
      color: null,
      textAround: ink.textAround,
      iconsAround: ink.iconsAround,
      child: _colored(
        text: _textAround(context),
        icons: _iconsAround(context),
        child: child,
      ),
    );
  }

  /// The text color at [context], or the one around the plate where the
  /// plate's own is in reach.
  static Color? _textAround(BuildContext context) {
    final ink = _of(context);
    final color = DefaultTextStyle.of(context).style.color;
    return color != null && color == ink?.color ? ink!.textAround : color;
  }

  static Color? _iconsAround(BuildContext context) {
    final ink = _of(context);
    final color = IconTheme.of(context).color;
    return color != null && color == ink?.color ? ink!.iconsAround : color;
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
  Widget wrap(BuildContext context, Widget child) => MediaPlateInk._(
    color: color,
    textAround: textAround,
    iconsAround: iconsAround,
    child: child,
  );

  @override
  bool updateShouldNotify(MediaPlateInk oldWidget) =>
      color != oldWidget.color ||
      textAround != oldWidget.textAround ||
      iconsAround != oldWidget.iconsAround;
}
