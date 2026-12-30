import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:meta/meta.dart';

/// Owns the node of the control in play's place of a media player: the play
/// button, or Retry, so the focus stays there through a failure and a new try.
/// A failure that takes another focused control away gives that node the focus.
///
/// Internal: no barrel exports this file.
@internal
class MediaPlayFocus extends StatefulWidget {
  const new({super.key, required this.controller, required this.builder});

  // MARK: - Properties

  final MediaPlaybackController controller;

  final Widget Function(BuildContext context, FocusNode node) builder;

  @override
  State<MediaPlayFocus> createState() => _MediaPlayFocusState();
}

class _MediaPlayFocusState extends State<MediaPlayFocus> {
  // MARK: - Properties

  final FocusNode _node = FocusNode(debugLabel: 'MediaPlayFocus');

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(MediaPlayFocus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_keepFocus);
    _listen();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_keepFocus);
    _node.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) => widget.builder(context, _node);

  // MARK: - Private Methods

  void _listen() {
    // A player may be handed a controller that is already disposed.
    if (!widget.controller.isDisposed) {
      widget.controller.addListener(_keepFocus);
    }
  }

  /// Heard before the player rebuilds, while the focused control still stands.
  void _keepFocus() {
    if (widget.controller.value.phase != MediaPlaybackPhase.failed) return;
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null ||
        focused.findAncestorStateOfType<_MediaPlayFocusState>() != this) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !focused.mounted) _node.requestFocus();
    });
  }
}
