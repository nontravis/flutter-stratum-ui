import 'dart:async' show Timer;
import 'dart:convert' show ByteConversionSink, Utf8Decoder, utf8;
import 'dart:math' as math;
import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_extents.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_hand_off.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager_rest.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The most bytes of a text file the text page shows.
const int kMediaViewerTextMaxBytes = 512 * 1024;

/// The bytes checked in one event-loop turn, so a frame can run between two.
const int kMediaViewerTextSliceBytes = 256 * 1024;

/// The most bytes of a text that shows at once, even while the viewer moves:
/// its first frame is short enough.
const int kMediaViewerTextInstantBytes = 32 * 1024;

/// The most UTF-16 units of text one block lays out; one more when a code point
/// crosses that length.
const int kMediaViewerTextBlockLength = 1000;

/// The most line ends in one block, so a run of blank lines makes no block far
/// taller than the rest.
const int kMediaViewerTextBlockLines = 50;

/// A loaded text file: a spinner while its bytes are checked, then its text,
/// the empty-file line, or the card for bytes that are not UTF-8.
///
/// The check reads the whole file once, a slice per event-loop turn, and stops
/// when the page leaves. The first frame of a text over
/// [kMediaViewerTextInstantBytes] is a long one, so it waits behind the spinner
/// until the pager rests and the viewer has opened. Give each file its own key.
class MediaViewerTextFile extends StatefulWidget {
  const new({
    super.key,
    required this.held,
    required this.fixedBuilder,
    required this.zoomedBuilder,
    required this.loadingBuilder,
    required this.cardBuilder,
    this.zoom,
    this.handOff,
    required this.onShown,
  });

  final MediaViewerHeldBytes held;

  /// Holds a child at 1x.
  final Widget Function(Widget child) fixedBuilder;

  /// Puts the text inside the zoom, which reads its scroll controller.
  final Widget Function(Widget child, ScrollController scroll) zoomedBuilder;

  /// Draws the spinner of a text that is not ready to show.
  final Widget Function() loadingBuilder;

  /// Runs once the text, or the empty-file line, first shows.
  final VoidCallback onShown;

  /// Draws the cannot-preview card.
  final Widget Function() cardBuilder;

  /// The zoom around the page; null on a page that is not in view.
  final MediaViewerZoomController? zoom;

  /// The viewer's swipe, which a sideways drag on the text goes to.
  final MediaViewerHandOff? handOff;

  @override
  State<MediaViewerTextFile> createState() => _MediaViewerTextFileState();
}

class _MediaViewerTextFileState extends State<MediaViewerTextFile> {
  final _scroll = ScrollController();

  /// Stands in for the chrome of a page shown outside a viewer.
  final _noChrome = MediaViewerChromeExtents();

  /// Runs the check's next slice; null while none is due.
  Timer? _nextSlice;

  /// Waits for the viewer to rest once the check has passed.
  MediaViewerRestWait? _restWait;

  /// Whether the spinner still stands in for the text.
  bool _isPending = true;

  /// The file's text; null while it is pending, and when it is not UTF-8.
  _TextContent? _content;

  @override
  void initState() {
    super.initState();
    final bytes = widget.held.bytes;
    if (bytes == null) return;
    final check = const Utf8Decoder().startChunkedConversion(_DiscardSink());
    _checkFrom(0, bytes, check);
  }

  /// Checks the slice of [bytes] at [start], then the next in a later turn.
  void _checkFrom(int start, Uint8List bytes, ByteConversionSink check) {
    _nextSlice = null;
    final end = math.min(start + kMediaViewerTextSliceBytes, bytes.length);
    try {
      check.addSlice(bytes, start, end, false);
      if (end == bytes.length) check.close();
    } on FormatException {
      _show(null);
      return;
    }
    if (end < bytes.length) {
      _nextSlice = Timer(Duration.zero, () => _checkFrom(end, bytes, check));
    } else if (end <= kMediaViewerTextInstantBytes || _isResting()) {
      _show(bytes);
    } else {
      _restWait = MediaViewerRestWait(context, _isResting, () => _show(bytes));
    }
  }

