import 'package:flutter_stratum_ui/src/components/overlay/tooltip/overflow_tooltip.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws a string as Flutter [Text] does, with the same arguments, such as a
/// label that may be cut short by its parent's width.
///
/// Also called: Label, Truncated text. It draws, sizes, reads, and answers
/// intrinsic widths exactly as a [Text] given the same [data], [maxLines],
/// [overflow], [softWrap], [textAlign], [semanticsLabel], and [style]. A null
/// [style] inherits the surrounding [DefaultTextStyle].
///
/// With [tooltipOnOverflow] on, a pointer rest or a touch long-press opens a
/// simple tooltip holding the whole [data] while the text is cut short.
///
/// ## Use when
///
/// - A label should behave as plain text and take the Stratum name
///
/// ## Don't use when
///
/// - The text needs several styles in one run; use [Text.rich] instead
///
/// ## Accessibility
///
/// - Reads [semanticsLabel] when set, otherwise the whole [data] even when it
///   is cut short on screen
class StratumText extends StatelessWidget {
  const new(
    this.data, {
    super.key,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textAlign,
    this.semanticsLabel,
    this.tooltipOnOverflow = false,
    this.style,
  });

  /// The text to draw.
  final String data;

  /// The most lines the text takes; null puts no limit on them.
  final int? maxLines;

  /// How text beyond [maxLines] or the width is cut; null inherits the
  /// surrounding style's choice.
  final TextOverflow? overflow;

  /// Whether the text wraps at the width; null inherits the surrounding style's
  /// choice.
  final bool? softWrap;

  /// How the lines align across the width; null inherits the surrounding
  /// style's choice.
  final TextAlign? textAlign;

  /// What the screen reader reads in place of [data].
  final String? semanticsLabel;

  /// Whether a pointer rest or a touch long-press opens a tooltip with the
  /// whole [data] while it is cut short; a text that fits opens nothing.
  ///
  /// Opens only when the text runs past [maxLines]; with [softWrap] false, a
  /// line cut by clip or fade opens nothing.
  final bool tooltipOnOverflow;

  /// The text style, merged over the surrounding [DefaultTextStyle].
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      data,
      style: style,
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
    );
    if (!tooltipOnOverflow) return text;
    return _CutTooltipText(data: data, child: text);
  }
}

class _CutTooltipText extends StatefulWidget {
  const new({required this.data, required this.child});

  final String data;
  final Widget child;

  @override
  State<_CutTooltipText> createState() => _CutTooltipTextState();
}

class _CutTooltipTextState extends State<_CutTooltipText> {
  bool _isCut = false;

  void _setCut(bool isCut) {
    if (!mounted || isCut == _isCut) return;
    setState(() => _isCut = isCut);
  }

  @override
  Widget build(BuildContext context) {
    return OverflowTooltip(
      text: widget.data,
      isCut: _isCut,
      child: CutReporter(onChanged: _setCut, child: widget.child),
    );
  }
}
