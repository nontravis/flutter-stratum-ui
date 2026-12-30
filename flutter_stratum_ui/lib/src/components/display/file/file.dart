import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/file_name.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_page_shape.dart';
import 'package:flutter_stratum_ui/src/components/display/file/middle_ellipsis_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The width of the loading bars at the large step, in logical px.
const double _largeBarsWidth = 137;

/// The width of the loading bars at the small step, in logical px.
const double _smallBarsWidth = 50;

/// Shows a file as a mark beside its name.
///
/// Also called: File Chip, Attachment.
///
/// A file name can hold characters nobody sees and marks that turn the text
/// around, which make a program look like a picture. The row shows, reads, and
/// marks [name] without them, with a line break or a run of spaces as one
/// space, and a very long name loses its middle. When nothing visible is left,
/// the row shows the kind word in the name's place.
///
/// The mark follows the extension of that cleaned name, read after its last dot
/// and compared without case: a known extension, such as `pdf`, shows that
/// format's label in the format's color. Any other name, including one with
/// no extension or a trailing dot, shows the glyph of [kind], or the plain
/// file glyph when [kind] is null.
///
/// At the small [size] steps the mark is the glyph of the file's kind, with
/// no tile, and the name takes the small text; a known format shows the
/// glyph of its kind.
///
/// A name too long for its row shortens in the middle on one line and keeps
/// its extension. [style] has no effect at the small steps, which draw the
/// glyph only.
///
/// [customHeight] is the height in logical px of the mark, the tile's tall
/// side; the width keeps the ratio of the step's mark. It picks the size step
/// that sets the text and the form, and it sets no width: an app-wide width
/// still applies. Null draws the step's mark.
///
/// While [loading], shows a skeleton of the mark and the name at the same
/// size on one shared shimmer, then fades to the file on the theme's normal
/// motion; reduced motion swaps them at once and stops the shimmer.
///
/// ## Use when
///
/// - Listing an attachment or a download by its name
///
/// ## Don't use when
///
/// - The file is an image the user should see; use the image instead
///
/// ## Accessibility
///
/// - Reads as one node, "name, kind word, details", with the whole cleaned
///   name even when a narrow row shortens it in the middle; with no name left,
///   "kind word, details". The kind word is built in, in English and Thai, and
///   the mark is hidden from the screen reader
/// - Reads [loadingLabel], else the built-in loading label, while [loading]
/// - With [onPressed], reads as one button, takes focus, and activates on tap,
///   Enter, and Space; the platform's tap-target size sets the target, so the
///   hit area grows past a small row that draws smaller. Without it, and
///   while [loading], takes no focus and no tap
class StratumFile extends StratumStatefulWidget {
  const new({
    super.key,
    required this.name,
    this.loadingLabel,
    this.details,
    this.kind,
    this.kindLabel,
    this.semanticsLabel,
    this.style = StratumFileStyle.outline,
    super.size,
    super.customHeight,
    super.loading,
    this.onPressed,
    this.customStyle,
    this.metrics,
  });

  /// The file name shown beside the mark, such as `budget.xlsx`, shown and read
  /// without its hidden and text-direction characters.
  final String name;

  /// What a screen reader reads while [loading]; null or blank reads the
  /// built-in loading label.
  final String? loadingLabel;

  /// The glyph shown when the extension of [name] has no mark of its own;
  /// null shows the plain file glyph.
  final StratumFileKind? kind;

  /// The kind word a screen reader reads after the name, such as `contract`,
  /// and the row shows when the name has nothing visible; null reads the
  /// built-in word of the file's format or [kind].
  final String? kindLabel;

  /// What a screen reader reads for the whole row; null or blank reads the
  /// name, the kind word, and [details] joined by commas.
  final String? semanticsLabel;

  /// Called when the whole row is pressed; null leaves the row inert, with no
  /// button role and no focus stop.
  final VoidCallback? onPressed;

  /// The line under the name, such as `2.4 MB · 3 May`, shown as given and
  /// wrapped at a large text scale; null or blank hides it. The caller
  /// formats any size or date.
  final String? details;

  /// How the mark is drawn: an outlined, a tinted, or a filled tile. The
  /// outlined one is white in every theme.
  final StratumFileStyle style;

  /// The lengths of the mark; null takes [StratumFileMetrics.of] the
  /// resolved size. When set, it replaces the values of the step
  /// [customHeight] picks, and [customHeight] then sets the side it draws.
  final StratumFileMetrics? metrics;

  /// The row's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  State<StratumFile> createState() => _StratumFileState();
}

class _StratumFileState extends State<StratumFile> {
  /// Whether the row holds the focus now.
  bool _rowHasFocus = false;

  /// Whether the row held the focus when loading began, so the row takes it
  /// back when loading ends.
  bool _restoreFocus = false;

