import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The size and tap-area rule a `StratumTextDropdown` below it takes when it
/// sets none of its own; null leaves such a dropdown to the theme's default
/// size.
///
/// Package-internal: a text field that holds a dropdown it did not build sets
/// the field's step for it, and takes the tap area on itself.
class TextDropdownSizeScope extends InheritedWidget {
  const new({
    super.key,
    required super.child,
    this.tapTargetSize = TapTargetSize.platform,
    required this.size,
  });

  /// The size of a text dropdown that sets none.
  final WidgetSize? size;

  /// Whether the dropdown pads its own tap area to the platform minimum;
  /// [TapTargetSize.shrinkWrap] leaves the tap area to the field around it.
  final TapTargetSize tapTargetSize;

  /// The size of the nearest scope above [context], or null when none stands.
  static WidgetSize? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TextDropdownSizeScope>()?.size;

  /// The tap-area rule of the nearest scope above [context], or the platform's
  /// when none stands.
  static TapTargetSize tapTargetSizeOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<TextDropdownSizeScope>()
          ?.tapTargetSize ??
      TapTargetSize.platform;

  @override
  bool updateShouldNotify(TextDropdownSizeScope oldWidget) =>
      size != oldWidget.size || tapTargetSize != oldWidget.tapTargetSize;
}
