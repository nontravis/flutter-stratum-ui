import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code_painter.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of the card when no [StratumQrCode.customSize] is set.
const double _defaultSize = 200;

/// The least side of the card; a smaller custom size draws at this.
const double _minSize = 120;

/// Draws the data a backend sends as a QR code on a white card.
///
/// Also called: Quick Response code.
///
/// The modules are dark and the card is white in every theme and mode, so a
/// phone camera reads it; [themeMode] changes nothing on the card. Data a QR
/// code cannot hold, null, and empty data show the error look.
///
/// ## Use when
///
/// - A ticket, a link, or a payment reference reaches the screen as text
///
/// ## Don't use when
///
/// - The data is a product number in bars; use a barcode instead
class StratumQrCode extends StratumStatelessWidget {
  const new({
    super.key,
    this.data,
    this.logo,
    this.semanticLabel,
    this.expiredText,
    this.refreshLabel,
    this.errorText,
    this.expired = false,
    this.customSize,
    super.loading,
    super.themeMode,
    this.onRefreshPressed,
  }) : assert(
         // `isFinite` is not const-evaluable; a NaN comparison is false.
         customSize == null ||
             (customSize > -double.infinity && customSize < double.infinity),
         'customSize must be finite.',
       );

  /// The text to encode, such as a link or a ticket number; null or empty
  /// shows the error look unless [loading] is true.
  final String? data;

  /// An image laid over the center of the code; it raises the error
  /// correction level so the code stays readable.
  final ImageProvider? logo;

  /// What a screen reader reads for the code; null reads the built-in "QR
  /// code". The data is never read.
  final String? semanticLabel;

  /// Replaces the built-in expired text; null reads the built-in one.
  final String? expiredText;

  /// Replaces the built-in Refresh label; null reads the built-in one.
  final String? refreshLabel;

  /// Replaces the built-in error text; null reads the built-in one.
  final String? errorText;

  /// Dims and blurs the code and shows the expired text and, with
  /// [onRefreshPressed], the Refresh button.
  final bool expired;

  /// The side of the white card in logical px, the modules and their quiet
  /// zone together; null is 200, and a value below 120 draws at 120. A debug
  /// build stops on a value that is not finite; a release build reads it as
  /// null. A parent with less room shrinks the card, still square; the state
  /// text and Refresh button keep their size.
  final double? customSize;

  /// Runs on Refresh while [expired] is true; null draws no button.
  final VoidCallback? onRefreshPressed;

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    final logo = this.logo;
    final matrix = data == null || data.isEmpty
        ? null
        : qrMatrixOf(data, hasLogo: logo != null);
    final theme = StratumTheme.of(context, themeMode: ThemeMode.light);
    final custom = customSize;
    final side = math.max(
      custom != null && custom.isFinite ? custom : _defaultSize,
      _minSize,
    );
    final glyph = matrix == null
        ? const SizedBox.shrink()
        : Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  painter: QrCodePainter(
                    matrix,
                    color: theme.palette.neutral.c950,
                    clearRect: logo == null
                        ? null
                        : qrLogoClearRectOf(matrix.size),
                  ),
                ),
              ),
              if (logo != null) _logoLayer(logo, matrix.size),
            ],
          );
    // Align lets a tight parent, such as a list, leave the card its own size.
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: ContainerLayout(
        style: WidgetStyle(
          backgroundColor: theme.transparent.white.p100,
          borderRadius: BorderRadius.circular(theme.radius.lg),
        ),
        child: CodeStateFrame(
          glyph: glyph,
          glyphSize: Size.square(side),
          moduleSpan: (matrix?.size ?? 0) + 2 * qrQuietModules.toDouble(),
          look: codeLookOf(
            loading: loading,
            fits: matrix != null,
            expired: expired,
          ),
          label: semanticLabel ?? builtInLabelsOf(context).qrCodeLabel,
          expiredText: expiredText,
          refreshLabel: refreshLabel,
          errorText: errorText,
          onRefreshPressed: onRefreshPressed,
        ),
      ),
    );
  }

  /// The logo at the center, capped at [qrLogoShareOf] of the matrix width. The
  /// cap is a share of the glyph's square, so no layout pass reads its size.
  Widget _logoLayer(ImageProvider logo, int matrixSize) {
    final cap =
        qrLogoShareOf(matrixSize) *
        matrixSize /
        (matrixSize + 2 * qrQuietModules);
    return Center(
      child: FractionallySizedBox(
        widthFactor: cap,
        heightFactor: cap,
        child: Center(
          child: Image(
            image: GuardedImage.around(logo),
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
