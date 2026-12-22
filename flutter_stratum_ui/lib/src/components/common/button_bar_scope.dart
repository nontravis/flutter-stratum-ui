import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The rules a bar that draws its own buttons sets for each button or icon
/// button below it, unless the button sets its own.
///
/// Package-internal: a bar that draws its buttons at a fixed height sets
/// [TapTargetSize.shrinkWrap] and gives the tap area back itself, and a bar
/// that draws its own surface turns off the ghost backdrop blur.
class ButtonBarScope extends InheritedWidget {
  const new({
    super.key,
    required super.child,
    required this.tapTargetSize,
    this.ghostBlurs = true,
    this.iconForeground,
  });

  /// Whether the buttons pad their own tap area to the platform minimum.
  final TapTargetSize tapTargetSize;

  /// Whether a ghost button blurs what sits behind its fill.
  final bool ghostBlurs;

  /// The glyph color an icon button below draws in every state, unless the
  /// button sets its own; null keeps the button's look.
  final Color? iconForeground;

  static ButtonBarScope? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ButtonBarScope>();

  /// The tap-area rule of the nearest scope above [context], or the
  /// platform's when none stands.
  static TapTargetSize tapTargetSizeOf(BuildContext context) =>
      _of(context)?.tapTargetSize ?? TapTargetSize.platform;

  /// Whether a ghost button below [context] blurs behind its fill; true when
  /// no scope stands.
  static bool ghostBlursOf(BuildContext context) =>
      _of(context)?.ghostBlurs ?? true;

  /// The glyph color of the nearest scope above [context], or null when none
  /// sets one.
  static Color? iconForegroundOf(BuildContext context) =>
      _of(context)?.iconForeground;

  @override
  bool updateShouldNotify(ButtonBarScope oldWidget) =>
      tapTargetSize != oldWidget.tapTargetSize ||
      ghostBlurs != oldWidget.ghostBlurs ||
      iconForeground != oldWidget.iconForeground;
}
