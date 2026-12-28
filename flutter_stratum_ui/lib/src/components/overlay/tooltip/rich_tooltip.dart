import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_end.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/tooltip_action.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The tail's width where it leaves the bubble, from the Figma set.
const double _tailWidth = 14;

/// The width of the stroke around the bubble.
const double _strokeWidth = 0.5;

/// The share of the default border color the stroke keeps.
const double _strokeAlpha = 0.1;

/// The width of the content, inside the padding, from the Figma set.
const double _contentWidth = 156;

/// Draws the richer hint bubble: a title, a short body, and an optional media
/// preview, shortcut, and up to two actions, with a pointing tail.
///
/// Also called: Rich Hint, Feature Callout. The bubble only draws; it places,
/// opens, and closes nothing. Its width is the Figma width, or [customWidth]
/// when set, the tail not counted: a start or end tail sits outside it. Taller
/// than its parent allows, it keeps that height and scrolls its content.
///
/// ## Use when
///
/// - A feature needs a sentence of context and a call to action
///
/// ## Don't use when
///
/// - One short phrase is enough; use a simple tooltip instead
/// - The user works in the panel; use a popover instead
///
/// ## Content
///
/// - Write [title] in one short phrase under about 50 characters, in sentence
///   case, and [description] in one or two plain sentences
/// - Give each action a verb label, and at most two actions
/// - A null or empty [title], [description], [primaryActionLabel], or
///   [secondaryActionLabel] draws nothing for that part
/// - The caps of [shortcut] show while the hint visibility shows hints
///
/// ## Accessibility
///
/// - With no action and no preview that opens, the bubble stays hidden from
///   the screen reader: its text names or describes the trigger, which carries
///   the label
/// - With an action or a preview that opens, the bubble reads as a region
///   named by [title], or by the label of the trigger holding it when it has
///   none; each action reads as a button named by its label and takes a Tab
///   stop in reading order; the bubble adds no tap target of its own; a tap on
///   the bubble or the shortcut caps runs nothing
/// - A scrolling bubble with no control takes no Tab stop for its scroll box
/// - Wraps its text and grows with it at a larger text scale
/// - Moves and resizes nothing itself, so reduced motion changes nothing
class StratumRichTooltip extends StratumStatelessWidget {
  const new({
    super.key,
    this.title,
    this.description,
    this.image,
    this.shortcut,
    this.primaryActionLabel,
    this.secondaryActionLabel,
    this.tailSide,
    this.tailOffset = 0.5,
    super.customWidth,
    super.themeMode,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  /// The bold first line; null or empty shows no title.
  final String? title;

  /// The body under the title; null or empty shows no description.
  final String? description;

  /// A preview above the text; it takes no file name and no remove button.
  ///
  /// It draws in the dark theme, as the bubble does. One that opens makes the
  /// bubble interactive, as an action does.
  final StratumMediaPreview? image;

  /// The shortcut whose resolved keys draw on the bubble's own color; null
  /// shows none. A scope above declares it, and the hint visibility decides
  /// whether its caps show.
  final StratumKeyboardShortcut? shortcut;

  /// The label of the first action; null or empty shows no first action.
  final String? primaryActionLabel;

  /// The label of the second action; null or empty shows no second action.
  final String? secondaryActionLabel;

  /// The side of the bubble the tail points out of; null draws no tail.
  ///
  /// `start` and `end` follow the text direction.
  final StratumOverlaySide? tailSide;

  /// Where the tail sits along its edge, from 0 to 1.
  ///
  /// Measured from the edge's visual left on the top and bottom, and from its
  /// top on the start and end side; the tail stays clear of the corners.
  final double tailOffset;

  /// Runs when the first action is pressed.
  final VoidCallback? onPrimaryPressed;

  /// Runs when the second action is pressed.
  final VoidCallback? onSecondaryPressed;

  /// Whether the bubble holds a control: a shown action, or a preview that
  /// opens.
  @internal
  bool get holdsControls =>
      _isShown(primaryActionLabel) ||
      _isShown(secondaryActionLabel) ||
      (image?.opensViewer ?? false);

  @override
  Widget build(BuildContext context) {
    assert(
      image?.fileName == null && image?.onRemove == null,
      'StratumRichTooltip.image takes no fileName and no onRemove.',
    );
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final shape = OverlayBubbleBorder(
      radius: BorderRadius.circular(theme.radius.xl2),
      tailWidth: _tailWidth,
      tailHeight: richTooltipTailHeight,
      tailSide: tailSide,
      tailOffset: tailOffset,
      side: BorderSide(
        color: theme.color.border.defaults.normal.withValues(
          alpha: _strokeAlpha,
        ),
        width: _strokeWidth,
      ),
    );
    final inset = shape.dimensions.resolve(Directionality.of(context));
    final padding = EdgeInsets.all(theme.space.sm);
    final hint = ShortcutHint.of(
      context,
      shortcut,
      componentDisabled: false,
      ownAction: null,
      registersWithTrigger: false,
    );
    final bubble = MediaGroundEnd(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: theme.color.background.control.tooltip,
          shape: shape,
          shadows: theme.shadow.level3,
        ),
        child: ContainerLayout(
          style: WidgetStyle(
            padding: inset,
            width:
                (customWidth ?? _contentWidth + padding.horizontal) +
                inset.horizontal,
          ),
          // A bubble with no control is never interactive: its scroll takes no
          // focus.
          child: ExcludeFocus(
            excluding: !holdsControls,
            child: ContainerLayout(
              style: WidgetStyle(padding: padding),
              scroll: const Scroll(),
              child: _content(context, theme, hint, isRegion: holdsControls),
            ),
          ),
        ),
      ),
    );
    return holdsControls
        ? _region(context, bubble)
        : ExcludeSemantics(child: bubble);
  }

