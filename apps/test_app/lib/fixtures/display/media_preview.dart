import 'dart:convert';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import 'media_viewer.dart' show mediaFixturePixel;

/// The name of the pictures, which the page's preview reads as its button.
const mediaPreviewFixtureName = 'Tour';

/// The name of the button with the rich tooltip, and the tooltip's title.
const mediaPreviewFixtureHintLabel = 'Show hint';
const mediaPreviewFixtureHintTitle = 'New editor';

/// The name of the button with the popover, and the popover's title.
const mediaPreviewFixturePanelLabel = 'Show panel';
const mediaPreviewFixturePanelTitle = 'Product tour';

/// The side of the page's preview, in logical px.
const double _pageSide = 160;

/// Fixture for the way back from the viewer a media preview opens.
///
/// A page with a 160 px preview, button `Show hint`, whose rich tooltip titled
/// `New editor` holds a preview, and button `Show panel`, whose popover titled
/// `Product tour` holds another. Every preview reads `Open picture, Tour` and
/// keeps its default press.
///
/// The page has a navigator of its own, so the viewer opens on the root
/// navigator above the one that holds the tooltip and the popover.
class MediaPreviewFixture extends StatefulWidget {
  const MediaPreviewFixture({super.key});

  @override
  State<MediaPreviewFixture> createState() => _MediaPreviewFixtureState();
}

class _MediaPreviewFixtureState extends State<MediaPreviewFixture> {
  // MARK: - Properties

  final _picture = MemoryImage(base64Decode(mediaFixturePixel));

  // MARK: - Build

  @override
  Widget build(BuildContext context) => Navigator(
    onDidRemovePage: (_) {},
    pages: [MaterialPage<void>(child: Material(child: _page()))],
  );

  // MARK: - Private Methods

  Widget _page() => ColumnLayout(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _preview(width: _pageSide),
      StratumRichTooltipContainer(
        triggerLabel: mediaPreviewFixtureHintLabel,
        tooltip: StratumRichTooltip(
          title: mediaPreviewFixtureHintTitle,
          image: _preview(),
        ),
        child: StratumButton(
          label: mediaPreviewFixtureHintLabel,
          onPressed: () {},
        ),
      ),
      StratumPopoverContainer(
        triggerLabel: mediaPreviewFixturePanelLabel,
        popover: StratumPopover(
          title: mediaPreviewFixturePanelTitle,
          image: _preview(),
        ),
        child: StratumButton(
          label: mediaPreviewFixturePanelLabel,
          onPressed: () {},
        ),
      ),
    ],
  );

  StratumMediaPreview _preview({double? width}) => StratumMediaPreview(
    item: MediaViewerItem.image(
      _picture,
      semanticLabel: mediaPreviewFixtureName,
    ),
    semanticLabel: mediaPreviewFixtureName,
    customWidth: width,
  );
}
