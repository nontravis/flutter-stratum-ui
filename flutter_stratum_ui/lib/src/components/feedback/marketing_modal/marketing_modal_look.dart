import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The kind of graphic a marketing modal draws, picked by the slot its caller
/// passes.
enum MarketingGraphic { icon, illustration, media }

/// How a marketing modal lays out its graphic and text: the graphic on top, or
/// beside the text at the start or end of the text direction.
enum MarketingArrangement { stacked, graphicStart, graphicEnd }

/// The drawn look of a marketing modal for one position and graphic.
class MarketingModalLook {
  const new _({
    required this.size,
    required this.padding,
    required this.gap,
    required this.graphicSize,
    required this.iconColor,
    required this.arrangement,
    this.textAlign = TextAlign.start,
    this.underMediaInset = 0,
    this.graphicAlignment = CrossAxisAlignment.center,
    this.smallDescription = false,
  });

  /// The look with the graphic on top, in a sheet or a centered modal.
  factory top(
    StratumTheme theme, {
    required MarketingGraphic graphic,
    required bool isSheet,
  }) {
    final side = isSheet ? _sheetSide : _side;
    final iconColor = _iconColorOf(theme, graphic);
    return switch (graphic) {
      MarketingGraphic.icon => MarketingModalLook._(
        size: ModalLayoutSize.medium,
        padding: EdgeInsetsDirectional.fromSTEB(side, 56, side, 40),
        gap: 40,
        graphicSize: _circleSize,
        iconColor: iconColor,
        arrangement: MarketingArrangement.stacked,
        textAlign: TextAlign.center,
      ),
      MarketingGraphic.illustration => MarketingModalLook._(
        size: ModalLayoutSize.medium,
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: side,
          vertical: 48,
        ),
        gap: 20,
        graphicSize: const Size(256, 194),
        iconColor: iconColor,
        arrangement: MarketingArrangement.stacked,
        textAlign: TextAlign.center,
      ),
      MarketingGraphic.media => MarketingModalLook._(
        size: ModalLayoutSize.medium,
        padding: const EdgeInsetsDirectional.only(bottom: 48),
        gap: 32,
        graphicSize: Size.zero,
        iconColor: iconColor,
        arrangement: MarketingArrangement.stacked,
        textAlign: TextAlign.center,
        underMediaInset: side,
      ),
    };
  }

  /// The look a centered modal draws at [position] with room for it.
  factory of(
    StratumTheme theme, {
    required StratumMarketingModalPosition position,
    required MarketingGraphic graphic,
  }) {
    if (position == StratumMarketingModalPosition.top) {
      return MarketingModalLook.top(theme, graphic: graphic, isSheet: false);
    }
    final iconColor = _iconColorOf(theme, graphic);
    final atEnd = position == StratumMarketingModalPosition.end;
    final beside = atEnd
        ? MarketingArrangement.graphicEnd
        : MarketingArrangement.graphicStart;
    return switch (graphic) {
      MarketingGraphic.icon => MarketingModalLook._(
        size: ModalLayoutSize.large,
        padding: EdgeInsetsDirectional.fromSTEB(48, 48, atEnd ? 56 : 48, 40),
        gap: 56,
        graphicSize: _circleSize,
        iconColor: iconColor,
        arrangement: beside,
        graphicAlignment: CrossAxisAlignment.start,
        smallDescription: !atEnd,
      ),
      MarketingGraphic.illustration => MarketingModalLook._(
        size: ModalLayoutSize.large,
        padding: const EdgeInsetsDirectional.fromSTEB(48, 40, 48, 40),
        gap: 24,
        graphicSize: const Size(240, 252),
        iconColor: iconColor,
        arrangement: beside,
      ),
      MarketingGraphic.media => MarketingModalLook._(
        size: ModalLayoutSize.huge,
        padding: EdgeInsetsDirectional.only(
          start: atEnd ? 48 : 0,
          end: atEnd ? 0 : 48,
        ),
        gap: 48,
        graphicSize: Size.zero,
        iconColor: iconColor,
        arrangement: beside,
      ),
    };
  }

  static Color _iconColorOf(StratumTheme theme, MarketingGraphic graphic) {
    final icon = theme.color.icon.defaults;
    return graphic == MarketingGraphic.icon
        ? icon.primaryOnColor
        : icon.primary;
  }

  /// The space at each side of the top look.
  static const double _side = 48;
  static const double _sheetSide = 24;
  static const Size _circleSize = Size.square(72);

  /// The size of the modal layout the look needs.
  final ModalLayoutSize size;

  /// The space around the graphic and the text; media beside the text takes
  /// the edge with no space.
  final EdgeInsetsDirectional padding;

  /// The space between the graphic and the text.
  final double gap;

  /// The box of the graphic; zero for media, which takes its side from the
  /// width.
  final Size graphicSize;

  /// The color of the icon or the illustration.
  final Color iconColor;

  /// Where a graphic beside the text sits down the modal.
  final CrossAxisAlignment graphicAlignment;

  final bool smallDescription;

  final MarketingArrangement arrangement;

  final TextAlign textAlign;

  /// The space at each side of the text under media on top.
  final double underMediaInset;

  /// The side of media beside the text, which share [width] in equal parts.
  double mediaSideIn(double width) => (width - padding.horizontal - gap) / 2;

  StratumTextStyle get descriptionStyle => smallDescription
      ? StratumTextStyle.paragraph.s14.regular
      : StratumTextStyle.paragraph.s16.regular;
}
