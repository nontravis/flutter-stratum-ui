import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Has a screen reader read text aloud on Android, which deprecates
/// announcements; draws [child] alone anywhere else.
///
/// It sits over its host's child, since a notice still on its way in lies past
/// the screen edge, where a node of its own would be dropped.
/// Public for the host, but no barrel exports it.
class ToastLiveRegion extends StatefulWidget {
  const new({super.key, required this.child});

  /// Whether this platform reads a live region and takes no announcement.
  static bool get isUsed =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final Widget child;

  @override
  State<ToastLiveRegion> createState() => ToastLiveRegionState();
}

/// The state of [ToastLiveRegion].
class ToastLiveRegionState extends State<ToastLiveRegion> {
  /// The texts of the latest frame that had any.
  List<_Speech> _speeches = const [];

  /// Whether a frame has drawn every one of [_speeches].
  bool _areDrawn = true;

  /// Reads [text] once, in a live region [MessageAnnouncer] keeps just long
  /// enough; texts of one frame are all read.
  ///
  /// The outermost region reads it: a dialog hides one inside the page it
  /// covers.
  void read(String text) {
    final outer = context.findAncestorStateOfType<ToastLiveRegionState>();
    if (outer != null) {
      outer.read(text);
      return;
    }
    setState(() {
      _speeches = [if (!_areDrawn) ..._speeches, _Speech(text)];
    });
    if (!_areDrawn) return;
    _areDrawn = false;
    SchedulerBinding.instance.addPostFrameCallback((_) => _areDrawn = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!ToastLiveRegion.isUsed) return widget.child;
    return StackLayout(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        for (final speech in _speeches)
          PositionedDirectional(
            key: ObjectKey(speech),
            top: 0,
            start: 0,
            // A node of no size is dropped.
            width: 1,
            height: 1,
            child: MessageAnnouncer(
              message: speech.text,
              // Picks the urgency on the web alone.
              kind: FeedbackState.info,
              announce: true,
              builder: (context, {required liveRegion}) => liveRegion
                  ? Semantics(
                      container: true,
                      liveRegion: true,
                      label: speech.text,
                      child: const SizedBox.expand(),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
      ],
    );
  }
}

/// One text to read, told apart from an equal one by identity.
final class _Speech {
  new(this.text);

  final String text;
}
