import 'dart:async';

import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:material_ui/material_ui.dart' hide Badge;

/// How long a load runs before its page shows and tells that it loads, so one
/// that ends sooner flashes no spinner.
const Duration kMediaViewerLoadingDelay = Duration(milliseconds: 300);

/// One page's wait for its item, from the start of a load to its end, and what
/// stands in for the item meanwhile.
///
/// The one owner of when the viewer shows its spinner: once [isLate], unless
/// something [isStoodInFor] it. The reports may come from inside a build.
class MediaViewerLoadWait extends ChangeNotifier {
  Timer? _timer;
  bool _isRunning = false;
  bool _isLate = false;
  bool _isStandInDrawn = false;
  bool _hasStandInFailed = false;
  bool _holdsStandIn = true;
  bool _isDisposed = false;
  bool _isNotifying = false;

  /// Whether a load runs.
  bool get isRunning => _isRunning;

  /// Whether the load has run for [kMediaViewerLoadingDelay].
  bool get isLate => _isLate;

  /// Whether a preview, or the picture's own thumbnail, stands on the page in
  /// place of the item.
  bool get isStoodInFor => _holdsStandIn && _isStandInDrawn;

  /// Whether the preview does not decode.
  bool get hasStandInFailed => _hasStandInFailed;

  /// Whether the page still holds the preview, drawn or not.
  set holdsStandIn(bool value) {
    if (_holdsStandIn == value) return;
    _holdsStandIn = value;
    _notify();
  }

  /// Starts the wait, unless one runs. A wait that [isHeld] answers for once it
  /// is late, as a picture still flown from the opener does, shows nothing.
  void start({ValueGetter<bool>? isHeld}) {
    if (_isRunning) return;
    _isRunning = true;
    _timer = Timer(kMediaViewerLoadingDelay, () {
      if (isHeld?.call() ?? false) return;
      _isLate = true;
      notifyListeners();
    });
  }

  /// Ends the wait, if one runs.
  void end() {
    if (!_isRunning) return;
    _timer?.cancel();
    _isRunning = false;
    _isLate = false;
    _notify();
  }

  /// Ends the wait and forgets the stand-in, for another item.
  void reset() {
    end();
    _isStandInDrawn = false;
    _hasStandInFailed = false;
  }

  /// Tells that the stand-in has a frame to show.
  void onStandInDrawn() {
    if (_isStandInDrawn) return;
    _isStandInDrawn = true;
    _notify();
  }

  /// Tells that the preview does not decode.
  void onStandInFailed() {
    if (_hasStandInFailed) return;
    _hasStandInFailed = true;
    _isStandInDrawn = false;
    _notify();
  }

  /// Notifies now, or after the frame whose build reports.
  void _notify() {
    if (_isNotifying) return;
    final binding = WidgetsBinding.instance;
    final phase = binding.schedulerPhase;
    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      notifyListeners();
      return;
    }
    _isNotifying = true;
    binding.addPostFrameCallback((_) {
      _isNotifying = false;
      if (!_isDisposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

/// Follows the load of [picture] in a [MediaViewerLoadWait] that what [builder]
/// builds reports to, and builds again as it changes.
class MediaViewerPictureWait extends StatefulWidget {
  const new({super.key, required this.picture, required this.builder});

  /// The picture on its way; a new one starts a new wait.
  final ImageProvider? picture;

  final Widget Function(BuildContext context, MediaViewerPictureWaitState wait)
  builder;

  @override
  State<MediaViewerPictureWait> createState() => MediaViewerPictureWaitState();
}

class MediaViewerPictureWaitState extends State<MediaViewerPictureWait> {
  final load = MediaViewerLoadWait();

  /// Whether the picture has drawn or failed, after which what stood in for it
  /// may still build under its fade.
  bool _hasEnded = false;

  /// Tells that the picture has nothing to draw yet; [isHeld] as in
  /// [MediaViewerLoadWait.start].
  void onLoading({required ValueGetter<bool> isHeld}) {
    if (!_hasEnded) load.start(isHeld: isHeld);
  }

  /// Tells that the picture has drawn or failed.
  void onEnded() {
    _hasEnded = true;
    load.end();
  }

  @override
  void didUpdateWidget(MediaViewerPictureWait oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.picture == widget.picture) return;
    _hasEnded = false;
    load.reset();
  }

  @override
  void dispose() {
    load.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: load,
    builder: (context, _) => widget.builder(context, this),
  );
}
