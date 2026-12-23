/// @docImport 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion_group.dart';
library;

import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/show.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion_group.dart'
    show AccordionGroupScope;
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion_header.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows or hides a body of any content under one header, such as the
/// advanced settings of a form.
///
/// Also called: Collapsible, Expansion panel, Disclosure.
/// [StratumAccordion.text] takes a string instead of a widget and draws it as
/// the section's text.
///
/// Fills the width its parent gives. [style] picks one of three Figma looks
/// and [size] one of large, medium, and small, large by default whatever the
/// theme's default size; any other explicit size fails an assertion. The
/// header is at least as tall as its size draws, and its label and helper
/// texts wrap and grow it at a larger text scale. A tap, a click, Enter, or
/// Space on the header toggles the section. With [expanded] set the caller
/// owns the state and [onExpansionChanged] reports each request; with it null
/// the section keeps its own state, starting from [initiallyExpanded], and a
/// [PageStorageKey] on the section keeps that state through a lazy list. A
/// [customHeight] picks the largest size that fits and sets the header height,
/// never below the small header. Inside a [StratumAccordionGroup] the group's
/// style, size, width, and header height win over the section's own.
///
/// ## Use when
///
/// - Secondary content, such as advanced settings or a filter list, should
///   stay closed until asked for
///
/// ## Don't use when
///
/// - The body is plain text only; use [StratumAccordion.text] instead
/// - The content is a multi-level hierarchy; use a tree view instead
///
/// ## Accessibility
///
/// - Reads the [label] and the helper texts in full; the [icon] and the caret
///   are decorative and hidden from the screen reader
/// - Reads the header as a button with its open or closed state, and the
///   spinner of [loading] as a busy announcement
/// - Hides a closed body from Tab and the screen reader
/// - Wraps its texts and grows the header at a larger text scale
class StratumAccordion extends StratumStatefulWidget {
  const new({
    super.key,
    required this.label,
    required Widget this.body,
    this.helperText,
    this.helperEndText,
    this.icon,
    this.caretSide = StratumAccordionCaretSide.start,
    this.expanded,
    this.initiallyExpanded = false,
    this.expandedLabel,
    this.collapsedLabel,
    this.loadingLabel,
    super.windowSize,
    this.style,
    super.size,
    super.customWidth,
    super.customHeight,
    super.state,
    super.disabled,
    super.loading,
    super.themeMode,
    this.onExpansionChanged,
    this.customStyle,
  }) : content = null,
       assert(label != '', 'A StratumAccordion needs a label.'),
       assert(
         helperText != '',
         'A StratumAccordion helperText must not be empty.',
       ),
       assert(
         helperEndText != '',
         'A StratumAccordion helperEndText must not be empty.',
       ),
       assert(
         expandedLabel != '',
         'A StratumAccordion expandedLabel must not be empty.',
       ),
       assert(
         collapsedLabel != '',
         'A StratumAccordion collapsedLabel must not be empty.',
       ),
       assert(
         loadingLabel != '',
         'A StratumAccordion loadingLabel must not be empty.',
       );

  /// A section whose body is [content], drawn as the section's plain text.
  const new text({
    super.key,
    required this.label,
    required String this.content,
    this.helperText,
    this.helperEndText,
    this.icon,
    this.caretSide = StratumAccordionCaretSide.start,
    this.expanded,
    this.initiallyExpanded = false,
    this.expandedLabel,
    this.collapsedLabel,
    this.loadingLabel,
    super.windowSize,
    this.style,
    super.size,
    super.customWidth,
    super.customHeight,
    super.state,
    super.disabled,
    super.loading,
    super.themeMode,
    this.onExpansionChanged,
    this.customStyle,
  }) : body = null,
       assert(label != '', 'A StratumAccordion needs a label.'),
       assert(content != '', 'A StratumAccordion.text needs content.'),
       assert(
         helperText != '',
         'A StratumAccordion helperText must not be empty.',
       ),
       assert(
         helperEndText != '',
         'A StratumAccordion helperEndText must not be empty.',
       ),
       assert(
         expandedLabel != '',
         'A StratumAccordion expandedLabel must not be empty.',
       ),
       assert(
         collapsedLabel != '',
         'A StratumAccordion collapsedLabel must not be empty.',
       ),
       assert(
         loadingLabel != '',
         'A StratumAccordion loadingLabel must not be empty.',
       );

