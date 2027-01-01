import 'package:material_ui/material_ui.dart' hide Badge;

/// The colors, border, and text shadow one message widget draws: an alert,
/// an inline alert, a callout, or an inline callout.
class MessageLook {
  const new({
    required this.background,
    required this.icon,
    required this.text,
    this.border,
    this.textShadows = const [],
    this.closeIcon,
    this.contentMode,
  });

  /// The border width of the light accent.
  static const double lightBorderWidth = 1;

  /// The border width of the medium accent.
  static const double thinBorderWidth = 0.5;

  final Color background;
  final Color icon;

  /// The color of the title and the description.
  final Color text;

  /// The border around the surface; null draws none.
  final Border? border;

  final List<Shadow> textShadows;

  /// The color of the close button's X; null keeps the button's own.
  final Color? closeIcon;

  /// The theme mode the close button draws in; null keeps the message
  /// widget's.
  final ThemeMode? contentMode;

  /// This look with each non-null color laid over its own.
  ///
  /// [icon] recolors the close button's X as well. [borderColor] keeps the
  /// border's width, and a look with no border draws none.
  MessageLook recolored({
    Color? background,
    Color? borderColor,
    Color? text,
    Color? icon,
  }) {
    final border = this.border;
    return MessageLook(
      background: background ?? this.background,
      icon: icon ?? this.icon,
      text: text ?? this.text,
      border: border == null || borderColor == null
          ? border
          : Border.all(color: borderColor, width: border.top.width),
      textShadows: textShadows,
      closeIcon: icon ?? closeIcon,
      contentMode: contentMode,
    );
  }
}
