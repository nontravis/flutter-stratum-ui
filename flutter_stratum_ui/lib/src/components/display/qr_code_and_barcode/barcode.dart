import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode_painter.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The height of the bars when no [StratumBarcode.customHeight] is set.
const double _defaultBarHeight = 80;

/// The width of the loading and error looks where the parent sets none, and
/// the data gives no bars to measure.
const double _stateWidth = 200;

/// The share of the text's font size that the expired blur's sigma reaches at
/// least, so the digits under the bars are unreadable at any card width.
const double _textBlurFontShare = 0.3;

/// Draws the data a backend sends as a barcode on a white card.
///
/// Also called: linear barcode, bar code.
///
/// The bars are dark and the card is white in every theme and mode, so a
/// scanner reads it; [themeMode] changes nothing on the card. Data the picked
/// [type] cannot hold, null, and empty data show the error look.
///
/// `customHeight` sets the bars' height in logical px, the text left out, and
/// the box grows taller for the text; null is 80. `customWidth` sets the
/// card's width; null fills the parent's width, and a parent with no width
/// limit gives the bars 2 px per narrowest bar. A parent with less room
/// shrinks the card, never the bars' height.
///
/// ## Use when
///
/// - A coupon, a product, or a parcel number reaches the screen as digits or
///   letters a scanner reads
///
/// ## Don't use when
///
/// - The data is a link or a ticket; use a QR code instead
class StratumBarcode extends StratumStatelessWidget {
  const new({
    super.key,
    this.data,
    this.showText = true,
    this.semanticLabel,
    this.expiredText,
    this.refreshLabel,
    this.errorText,
    this.expired = false,
    this.type = StratumBarcodeType.code128,
    super.customWidth,
    super.customHeight,
    super.loading,
    super.themeMode,
    this.onRefreshPressed,
  });

  /// The text or number to encode; null or empty shows the error look unless
  /// [loading] is true.
  final String? data;

  /// Shows the data as text under the bars; false draws the bars alone.
  final bool showText;

  /// What a screen reader reads for the code, before the shown text; null
  /// reads the built-in "Barcode".
  final String? semanticLabel;

  /// Replaces the built-in expired text; null reads the built-in one.
  final String? expiredText;

  /// Replaces the built-in Refresh label; null reads the built-in one.
  final String? refreshLabel;

  /// Replaces the built-in error text; null reads the built-in one.
  final String? errorText;

  /// Dims and blurs the bars and text and shows the expired text and, with
  /// [onRefreshPressed], the Refresh button.
  final bool expired;

  /// The symbology to draw; data it cannot hold shows the error look.
  final StratumBarcodeType type;

  /// Runs on Refresh while [expired] is true; null draws no button.
  final VoidCallback? onRefreshPressed;

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    final line = data == null || data.isEmpty ? null : barLineOf(data, type);
    final theme = StratumTheme.of(context, themeMode: ThemeMode.light);
    final barHeight = customHeight ?? _defaultBarHeight;
    final width = customWidth;
    final codeWidth = line == null ? _stateWidth : barcodeNaturalWidthOf(line);
    final look = codeLookOf(
      loading: loading,
      fits: line != null,
      expired: expired,
    );
    final glyph = line == null
        ? const SizedBox.shrink()
        : _glyphOf(context, theme, line, barHeight);
    // Align lets a tight parent, such as a list, leave the card its own size.
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width ?? double.infinity),
        child: ContainerLayout(
          style: WidgetStyle(
            backgroundColor: theme.transparent.white.p100,
            borderRadius: BorderRadius.circular(theme.radius.lg),
          ),
          child: CodeStateFrame(
            glyph: glyph,
            glyphSize: Size(width ?? codeWidth, barHeight),
            fillWidth: true,
            moduleSpan: line == null ? 1 : barcodeUnitsOf(line),
            minBlurSigma: look == CodeLook.expired && showText
                ? _textBlurSigmaOf(context)
                : 0,
            placeholderSizer: _placeholderSizerOf(
              context,
              theme,
              codeWidth,
              barHeight,
            ),
            look: look,
            label: semanticLabel ?? builtInLabelsOf(context).barcodeLabel,
            shownText: showText ? line?.text : null,
            expiredText: expiredText,
            refreshLabel: refreshLabel,
            errorText: errorText,
            onRefreshPressed: onRefreshPressed,
          ),
        ),
      ),
    );
  }

  /// The sigma that blurs the readable text past reading at its scaled font
  /// size; the bars' own blur shrinks with a narrow card, the text does not.
  double _textBlurSigmaOf(BuildContext context) {
    final fontSize = StratumTextStyle.body.s14.regular.lightTheme.colorPrimary
        .build(context)
        .fontSize;
    return _textBlurFontShare *
        MediaQuery.textScalerOf(context).scale(fontSize ?? 0);
  }

  /// The bars at [barHeight], and the text under them when [showText], on one
  /// repaint boundary. The bars take the glyph's width and the text its own
  /// height, so a larger text scale grows the box and leaves the bars alone.
  Widget _glyphOf(
    BuildContext context,
    StratumTheme theme,
    BarLine line,
    double barHeight,
  ) => RepaintBoundary(
    child: _columnOf(
      context,
      theme,
      bars: SizedBox(
        height: barHeight,
        child: CustomPaint(
          size: Size(barcodeNaturalWidthOf(line), barHeight),
          painter: BarcodePainter(line, color: theme.palette.neutral.c950),
        ),
      ),
      text: showText ? line.text : null,
    ),
  );

  /// An invisible copy of the code's layout, [codeWidth] wide with one blank
  /// text line, so the loading and error looks take the code look's width and
  /// height at the current text scale and loading ending shifts nothing. The
  /// blank line is no semantics node and no selectable text.
  Widget _placeholderSizerOf(
    BuildContext context,
    StratumTheme theme,
    double codeWidth,
    double barHeight,
  ) => ExcludeSemantics(
    child: SelectionContainer.disabled(
      child: Opacity(
        opacity: 0,
        child: _columnOf(
          context,
          theme,
          bars: SizedBox(width: codeWidth, height: barHeight),
          text: showText ? ' ' : null,
        ),
      ),
    ),
  );

  /// [bars] with [text] under them, when it is not null.
  Widget _columnOf(
    BuildContext context,
    StratumTheme theme, {
    required Widget bars,
    required String? text,
  }) {
    final gap = theme.space.xs2;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: gap,
      style: text == null
          ? null
          : WidgetStyle(padding: SpaceDirectional.insetOnly(bottom: gap)),
      children: [
        bars,
        if (text != null)
          Text(
            text,
            textAlign: TextAlign.center,
            style: StratumTextStyle.body.s14.regular.lightTheme.colorPrimary
                .build(context),
          ),
      ],
    );
  }
}
