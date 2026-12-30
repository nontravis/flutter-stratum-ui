import 'dart:async' show unawaited;
import 'dart:convert';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:stratum_ui_test_app/fixtures/control/media_player.dart';

/// The name of the page button that opens the viewer.
const mediaViewerFixtureOpenLabel = 'Open viewer';

/// The name of the page button that only counts, to tell page focus apart.
const mediaViewerFixturePageControlLabel = 'Page control';

/// The name of the page button that opens the viewer on files.
const mediaViewerFixtureOpenFilesLabel = 'Open files';

/// The name of the fake ready action, and the Toast its success shows.
const mediaViewerFixtureKeepLabel = 'Keep';
const mediaViewerFixtureKeptText = 'Kept';

/// The names of the two files: one draws its file mark, the other the card.
const mediaViewerFixtureMarkFile = 'clip.mp4';
const mediaViewerFixtureCardFile = 'backup.zip';

/// The name of the page button that opens the viewer on files it can show.
const mediaViewerFixtureOpenDocumentsLabel = 'Open documents';

/// The name of the page button that opens the viewer on clips it plays.
const mediaViewerFixtureOpenClipsLabel = 'Open clips';

/// The words of the text file, which its loader hands over after a wait.
const mediaViewerFixtureText = 'The boat leaves at nine';

/// A one-pixel PNG, so the media fixtures have pictures with no network or
/// asset.
const mediaFixturePixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEA'
    'X+XDSwAAAABJRU5ErkJggg==';

/// Fixture for the media viewer's modal name and focus trap, its file pages,
/// a text and a paged document, a ready action, and the delete prompt.
///
/// A page with button `Open viewer`, which opens the viewer on two images,
/// button `Page control` with text `page taps: <n>`, and button `Open files`,
/// which opens it on a video file's mark and a cannot-preview card, with the
/// actions `Keep`, which ends in the Toast `Kept`, and `Delete`, which asks
/// first. Button `Open documents` opens it on a text file that loads for a
/// moment and a document of two pages. Button `Open clips` opens it on a video
/// clip, a sound, and a picture, and plays them with [MediaViewerFixture]'s
/// factory, by default the ready one of the opt-in package. The open viewer is one modal route named `Media viewer`; the page's
/// nodes leave the accessibility tree while it is open, and Tab never reaches
/// them.
///
/// The page has a navigator of its own under a Toast host, so the viewer sits
/// under that host as a ready action needs.
class MediaViewerFixture extends StatefulWidget {
  const MediaViewerFixture({
    super.key,
    this.playbackFactory = const MediaFilePlaybackFactory(),
  });

  final MediaPlaybackFactory playbackFactory;

  @override
  State<MediaViewerFixture> createState() => _MediaViewerFixtureState();
}

class _MediaViewerFixtureState extends State<MediaViewerFixture> {
  // MARK: - Properties

  int _pageTaps = 0;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => StratumToastHost(
    child: Navigator(
      onDidRemovePage: (_) {},
      pages: [
        MaterialPage<void>(
          child: Material(child: Builder(builder: _page)),
        ),
      ],
    ),
  );

  // MARK: - Private Methods

  Widget _page(BuildContext context) {
    return ColumnLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FilledButton(
          onPressed: () => setState(() => _pageTaps++),
          child: const Text(mediaViewerFixturePageControlLabel),
        ),
        Text('page taps: $_pageTaps'),
        FilledButton(
          onPressed: () => _open(context),
          child: const Text(mediaViewerFixtureOpenLabel),
        ),
        FilledButton(
          onPressed: () => _openFiles(context),
          child: const Text(mediaViewerFixtureOpenFilesLabel),
        ),
        FilledButton(
          onPressed: () => _openDocuments(context),
          child: const Text(mediaViewerFixtureOpenDocumentsLabel),
        ),
        FilledButton(
          onPressed: () => _openClips(context),
          child: const Text(mediaViewerFixtureOpenClipsLabel),
        ),
      ],
    );
  }

  void _open(BuildContext context) {
    final bytes = base64Decode(mediaFixturePixel);
    unawaited(
      showMediaViewer(
        context,
        items: [
          MediaViewerItem.image(MemoryImage(bytes), semanticLabel: 'First'),
          MediaViewerItem.image(MemoryImage(bytes), semanticLabel: 'Second'),
        ],
        useRootNavigator: false,
      ),
    );
  }

  void _openFiles(BuildContext context) => unawaited(
    showMediaViewer(
      context,
      items: [
        for (final name in [
          mediaViewerFixtureMarkFile,
          mediaViewerFixtureCardFile,
        ])
          MediaViewerItem.file(MediaViewerFile.bytes(Uint8List(4), name: name)),
      ],
      actions: [
        const MediaViewerAction.ready(_KeepAction()),
        MediaViewerAction.ready(
          MediaViewerDeleteAction(onDelete: (_) async => true),
        ),
      ],
      useRootNavigator: false,
    ),
  );

  void _openClips(BuildContext context) {
    final picture = MemoryImage(base64Decode(mediaFixturePixel));
    unawaited(
      showMediaViewer(
        context,
        items: [
          MediaViewerItem.video(picture, source: mediaPlayerFixtureClip),
          MediaViewerItem.file(
            MediaViewerFile.bytes(Uint8List(4), name: 'tone.mp3'),
            source: mediaPlayerFixtureTone,
          ),
          MediaViewerItem.image(picture, semanticLabel: 'Last'),
        ],
        playbackFactory: widget.playbackFactory,
        useRootNavigator: false,
      ),
    );
  }

  void _openDocuments(BuildContext context) => unawaited(
    showMediaViewer(
      context,
      items: [
        MediaViewerItem.file(
          MediaViewerFile.load((_) async {
            // Well over the viewer's loading delay, so that the end of the
            // load is one the viewer tells.
            await Future<void>.delayed(const Duration(milliseconds: 900));
            return utf8.encode(mediaViewerFixtureText);
          }, name: 'notes.txt'),
        ),
        MediaViewerItem.file(
          MediaViewerFile.bytes(Uint8List(4), name: 'ticket.pdf'),
        ),
      ],
      previewers: const [_TwoPagePreviewer()],
      useRootNavigator: false,
    ),
  );
}

/// Shows any file as two blank pages, so the paged look needs no PDF engine.
class _TwoPagePreviewer extends MediaViewerPreviewer {
  const _TwoPagePreviewer();

  @override
  bool canPreview(MediaViewerPreviewKind kind) => true;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      request.pages(
        count: 2,
        aspectRatioOf: (_) => 1,
        pageBuilder: (_, _) => const ColoredBox(color: Color(0xFFFFFFFF)),
      );
}

/// A ready action that needs no plugin and always succeeds.
class _KeepAction extends MediaViewerReadyAction {
  const _KeepAction() : super(label: mediaViewerFixtureKeepLabel);

  @override
  MediaViewerReadyRole get role => MediaViewerReadyRole.share;

  @override
  IconData get icon => PhosphorIconsRegular.bookmarkSimple;

  @override
  String builtInLabel(StratumLabels labels) => mediaViewerFixtureKeepLabel;

  @override
  String successText(StratumLabels labels) => mediaViewerFixtureKeptText;

  @override
  bool canRun(MediaViewerItem item) => true;

  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) async =>
      const MediaViewerActionOutcome.done();
}