  bool _isResting() =>
      MediaViewerRoute.isOpenedOf(context).value &&
      isMediaViewerPagerResting(context);

  /// Shows the text of [bytes], or the card for null.
  void _show(Uint8List? bytes) {
    setState(() {
      _isPending = false;
      if (bytes != null) _content = _TextContent.of(bytes);
    });
    if (bytes == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onShown();
    });
  }

  @override
  void dispose() {
    _nextSlice?.cancel();
    _restWait?.cancel();
    _scroll.dispose();
    _noChrome.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.held.bytes == null) {
      return widget.fixedBuilder(const SizedBox.shrink());
    }
    if (_isPending) {
      return widget.fixedBuilder(widget.loadingBuilder());
    }
    final content = _content;
    if (content == null) return widget.fixedBuilder(widget.cardBuilder());
    // The viewer words both lines, the app's own text winning.
    final viewer = context.findAncestorStateOfType<MediaViewerState>();
    final labels = builtInLabelsOf(context);
    if (content.blocks.isEmpty) {
      return widget.fixedBuilder(
        _EmptyText(viewer?.emptyFileLabel ?? labels.mediaViewerEmptyFile),
      );
    }
    final chrome = viewer?.chromeExtents ?? _noChrome;
    final line = StratumTextStyle.body.s14.darkTheme.colorPrimary.build(
      context,
    );
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(line.fontSize ?? 0) *
        (line.height ?? 1);
    return MediaViewerScrollbar(
      controller: _scroll,
      insets: chrome,
      // The line the chrome cuts, and one whole line to go on from.
      overlap: lineHeight * 2,
      zoom: widget.zoom,
      child: widget.zoomedBuilder(
        MediaViewerTextPage(
          blocks: content.blocks,
          tooLongLabel: content.isCut
              ? viewer?.tooLongLabel ?? labels.mediaViewerTooLong
              : null,
          scroll: _scroll,
          chrome: chrome,
          zoom: widget.zoom,
          handOff: widget.handOff,
          onTap: viewer?.tapItem,
          onMultiClick: viewer?.dropItemTap,
        ),
        _scroll,
      ),
    );
  }
}

/// What the check made of a file's bytes; it never leaves this page.
class _TextContent {
  const new({required this.blocks, required this.isCut});

  /// The text of [bytes], valid UTF-8, up to the last whole character under
  /// the cap.
  factory of(Uint8List bytes) {
    final isCut = bytes.length > kMediaViewerTextMaxBytes;
    var end = isCut ? kMediaViewerTextMaxBytes : bytes.length;
    // A continuation byte at the cut belongs to a character past it.
    while (isCut && end > 0 && bytes[end] & 0xC0 == 0x80) {
      end--;
    }
    final text = utf8.decode(Uint8List.sublistView(bytes, 0, end));
    // The replace copies the text, which most files need not pay for.
    final lines = text.contains('\r')
        ? text.replaceAll(_carriageReturn, '\n')
        : text;
    return _TextContent(blocks: mediaViewerTextBlocks(lines), isCut: isCut);
  }

  /// The text in pieces that lay out alone; one that ends a line keeps its
  /// line end, and one cut inside a long line has none.
  final List<MediaViewerTextBlock> blocks;

  /// Whether the file goes on past the cap.
  final bool isCut;
}

