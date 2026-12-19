import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_viewer_action.freezed.dart';

/// One app action in the media viewer's top bar.
///
/// The viewer saves, shares, forwards, and deletes nothing itself; only
/// [onPressed] runs.
@valueModel
class MediaViewerAction with _$MediaViewerAction {
  const new({required this.icon, required this.label, required this.onPressed});

  /// The button's icon.
  final IconData icon;

  /// The button's name on screen and to a screen reader.
  final String label;

  /// Runs with the item in view.
  final void Function(MediaViewerItem item) onPressed;
}
