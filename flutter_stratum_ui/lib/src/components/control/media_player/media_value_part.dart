import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:meta/meta.dart';

/// Builds one part of a media player, and builds it again only when what
/// [select] reads of the value changes, or [controller] is disposed of.
///
/// Internal: no barrel exports this file.
@internal
class MediaValuePart<T> extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.select,
    required this.builder,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final T Function(MediaPlaybackValue value) select;
  final Widget Function(BuildContext context, T part) builder;

  @override
  State<MediaValuePart<T>> createState() => _MediaValuePartState<T>();
}

class _MediaValuePartState<T> extends State<MediaValuePart<T>> {
  // MARK: - Properties

  late T _part;
  late bool _isDisposed;

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    _listenTo(widget.controller);
    _read();
  }

  @override
  void didUpdateWidget(MediaValuePart<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleChange);
      _listenTo(widget.controller);
    }
    _read();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleChange);
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) => widget.builder(context, _part);

  // MARK: - Private Methods

  /// A disposed controller takes no listener, and has nothing left to tell.
  void _listenTo(MediaPlaybackController controller) {
    if (!controller.isDisposed) controller.addListener(_handleChange);
  }

  void _read() {
    _part = widget.select(widget.controller.value);
    _isDisposed = widget.controller.isDisposed;
  }

  void _handleChange() {
    final part = widget.select(widget.controller.value);
    if (part == _part && widget.controller.isDisposed == _isDisposed) return;
    setState(_read);
  }
}