  /// Reads [bubble] as a region named by [title], else by the trigger's label.
  Widget _region(BuildContext context, Widget bubble) {
    final name = _isShown(title)
        ? title
        : TooltipActionScope.maybeOf(context)?.triggerLabel;
    final isNamed = _isShown(name);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: isNamed ? SemanticsRole.region : null,
      label: isNamed ? name : null,
      child: bubble,
    );
  }

  Widget _content(
    BuildContext context,
    StratumTheme theme,
    ShortcutHint hint, {
    required bool isRegion,
  }) {
    final caps = hint.capsKeys;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: theme.space.sm,
      children: [
        // The bubble's fill is dark in every theme, as for its actions.
        if (image case final image?)
          MediaPreviewPartsScope(themeMode: ThemeMode.dark, child: image),
        if (_isShown(title) || _isShown(description))
          _text(context, theme, isRegion: isRegion),
        if (caps != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            // The trigger reads the key names; a disabled look adds no node.
            child: ExcludeSemantics(
              child: StratumDisabled(
                disabled: hint.capsDimmed,
                child: StratumShortcutGroup(keys: caps, onColor: true),
              ),
            ),
          ),
        if (_isShown(primaryActionLabel) || _isShown(secondaryActionLabel))
          TooltipAction(
            primaryLabel: primaryActionLabel,
            secondaryLabel: secondaryActionLabel,
            onPrimaryPressed: onPrimaryPressed,
            onSecondaryPressed: onSecondaryPressed,
          ),
      ],
    );
  }

  Widget _text(
    BuildContext context,
    StratumTheme theme, {
    required bool isRegion,
  }) {
    final title = this.title;
    final description = this.description;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: theme.space.xs4,
      children: [
        if (title != null && title.isNotEmpty)
          _titleText(context, title, isNamedByTitle: isRegion),
        if (description != null && description.isNotEmpty)
          Text(
            description,
            style: StratumTextStyle.body.s12.regular.colorPrimaryOnColor.build(
              context,
            ),
          ),
      ],
    );
  }

  /// The title; read once, since a region named by it already speaks it.
  Widget _titleText(
    BuildContext context,
    String title, {
    required bool isNamedByTitle,
  }) {
    final text = Text(
      title,
      style: StratumTextStyle.body.s12.semiBold.colorPrimaryOnColor.build(
        context,
      ),
    );
    return isNamedByTitle ? ExcludeSemantics(child: text) : text;
  }

  static bool _isShown(String? text) => text != null && text.isNotEmpty;
}
