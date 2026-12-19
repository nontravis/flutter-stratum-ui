import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_tab_item.freezed.dart';

/// One tab of a tab bar.
@valueModel
abstract class StratumTabItem with _$StratumTabItem {
  /// Creates a tab that shows [label].
  ///
  /// A [closable] tab draws a close glyph after its label; [badge] is a slot
  /// for a counter or a badge, drawn after the label in reading order and
  /// before the glyph. A bar with its icons on top draws neither part, and a
  /// debug build fails an assert on an item that sets one.
  /// [icon] draws before the label, sized and colored by the bar; a
  /// [disabled] tab dims.
  ///
  /// A tab with [showLabel] false draws no label text and needs a
  /// [semanticsLabel]; a screen reader reads [semanticsLabel] in place of
  /// [label] when it is set.
  @Assert('label.length > 0', 'StratumTabItem.label must not be empty')
  @Assert(
    'semanticsLabel == null || semanticsLabel.length > 0',
    'StratumTabItem.semanticsLabel must not be empty',
  )
  const factory({
    required String label,
    @Default(false) bool closable,
    Widget? badge,
    Widget? icon,
    @Default(false) bool disabled,
    @Default(true) bool showLabel,
    String? semanticsLabel,
  }) = _StratumTabItem;
}
