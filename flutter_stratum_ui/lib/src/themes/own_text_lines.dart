import 'package:material_ui/material_ui.dart';

/// Marks the text below it as inside a slot of a bar, which draws it on one
/// line, and holds the line count and overflow that stood around the slot.
/// Internal: the barrel leaves it out.
class BarSlotScope extends InheritedWidget {
  /// Creates the mark of one slot over [child].
  const new({
    super.key,
    required this.maxLines,
    required this.overflow,
    required super.child,
  }) : _isInSlot = true;

  /// Creates the end of a slot's mark: the text below [child] is in no slot.
  const new _ended({required super.child})
    : maxLines = null,
      overflow = TextOverflow.clip,
      _isInSlot = false;

  /// The line count around the slot.
  final int? maxLines;

  /// The overflow around the slot.
  final TextOverflow overflow;

  final bool _isInSlot;

  /// The mark of the slot around [context], or null outside a slot.
  static BarSlotScope? maybeOf(BuildContext context) =>
      _ofSlot(context.dependOnInheritedWidgetOfExactType<BarSlotScope>());

  /// [child], which a route builds away from [from], with the lines around
  /// [from]'s slot in place of the slot's one line it captured there.
  static Widget leave(BuildContext from, Widget child) {
    final scope = _ofSlot(from.getInheritedWidgetOfExactType<BarSlotScope>());
    if (scope == null) return child;
    return BarSlotScope(
      maxLines: scope.maxLines,
      overflow: scope.overflow,
      child: OwnTextLines(child: child),
    );
  }

  /// [child] with the lines around [context] put back under a widget that sets
  /// a default text style anew, as a `Material` does; outside a slot, [child].
  static Widget resume(BuildContext context, {required Widget child}) {
    if (maybeOf(context) == null) return child;
    final around = DefaultTextStyle.of(context);
    return DefaultTextStyle.merge(
      maxLines: around.maxLines,
      overflow: around.overflow,
      child: child,
    );
  }

  static BarSlotScope? _ofSlot(BarSlotScope? scope) =>
      scope != null && scope._isInSlot ? scope : null;

  @override
  bool updateShouldNotify(BarSlotScope oldWidget) =>
      maxLines != oldWidget.maxLines ||
      overflow != oldWidget.overflow ||
      _isInSlot != oldWidget._isInSlot;
}

/// Gives the text below it its own lines again, as on a surface a widget opens,
/// such as a menu or a field: in a slot of a bar it puts back the lines around
/// the slot and ends the slot; outside one it adds nothing. Internal: the
/// barrel leaves it out.
class OwnTextLines extends StatelessWidget {
  /// Creates the reset around [child].
  const new({super.key, required this.child});

  /// The content that keeps its own lines.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final slot = BarSlotScope.maybeOf(context);
    if (slot == null) return child;
    final around = DefaultTextStyle.of(context);
    return BarSlotScope._ended(
      child: DefaultTextStyle(
        style: around.style,
        textAlign: around.textAlign,
        softWrap: around.softWrap,
        overflow: slot.overflow,
        maxLines: slot.maxLines,
        textWidthBasis: around.textWidthBasis,
        textHeightBehavior: around.textHeightBehavior,
        child: child,
      ),
    );
  }
}
