import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../kit/sample_text.dart';
import '../../kit/scene_scale.dart';
import '../../kit/story_set.dart';
import '../../kit/variants_grid.dart';

/// A Variants section for the enum prop [property]: one cell per value of
/// [values], captioned with the value's name, each drawn by [cell].
VariantSection enumSection<T extends Enum>({
  required String property,
  required List<T> values,
  required Widget Function(T value) cell,
}) => VariantSection(
  title: property,
  cells: [
    for (final value in values)
      VariantCell(caption: value.name, child: cell(value)),
  ],
);

/// A Variants section for the bool prop [property]: a cell for `false` and one
/// for `true`, each drawn by [cell].
VariantSection boolSection({
  required String property,
  required Widget Function(bool value) cell,
}) => VariantSection(
  title: property,
  cells: [
    for (final value in const [false, true])
      VariantCell(caption: '$value', child: cell(value)),
  ],
);

/// The widest a Variants box grows, so one still fits the mobile window.
const _widestBox = 340.0;

/// [width] and [height] grown by the toolbar's text scale, the width capped at
/// [_widestBox], so the text of a box's slots never runs out of it.
({double width, double height}) _scaledSize(
  BuildContext context,
  double width,
  double height,
) {
  final scale = sceneTextScale(context);
  return (
    width: math.min(width * scale, math.max(width, _widestBox)),
    height: height * scale,
  );
}

/// [child] in a box of [width] by [height], grown with the text scale.
Widget scaledBox(
  BuildContext context, {
  required double width,
  required double height,
  required Widget child,
}) {
  final size = _scaledSize(context, width, height);
  return fixedBox(width: size.width, height: size.height, child: child);
}

/// [count] short slot placeholders named `1` to `$count`, which a horizontal
/// pair still holds inside a mobile window at large text.
List<Widget> compactSlots(int count) => [
  for (var i = 1; i <= count; i++) StratumSlot(name: '$i'),
];

/// [layout] in an outlined box of [width] by [height], grown with the text
/// scale, that gives it loose constraints, so a flex of `MainAxisSize.min` hugs its slots and one of
/// `MainAxisSize.max` spans the box.
Widget looseBox(
  BuildContext context, {
  required double width,
  required double height,
  required Widget layout,
}) {
  final size = _scaledSize(context, width, height);
  return ContainerLayout(
    style: WidgetStyle(
      width: size.width,
      height: size.height,
      alignment: AlignmentDirectional.topStart,
      border: Border.all(color: context.theme.color.border.color.gray),
    ),
    child: layout,
  );
}

const _baselineNote = SampleText(
  th: 'การจัดแนวเส้นฐานใช้ได้กับแกนนอนเท่านั้น',
  en: 'Baseline applies only to a horizontal axis.',
);

/// [cell] over a note that a baseline alignment applies only to a horizontal
/// axis, for a cell of a vertical flex that sets one.
Widget withBaselineNote(BuildContext context, Widget cell) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  children: [
    cell,
    scaledBox(
      context,
      width: 160,
      height: 40,
      child: Text(
        _baselineNote.of(context),
        style: StratumTextStyle.body.s12.colorTertiary.build(context),
      ),
    ),
  ],
);
