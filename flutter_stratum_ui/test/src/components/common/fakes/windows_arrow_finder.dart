import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The painters of the scrollbar's Windows arrow buttons, which are private to
/// the package, so this names their type.
final Finder windowsArrowPainters = find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      widget.painter.runtimeType.toString() == '_ArrowPainter',
);