  /// The header's name, such as "Shipping options".
  final String label;

  /// Any widget; set by the default constructor.
  final Widget? body;

  /// The plain text of the body; set by [StratumAccordion.text].
  final String? content;

  /// A line under the [label]; null shows none.
  final String? helperText;

  /// A short text at the header end, such as "3 selected"; null shows none.
  final String? helperEndText;

  /// Shown before the label, sized by the section and hidden from the screen
  /// reader; null shows none.
  final Widget? icon;

  /// Which end of the header holds the caret.
  final StratumAccordionCaretSide caretSide;

  /// Whether the body shows; null follows [initiallyExpanded].
  final bool? expanded;

  /// Called with the new state when the header toggles.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether the body shows at first when [expanded] is null.
  final bool initiallyExpanded;

  /// The screen reader's name for the open state; null reads the built-in.
  final String? expandedLabel;

  /// The screen reader's name for the closed state; null reads the built-in.
  final String? collapsedLabel;

  /// The screen reader's name for the busy state; null reads the built-in.
  final String? loadingLabel;

  /// The look; null draws [StratumAccordionStyle.simple].
  final StratumAccordionStyle? style;

  /// The section's own colors over the theme's, field by field.
  final StratumAccordionCustomStyle? customStyle;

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

  @override
  State<StratumAccordion> createState() => _StratumAccordionState();
}

class _StratumAccordionState extends State<StratumAccordion> {
  /// The open state while [StratumAccordion.expanded] is null.
  late bool _open;

  /// The bucket that keeps the open state of a section with a
  /// [PageStorageKey], null for one with none.
  PageStorageBucket? get _bucket =>
      widget.key is PageStorageKey ? PageStorage.maybeOf(context) : null;

  bool get _shown => widget.expanded ?? _open;

  @override
  void initState() {
    super.initState();
    final stored = _bucket?.readState(context);
    _open = stored is bool ? stored : widget.initiallyExpanded;
  }

  @override
  void didUpdateWidget(StratumAccordion oldWidget) {
    super.didUpdateWidget(oldWidget);
    final last = oldWidget.expanded;
    if (last != null && widget.expanded == null) _open = last;
  }

