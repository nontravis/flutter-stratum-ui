import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/setting_layout_item_style.freezed.dart';

/// The row box and the three text styles of a `SettingLayoutItem`, each part
/// merged field by field over the theme defaults.
///
/// `WidgetStyle` holds no text color, so the text parts are [TextStyle]s.
@valueModel
class SettingLayoutItemStyle with _$SettingLayoutItemStyle {
  const new({this.row, this.title, this.description, this.requiredMark});

  /// The row's box: side margin, vertical padding, and the bottom divider.
  final WidgetStyle? row;

  /// The title text.
  final TextStyle? title;

  /// The description text under the title.
  final TextStyle? description;

  /// The asterisk after the title of a required row.
  final TextStyle? requiredMark;

  /// Returns a copy where each part of [other] merges over this one: a box
  /// through [WidgetStyle.merge], a text style through [TextStyle.merge].
  SettingLayoutItemStyle merge(SettingLayoutItemStyle? other) {
    if (other == null) return this;
    return SettingLayoutItemStyle(
      row: _mergeBox(row, other.row),
      title: _mergeText(title, other.title),
      description: _mergeText(description, other.description),
      requiredMark: _mergeText(requiredMark, other.requiredMark),
    );
  }

  static WidgetStyle? _mergeBox(WidgetStyle? base, WidgetStyle? other) =>
      base?.merge(other) ?? other;

  static TextStyle? _mergeText(TextStyle? base, TextStyle? other) =>
      base?.merge(other) ?? other;
}
