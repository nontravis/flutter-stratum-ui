import 'dart:async' show unawaited;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';

/// Opens the media viewer on [item] on the story's own navigator, so it stays
/// under the toolbar settings.
VoidCallback openInStage(
  BuildContext context,
  MediaViewerItem item, {
  List<MediaViewerPreviewer> previewers = const [],
}) =>
    () => unawaited(
      showMediaViewer(
        context,
        items: [item],
        previewers: previewers,
        useRootNavigator: false,
      ),
    );
