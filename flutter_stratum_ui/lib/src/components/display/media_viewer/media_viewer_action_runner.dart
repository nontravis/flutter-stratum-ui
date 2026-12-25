import 'package:flutter/foundation.dart'
    show ChangeNotifier, ErrorDescription, FlutterError, FlutterErrorDetails;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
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
  /// it already runs. An error [isReported] knows is not reported again.
  Future<void> press(
    MediaViewerReadyAction action,
    MediaViewerActionRun run, {
    required void Function(MediaViewerActionOutcome outcome) onOutcome,
    bool Function(Object error)? isReported,
  }) async {
    if (!_running.add(action)) return;
    _notify();
    final outcome = await _runOnce(action, run, isReported);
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
    bool Function(Object error)? isReported,
  ) async {
    try {
      return await action.run(run);
    } on Object catch (error, stack) {
      if (isReported?.call(error) ?? false) {
        return MediaViewerActionOutcome.failed(error);
      }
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
