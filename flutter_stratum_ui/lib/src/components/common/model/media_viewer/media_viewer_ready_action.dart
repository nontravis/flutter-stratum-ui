import 'dart:typed_data' show Uint8List;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';

/// What a ready action does with the file, which names its built-in text.
enum MediaViewerReadyRole { share, download, copy, openWith, delete }

/// An action the viewer runs on the item in view and reports on: a busy
/// state while it runs, then a Toast for its outcome.
///
/// Extend it to add an action of your own; list it in the viewer's actions
/// with `MediaViewerAction.ready`. The viewer hides the action on an item it
/// cannot take, never draws it disabled.
abstract class MediaViewerReadyAction {
  /// Creates a ready action; a null [label] reads the built-in text.
  const new({this.label});

  /// The button's name on screen and to a screen reader; null reads
  /// [builtInLabel].
  final String? label;

  /// What the action does with the file.
  MediaViewerReadyRole get role;

  /// The button's icon.
  IconData get icon;

  /// The name [label] falls back to, in the app's language.
  String builtInLabel(StratumLabels labels);

  /// The Toast text after [MediaViewerActionDone]; null shows no Toast.
  String? successText(StratumLabels labels) => null;

  /// Whether the action needs the item to carry a file.
  bool get needsFile => true;

  /// Whether the action can run on [item] on this platform.
  bool canRun(MediaViewerItem item);

  /// Runs the action; return its outcome rather than throwing.
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run);
}

/// What a ready action receives to run once.
final class MediaViewerActionRun {
  /// Creates the input of one run.
  const new({
    required this.context,
    required this.item,
    required this.file,
    required this.anchor,
  });

  /// The viewer's context, for a dialog or a platform call that needs one.
  /// Do not use it after an `await`; a Retry after the viewer closed finds it
  /// unmounted.
  final BuildContext context;

  /// The item in view when the action was pressed.
  final MediaViewerItem item;

  /// Reads the item's file bytes.
  final Future<Uint8List> Function() file;

  /// The pressed button's rect in the window, or the More button's.
  final Rect anchor;
}
