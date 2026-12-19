import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Marks where content goes: a dashed, labelled placeholder that stands in
/// for a widget not built yet; a release build keeps its size and paints,
/// reads, and selects nothing unless the app turns [alwaysVisible] on.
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
  static const _labelFontSize = 14.0;
  static const _labelLineHeight = 24.0;
  static const _labelLetterSpacingRatio = -0.006;

  /// Stands in for the build mode in tests: a test sets it to prove the
  /// release path; [alwaysVisible] wins over it.
  @visibleForTesting
  static bool isReleaseBuild = kReleaseMode;

  /// Whether a release build draws every slot as a debug build does; an app
  /// sets it before `runApp`.
  static bool alwaysVisible = false;

  final double? height;
  final double? width;
  final EdgeInsets? padding;

  /// The marker text drawn after the glyph; an empty string asserts in debug
  /// builds, and a release build paints nothing unless [alwaysVisible] is on.
  final String name;

  bool get _paintsNothing => isReleaseBuild && !alwaysVisible;

  @override
  Widget build(BuildContext context) => Visibility(
    visible: !_paintsNothing,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: _paintsNothing
        ? SelectionContainer.disabled(child: _buildSlot())
        : _buildSlot(),
  );

  Widget _buildSlot() => DottedBorder(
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
          fontSize: _labelFontSize,
          height: _labelLineHeight / _labelFontSize,
          letterSpacing: _labelFontSize * _labelLetterSpacingRatio,
          fontWeight: FontWeight.w400,
        ),
      ),
    ),
  );
}
