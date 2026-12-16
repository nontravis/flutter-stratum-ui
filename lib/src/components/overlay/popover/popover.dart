import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_region_name.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/stratum_popover_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/base_popover.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The width of the popover, from the Figma set.
const double _figmaWidth = 340;

/// Draws the content of a popover: an optional image, a title, a description,
/// a link, a slot of the caller's own, and up to three buttons, on a
/// [StratumBasePopover].
///
/// Also called: Panel, Flyout. The popover only draws; it places and opens
/// nothing. A button closes the container popover it sits in, then runs its
/// callback, unless its `...ClosesPopover` flag is false, and does no more on
/// its own. Its width is the Figma width, or
/// [customWidth] when set. The compact [type] draws the [content] slot alone
/// and ignores every other part. A [tailSide] draws the pointing tail on that
/// side; a container passes the side and offset its overlay reports.
///
/// ## Use when
///
/// - A control opens details or a quick task, such as a short form or a few
///   options, and the user then returns to the page
///
/// ## Don't use when
///
/// - The content is a hint that closes on its own; use a tooltip instead
/// - The task is long, scrolls, or must block the page; use a modal instead
///
/// ## Content
///
/// - Write [title] in a short phrase of five words or fewer, in sentence case,
///   and [description] in one to three sentences
/// - Give it one primary button, and add a secondary one only for a real
///   alternative
/// - A null or empty [title], [description], [primaryLabel], [secondaryLabel],
///   or [tertiaryLabel] draws nothing for that part
///
/// ## Accessibility
///
/// - Each button reads as a button named by its label, and [link] reads as
///   the link its caller builds; all take a Tab stop in reading order
/// - Inside a container the title names the popover's region, so the title
///   text itself is not read a second time
/// - The popover adds no tap target of its own
/// - Wraps its text and grows with it at a larger text scale
/// - Moves and resizes nothing itself, so reduced motion changes nothing
/// - The light description reads under 4.5:1, which is the Figma look
class StratumPopover extends StratumStatelessWidget {
  const new({
    super.key,
    this.title,
    this.description,
    this.image,
    this.link,
    this.content,
    this.primaryLabel,
    this.secondaryLabel,
    this.tertiaryLabel,
    this.primaryClosesPopover = true,
    this.secondaryClosesPopover = true,
    this.tertiaryClosesPopover = true,
    this.tailSide,
    this.tailOffset = 0.5,
    this.type = StratumPopoverType.full,
    super.customWidth,
    super.themeMode,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
    this.onTertiaryPressed,
  });

  /// The first line; null or empty shows no title.
  ///
  /// Only the full look draws it.
  final String? title;

  /// The body under the title; null or empty shows no description.
  ///
  /// Only the full look draws it.
  final String? description;

  /// A picture above the text; the caller builds it with its own label.
  ///
  /// Only the full look draws it.
  final StratumImage? image;

  /// A link under the text, a `StratumLinkText` the caller builds.
  ///
  /// Only the full look draws it.
  final Widget? link;

  /// The slot under the link, for content of the caller's own.
  final Widget? content;

  /// The label of the first button; null or empty shows no first button.
  ///
  /// Only the full look draws it.
  final String? primaryLabel;

  /// The label of the second button; null or empty shows no second button.
  ///
  /// Only the full look draws it.
  final String? secondaryLabel;

  /// The label of the third button; null or empty shows no third button.
  ///
  /// Only the full look draws it.
  final String? tertiaryLabel;

  /// Whether the first button closes the popover before it runs its callback.
  final bool primaryClosesPopover;

  /// Whether the second button closes the popover before it runs its callback.
  final bool secondaryClosesPopover;

  /// Whether the third button closes the popover before it runs its callback.
  final bool tertiaryClosesPopover;

  /// The side of the popover the tail points out of; null draws no tail.
  ///
  /// `start` and `end` follow the text direction.
  final StratumOverlaySide? tailSide;

  /// Where the tail sits along its edge, from 0 to 1.
  ///
  /// Measured from the edge's visual left on the top and bottom, and from its
  /// top on the start and end side; the tail stays clear of the corners.
  final double tailOffset;

  /// How much of the popover draws: the full look draws every part given,
  /// the compact look the [content] slot alone.
  final StratumPopoverType type;

  /// Runs when the first button is pressed.
  final VoidCallback? onPrimaryPressed;

  /// Runs when the second button is pressed.
  final VoidCallback? onSecondaryPressed;

