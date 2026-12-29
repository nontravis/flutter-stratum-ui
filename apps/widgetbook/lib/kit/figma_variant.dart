import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// [child] at the [width] of a Figma variant, scrolling sideways in a narrower
/// window.
class FigmaFrame extends StatelessWidget {
  const FigmaFrame({super.key, required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => RowLayout(
    scroll: const Scroll(),
    children: [
      ContainerLayout(
        style: WidgetStyle(width: width),
        child: child,
      ),
    ],
  );
}

/// The value the Figma color property gives [color]; Figma names red, green,
/// and amber by what they mean.
String figmaColorName(ColorEnum color) => switch (color) {
  ColorEnum.red => '🔴 NEGATIVE',
  ColorEnum.green => '🟢 POSITIVE',
  ColorEnum.amber => '🟡 WARNING',
  _ => color.name.toUpperCase(),
};
