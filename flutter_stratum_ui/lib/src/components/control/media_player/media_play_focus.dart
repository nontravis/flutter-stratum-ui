import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Owns the node of the control in play's place of a media player: the play
/// button, or Retry, so the focus stays there through a failure and a new try.
///
/// Internal: no barrel exports this file.
@internal
class MediaPlayFocus extends StatefulWidget {
  const new({super.key, required this.builder});

  // MARK: - Properties

  final Widget Function(BuildContext context, FocusNode node) builder;

  @override
  State<MediaPlayFocus> createState() => _MediaPlayFocusState();
}

class _MediaPlayFocusState extends State<MediaPlayFocus> {
  // MARK: - Properties

  final FocusNode _node = FocusNode(debugLabel: 'MediaPlayFocus');

  // MARK: - Lifecycle

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) => widget.builder(context, _node);
}