  /// Runs when the third button is pressed.
  final VoidCallback? onTertiaryPressed;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final isFull = type == StratumPopoverType.full;
    return StratumBasePopover(
      tailSide: tailSide,
      tailOffset: tailOffset,
      customWidth: customWidth ?? _figmaWidth,
      themeMode: themeMode,
      child: LayoutBuilder(
        builder: (context, constraints) => ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          style: isFull
              ? WidgetStyle(padding: EdgeInsets.only(bottom: theme.space.md))
              : null,
          children: [
            if (_hasBody(isFull: isFull))
              _scrolling(
                _body(context, theme, isFull: isFull),
                isBounded: constraints.hasBoundedHeight,
              ),
            if (isFull && _hasButtons) _inset(theme, _buttons(context, theme)),
          ],
        ),
      ),
    );
  }

  /// The parts that scroll when the popover is taller than its room, with the
  /// buttons kept in place under them.
  ///
  /// A popover with no control of its own, nor a slot that may hold one, is
  /// read, never tabbed into: its scroll takes no focus.
  Widget _scrolling(Widget body, {required bool isBounded}) {
    if (!isBounded) return body;
    return Flexible(
      child: ExcludeFocus(
        excluding: !_mayHoldControls,
        child: ContainerLayout(scroll: const Scroll(), child: body),
      ),
    );
  }

  /// The parts of the full look each carry the 16 px above them and, but the
  /// slot, the 16 px at each side; the slot spans the full width and sits right
  /// under the text. With no text, the slot still sits 16 px below what comes
  /// before it. The compact look draws the slot alone, at 0.
  Widget _body(
    BuildContext context,
    StratumTheme theme, {
    required bool isFull,
  }) {
    final content = this.content;
    if (!isFull) {
      return ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [if (content != null) _slot(content)],
      );
    }
    final hasText = _isShown(title) || _isShown(description) || link != null;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (image case final image?) _inset(theme, image),
        if (hasText)
          _inset(theme, _text(context, theme))
        else if (content != null)
          ContainerLayout(style: WidgetStyle(height: theme.space.md)),
        if (content != null) _slot(content),
      ],
    );
  }

  /// [child] with the 16 px above it and at each side that the full look puts
  /// around its image, text, and buttons.
  Widget _inset(StratumTheme theme, Widget child) => ContainerLayout(
    style: WidgetStyle(
      padding: EdgeInsets.fromLTRB(
        theme.space.md,
        theme.space.md,
        theme.space.md,
        0,
      ),
    ),
    child: child,
  );

  /// The slot's content, which reads its own titles: this popover's title names
  /// the region, not theirs.
  Widget _slot(Widget content) =>
      PopoverRegionName(isNamingRegion: false, child: content);

  bool _hasBody({required bool isFull}) => isFull
      ? image != null ||
            _isShown(title) ||
            _isShown(description) ||
            link != null ||
            content != null
      : content != null;

  bool get _mayHoldControls => type == StratumPopoverType.full
      ? link != null || content != null || _hasButtons
      : content != null;

  bool get _hasButtons =>
      _isShown(primaryLabel) ||
      _isShown(secondaryLabel) ||
      _isShown(tertiaryLabel);

  Widget _text(BuildContext context, StratumTheme theme) {
    final title = this.title;
    final description = this.description;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: theme.space.xs2,
      children: [
        if (title != null && title.isNotEmpty)
          // A container names the popover's region by this title, so the
          // text is left out of the tree to read once.
          ExcludeSemantics(
            excluding: PopoverRegionName.isNamed(context),
            child: Text(
              title,
              style: StratumTextStyle.header.s18.colorPrimary.build(context),
            ),
          ),
        if (description != null && description.isNotEmpty)
          Text(
            description,
            style: StratumTextStyle.paragraph.s14.regular.colorSecondary.build(
              context,
            ),
          ),
        if (link != null)
          Align(alignment: AlignmentDirectional.centerStart, child: link),
      ],
    );
  }

  Widget _buttons(BuildContext context, StratumTheme theme) => WrapLayout(
    gap: theme.space.sm,
    runGap: theme.space.xs2,
    children: [
      ?_button(
        context,
        primaryLabel,
        StratumButtonStyle.filledBrand,
        onPrimaryPressed,
        primaryClosesPopover,
      ),
      ?_button(
        context,
        secondaryLabel,
        StratumButtonStyle.shaded,
        onSecondaryPressed,
        secondaryClosesPopover,
      ),
      ?_button(
        context,
        tertiaryLabel,
        StratumButtonStyle.ghost,
        onTertiaryPressed,
        tertiaryClosesPopover,
      ),
    ],
  );

  /// A button that closes the popover this one sits in when [closes], then
  /// runs [onPressed], so a handler that pops the route is not refused by the
  /// open popover; with no [onPressed] it stays disabled.
  Widget? _button(
    BuildContext context,
    String? label,
    StratumButtonStyle style,
    VoidCallback? onPressed,
    bool closes,
  ) {
    if (!_isShown(label)) return null;
    return StratumButton(
      label: label!,
      style: style,
      themeMode: themeMode,
      onPressed: onPressed == null
          ? null
          : () {
              if (closes) StratumPopoverScope.maybeOf(context)?.close();
              onPressed();
            },
    );
  }

  static bool _isShown(String? text) => text != null && text.isNotEmpty;
}
