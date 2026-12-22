/// The size of a widget, ordered from smallest to largest.
///
/// Compare sizes with the operators, e.g. `size <= WidgetSize.small`.
enum WidgetSize {
  extraTiny,
  tiny,
  small,
  medium,
  large,
  huge,
  extraHuge;

  bool get isExtraTiny => this == extraTiny;
  bool get isTiny => this == tiny;
  bool get isSmall => this == small;
  bool get isMedium => this == medium;
  bool get isLarge => this == large;
  bool get isHuge => this == huge;
  bool get isExtraHuge => this == extraHuge;

  bool operator <(WidgetSize other) => index < other.index;

  bool operator <=(WidgetSize other) => index <= other.index;

  bool operator >(WidgetSize other) => index > other.index;

  bool operator >=(WidgetSize other) => index >= other.index;
}
