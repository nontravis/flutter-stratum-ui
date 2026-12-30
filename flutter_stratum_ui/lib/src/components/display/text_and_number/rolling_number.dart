import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_format.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:meta/meta.dart';

final RegExp _digit = RegExp(r'\p{Nd}', unicode: true);
final RegExp _letter = RegExp(r'\p{L}', unicode: true);

const Offset _lineBelow = Offset(0, 1);
const Offset _lineAbove = Offset(0, -1);

/// For each digit of [next] that changed, its index in [next] and the digit it
/// replaces, matched by place value; a digit with no old one gives null.
///
/// An index counts through the number, then its decimals. Under another short
/// unit no place is the same, so no digit has an old one.
@internal
Map<int, String?> changedDigits(
  NumberTextParts previous,
  NumberTextParts next,
) {
  final hasSamePlaces = _shortUnitOf(previous) == _shortUnitOf(next);
  final oldDigits = {
    if (hasSamePlaces)
      for (final digit in _digitsOf(previous)) digit.place: digit.text,
  };
  return {
    for (final digit in _digitsOf(next))
      if (oldDigits[digit.place] != digit.text)
        digit.index: oldDigits[digit.place],
  };
}

/// The short unit, which some languages write before the digits.
String _shortUnitOf(NumberTextParts parts) => [
  for (final letter in _letter.allMatches(parts.number)) letter[0],
  parts.compactUnit,
].join();

List<_PlacedDigit> _digitsOf(NumberTextParts parts) {
  final text = '${parts.number}${parts.decimal}';
  final wholeCount = _digit.allMatches(parts.number).length;
  return [
    for (final (order, match) in _digit.allMatches(text).indexed)
      _PlacedDigit(
        text: text.substring(match.start, match.end),
        index: match.start,
        place: wholeCount - 1 - order,
      ),
  ];
}

class _PlacedDigit {
  const new({required this.text, required this.index, required this.place});

  final String text;
  final int index;

  /// The power of ten the digit counts: 0 for ones, -1 for tenths.
  final int place;
}

/// One running change of a number, digit by digit.
@internal
class NumberRoll {
  const new({
    required this.replacedDigits,
    required this.isGrowing,
    required this.progress,
  });

  /// The changed digits, as [changedDigits] gives them.
  final Map<int, String?> replacedDigits;

  /// Whether the new digits come from below, else from above.
  final bool isGrowing;

  /// 0 shows the old digits, 1 the new ones.
  final Animation<double> progress;
}

/// Builds a number; the roll is null at rest.
@internal
typedef NumberRollBuilder = Widget Function(
  BuildContext context,
  NumberRoll? roll,
);

/// Rolls a number from each value to the next. The first value shows at rest,
/// so a number put in place of another state never rolls.
@internal
class RollingNumber extends StatefulWidget {
  const new({
    super.key,
    required this.value,
    required this.partsOf,
    required this.builder,
  });

  final num value;

  /// Writes a value the way the number shows now. The old value goes through
  /// it too, so a change of format alone rolls nothing.
  final NumberTextParts? Function(num value) partsOf;

  final NumberRollBuilder builder;

  @override
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber>
    with SingleTickerProviderStateMixin {
  /// Null until the first roll, as most numbers never change.
  AnimationController? _controller;

  /// The value the digits roll from; null at rest.
  num? _rollsFrom;

  bool _reducesMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducesMotion = context.reducesMotion;
    if (_reducesMotion) _rest();
  }

  @override
  void didUpdateWidget(RollingNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.value;
    if (previous == widget.value || _reducesMotion) return;
    if (_replacedSince(previous).isEmpty) return;
    _rollsFrom = previous;
    (_controller ??= _newController())
      ..duration = durationOf(context.theme.animation.normal)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  AnimationController _newController() =>
      AnimationController(vsync: this)..addStatusListener(_onStatus);

  void _onStatus(AnimationStatus status) {
    if (status.isCompleted) setState(() => _rollsFrom = null);
  }

  void _rest() {
    _controller?.stop();
    _rollsFrom = null;
  }

  Map<int, String?> _replacedSince(num previous) {
    final from = widget.partsOf(previous);
    final to = widget.partsOf(widget.value);
    return from == null || to == null ? const {} : changedDigits(from, to);
  }

  NumberRoll? _roll(BuildContext context) {
    final previous = _rollsFrom;
    final controller = _controller;
    if (previous == null || controller == null) return null;
    return NumberRoll(
      replacedDigits: _replacedSince(previous),
      isGrowing: widget.value > previous,
      progress: controller.drive(
        CurveTween(curve: curveOf(context.theme.animation.normal)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _roll(context));
}

/// One changed digit on its way in, and the digit it replaces on its way out.
///
/// It takes the room of the new digit, as high as the line of [strutStyle].
@internal
class RollingDigit extends StatelessWidget {
  const new({
    super.key,
    required this.digit,
    required this.replacedDigit,
    required this.roll,
    required this.strutStyle,
    required this.style,
  });

  final String digit;

  /// Null when the number had no digit at this place.
  final String? replacedDigit;

  final NumberRoll roll;
  final StrutStyle strutStyle;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final (start, end) = roll.isGrowing
        ? (_lineBelow, _lineAbove)
        : (_lineAbove, _lineBelow);
    final replacedDigit = this.replacedDigit;
    final digits = Stack(
      alignment: Alignment.topLeft,
      children: [
        SlideTransition(
          position: roll.progress.drive(Tween(begin: start, end: Offset.zero)),
          child: _text(digit, style),
        ),
        if (replacedDigit != null)
          Positioned.fill(
            child: SlideTransition(
              position: roll.progress.drive(
                Tween(begin: Offset.zero, end: end),
              ),
              child: _text(replacedDigit, style),
            ),
          ),
      ],
    );
    return ClipRect(
      child: SelectionContainer.maybeOf(context) == null
          ? digits
          : _selectable(digits),
    );
  }

  /// [digits] over the new digit at rest, unseen, which a selection takes in
  /// their place: it orders texts by where they stand, and [digits] move.
  Widget _selectable(Widget digits) => Stack(
    children: [
      _text(digit, style.copyWith(color: const Color(0x00000000))),
      Positioned.fill(child: SelectionContainer.disabled(child: digits)),
    ],
  );

  Widget _text(String digit, TextStyle style) =>
      numberTextPlaced(digit, style: style, strutStyle: strutStyle);
}

/// A [text] that stands in the line of a number as a box of its own.
@internal
Text numberTextPlaced(
  String text, {
  required TextStyle style,
  required StrutStyle strutStyle,
}) => Text(
  text,
  style: style,
  strutStyle: strutStyle,
  textDirection: TextDirection.ltr,
  textAlign: TextAlign.center,
  // The line around it scales what it holds.
  textScaler: TextScaler.noScaling,
  softWrap: false,
  maxLines: 1,
);
