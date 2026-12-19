import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_text_input_right_item.freezed.dart';

/// The item a text input draws after its value, at the field's size step.
///
/// The end side holds it, so it draws at the left under right-to-left text.
/// Null on the field draws no item there.
@valueModel
sealed class StratumTextInputRightItem with _$StratumTextInputRightItem {
  /// An [icon]: decorative and unread while [onPressed] is null; with
  /// [onPressed], a ghost icon button with its own Tab stop, read as a button
  /// named [semanticLabel], which it then needs.
  @Assert(
    'onPressed == null || (semanticLabel != null && semanticLabel.length > 0)',
    'An icon item with onPressed needs a semanticLabel',
  )
  const factory icon({
    required IconData icon,
    String? semanticLabel,
    VoidCallback? onPressed,
  }) = StratumTextInputRightIcon;

  /// A [text] after the value, such as a unit, on the Figma surface with its
  /// divider; it takes no Tab stop.
  const factory suffix(String text) = StratumTextInputRightSuffix;

  /// A button read and shown as [label], with its own Tab stop after the
  /// field; a null [onPressed] draws it disabled.
  @Assert('label.length > 0', 'A button item needs a label')
  const factory button({
    required String label,
    required VoidCallback? onPressed,
  }) = StratumTextInputRightButton;

  /// A [dropdown] beside the value: the one `StratumTextDropdown` it takes,
  /// drawn at the field's size step with its own Tab stop. The dropdown sets
  /// no `size` of its own, else the field does not build.
  const factory dropdown(Widget dropdown) = StratumTextInputRightDropdown;
}
