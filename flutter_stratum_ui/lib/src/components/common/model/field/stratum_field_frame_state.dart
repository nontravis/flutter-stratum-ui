import 'package:flutter/widgets.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_field_frame_state.freezed.dart';

/// The look a field's box takes from the `StratumFieldFrame` around it.
///
/// Handed to the frame's builder, which draws the box from [boxStyle] and
/// adds its own size, padding, and content.
@valueModel
class StratumFieldFrameState with _$StratumFieldFrameState {
  /// A state of the given look; the frame builds it, never the app.
  const new({
    required this.isFocused,
    required this.isHovered,
    required this.isDisabled,
    required this.status,
    required this.fill,
    required this.borderColor,
    required this.borderWidth,
    required this.borderAlign,
    required this.borderRadius,
    required this.animationStyle,
    required this.ringState,
    required this.ringStyle,
  });

  /// Whether the box or anything inside it holds focus, from a click, a
  /// tap, or Tab; false while [isDisabled].
  final bool isFocused;

  /// Whether a pointer is over the box; false while [isDisabled].
  final bool isHovered;

  /// Whether a disabled component above the frame disables the field.
  final bool isDisabled;

  /// The status message the frame shows, or null for none.
  final StratumFieldStatus? status;

  /// Fills the box with the status color while enabled in `outline`, with the
  /// disabled color while disabled with no fade above and the frame's
  /// `usesFieldLook` false, else with the style's.
  final Color fill;

  /// The box's border color, or null for no border.
  final Color? borderColor;

  /// The box's border width.
  final double borderWidth;

  /// Where the border sits on the box's edge, a `BorderSide.strokeAlign`
  /// value: outside, except for a shaded box at rest or disabled, which
  /// draws it inside.
  final double borderAlign;

  /// The box's corner radius, which the focus ring follows.
  final BorderRadius borderRadius;

  /// How the box's look changes: the theme's `fast` level, or none under
  /// reduced motion.
  final AnimationStyle animationStyle;

  /// The state the focus ring shows: focused, else hovered, else normal.
  final FullWidgetState ringState;

  /// The focus ring's style: drawn inside the box, which no frame user
  /// changes.
  final StratumFocusBorderStyle ringStyle;

  /// How far the border reaches into the box: its width when drawn inside,
  /// else 0.
  double get borderInset {
    final isInside = borderAlign == BorderSide.strokeAlignInside;
    return isInside && borderColor != null ? borderWidth : 0;
  }

  /// The fill, border, radius, and animation of the box, for a
  /// `ContainerLayout` or any `WidgetStyle`.
  WidgetStyle get boxStyle {
    final borderColor = this.borderColor;
    return WidgetStyle(
      backgroundColor: fill,
      border: borderColor == null
          ? null
          : Border.all(
              color: borderColor,
              width: borderWidth,
              strokeAlign: borderAlign,
            ),
      borderRadius: borderRadius,
      animationStyle: animationStyle,
    );
  }
}
