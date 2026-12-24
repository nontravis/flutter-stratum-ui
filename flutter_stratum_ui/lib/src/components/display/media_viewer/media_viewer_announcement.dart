import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Tells a screen reader [message] once per mount, so give each one its own
/// key; draws nothing.
///
/// Android, which drops announcements, reads it from a live region that stays
/// for one frame.
class MediaViewerAnnouncement extends StatelessWidget {
  const new(this.message, {super.key});

  /// The words to say.
  final String message;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: MessageAnnouncer(
      message: message,
      kind: FeedbackState.info,
      announce: true,
      builder: (context, {required liveRegion}) => liveRegion
          ? Semantics(
              container: true,
              liveRegion: true,
              label: message,
              // A node of no size is dropped.
              child: const SizedBox.square(dimension: 1),
            )
          : const SizedBox.shrink(),
    ),
  );
}
