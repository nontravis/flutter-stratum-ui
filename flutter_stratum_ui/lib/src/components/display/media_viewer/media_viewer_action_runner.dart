import 'dart:typed_data' show Uint8List;

import 'package:desktop_drop/desktop_drop.dart' show XFile;
import 'package:flutter/foundation.dart'
    show ChangeNotifier, ErrorDescription, FlutterError, FlutterErrorDetails;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';

/// Runs the viewer's ready actions one run at a time each, tells which are
/// running, and hands each outcome on.
///
/// A press on an action that already runs does nothing, so the item a run
/// started on is the item it ends on, however the viewer pages meanwhile. An
/// action that throws ends as a failed outcome, reported through
/// [FlutterError.reportError] so a broken action stays visible. A run outlives
/// the runner: once disposed, a run still ends and reports its outcome, but
/// notifies no listener.
class MediaViewerActionRunner extends ChangeNotifier {
  final _running = <MediaViewerReadyAction>{};
  bool _isDisposed = false;

  /// Whether [action] has a run in flight.
  bool isRunning(MediaViewerReadyAction action) => _running.contains(action);

  /// Runs [action] with [run] and calls [onOutcome] with how it ended, unless
  /// it already runs.
  Future<void> press(
    MediaViewerReadyAction action,
    MediaViewerActionRun run, {
    required void Function(MediaViewerActionOutcome outcome) onOutcome,
  }) async {
    if (!_running.add(action)) return;
    _notify();
    final outcome = await _runOnce(action, run);
    _running.remove(action);
    _notify();
    onOutcome(outcome);
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<MediaViewerActionOutcome> _runOnce(
    MediaViewerReadyAction action,
    MediaViewerActionRun run,
  ) async {
    try {
      return await action.run(run);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'flutter_stratum_ui',
          context: ErrorDescription('while running a media viewer action'),
        ),
      );
      return MediaViewerActionOutcome.failed(error);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

/// Reads the file [item] carries from its own source: the bytes it holds, the
/// file at its path, or the bytes its loader returns.
///
/// The reader fails with a [StateError] when the item carries no file.
Future<Uint8List> Function() fileReaderOf(MediaViewerItem item) {
  final file = item.file;
  if (file == null) {
    return () => Future.error(StateError('The item carries no file.'));
  }
  return switch (file) {
    MediaViewerBytesFile(:final bytes) => () => Future.syncValue(bytes),
    MediaViewerPathFile(:final path) => () => XFile.fileSystem(
      path: path,
    ).readAsBytes(),
    MediaViewerLoadedFile(:final load) => () => load((_) {}),
  };
}
