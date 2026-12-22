import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const _minLength = 4;
const _maxLength = 8;
const _errorRowMinHeight = 24.0;

/// A field for a code of a fixed [length], one digit per cell, such as a
/// one-time password or a PIN.
///
/// It draws the digits of [controller] and takes no typing yet. An error text
/// and a reference line sit under the cells. The cells share the parent's
/// width, so the parent must bound it.
class StratumPinInput extends StratumStatefulWidget {
  /// A code field named [semanticLabel].
  const new({
    super.key,
    required this.semanticLabel,
    this.length = 6,
    this.controller,
    this.secure = true,
    this.errorText,
    this.reference,
    this.referenceLabel,
    this.style = StratumFieldStyle.outline,
    super.disabled,
  }) : assert(semanticLabel != '', 'semanticLabel must not be empty.'),
       assert(
         length >= _minLength && length <= _maxLength,
         'length must be between 4 and 8.',
       ),
       assert(errorText != '', 'errorText must not be empty.'),
       assert(reference != '', 'reference must not be empty.');

  /// The name of the field; it must not be empty.
  final String semanticLabel;

  /// The number of cells, 4 to 8.
  final int length;

  /// Holds the code; null makes the field keep its own.
  final TextEditingController? controller;

  /// Whether a filled cell shows a dot in place of its digit.
  final bool secure;

  /// How the cells are filled and bordered.
  final StratumFieldStyle style;

  /// Shows under the cells and turns them negative; it must not be empty.
  final String? errorText;

  /// The code to match against the message that carried the digits; null
  /// draws no line, and it must not be empty.
  final String? reference;

  /// Builds the whole reference line from [reference], in place of the
  /// built-in English or Thai text; it must not return empty text.
  final String Function(String reference)? referenceLabel;

  @override
  State<StratumPinInput> createState() => _StratumPinInputState();
}

class _StratumPinInputState extends State<StratumPinInput> {
  TextEditingController? _ownController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  /// The controller [_onText] listens to.
  late TextEditingController _listened;

  /// The text the row last drew.
  late String _code;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(StratumPinInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_listened != _controller) {
      _listened.removeListener(_onText);
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _listen();
    }
  }

  @override
  void dispose() {
    _listened.removeListener(_onText);
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final errorText = widget.errorText;
    final reference = widget.reference;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      gap: theme.space.sm,
      children: [
        PinInputCells(
          code: _code,
          length: widget.length,
          secure: widget.secure,
          style: widget.style,
          caretIndex: null,
          isHovered: false,
          isNegative: errorText != null,
        ),
        _errorRow(context, theme, errorText),
        if (reference != null) _referenceLine(context, reference),
      ],
    );
  }

  void _listen() {
    _listened = _controller..addListener(_onText);
    _code = _listened.text;
  }

  void _onText() {
    if (_listened.text == _code) return;
    setState(() => _code = _listened.text);
  }

  /// Holds one scaled line even with no error, so a one-line error moves
  /// nothing.
  Widget _errorRow(
    BuildContext context,
    StratumTheme theme,
    String? errorText,
  ) {
    return RowLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      style: const WidgetStyle(minHeight: _errorRowMinHeight),
      children: [
        Flexible(
          child: ExcludeSemantics(
            child: Text(
              errorText ?? '',
              textAlign: TextAlign.center,
              style: StratumTextStyle.paragraph.s14
                  .color(theme.color.text.color.negative)
                  .build(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _referenceLine(BuildContext context, String reference) {
    final line =
        widget.referenceLabel?.call(reference) ??
        builtInLabelsOf(context).pinReferenceLabel(reference);
    assert(line != '', 'referenceLabel must not return empty text.');
    return Text(
      line,
      textAlign: TextAlign.center,
      style: StratumTextStyle.body.s12.colorSecondary.build(context),
    );
  }
}
