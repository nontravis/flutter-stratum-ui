import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_pictures.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The share of its tile's height a file mark takes.
const double _markShare = 0.75;

/// The thumbnail of a file item with no cover: its small picture once there is
/// one, else its [preview], else its file mark.
///
/// A picture that arrives fades in over what stood there, and shows at once
/// under reduced motion; one there from the start shows alone.
class MediaViewerStripFile extends StatefulWidget {
  const new({
    super.key,
    required this.item,
    required this.pictures,
    required this.height,
    required this.preview,
    required this.onAspect,
  });

  /// A file item with no picture of its own.
  final MediaViewerItem item;

  /// Makes the picture, and keeps it when this widget goes.
  final MediaViewerStripPictures pictures;

  /// The height of the thumbnail.
  final double height;

  /// The item's preview, sized for the thumbnail; null for none.
  final ImageProvider? preview;

  /// Called with the picture's aspect once it is known.
  final ValueChanged<double> onAspect;

  @override
  State<MediaViewerStripFile> createState() => _MediaViewerStripFileState();
}

class _MediaViewerStripFileState extends State<MediaViewerStripFile>
    with SingleTickerProviderStateMixin {
  late final ValueListenable<ui.Image?> _picture = widget.pictures.pictureOf(
    widget.item,
  );
  late final AnimationController _fade;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(
      vsync: this,
      value: _picture.value == null ? 0 : 1,
    )..addStatusListener((_) => setState(() {}));
    _picture.addListener(_onPicture);
    widget.pictures.want(widget.item);
    _tellAspect();
  }

  @override
  void dispose() {
    _picture.removeListener(_onPicture);
    widget.pictures.unwant(widget.item);
    _fade.dispose();
    super.dispose();
  }

  void _onPicture() {
    setState(() {});
    if (_picture.value == null) return;
    _tellAspect();
    _fade
      ..duration = loadingFillDuration(
        context,
        StratumTheme.of(context).animation,
      )
      ..forward();
  }

  void _tellAspect() {
    final picture = _picture.value;
    if (picture != null) widget.onAspect(picture.width / picture.height);
  }

  @override
  Widget build(BuildContext context) {
    final picture = _picture.value;
    return StackLayout(
      fit: StackFit.expand,
      children: [
        if (picture == null || !_fade.isCompleted) _standIn(context),
        if (picture != null)
          FadeTransition(
            opacity: _fade.drive(
              CurveTween(
                curve: curveOf(StratumTheme.of(context).animation.normal),
              ),
            ),
            child: RawImage(
              image: picture,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
      ],
    );
  }

  Widget _standIn(BuildContext context) {
    final preview = widget.preview;
    if (preview == null) return _mark(context);
    return Image(
      image: preview,
      fit: BoxFit.cover,
      errorBuilder: (context, _, _) => _mark(context),
    );
  }

  /// The mark on a tile that fills the thumbnail, so the current one widens
  /// with it.
  Widget _mark(BuildContext context) {
    final file = widget.item.file;
    return ContainerLayout(
      style: WidgetStyle(
        backgroundColor: StratumTheme.of(context).color.background.muted.gray,
      ),
      child: file == null
          ? null
          : Center(
              child: MediaViewerFileMark(
                file: file,
                size: widget.height * _markShare,
              ),
            ),
    );
  }
}
