import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_text_input_left_item.freezed.dart';

/// The item a text input draws before its value, at the field's size step.
///
/// The start side holds it, so it draws at the right under right-to-left
/// text. Null on the field draws no item there.
@valueModel
sealed class StratumTextInputLeftItem with _$StratumTextInputLeftItem {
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
  }) = StratumTextInputLeftIcon;

  /// A [text] before the value, such as `https://`, on the Figma surface
  /// with its divider; it takes no Tab stop.
  const factory prefix(String text) = StratumTextInputLeftPrefix;

  /// A [dropdown] beside the value: the one `StratumTextDropdown` it takes,
  /// drawn at the field's size step with its own Tab stop. The dropdown sets
  /// no `size` of its own, else the field does not build.
  const factory dropdown(Widget dropdown) = StratumTextInputLeftDropdown;
}
