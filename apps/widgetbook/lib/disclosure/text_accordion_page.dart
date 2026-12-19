import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows or hides a string under one header, such as the answer to a
/// frequently asked question.
///
/// The catalog page of `StratumAccordion.text`: it takes the same parameters
/// and draws that constructor, so the Text accordion has a page of its own
/// beside the slot Accordion, as the Figma Accordion page holds both sets.
///
/// ## Use when
///
/// - The body is plain text, such as an answer or a short description
///
/// ## Don't use when
///
/// - The body holds widgets of your own; use the Accordion with a body
/// - The content is a multi-level hierarchy; use a tree view instead
///
/// ## Accessibility
///
/// - Reads the label and the helper texts in full as a button with its open
///   or closed state; the icon and the caret are decorative
/// - Hides a closed body from Tab and the screen reader
/// - Wraps its texts and grows the header at a larger text scale
class TextAccordionPage extends StatelessWidget {
  /// Creates the text accordion page.
  const TextAccordionPage({
    super.key,
    required this.label,
    required this.content,
    this.helperText,
    this.helperEndText,
    this.icon,
    this.caretSide = StratumAccordionCaretSide.start,
    this.expanded,
    this.onExpansionChanged,
    this.initiallyExpanded = false,
    this.expandedLabel,
    this.collapsedLabel,
    this.loadingLabel,
    this.windowSize,
    this.style,
    this.size,
    this.customWidth,
    this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.themeMode,
    this.customStyle,
  });

  final String label;
  final String content;
  final String? helperText;
  final String? helperEndText;
  final Widget? icon;
  final StratumAccordionCaretSide caretSide;
  final bool? expanded;
  final ValueChanged<bool>? onExpansionChanged;
  final bool initiallyExpanded;
  final String? expandedLabel;
  final String? collapsedLabel;
  final String? loadingLabel;
  final WindowSize? windowSize;
  final StratumAccordionStyle? style;
  final WidgetSize? size;
  final double? customWidth;
  final double? customHeight;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final ThemeMode? themeMode;
  final StratumAccordionCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) => StratumAccordion.text(
    label: label,
    content: content,
    helperText: helperText,
    helperEndText: helperEndText,
    icon: icon,
    caretSide: caretSide,
    expanded: expanded,
    onExpansionChanged: onExpansionChanged,
    initiallyExpanded: initiallyExpanded,
    expandedLabel: expandedLabel,
    collapsedLabel: collapsedLabel,
    loadingLabel: loadingLabel,
    windowSize: windowSize,
    style: style,
    size: size,
    customWidth: customWidth,
    customHeight: customHeight,
    state: state,
    disabled: disabled,
    loading: loading,
    themeMode: themeMode,
    customStyle: customStyle,
  );
}
