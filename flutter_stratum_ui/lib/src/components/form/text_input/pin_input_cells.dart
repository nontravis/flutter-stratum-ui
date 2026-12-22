import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_look.dart';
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
    required this.style,
    required this.caretIndex,
    required this.isHovered,
    required this.isNegative,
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

  @override
  Widget build(BuildContext context) {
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
                    ),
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
  const new({required this.glyph, required this.look});

  static const _height = 58.0;

  /// The character drawn; null leaves the box empty.
  final String? glyph;

  final PinCellLook look;

  @override
  Widget build(BuildContext context) {
    final type = StratumTextStyle.header.s24;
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
    return ContainerLayout(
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
      ),
      child: SizedBox(
        height: line,
        child: glyph == null
            ? null
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(glyph, maxLines: 1, style: text),
              ),
      ),
    );
  }
}
