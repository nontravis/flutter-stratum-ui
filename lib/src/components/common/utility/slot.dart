import 'package:flutter_stratum_ui/src/src.dart';

/// Marks where content goes: a dashed, labelled placeholder that stands in
/// for a widget not built yet.
class StratumSlot extends StatelessWidget {
  const new({
    super.key,
    this.height,
    this.width,
    this.padding,
    this.name = 'Slot',
  }) : assert(name != '', 'StratumSlot.name must not be empty.');

  static const _strokeWidth = 1.0;
  static const _outerCornerRadius = 6.0;

  final double? height;
  final double? width;
  final EdgeInsets? padding;

  /// The marker text drawn after the glyph; an empty string asserts in debug
  /// builds, and a release build draws it as given.
  final String name;

  @override
  Widget build(BuildContext context) => DottedBorder(
    options: RoundedRectDottedBorderOptions(
      dashPattern: [4, 2],
      strokeWidth: _strokeWidth,
      // Flutter centers a stroke on its path; inset the path by half the
      // stroke so the whole dash sits inside the box, as Figma's inside stroke.
      borderPadding: const EdgeInsets.all(_strokeWidth / 2),
      radius: const Radius.circular(_outerCornerRadius - _strokeWidth / 2),
      padding: padding ?? const EdgeInsets.all(12),
      color: const Color(0xFF9747FF),
    ),
    child: ContainerLayout(
      style: WidgetStyle(
        width: width,
        height: height,
        alignment: Alignment.center,
      ),
      child: Text(
        '❖ $name',
        style: const TextStyle(
          color: Color(0xFF9747FF),
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
      ),
    ),
  );
}
