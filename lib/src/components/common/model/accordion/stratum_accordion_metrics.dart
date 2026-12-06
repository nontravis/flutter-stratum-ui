import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_accordion_metrics.freezed.dart';

/// The lengths and text sizes of one accordion style at one size, in logical
/// px.
///
/// [StratumAccordionMetrics.of] gives the Figma step of a style and size. The
/// corner radius and the colors are not here: they follow the theme's
/// tokens.
@valueModel
abstract class StratumAccordionMetrics with _$StratumAccordionMetrics {
  const factory({
    /// The height of the header with a helper text under its label. It picks
    /// the step of a custom height and floors that height; a header hugs its
    /// content, so one without helper text is shorter.
    required double headerHeight,

    /// The space above and below the header's parts; the header hugs them, so
    /// a header with only a label is this twice plus the label line.
    required double headerPadding,

    /// The space before the first and after the last part of the header: the
    /// outline's box sits close to its border, so its parts sit in from it;
    /// the other looks draw their parts flush to their own inset.
    required double headerInset,

    /// The space between the caret, the icon, and the label.
    required double headerGap,

    /// The height of the frame the caret sits centered in, at the top of the
    /// header.
    required double caretFrame,

    /// The space between the label and the helper text under it.
    required double labelHelperGap,

    /// The side of the box of the loading spinner.
    required double spinnerBox,

    /// The side of the leading icon.
    required double iconSide,

    /// The side of the caret box.
    required double caretBox,

    /// The text size of the label.
    required FontSize labelSize,

    /// The text size of the helper text under the label.
    required FontSize helperSize,

    /// The text size of the helper text at the header end.
    required FontSize helperEndSize,

    /// The text size of the content of a text section.
    required FontSize contentSize,

    /// The space between the box and the header on the left and right.
    required double boxInset,

    /// The space below the body while the section is open.
    required double expandedBottomInset,

    /// The space below the content of a text section while it is open.
    required double textExpandedBottomInset,

    /// The space above and below the content of a text section, inside the
    /// panel it sits on; 0 draws none.
    required double textPanelInset,

    /// The space left and right of the content inside a shaded text panel; 0
    /// draws none.
    required double textPanelSide,

    /// The space right of the content of a simple or outlined text section.
    required double textBodyEnd,

    /// The width of the border; 0 draws none.
    required double borderWidth,
  }) = _StratumAccordionMetrics;

  const new _();

  /// The drawn size nearest [size]: large, medium, or small, the smaller on
  /// a tie.
  static WidgetSize stepOf(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => WidgetSize.small,
    WidgetSize.medium => WidgetSize.medium,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => WidgetSize.large,
  };

  /// The step of [style] at [size]; a size the design does not draw takes
  /// the nearest drawn step.
  static StratumAccordionMetrics of(
    StratumAccordionStyle style,
    WidgetSize size,
  ) {
    final step = switch (stepOf(size)) {
      WidgetSize.large => _Step.large,
      WidgetSize.medium => _Step.medium,
      WidgetSize.small ||
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => _Step.small,
    };
    final shaded = style == StratumAccordionStyle.shaded;
    final (box, open, textOpen, border) = switch (style) {
      StratumAccordionStyle.simple => (0.0, step.bottom, step.bottom, 0.0),
      StratumAccordionStyle.outline => (0.0, 0.0, step.textBottom, 1.0),
      StratumAccordionStyle.shaded => (step.inset, step.inset, step.inset, 1.0),
    };
    return StratumAccordionMetrics(
      headerHeight: step.header,
      headerPadding: step.pad,
      headerInset: style == StratumAccordionStyle.outline ? step.inset : 0,
      headerGap: style == StratumAccordionStyle.simple
          ? step.simpleGap
          : step.gap,
      caretFrame: step.caretFrame,
      labelHelperGap: step.labelGap,
      spinnerBox: step.spinner,
      iconSide: step.icon,
      caretBox: 16,
      labelSize: step.label,
      helperSize: FontSize.s12,
      helperEndSize: step.helperEnd,
      contentSize: step.content,
      boxInset: box,
      expandedBottomInset: open,
      textExpandedBottomInset: textOpen,
      textPanelInset: shaded ? step.panel : 0,
      textPanelSide: shaded ? step.side : 0,
      textBodyEnd: step.bodyEnd,
      borderWidth: border,
    );
  }
}

/// The lengths of one size that do not depend on the style.
enum _Step {
  large(
    gap: 8,
    simpleGap: 8,
    bodyEnd: 16,
    pad: 12,
    caretFrame: 24,
    labelGap: 2,
    spinner: 24,
    side: 16,
    header: 66,
    icon: 24,
    label: FontSize.s16,
    helperEnd: FontSize.s14,
    content: FontSize.s14,
    bottom: 16,
    textBottom: 16,
    inset: 8,
    panel: 10,
  ),
  medium(
    gap: 8,
    simpleGap: 8,
    bodyEnd: 16,
    pad: 6,
    caretFrame: 24,
    labelGap: 0,
    spinner: 24,
    side: 12,
    header: 52,
    icon: 24,
    label: FontSize.s14,
    helperEnd: FontSize.s14,
    content: FontSize.s14,
    bottom: 16,
    textBottom: 12,
    inset: 6,
    panel: 8,
  ),
  small(
    gap: 4,
    simpleGap: 6,
    bodyEnd: 16,
    pad: 4,
    caretFrame: 16,
    labelGap: 0,
    spinner: 16,
    side: 8,
    header: 40,
    icon: 16,
    label: FontSize.s12,
    helperEnd: FontSize.s12,
    content: FontSize.s12,
    bottom: 8,
    textBottom: 8,
    inset: 4,
    panel: 6,
  );

  new({
    required this.gap,
    required this.simpleGap,
    required this.bodyEnd,
    required this.pad,
    required this.caretFrame,
    required this.labelGap,
    required this.spinner,
    required this.side,
    required this.header,
    required this.icon,
    required this.label,
    required this.helperEnd,
    required this.content,
    required this.bottom,
    required this.textBottom,
    required this.inset,
    required this.panel,
  });

  /// The space between the caret, icon, and label of an outlined or shaded
  /// header: `space.xs2`, and `space.4xs` at the small size.
  final double gap;

  /// The same space of a simple header: 6 px at the small size, which no
  /// token names.
  final double simpleGap;

  /// The space right of the text of a simple or outlined text section:
  /// `space.md`.
  final double bodyEnd;

  /// The header's space above and below its parts: `space.sm`, `space.3xs`,
  /// and `space.4xs`.
  final double pad;

  /// The caret's frame height: 24 px, and 16 px at the small size.
  final double caretFrame;

  /// The label-to-helper gap: 2 px at the large size, none below.
  final double labelGap;

  /// The spinner box: 24 px, and 16 px at the small size.
  final double spinner;

  /// The side padding of a shaded text panel: `space.md`, `space.sm`, and
  /// `space.2xs`.
  final double side;

  final double header;
  final double icon;
  final FontSize label;
  final FontSize helperEnd;
  final FontSize content;

  /// The bottom space of a simple section: the design's `space.md` at the two
  /// larger sizes and `space.2xs` at the small one.
  final double bottom;

  /// The bottom space of an outlined text section: `space.md`, `space.sm`,
  /// and `space.2xs`.
  final double textBottom;

  /// The inset of a shaded section, and of the parts of an outlined header:
  /// `space.2xs`, `space.3xs`, and `space.4xs`.
  final double inset;

  /// The space above and below the content of a shaded text section.
  final double panel;
}
