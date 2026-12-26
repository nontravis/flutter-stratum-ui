import 'package:material_ui/material_ui.dart' hide Badge;

/// Follows the load of [picture], which what [builder] builds reports to the
/// state it is handed, and builds again as the load starts and ends.
class MediaViewerPictureWait extends StatefulWidget {
  const new({
    super.key,
    required this.picture,
    required this.hasPreview,
    required this.isScrubbing,
    required this.builder,
  });

  /// The picture on its way; a new one starts a new wait.
  final ImageProvider? picture;

  /// Whether a preview stands in for the picture unless it does not decode.
  final bool hasPreview;

  /// Whether the strip scrubs past the page, which loads nothing then.
  final bool isScrubbing;

  final Widget Function(BuildContext context, MediaViewerPictureWaitState wait)
  builder;

  @override
  State<MediaViewerPictureWait> createState() => MediaViewerPictureWaitState();
}

class MediaViewerPictureWaitState extends State<MediaViewerPictureWait> {
  bool _isLoading = false;

  /// Whether the picture has arrived or failed, after which what stood in for
  /// it may still build under its fade.
  bool _hasEnded = false;
  bool _hasPreviewFailed = false;
  bool _hasThumbnail = false;

  /// Whether the picture is on its way.
  bool get isLoading => _isLoading;

  /// Whether something stands in for the picture, or may still decode to.
  bool get isPreviewed =>
      _hasThumbnail || (widget.hasPreview && !_hasPreviewFailed);

  /// Tells that the picture has nothing to draw yet.
  void onLoading() {
    if (_hasEnded || _isLoading) return;
    _isLoading = true;
    _rebuildAfterFrame();
  }

  /// Tells that the picture has drawn or failed.
  void onEnded() {
    if (_hasEnded) return;
    _hasEnded = true;
    if (!_isLoading) return;
    _isLoading = false;
    _rebuildAfterFrame();
  }

  /// Tells that the preview does not decode.
  void onPreviewFailed() {
    if (_hasPreviewFailed) return;
    _hasPreviewFailed = true;
    _rebuildAfterFrame();
  }

  /// Tells that the picture's own thumbnail stands in for it.
  void onThumbnailDrawn() {
    if (_hasThumbnail) return;
    _hasThumbnail = true;
    _rebuildAfterFrame();
  }

  /// The reports come from inside a build.
  void _rebuildAfterFrame() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });

  @override
  void didUpdateWidget(MediaViewerPictureWait oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isNew = oldWidget.picture != widget.picture;
    if (isNew) _hasPreviewFailed = false;
    if (!isNew && !widget.isScrubbing) return;
    _isLoading = false;
    _hasEnded = false;
    _hasThumbnail = false;
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, this);
}
