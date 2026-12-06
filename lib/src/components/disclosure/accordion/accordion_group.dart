import 'package:flutter_stratum_ui/src/src.dart';

/// The space between the rows of a simple group, and the thickness of the
/// line between the rows of an outline group.
const double _hairline = 1;

/// Shows several [StratumAccordion] rows as one list, such as an FAQ.
///
/// Also called: Accordion list, FAQ list.
/// Every row stays an independent section with its own open state, so any
/// number of rows stay open at once and opening one never closes another.
/// The group's [style] and [size] apply to every row and win over a row's
/// own; a null [style] draws simple rows and a null [size] is large whatever
/// the theme's default size, and any other explicit size fails an
/// assertion. A [customHeight] picks the largest size whose header fits it.
/// Under [StratumAccordionStyle.outline] the rows join in one bordered box
/// with a line between rows; under shaded they sit apart by a gap that grows
/// with the size. Fills the width its parent gives unless [customWidth] sets
/// one. A row's own width and header height give way to the group's.
///
/// ## Use when
///
/// - An FAQ or a settings category has several related sections, each with
///   its own header
///
/// ## Don't use when
///
/// - Only one section collapses; use a single [StratumAccordion] instead
/// - The content is a multi-level hierarchy; use a tree view instead
///
/// ## Accessibility
///
/// - Adds no role of its own; each header is a button that reads its open or
///   closed state, so put a heading above the group to name the list
/// - Tab reaches each header in row order, entering an open row's body
///   before the next header
class StratumAccordionGroup extends StratumStatelessWidget {
  const new({
    super.key,
    required this.children,
    this.style,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.themeMode,
    super.windowSize,
  });

  /// The rows, in order; any number, none included.
  final List<StratumAccordion> children;

  /// The look of every row; null draws simple rows.
  final StratumAccordionStyle? style;

  /// The sizes Figma draws for the section, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// Large when [size] is null, whatever the theme's default size.
  @override
  WidgetSize resolveDefaultSize(BuildContext context) =>
      size ?? WidgetSize.large;

  /// False: each row draws the disabled look part by part, so the group
  /// does not dim its rows a second time.
  @override
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    assert(
      size == null || _steps.contains(size),
      'A StratumAccordionGroup draws the sizes large, medium, and small '
      'only, not ${size?.name} as its size.',
    );
    if (children.isEmpty) return const SizedBox.shrink();
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final look = style ?? StratumAccordionStyle.simple;
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumAccordionMetrics.of(look, step).headerHeight,
      steps: _steps,
    );
    final step = StratumAccordionMetrics.stepOf(fit.step);
    final metrics = StratumAccordionMetrics.of(look, step);
    final joined = look == StratumAccordionStyle.outline;
    final border = theme.color.border.defaults.normal;
    return AccordionGroupScope(
      style: look,
      size: step,
      joined: joined,
      disabled: disabled,
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        style: WidgetStyle(
          width: fit.width,
          border: joined
              ? Border.all(
                  color: border,
                  width: metrics.borderWidth,
                  strokeAlign: BorderSide.strokeAlignOutside,
                )
              : null,
          borderRadius: joined
              ? BorderRadius.circular(
                  step == WidgetSize.small ? theme.radius.sm : theme.radius.md,
                )
              : null,
          clipBehavior: joined ? Clip.antiAlias : null,
        ),
        children: [
          // One separator of one type between every two rows in every
          // style: the rows are unkeyed, and a list keeps the state of an
          // unkeyed middle child only while its neighbors keep their types,
          // so a row keeps its open state when the style changes.
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0)
              ContainerLayout(
                style: WidgetStyle(
                  height: joined
                      ? metrics.borderWidth
                      : _gapOf(theme, look, step),
                  backgroundColor: joined ? border : null,
                ),
              ),
            children[index],
          ],
        ],
      ),
    );
  }

  /// The space between rows that do not join: a hairline for simple, and
  /// shaded steps of 8, 6, and 4 px from large to small.
  double _gapOf(
    StratumTheme theme,
    StratumAccordionStyle look,
    WidgetSize step,
  ) {
    if (look != StratumAccordionStyle.shaded) return _hairline;
    return switch (step) {
      WidgetSize.large => theme.space.xs2,
      WidgetSize.medium => theme.space.xs3,
      WidgetSize.small ||
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => theme.space.xs4,
    };
  }
}

/// Hands the group's style, size, and joined box to the rows below it.
///
/// A row reads it through [maybeOf]: the group's style and size win over the
/// row's own, and a joined row draws no border or corner radius, since the
/// group draws the one box around all rows.
class AccordionGroupScope extends InheritedWidget {
  const new({
    super.key,
    required this.style,
    required this.size,
    required this.joined,
    required this.disabled,
    required super.child,
  }) : active = true;

  /// Ends the group above [child], so a section inside it stands alone.
  ///
  /// It carries no disabled state: the row's body already fades once under a
  /// disabled group, and a section inside it adds no dim of its own.
  const new none({super.key, required super.child})
    : style = StratumAccordionStyle.simple,
      size = WidgetSize.medium,
      joined = false,
      disabled = false,
      active = false;

  /// The look every row draws.
  final StratumAccordionStyle style;

  /// The drawn size step every row draws.
  final WidgetSize size;

  /// Whether the rows share the group's one border, so a row draws none.
  final bool joined;

  /// Whether the group is disabled; its rows then draw the disabled look
  /// part by part, since the group fades nothing itself.
  final bool disabled;

  /// Whether this scope hands a group to the rows below; false for the scope
  /// a row puts around its body so a section inside it stands alone.
  final bool active;

  /// The nearest group above [context], null when the row stands alone or
  /// sits in the body of a group's row; registers a dependency.
  static AccordionGroupScope? maybeOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AccordionGroupScope>();
    return scope != null && scope.active ? scope : null;
  }

  /// Whether the group above [context] is disabled; false with no group and
  /// inside a section that stands alone in a row's body.
  static bool disabledOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AccordionGroupScope>()
          ?.disabled ??
      false;

  @override
  bool updateShouldNotify(AccordionGroupScope oldWidget) =>
      style != oldWidget.style ||
      size != oldWidget.size ||
      joined != oldWidget.joined ||
      active != oldWidget.active ||
      disabled != oldWidget.disabled;
}
