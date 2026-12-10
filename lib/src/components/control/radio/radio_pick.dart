import 'package:material_ui/material_ui.dart' hide Badge;

/// Tells the radios below a group whether the group can take a pick.
///
/// A read-only group, one with a null `onChanged`, blocks only the control
/// side of its rows: a read-only radio takes no input and no focus, while the
/// content side of a split row or card keeps its own press. It is not a
/// disabled scope, which blocks every part of a row.
///
/// Internal: no barrel exports this file, so it changes with no deprecation.
class RadioGroupAccess extends InheritedWidget {
  const new({super.key, required this.readOnly, required super.child});

  /// Whether the group takes no pick.
  final bool readOnly;

  /// Whether the group above [context] takes no pick; false with no group
  /// access above it. [context] rebuilds when that changes.
  static bool readOnlyOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<RadioGroupAccess>()
          ?.readOnly ??
      false;

  @override
  bool updateShouldNotify(RadioGroupAccess oldWidget) =>
      readOnly != oldWidget.readOnly;
}

/// The pick rule of a labeled, card, or tile radio: it reads the group value
/// above it and reports its own value once, never while it is selected.
///
/// Internal: no barrel exports this file, so it changes with no deprecation.
class RadioPick<T> {
  const new(this._group, this._value, {bool readOnly = false})
    : _readOnly = readOnly;

  final RadioGroupRegistry<T>? _group;
  final T _value;
  final bool _readOnly;

  /// The pick of the radio holding [value] under the group above [context].
  ///
  /// A debug build asserts when no `StratumRadioGroup<T>` or `RadioGroup<T>`
  /// is above [context], naming [owner] and [noun], such as
  /// `StratumRadioCard` and `card`.
  static RadioPick<T> of<T>(
    BuildContext context, {
    required T value,
    required String owner,
    required String noun,
  }) {
    final group = RadioGroup.maybeOf<T>(context);
    assert(
      group != null,
      '$owner<$T> needs a StratumRadioGroup<$T> or a RadioGroup<$T> above '
      'it: a $noun reads the group value and reports a pick through its '
      'group, so wrap the ${noun}s of one question in one of them.',
    );
    return RadioPick<T>(
      group,
      value,
      readOnly: RadioGroupAccess.readOnlyOf(context),
    );
  }

  /// Whether the group value equals the radio's value.
  bool get selected => _group?.groupValue == _value;

  /// Reports the value to the group when unselected; null with no group or a
  /// read-only one.
  VoidCallback? get onTap {
    final group = _group;
    if (group == null || _readOnly) return null;
    return () {
      if (group.groupValue != _value) group.onChanged(_value);
    };
  }
}