/// Splits [text], whose line ends are line feeds, into the blocks that lay out
/// alone, each of lines that read in one direction.
@visibleForTesting
List<MediaViewerTextBlock> mediaViewerTextBlocks(String text) {
  final blocks = <MediaViewerTextBlock>[];
  final isMixed = Bidi.hasAnyRtl(text);
  var start = 0;
  // The direction of the paragraph a cut splits, for every block of it.
  TextDirection? paragraph;
  while (start < text.length) {
    var end = _blockEnd(text, start);
    final isInParagraph = start > 0 && text.codeUnitAt(start - 1) != _lineFeed;
    if (!isInParagraph) {
      final isCut = end < text.length && text.codeUnitAt(end - 1) != _lineFeed;
      paragraph = isCut ? _paragraphDirection(text, start) : null;
    }
    if (isInParagraph && paragraph == null) {
      // A cut paragraph with no letter takes none from the lines after it.
      final feed = text.substring(start, end).indexOf('\n');
      if (feed >= 0) end = start + feed + 1;
    } else if (isMixed) {
      end = _directionEnd(text, start, end, paragraph);
    }
    blocks.add(
      MediaViewerTextBlock(
        text.substring(start, end),
        paragraphDirection: paragraph,
      ),
    );
    start = end;
  }
  return blocks;
}

/// The direction of the first letter in the paragraph at [start]; null when it
/// has none.
TextDirection? _paragraphDirection(String text, int start) {
  final feed = text.indexOf('\n', start);
  return MediaViewerTextPage.directionOf(
    text.substring(start, feed < 0 ? text.length : feed),
  );
}

/// The end of the block at [start]: past the last line end in reach, else
/// before the character that reaches the limit.
int _blockEnd(String text, int start) {
  var limit = start + kMediaViewerTextBlockLength;
  final lastLine = _lastLineEnd(text, start, math.min(limit, text.length));
  if (lastLine != null) return lastLine;
  if (limit >= text.length) return text.length;
  if (_isHighSurrogate(text.codeUnitAt(limit - 1))) limit++;
  final window = text.substring(start, limit);
  final lineEnd = window.lastIndexOf('\n');
  if (lineEnd >= 0) return start + lineEnd + 1;
  final before = CharacterRange.at(
    window,
    window.length - 1,
  ).stringBeforeLength;
  if (before > 0) return start + before;
  // No written character is this long. Laid out whole, a crafted run of
  // combining marks stalls the app, so it is cut between two code points.
  return limit;
}

/// Past the last line end a block at [start] may hold; null when fewer lie
/// before [end].
int? _lastLineEnd(String text, int start, int end) {
  var lines = 0;
  for (var at = start; at < end; at++) {
    if (text.codeUnitAt(at) != _lineFeed) continue;
    if (++lines == kMediaViewerTextBlockLines) return at + 1;
  }
  return null;
}

const int _lineFeed = 0x0A;

/// Where the first line between [start] and [end] begins that reads against the
/// lines before it, else [end]; a line with no letter goes with the others.
/// The first line reads as [paragraph] when a cut splits its paragraph.
int _directionEnd(String text, int start, int end, TextDirection? paragraph) {
  TextDirection? direction;
  var line = start;
  while (line < end) {
    final feed = text.substring(line, end).indexOf('\n');
    final next = feed < 0 ? end : line + feed + 1;
    final own =
        (line == start ? paragraph : null) ??
        MediaViewerTextPage.directionOf(text.substring(line, next));
    if (direction != null && own != null && own != direction) return line;
    direction ??= own;
    line = next;
  }
  return end;
}

bool _isHighSurrogate(int unit) => unit & 0xFC00 == 0xD800;

/// A Windows line end, or an old Mac one.
final _carriageReturn = RegExp('\r\n?');

/// The empty-file line on the text page's ground.
class _EmptyText extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: ThemeMode.dark);
    return ContainerLayout(
      style: WidgetStyle(
        backgroundColor: theme.color.background.defaults.normal,
      ),
      child: Center(
        child: Semantics(
          container: true,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: StratumTextStyle.body.s14.darkTheme.colorSecondary.build(
              context,
            ),
          ),
        ),
      ),
    );
  }
}

class _DiscardSink implements Sink<String> {
  @override
  void add(String data) {}

  @override
  void close() {}
}