  @override
  void didUpdateWidget(StratumFile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.loading && widget.loading) _restoreFocus = _rowHasFocus;
    if (oldWidget.loading && !widget.loading && _restoreFocus) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _restoreFocus = false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.theme.animation.normal;
    return AnimatedSwitcher(
      duration: context.reducesMotion
          ? Duration.zero
          : motion.duration ?? Duration.zero,
      switchInCurve: Curves.easeInOutSine,
      switchOutCurve: Curves.easeInOutSine,
      layoutBuilder: _startAligned,
      child: widget.loading ? _loadingForm(context) : _content(context),
    );
  }

  /// Stacks the fading forms on the start edge, so a row keeps its place in a
  /// tight or stretching parent and in right-to-left text. A fading form is
  /// inert: it takes no tap and no focus while it leaves.
  static Widget _startAligned(Widget? current, List<Widget> previous) => Stack(
    alignment: AlignmentDirectional.centerStart,
    children: [
      for (final form in previous)
        IgnorePointer(
          key: form.key,
          child: ExcludeFocus(child: form),
        ),
      ?current,
    ],
  );

  /// The two steps Figma draws, smallest first.
  static const List<WidgetSize> _steps = [WidgetSize.small, WidgetSize.large];

  /// The mark's lengths: the picked step's, or the instance `metrics`, then
  /// scaled to `customHeight` with the same width-to-height ratio.
  ///
  /// The step is picked by the tile's tall side, `markHeight`, the larger
  /// side of the mark.
  StratumFileMetrics _metricsOf(BuildContext context) {
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumFileMetrics.of(step).markHeight,
      steps: _steps,
    );
    final step = widget.metrics ?? StratumFileMetrics.of(fit.step);
    final side = fit.height;
    if (side == null) return step;
    return step.copyWith(
      markWidth: side * step.markWidth / step.markHeight,
      markHeight: side,
    );
  }

  Widget _loadingForm(BuildContext context) {
    final theme = StratumTheme.of(context);
    final step = _metricsOf(context);
    final isSmall = step.isGlyphOnly;
    return Semantics(
      key: const ValueKey('loading'),
      container: true,
      excludeSemantics: true,
      label: _isBlank(widget.loadingLabel)
          ? builtInLabelsOf(context).loadingLabel
          : widget.loadingLabel,
      child: StratumSkeleton(
        child: RowLayout(
          style: widget.resolveStyle(
            context,
            const WidgetStyle(),
            widget.customStyle,
          ),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: isSmall ? theme.space.xs3 : theme.space.sm,
          children: [
            ContainerLayout(
              style: WidgetStyle(
                width: step.markWidth,
                height: step.markHeight,
              ),
              child: isSmall
                  ? const StratumSquareSkeleton()
                  : ClipPath(
                      clipper: FilePageClipper(
                        cut: step.markHeight * filePageCutShare,
                        radius: theme.radius.xs2,
                      ),
                      child: const StratumSquareSkeleton(),
                    ),
            ),
            Flexible(
              child: ContainerLayout(
                style: WidgetStyle(
                  width: isSmall ? _smallBarsWidth : _largeBarsWidth,
                ),
                child: ColumnLayout(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StratumTextSkeleton(
                      fontSize: isSmall ? FontSize.s12 : FontSize.s14,
                      length: StratumTextSkeletonLength.fourFifths,
                    ),
                    const StratumTextSkeleton(
                      fontSize: FontSize.s12,
                      length: StratumTextSkeletonLength.half,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _isBlank(String? text) => text == null || text.trim().isEmpty;

  /// The whole-row label: [StratumFile.semanticsLabel] when it holds text,
  /// else the name, the kind word, and the details, each when it holds text.
  String _rowLabel(String name, String kindWord, String? details) {
    final given = widget.semanticsLabel;
    if (!_isBlank(given)) return given!;
    return [
      if (name.isNotEmpty) name,
      kindWord,
      if (!_isBlank(details)) details!,
    ].join(', ');
  }

  Widget _content(BuildContext context) {
    final theme = StratumTheme.of(context);
    final step = _metricsOf(context);
    final isSmall = step.isGlyphOnly;
    final text = isSmall
        ? StratumTextStyle.body.s12.colorPrimary
        : StratumTextStyle.body.s14.colorPrimary;
    final details = widget.details;
    final name = shownFileName(widget.name);
    final format = fileFormatOf(name);
    final kindLabel = widget.kindLabel;
    final kindWord = kindLabel == null || kindLabel.trim().isEmpty
        ? fileKindWord(format, widget.kind, builtInLabelsOf(context))
        : kindLabel;
    return RowLayout(
      key: const ValueKey('content'),
      style: widget.resolveStyle(
        context,
        const WidgetStyle(),
        widget.customStyle,
      ),
      interaction: widget.onPressed == null
          ? const Interaction()
          : Interaction(
              onTap: widget.onPressed,
              autofocus: _restoreFocus,
              onFocusChange: (hasFocus) => _rowHasFocus = hasFocus,
            ),
      semantics: SemanticsProperties(label: _rowLabel(name, kindWord, details)),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: isSmall ? theme.space.xs3 : theme.space.sm,
      children: [
        ExcludeSemantics(
          child: FileMark(
            format: format,
            kind: widget.kind,
            style: widget.style,
            glyphOnly: isSmall,
            markWidth: step.markWidth,
            markHeight: step.markHeight,
          ),
        ),
        Flexible(
          child: ExcludeSemantics(
            child: ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MiddleEllipsisText(
                  name.isEmpty ? kindWord : name,
                  style: text.build(context),
                ),
                if (!_isBlank(details))
                  Text(
                    details!,
                    style: StratumTextStyle.body.s12
                        .color(theme.color.text.defaults.secondary)
                        .build(context),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
