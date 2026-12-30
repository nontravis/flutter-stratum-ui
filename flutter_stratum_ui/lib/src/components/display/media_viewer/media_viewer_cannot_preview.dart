import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/file_name.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The smallest side of a card button's tap target, in logical px.
const double _minTarget = 44;

/// [button] with its tap target grown to the viewer's floor, or the platform's
/// minimum when that is larger, read as one node of that size.
Widget _withTarget(Widget button) => MergeSemantics(
  child: TapTargetPadding(
    minSize: Size.square(
      math.max(_minTarget, TapTargetSize.currentMinimum.width),
    ),
    child: button,
  ),
);

/// The card a file page shows when no preview applies: the file's kind mark,
/// name, and size centered, with the "Cannot preview" line under them.
///
/// The name, the size, and both lines wrap, so nothing overflows at a large
/// text scale; the mark keeps its size. A file that arrived and could not be
/// opened adds a line, and a load that failed shows its own line alone, never
/// the thrown text, which may hold a token, a web address, or a path.
/// [openWith] follows the lines, then a Retry button when [onRetry] is
/// set. Each button keeps the viewer's chrome target, the platform's minimum
/// when that is larger. Reads every dark-theme token.
class MediaViewerCannotPreview extends StatelessWidget {
  const new({
    super.key,
    required this.file,
    this.loadedSize,
    this.hasFailed = false,
    this.openWith,
    this.cannotPreviewLabel,
    this.retryLabel,
    this.fileFailedLabel,
    this.loadFailedLabel,
    this.wrapMark,
    this.onRetry,
  });

  /// The file the card names.
  final MediaViewerFile file;

  /// The byte count a load of [file] told, shown when the file names none.
  final int? loadedSize;

  /// Whether the file arrived and could not be opened, which adds a line.
  final bool hasFailed;

  /// The Open with button; null shows none.
  final Widget? openWith;

  /// Loads a file again after its load failed, which the card then says in
  /// place of its other lines; null shows no Retry button.
  final VoidCallback? onRetry;

  /// The line under the mark; null reads the built-in text.
  final String? cannotPreviewLabel;

  /// The Retry button's text; null reads the built-in text.
  final String? retryLabel;

  /// The line of a file that could not be opened; null reads the built-in
  /// text.
  final String? fileFailedLabel;

  /// The line of a failed load; null reads the built-in text.
  final String? loadFailedLabel;

  /// Wraps the file mark, such as in the shared element a flight lands on.
  final Widget Function(Widget mark)? wrapMark;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final onRetry = this.onRetry;
    final line = StratumTextStyle.body.s14.darkTheme;
    return Padding(
      padding: EdgeInsets.all(theme.space.lg),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: theme.layouts.maxWidthRead),
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: theme.space.md,
          children: [
            _fileRow(context, theme, labels),
            Text(
              onRetry == null
                  ? cannotPreviewLabel ?? labels.mediaViewerCannotPreview
                  : loadFailedLabel ?? labels.mediaViewerLoadFailed,
              textAlign: TextAlign.center,
              style: line.colorPrimary.build(context),
            ),
            if (hasFailed)
              Text(
                fileFailedLabel ?? labels.mediaViewerFileFailed,
                textAlign: TextAlign.center,
                style: line.colorSecondary.build(context),
              ),
            ?openWith,
            if (onRetry != null)
              _withTarget(
                StratumButton(
                  label: retryLabel ?? labels.retryLabel,
                  themeMode: ThemeMode.dark,
                  onPressed: onRetry,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The mark beside the name and the size, as one node that reads "name,
  /// kind, size". The name and the size wrap; the mark keeps its size. A name
  /// with nothing to show gives way to the kind.
  Widget _fileRow(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
  ) {
    final metrics = StratumFileMetrics.of(WidgetSize.large);
    final format = fileFormatOf(file.name);
    final kind = mediaViewerMarkKindOf(file);
    final mark = MediaViewerFileMark(
      file: file,
      size: metrics.markHeight,
      tile: Size(metrics.markWidth, metrics.markHeight),
    );
    final details = _sizeText(_size);
    final name = shownFileName(file.name);
    final kindWord = fileKindWord(format, kind, labels);
    return RowLayout(
      semantics: SemanticsProperties(
        label: [if (name.isNotEmpty) name, kindWord, ?details].join(', '),
      ),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: theme.space.sm,
      children: [
        ExcludeSemantics(child: wrapMark?.call(mark) ?? mark),
        Flexible(
          child: ExcludeSemantics(
            child: ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? kindWord : name,
                  style: StratumTextStyle.body.s14.darkTheme.colorPrimary.build(
                    context,
                  ),
                ),
                if (details != null)
                  Text(
                    details,
                    style: StratumTextStyle.body.s12.darkTheme.colorSecondary
                        .build(context),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The size the file declares, else the length of bytes it holds, else what
  /// a load told.
  int? get _size =>
      file.byteSize ??
      switch (file) {
        MediaViewerBytesFile(:final bytes) => bytes.length,
        _ => loadedSize,
      };

  /// [size] as `512 B`, `1.5 KB`, `2 MB`, or `3.2 GB`; null for no size.
  static String? _sizeText(int? size) {
    if (size == null) return null;
    const units = ['B', 'KB', 'MB', 'GB'];
    var value = size.toDouble();
    var unit = 0;
    while (value >= 1000 && unit < units.length - 1) {
      value /= 1000;
      unit++;
    }
    final text = unit == 0 ? '$size' : value.toStringAsFixed(1);
    return '${text.replaceFirst(RegExp(r'\.0$'), '')} ${units[unit]}';
  }
}

/// The page's button for the viewer's Open with action, the same run as the
/// button on the top bar: a press on either shows both busy.
class MediaViewerOpenWithButton extends StatelessWidget {
  const new({
    super.key,
    required this.viewer,
    required this.action,
    required this.item,
  });

  /// The button for [item] on the page at [context]; null when the viewer lists
  /// no such action for it.
  static Widget? of(BuildContext context, MediaViewerItem item) {
    final viewer = context.findAncestorStateOfType<MediaViewerState>();
    final action = viewer?.openWithFor(item);
    if (viewer == null || action == null) return null;
    return MediaViewerOpenWithButton(
      viewer: viewer,
      action: action,
      item: item,
    );
  }

  /// The viewer that lists [action] and runs it.
  final MediaViewerState viewer;

  /// The Open with action.
  final MediaViewerReadyAction action;

  /// The item whose file opens.
  final MediaViewerItem item;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewer.runner,
    builder: (context, _) => _withTarget(
      StratumButton(
        label: readyActionName(
          action,
          builtInLabelsOf(context),
          openWithLabel: viewer.widget.openWithLabel,
        ),
        leadingIcon: PhosphorIconsRegular.arrowSquareOut,
        loading: viewer.runner.isRunning(action),
        themeMode: ThemeMode.dark,
        onPressed: () =>
            unawaited(viewer.runReady(action, item, _rectOf(context))),
      ),
    ),
  );

  /// The window rect of the button [context] builds, with its tap target.
  static Rect _rectOf(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
