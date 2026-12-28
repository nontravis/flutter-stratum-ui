import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/pin_input/stratum_pin_input_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_ring.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_look.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The drawn row of a code field: one cell per digit, left to right in every
/// app direction, with no semantics of its own.
///
/// The cells share the parent's width, each up to its drawn width, so the
/// parent must bound it.
@internal
class PinInputCells extends StatelessWidget {
  const new({
    super.key,
    required this.code,
    required this.length,
    required this.secure,
    required this.caretIndex,
    required this.isHovered,
    required this.isNegative,
    required this.style,
    this.customStyle,
  });

  static const _cellMaxWidth = 48.0;
  static const _cellGap = 12.0;

  /// The digits typed so far, one per cell from the left.
  final String code;

  /// The number of cells.
  final int length;

  /// Whether a filled cell shows a dot in place of its digit.
  final bool secure;

  /// How the cells are filled and bordered.
  final StratumFieldStyle style;

  /// The cell that holds the caret; null without focus.
  final int? caretIndex;

  /// Whether a pointer is over the row.
  final bool isHovered;

  /// Whether every cell draws the negative look.
  final bool isNegative;

  /// Colors that replace the themed ones in every state.
  final StratumPinInputCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final fast = context.reducesMotion
        ? AnimationStyle.noAnimation
        : StratumTheme.of(context).animation.fast
              .copyWith(curve: Curves.easeInOutSine);
    return ExcludeSemantics(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RowLayout(
          mainAxisAlignment: MainAxisAlignment.center,
          gap: _cellGap,
          children: [
            for (var index = 0; index < length; index++)
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints.tightFor(
                    width: _cellMaxWidth,
                  ),
                  child: _PinCell(
                    glyph: index >= code.length
                        ? null
                        : secure
                        ? '\u2022'
                        : code[index],
                    look: PinCellLook.resolve(
                      context,
                      style: style,
                      state: _stateOf(index),
                      isNegative: isNegative,
                      customStyle: customStyle,
                    ),
                    digitColor: customStyle?.digitColor,
                    caretColor: customStyle?.caretColor,
                    animationStyle: fast,
                    caretCode: index == caretIndex ? code : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  PinCellState _stateOf(int index) {
    if (index == caretIndex) return PinCellState.focused;
    return isHovered ? PinCellState.hovered : PinCellState.normal;
  }
}

/// One box of the row, with its digit or dot.
class _PinCell extends StatelessWidget {
  const new({
    required this.glyph,
    required this.look,
    required this.digitColor,
    required this.caretColor,
    required this.animationStyle,
    required this.caretCode,
  });

  static const _height = 58.0;
  static const _caretWidth = 2.0;
  static const _caretHeight = 28.0;

  /// The space between a digit and the caret past it.
  static const _caretGap = 1.0;

  /// The character drawn; null leaves the box empty.
  final String? glyph;

  final PinCellLook look;

  /// Replaces the themed color of the digit or dot.
  final Color? digitColor;

  /// Replaces the themed color of the caret.
  final Color? caretColor;

  /// The motion of a change to the look and the ring.
  final AnimationStyle animationStyle;

  /// The code the caret follows; null in every cell but the caret cell.
  final String? caretCode;

  @override
  Widget build(BuildContext context) {
    final type = StratumTextStyle.header.s24.colorPrimary;
    final text = type.build(context);
    final unscaled = type
        .copyWith(textScalerOverride: TextScaler.noScaling)
        .build(context);
    // A theme line taller than the box leaves no room to pad.
    final padding = math.max(
      0.0,
      (_height - unscaled.fontSize! * unscaled.height!) / 2,
    );
    // The line is as tall for an empty cell as for a filled one, so scaled
    // text grows every cell alike.
    final line =
        MediaQuery.textScalerOf(context).scale(text.fontSize!) * text.height!;
    final glyph = this.glyph;
    final caretCode = this.caretCode;
    final caret = caretCode == null
        ? null
        : _PinCaret(
            code: caretCode,
            color: caretColor,
            width: _caretWidth,
            height:
                _caretHeight *
                MediaQuery.textScalerOf(context).scale(text.fontSize!) /
                text.fontSize!,
          );
    return StratumFocusBorder(
      state: caret == null ? FullWidgetState.normal : FullWidgetState.focused,
      borderRadius: look.radius,
      customStyle: insideFocusRing.copyWith(
        motion: WidgetStatePropertyAll(animationStyle),
      ),
      child: ContainerLayout(
        style: WidgetStyle(
          minHeight: _height,
          padding: EdgeInsets.symmetric(vertical: padding),
          backgroundColor: look.fill,
          border: Border.all(
            color: look.borderColor,
            width: look.borderWidth,
            strokeAlign: look.borderAlign,
          ),
          borderRadius: look.radius,
          animationStyle: animationStyle,
        ),
        child: SizedBox(
          height: line,
          child: glyph == null
              ? Center(child: caret)
              // Every filled cell keeps room for the caret on both sides, so
              // a narrow cell holds it and the digit never shifts.
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _caretWidth + _caretGap,
                  ),
                  child: Center(
                    // The caret lies over the digit's box, past its end.
                    child: StackLayout(
                      clipBehavior: Clip.none,
                      children: [
                        // A digit scaled to fit keeps the line's height, so
                        // the caret keeps its own.
                        SizedBox(
                          height: line,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              glyph,
                              maxLines: 1,
                              style: text.copyWith(color: digitColor),
                            ),
                          ),
                        ),
                        if (caret != null)
                          Positioned(
                            top: 0,
                            bottom: 0,
                            right: -(_caretWidth + _caretGap),
                            child: Center(child: caret),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// The blinking bar that marks where the next digit goes; it stays on, with no
/// timer, under reduced motion.
class _PinCaret extends StatefulWidget {
  const new({
    required this.code,
    required this.color,
    required this.width,
    required this.height,
  });

  /// The code of the field; a change shows the caret at once.
  final String code;

  /// Replaces the themed color of the bar.
  final Color? color;

  final double width;

  final double height;

  @override
  State<_PinCaret> createState() => _PinCaretState();
}

class _PinCaretState extends State<_PinCaret> {
  static const _blink = Duration(milliseconds: 500);

  Timer? _timer;

  bool _isShown = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restart();
  }

  @override
  void didUpdateWidget(_PinCaret oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.code != oldWidget.code) _restart();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: _isShown
          ? ColoredBox(
              color:
                  widget.color ??
                  StratumTheme.of(context).color.text.defaults.primary,
            )
          : null,
    );
  }

  void _restart() {
    _timer?.cancel();
    _isShown = true;
    _timer = context.reducesMotion
        ? null
        : Timer.periodic(_blink, (_) => setState(() => _isShown = !_isShown));
  }
}
