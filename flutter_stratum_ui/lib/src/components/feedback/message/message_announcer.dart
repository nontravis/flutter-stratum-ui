import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Whether the engine has drawn the app's first frame.
///
/// Library-internal: the barrel never exports it; a headless test never
/// rasterizes a frame, so it sets this to stand in.
@visibleForTesting
bool Function() debugFirstFrameDrawn = () =>
    WidgetsBinding.instance.firstFrameRasterized;

/// Picks how urgently a screen reader speaks an alert of [kind].
///
/// Only the web honors the choice: an error and a warning interrupt there,
/// and every other kind, and every other platform, waits for a pause.
Assertiveness messageAssertiveness({
  required bool isWeb,
  required FeedbackState kind,
}) => isWeb && (kind.isNegative || kind.isWarning)
    ? Assertiveness.assertive
    : Assertiveness.polite;

/// Speaks [message] once per mount of its alert when the alert appears after
/// its route finished opening, or when [announce] is true.
///
/// An alert on the first frame or on a route still opening stays silent, and
/// a rebuild or a `GlobalKey` move keeps the first answer. On Android the
/// labeled node is a live region for the first frame only, instead of an
/// announce event. Internal: no
/// barrel exports it.
class MessageAnnouncer extends StatefulWidget {
  const new({
    super.key,
    required this.message,
    required this.kind,
    this.announce,
    required this.builder,
  });

  /// The kind word, the title, and the description as one sentence.
  final String message;

  /// The kind of the message, which picks the web assertiveness.
  final FeedbackState kind;

  /// True speaks at mount, false never speaks; null speaks when the alert
  /// appears after its route finished opening.
  final bool? announce;

  /// Builds the alert; `liveRegion` is true when the node carrying the
  /// spoken label must be a live region, which only Android needs.
  final Widget Function(BuildContext context, {required bool liveRegion})
  builder;

  @override
  State<MessageAnnouncer> createState() => _MessageAnnouncerState();
}

class _MessageAnnouncerState extends State<MessageAnnouncer> {
  bool? _speaks;
  bool _liveRegion = false;

  bool get _usesLiveRegion =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_speaks != null) return;
    final speaks = _speaksAtMount();
    _speaks = speaks;
    if (!speaks) return;
    if (_usesLiveRegion) {
      _liveRegion = true;
      _dropLiveRegionAfterFrame();
    } else if (MediaQuery.supportsAnnounceOf(context)) {
      _announceAfterFrame(widget.message);
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, liveRegion: _liveRegion);

  bool _speaksAtMount() {
    final announce = widget.announce;
    if (announce != null) return announce;
    if (!debugFirstFrameDrawn()) return false;
    final route = ModalRoute.of(context);
    if (route == null) return true;
    return route.animation?.status == AnimationStatus.completed;
  }

  /// Android speaks a label change on a live region, so the flag stays only
  /// for the frame that sends the first label; later text changes stay silent.
  void _dropLiveRegionAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _liveRegion = false);
    });
  }

  void _announceAfterFrame(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          message,
          Directionality.of(context),
          assertiveness: messageAssertiveness(isWeb: kIsWeb, kind: widget.kind),
        ),
      );
    });
  }
}
