import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/address_text/stratum_address_text_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/address_text_cut.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/cut_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The share of the primary text color the prefix, "…", and the middle keep.
const double _lightOpacity = 0.6;

const int _defaultEdgeLength = 4;

/// Shows a long code on one line, its first and last characters strong so
/// people can check it by its ends.
///
/// Also called: Wallet address, Account number, Hash.
///
/// A cut code shows whole in a tooltip on a pointer rest, a long press, and
/// the keyboard focus of the control above it, and joins no text selection.
/// The tooltip needs an `Overlay` above, as an app's `MaterialApp` gives.
///
/// ## Use when
///
/// - People compare a code, such as a wallet address before a transfer
///
/// ## Don't use when
///
/// - The value is an amount
/// - The value is source code or a command
///
/// ## Accessibility
///
/// - Reads [name], then the whole code, however little of it shows
class StratumAddressText extends StratumStatefulWidget {
  const new(
    this.code, {
    super.key,
    this.layout = StratumAddressTextLayout.short,
    this.fontSize = FontSize.s16,
    this.prefix,
    this.startLength = _defaultEdgeLength,
    this.endLength = _defaultEdgeLength,
    this.name,
    super.themeMode,
    this.customStyle,
  }) : assert(code != '', 'StratumAddressText needs a code; it is empty.'),
       assert(
         fontSize == FontSize.s10 ||
             fontSize == FontSize.s12 ||
             fontSize == FontSize.s14 ||
             fontSize == FontSize.s16,
         'StratumAddressText draws the sizes s10, s12, s14, and s16 only.',
       ),
       assert(startLength >= 0, 'startLength must be 0 or more.'),
       assert(endLength >= 1, 'endLength must be 1 or more.');

  /// The whole code.
  final String code;

  final StratumAddressTextLayout layout;

  /// One of `s10`, `s12`, `s14`, and `s16`.
  final FontSize fontSize;

  /// The part drawn light in front, such as "0x"; not drawn when [code] does
  /// not start with it.
  final String? prefix;

  /// How many characters after [prefix] are strong; 0 draws no strong start.
  final int startLength;

  /// How many characters at the end are strong and never cut, 1 at least.
  final int endLength;

  /// What the code is, such as "Wallet address", read before it.
  final String? name;

  /// The code's own box style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  State<StratumAddressText> createState() => _StratumAddressTextState();
}

class _StratumAddressTextState extends State<StratumAddressText> {
  @override
  Widget build(BuildContext context) => AddressTextBody(
    widget.code,
    layout: widget.layout,
    fontSize: widget.fontSize,
    prefix: widget.prefix,
    startLength: widget.startLength,
    endLength: widget.endLength,
    name: widget.name,
    style: widget.resolveStyle(
      context,
      const WidgetStyle(),
      widget.customStyle,
    ),
  );
}

/// What [StratumAddressText] draws, from any size and lengths.
///
/// It holds no assert, so a test reaches a release build's outcome through it.
@internal
class AddressTextBody extends StatefulWidget {
  const new(
    this.code, {
    super.key,
    this.layout = StratumAddressTextLayout.short,
    this.fontSize = FontSize.s16,
    this.prefix,
    this.startLength = _defaultEdgeLength,
    this.endLength = _defaultEdgeLength,
    this.name,
    this.style = const WidgetStyle(),
  });

  final String code;
  final StratumAddressTextLayout layout;
  final FontSize fontSize;
  final String? prefix;
  final int startLength;
  final int endLength;
  final String? name;
  final WidgetStyle style;

  @override
  State<AddressTextBody> createState() => _AddressTextBodyState();
}

class _AddressTextBodyState extends State<AddressTextBody> {
  /// Kept while its inputs hold, since a new one lays the text out again.
  AddressTextCut? _cut;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cut = null;
  }

  @override
  void didUpdateWidget(AddressTextBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isSameCut =
        widget.code == oldWidget.code &&
        widget.layout == oldWidget.layout &&
        widget.fontSize == oldWidget.fontSize &&
        widget.prefix == oldWidget.prefix &&
        widget.startLength == oldWidget.startLength &&
        widget.endLength == oldWidget.endLength;
    if (!isSameCut) _cut = null;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.code.isEmpty) return const SizedBox.shrink();
    final cut = _cut ??= _cutOf(context);
    final name = widget.name;
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;
    return ContainerLayout(
      style: widget.style,
      child: DefaultTextStyle.merge(
        // The code itself always runs left to right.
        textAlign: isRightToLeft ? TextAlign.right : TextAlign.left,
        child: CutText(
          text: widget.code,
          most: cut.most,
          spanOf: cut.spanOf,
          isAlwaysCut: cut.isAlwaysCut,
          // A selection would copy the marks with the code.
          isSelectableWhole: !cut.isMarked,
          isSelectableWhenCut: false,
          textDirection: TextDirection.ltr,
          semanticsLabel: name == null ? widget.code : '$name, ${widget.code}',
        ),
      ),
    );
  }

  AddressTextCut _cutOf(BuildContext context) {
    final settled = settledAddressText(
      fontSize: widget.fontSize,
      startLength: widget.startLength,
      endLength: widget.endLength,
    );
    final recipe = StratumTextStyle.body.mono
        .copyWith(fontSize: settled.fontSize)
        .colorPrimary;
    final weight = MediaQuery.boldTextOf(context) ? FontWeight.bold : null;
    final light = recipe.regular.build(context).copyWith(fontWeight: weight);
    final color = light.color;
    return AddressTextCut(
      code: widget.code,
      layout: widget.layout,
      prefix: widget.prefix,
      startLength: settled.startLength,
      endLength: settled.endLength,
      strongStyle: recipe.semiBold.build(context).copyWith(fontWeight: weight),
      lightStyle: light.copyWith(
        color: color?.withValues(alpha: color.a * _lightOpacity),
      ),
    );
  }
}