  /// Asks for the other state; a controlled section only reports it.
  void _toggle() {
    final next = !_shown;
    if (widget.expanded == null) {
      setState(() => _open = next);
      _bucket?.writeState(context, next);
    }
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final group = AccordionGroupScope.maybeOf(context);
    final look = group?.style ?? widget.style ?? StratumAccordionStyle.simple;
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumAccordionMetrics.of(look, step).headerHeight,
      steps: StratumAccordion._steps,
    );
    assert(
      group != null ||
          widget.size == null ||
          StratumAccordion._steps.contains(widget.size),
      'A StratumAccordion draws the sizes large, medium, and small only, '
      'not ${widget.size?.name} as its size.',
    );
    final step = StratumAccordionMetrics.stepOf(group?.size ?? fit.step);
    // A group owns its rows' width and header height, as it owns their style
    // and size.
    final width = group == null ? fit.width : null;
    final height = group == null ? fit.height : null;
    final joined = group?.joined ?? false;
    final metrics = StratumAccordionMetrics.of(look, step);
    final colors = _colorsOf(theme, look);
    final open = _shown;
    final inset = metrics.headerInset;
    final radius = joined
        ? 0.0
        : step == WidgetSize.small
        ? theme.radius.sm
        : theme.radius.md;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      style: WidgetStyle(
        width: width,
        padding: SpaceDirectional.insetOnly(
          start: metrics.boxInset,
          end: metrics.boxInset,
        ),
        backgroundColor: colors.fill,
        border: colors.border == null || joined
            ? null
            : Border.all(
                color: colors.border!,
                width: metrics.borderWidth,
                strokeAlign: look == StratumAccordionStyle.outline
                    ? BorderSide.strokeAlignOutside
                    : BorderSide.strokeAlignInside,
              ),
        borderRadius: BorderRadius.circular(radius),
      ),
      children: [
        AccordionHeader(
          label: widget.label,
          helperText: widget.helperText,
          helperEndText: widget.helperEndText,
          icon: widget.icon,
          onToggle: _toggle,
          loading: widget.loading,
          forcedState: widget.state,
          themeMode: widget.themeMode,
          expandedLabel: widget.expandedLabel,
          collapsedLabel: widget.collapsedLabel,
          loadingLabel: widget.loadingLabel,
          radius: radius,
          metrics: metrics,
          expanded: open,
          caretSide: widget.caretSide,
          minHeight: height == null
              ? 0
              : math.max(
                  height,
                  StratumAccordionMetrics.of(
                    look,
                    WidgetSize.small,
                  ).headerHeight,
                ),
          inset: inset,
          labelColor: colors.label,
          iconColor: colors.icon,
          helperColor: colors.helper,
          hoverColor: look == StratumAccordionStyle.simple
              ? null
              : theme.color.state.hoverLight,
          pressColor: look == StratumAccordionStyle.simple
              ? null
              : theme.color.state.pressLight,
        ),
        Show(
          visible: open,
          child: _bodyOf(context, theme, look, metrics, inset),
        ),
      ],
    );
  }

  Widget _bodyOf(
    BuildContext context,
    StratumTheme theme,
    StratumAccordionStyle look,
    StratumAccordionMetrics metrics,
    double inset,
  ) {
    final text = widget.content;
    final shown = text == null
        ? AccordionGroupScope.none(child: widget.body!)
        : _contentOf(context, text, metrics, theme.color.text.defaults.primary);
    final panel = look == StratumAccordionStyle.shaded
        ? ContainerLayout(
            style: WidgetStyle(
              backgroundColor: theme.color.background.defaults.normal,
              borderRadius: BorderRadius.circular(theme.radius.xs),
              padding: text == null
                  ? null
                  : EdgeInsets.symmetric(
                      vertical: metrics.textPanelInset,
                      horizontal: metrics.textPanelSide,
                    ),
            ),
            child: shown,
          )
        : shown;
    return ContainerLayout(
      style: WidgetStyle(
        padding: SpaceDirectional.insetOnly(
          start: text == null ? 0 : _textStartOf(look, metrics, inset),
          end: text == null || look == StratumAccordionStyle.shaded
              ? 0
              : metrics.textBodyEnd,
          bottom: text == null
              ? metrics.expandedBottomInset
              : metrics.textExpandedBottomInset,
        ),
      ),
      child: panel,
    );
  }

  /// Where the text of a text section starts: under the label of a simple or
  /// outlined section, after a spacer for the caret at the start and one for
  /// the icon; a shaded section pads its panel instead.
  double _textStartOf(
    StratumAccordionStyle look,
    StratumAccordionMetrics metrics,
    double inset,
  ) {
    if (look == StratumAccordionStyle.shaded) return 0;
    final caret = widget.caretSide == StratumAccordionCaretSide.start
        ? metrics.caretBox + metrics.headerGap
        : 0.0;
    final icon = widget.icon == null
        ? 0.0
        : metrics.iconSide + metrics.headerGap;
    return inset + caret + icon;
  }

  Widget _contentOf(
    BuildContext context,
    String text,
    StratumAccordionMetrics metrics,
    Color color,
  ) {
    final base = metrics.contentSize == FontSize.s12
        ? StratumTextStyle.body
        : StratumTextStyle.paragraph;
    return Text(
      text,
      style: base
          .copyWith(fontSize: metrics.contentSize)
          .regular
          .color(color)
          .build(context),
    );
  }

  _AccordionColors _colorsOf(StratumTheme theme, StratumAccordionStyle look) {
    final c = theme.color;
    final custom = widget.customStyle;
    final (fill, border) = switch (look) {
      StratumAccordionStyle.simple => (null, null),
      StratumAccordionStyle.outline => (
        c.background.control.input,
        c.border.defaults.normal,
      ),
      StratumAccordionStyle.shaded => (
        c.button.shaded.normal,
        c.border.control.shaded,
      ),
    };
    return _AccordionColors(
      fill: custom?.background ?? fill,
      border: border == null ? null : custom?.borderColor ?? border,
      label: custom?.foreground ?? c.text.defaults.primary,
      icon: custom?.foreground ?? c.icon.defaults.primary,
      helper: custom?.helperColor ?? c.text.defaults.secondary,
    );
  }
}

/// The colors one section draws, after the style's and the instance's.
class _AccordionColors {
  const new({
    required this.fill,
    required this.border,
    required this.label,
    required this.icon,
    required this.helper,
  });

  final Color? fill;
  final Color? border;
  final Color label;
  final Color icon;
  final Color helper;
}
