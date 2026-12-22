import 'dart:math' as math;

import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The smallest side of a card button's tap target, in logical px.
const double _minTarget = 44;

const String _svgMime = 'image/svg+xml';

/// The card a file page shows when no preview applies: the file's kind mark,
/// name, and size centered, with the "Cannot preview" line under them.
///
/// The name, the size, and both lines wrap, so nothing overflows at a large
/// text scale; the mark keeps its size. When the load failed, the failure's
/// [error] shows as a line after the card, with a Retry button when
/// [onRetry] is set. Each button keeps the viewer's chrome target, the
/// platform's minimum when that is larger. Reads every dark-theme token.
class MediaViewerCannotPreview extends StatelessWidget {
  const new({
    super.key,
    required this.file,
    this.error,
    this.onRetry,
    this.cannotPreviewLabel,
    this.retryLabel,
  });

  /// The file the card names.
  final MediaViewerFile file;

  /// Why the load failed; null shows no error line.
  final Object? error;

  /// Runs when Retry is pressed; null shows no Retry button.
  final VoidCallback? onRetry;

  /// The line under the mark; null reads the built-in text.
  final String? cannotPreviewLabel;

  /// The Retry button's text; null reads the built-in text.
  final String? retryLabel;

  static double get _target =>
      math.max(_minTarget, TapTargetSize.currentMinimum.width);

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final error = this.error;
    final onRetry = this.onRetry;
    final line = StratumTextStyle.body.s14.darkTheme;
    return Center(
      child: SingleChildScrollView(
        child: Padding(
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
                  cannotPreviewLabel ?? labels.mediaViewerCannotPreview,
                  textAlign: TextAlign.center,
                  style: line.colorPrimary.build(context),
                ),
                if (error != null)
                  Text(
                    '$error',
                    textAlign: TextAlign.center,
                    style: line.colorSecondary.build(context),
                  ),
                if (onRetry != null)
                  MergeSemantics(
                    child: TapTargetPadding(
                      minSize: Size.square(_target),
                      child: StratumButton(
                        label: retryLabel ?? labels.retryLabel,
                        themeMode: ThemeMode.dark,
                        onPressed: onRetry,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The mark beside the name and the size, as one node that reads "name,
  /// kind, size". The name and the size wrap; the mark keeps its size.
  Widget _fileRow(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
  ) {
    final metrics = StratumFileMetrics.of(WidgetSize.large);
    final format = fileFormatOf(file.name);
    final kind = _kindOf(file);
    final details = _sizeText(_sizeOf(file));
    return RowLayout(
      semantics: SemanticsProperties(
        label: [
          file.name,
          fileKindWord(format, kind, labels),
          ?details,
        ].join(', '),
      ),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: theme.space.sm,
      children: [
        ExcludeSemantics(
          child: FileMark(
            format: format,
            kind: kind,
            markWidth: metrics.markWidth,
            markHeight: metrics.markHeight,
          ),
        ),
        Flexible(
          child: ExcludeSemantics(
            child: ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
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

  /// The glyph family of the file's preview kind, for a name whose extension
  /// has no mark of its own.
  static StratumFileKind _kindOf(MediaViewerFile file) {
    if (_isSvgMime(file.mimeType)) return StratumFileKind.vector;
    return switch (previewKindOf(file)) {
      MediaViewerPreviewKind.image => StratumFileKind.bitmap,
      MediaViewerPreviewKind.video => StratumFileKind.video,
      MediaViewerPreviewKind.audio => StratumFileKind.music,
      MediaViewerPreviewKind.pdf ||
      MediaViewerPreviewKind.text => StratumFileKind.docs,
      MediaViewerPreviewKind.none => StratumFileKind.other,
    };
  }

  static bool _isSvgMime(String? mimeType) =>
      mimeType?.split(';').first.trim().toLowerCase() == _svgMime;

  /// The size the file declares, else the length of bytes it holds.
  static int? _sizeOf(MediaViewerFile file) =>
      file.byteSize ??
      switch (file) {
        MediaViewerBytesFile(:final bytes) => bytes.length,
        _ => null,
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
