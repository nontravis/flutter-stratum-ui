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
    required this.maxWidth,
    required this.padding,
    required this.gap,
    required this.graphicSize,
    required this.iconColor,
    required this.arrangement,
    this.textAlign = TextAlign.start,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.underMediaInset = 0,
    this.graphicAlignment = CrossAxisAlignment.center,
    this.smallDescription = false,
  });

  factory of(
    StratumTheme theme, {
    required StratumMarketingModalPosition position,
    required MarketingGraphic graphic,
  }) {
    final icon = theme.color.icon.defaults;
    final iconColor = graphic == MarketingGraphic.icon
        ? icon.primaryOnColor
        : icon.primary;
    final atEnd = position == StratumMarketingModalPosition.end;
    if (position == StratumMarketingModalPosition.top) {
      return switch (graphic) {
        MarketingGraphic.icon => MarketingModalLook._(
          maxWidth: _narrowWidth,
          padding: const EdgeInsetsDirectional.fromSTEB(48, 56, 48, 40),
          gap: 40,
          graphicSize: _circleSize,
          iconColor: iconColor,
          arrangement: MarketingArrangement.stacked,
          textAlign: TextAlign.center,
          mainAxisAlignment: MainAxisAlignment.start,
        ),
        MarketingGraphic.illustration => MarketingModalLook._(
          maxWidth: _narrowWidth,
          padding: const EdgeInsetsDirectional.all(48),
          gap: 20,
          graphicSize: const Size(256, 194),
          iconColor: iconColor,
          arrangement: MarketingArrangement.stacked,
          textAlign: TextAlign.center,
        ),
        MarketingGraphic.media => MarketingModalLook._(
          maxWidth: _narrowWidth,
          padding: const EdgeInsetsDirectional.only(bottom: 48),
          gap: 32,
          graphicSize: Size.zero,
          iconColor: iconColor,
          arrangement: MarketingArrangement.stacked,
          textAlign: TextAlign.center,
          underMediaInset: 48,
        ),
      };
    }
    final beside = atEnd
        ? MarketingArrangement.graphicEnd
        : MarketingArrangement.graphicStart;
    return switch (graphic) {
      MarketingGraphic.icon => MarketingModalLook._(
        maxWidth: _narrowWidth,
        padding: EdgeInsetsDirectional.fromSTEB(48, 48, atEnd ? 56 : 48, 40),
        gap: 56,
        graphicSize: _circleSize,
        iconColor: iconColor,
        arrangement: beside,
        graphicAlignment: CrossAxisAlignment.start,
        smallDescription: !atEnd,
      ),
      MarketingGraphic.illustration => MarketingModalLook._(
        maxWidth: 600,
        padding: const EdgeInsetsDirectional.fromSTEB(48, 40, 48, 40),
        gap: 24,
        graphicSize: const Size(240, 252),
        iconColor: iconColor,
        arrangement: beside,
      ),
      MarketingGraphic.media => MarketingModalLook._(
        maxWidth: 880,
        padding: EdgeInsetsDirectional.only(
          start: atEnd ? 48 : 0,
          end: atEnd ? 0 : 48,
        ),
        gap: 48,
        // As wide as this and as tall as the card, at least this tall.
        graphicSize: const Size.square(392),
        iconColor: iconColor,
        arrangement: beside,
      ),
    };
  }

  static const double _narrowWidth = 560;
  static const Size _circleSize = Size.square(72);

  /// The greatest width of the card.
  final double maxWidth;

  /// The space inside the card's edges; media beside the text takes the edge
  /// with no space.
  final EdgeInsetsDirectional padding;

  /// The space between the graphic and the text.
  final double gap;

  /// The box of the graphic; zero for media on top, which spans the card.
  final Size graphicSize;

  /// The color of the icon or the illustration.
  final Color iconColor;

  /// Where a graphic beside the text sits down the card.
  final CrossAxisAlignment graphicAlignment;

  final bool smallDescription;

  final MarketingArrangement arrangement;

  final TextAlign textAlign;

  /// Where the text, and a graphic on top of it, sit down a card taller than
  /// them.
  final MainAxisAlignment mainAxisAlignment;

  /// The space at each side of the text under media on top.
  final double underMediaInset;

  StratumTextStyle get descriptionStyle => smallDescription
      ? StratumTextStyle.paragraph.s14.regular
      : StratumTextStyle.paragraph.s16.regular;
}
