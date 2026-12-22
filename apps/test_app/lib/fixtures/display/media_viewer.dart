import 'dart:convert';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name of the page button that opens the viewer.
const mediaViewerFixtureOpenLabel = 'Open viewer';

/// The name of the page button that only counts, to tell page focus apart.
const mediaViewerFixturePageControlLabel = 'Page control';

/// A one-pixel PNG, so the viewer has pictures with no network or asset.
const _pixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEA'
    'gnr4tQAAAABJRU5ErkJggg==';

/// Fixture for the media viewer's modal name and focus trap.
///
/// A page with button `Open viewer`, which opens the viewer on two images, and
/// button `Page control` with text `page taps: <n>`. The open viewer is one
/// modal route named `Media viewer`; the page's nodes leave the accessibility
/// tree while it is open, and Tab never reaches them.
class MediaViewerFixture extends StatefulWidget {
  const MediaViewerFixture({super.key});

  @override
  State<MediaViewerFixture> createState() => _MediaViewerFixtureState();
}

class _MediaViewerFixtureState extends State<MediaViewerFixture> {
  // MARK: - Properties

  int _pageTaps = 0;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    return ColumnLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FilledButton(
          onPressed: () => setState(() => _pageTaps++),
          child: const Text(mediaViewerFixturePageControlLabel),
        ),
        Text('page taps: $_pageTaps'),
        FilledButton(
          onPressed: _open,
          child: const Text(mediaViewerFixtureOpenLabel),
        ),
      ],
    );
  }

  // MARK: - Private Methods

  void _open() {
    final bytes = base64Decode(_pixel);
    showMediaViewer(
      context,
      items: [
        MediaViewerItem.image(MemoryImage(bytes), semanticLabel: 'First'),
        MediaViewerItem.image(MemoryImage(bytes), semanticLabel: 'Second'),
      ],
    );
  }
}
