import 'dart:async' show Timer;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The button that empties a text field: the ghost [StratumIconButton] with a
/// filled x-circle that keeps the tertiary icon color in every state.
///
/// [size] picks the corner radius step; the drawn frame is [side] square with
/// the glyph [glyphSize] centered in it. It takes no keyboard focus, like the
/// field's other trailing buttons. It shows [label] as its tooltip.
///
/// On web a press lands one event-loop turn later, and only while the button
/// is still mounted.
///
/// Its tap area is the field's target extent at [size], kept inside a box
/// [boxHeight] high; a [FieldTargetHost] above the box sends the tap to it.
///
/// Internal: no barrel exports this file.
class ClearButton extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    required this.side,
    required this.glyphSize,
    required this.boxHeight,
    required this.size,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;
  final WidgetSize size;
  final double side;
  final double glyphSize;
  final double boxHeight;

  @override
  Widget build(BuildContext context) {
    final icon = StratumTheme.of(context).color.icon.defaults;
    // The tight box keeps the layout footprint at the drawn frame: the icon
    // button pads itself to the platform tap minimum, which would widen a
    // dense field row on touch platforms.
    return FieldTarget(
      step: size,
      boxHeight: boxHeight,
      child: SizedBox.square(
        dimension: side,
        child: StratumIconButton(
          icon: PhosphorIconsFill.xCircle,
          semanticLabel: label,
          style: StratumButtonStyle.ghost,
          size: size,
          canRequestFocus: false,
          // WORKAROUND: a press on this unfocusable button blurs the web
          // input, and the engine's stale safeBlur timer then takes focus back
          // from the input the clear refocused (flutter#198055); remove when
          // the Flutter SDK floor carries flutter PR #196550.
          onPressed: kIsWeb
              ? () => Timer.run(() {
                  if (context.mounted) onPressed();
                })
              : onPressed,
          customStyle: StratumIconButtonCustomStyle(
            side: side,
            glyphSide: glyphSize,
            padding: EdgeInsets.zero,
            foreground: icon.tertiary,
          ),
        ),
      ),
    );
  }
}
