import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_region_name.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/stratum_popover_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions_run.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/base_popover.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The width of the popover, from the Figma set.
const double _figmaWidth = 340;

/// Draws the content of a popover: an optional image, a title, a description,
/// a link, a slot of the caller's own, and up to four buttons, on a
/// [StratumBasePopover].
///
/// Also called: Panel, Flyout. The popover only draws; it places and opens
/// nothing. A button closes the container popover it sits in, then runs its
/// callback, unless its `...ClosesPopover` flag is false, and does no more on
/// its own. Its width is the Figma width, or [customWidth] when set, the tail
/// not counted. The compact [type] draws the [content] slot alone and ignores
/// every other part. A [tailSide] draws the pointing tail on that side; a
/// container passes the side and offset its overlay reports.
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
/// - Give it one main action: a primary button, or, when it confirms a
///   destructive action, the negative button beside a dismissive secondary
///   one and no primary; add a secondary button beside a primary one only for
///   a real alternative
/// - A null or empty [title], [description], [primaryLabel], [secondaryLabel],
///   [tertiaryLabel], or [negativeLabel] draws nothing for that part
/// - Give [negativeLabel] to an action that deletes or discards, drawn in the
///   destructive style
///
/// ## Accessibility
///
/// - Each button reads as a button named by its label, and [link] reads as
///   the link its caller builds; all take a Tab stop in reading order
/// - A container opens it with focus on the first control that is not the
///   negative button, or on that button when it is the only control; on web
///   and desktop a popover whose buttons scroll after the content opens on
///   that scroll
/// - Inside a container the title names the popover's region, so the title
///   text itself is not read a second time
/// - The popover adds no tap target of its own
/// - Wraps its text and grows with it at a larger text scale; with too little
///   height its content scrolls above the buttons, and buttons taller than
///   half its room scroll after the content, so nothing overflows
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
    this.negativeLabel,
    this.primaryClosesPopover = true,
    this.secondaryClosesPopover = true,
    this.tertiaryClosesPopover = true,
    this.negativeClosesPopover = true,
    this.reverse = false,
    this.tailSide,
    this.tailOffset = 0.5,
    this.type = StratumPopoverType.full,
    super.customWidth,
    super.themeMode,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
    this.onTertiaryPressed,
    this.onNegativePressed,
  });

  /// The first line; null or empty shows no title.
  ///
  /// Only the full look draws it.
  final String? title;

  /// The body under the title; null or empty shows no description.
  ///
  /// Only the full look draws it.
  final String? description;

  /// The media above the text: a `StratumImage`, which fills the width, or any
  /// widget, which keeps its own size at the start of the inset.
  ///
  /// The widget owns its semantics; the caller labels a `StratumImage`.
  ///
  /// Only the full look draws it.
  final Widget? image;

  /// A link under the text, a `StratumLinkText` the caller builds.
  ///
  /// Only the full look draws it.
  final Widget? link;

  /// The slot under the link, for content of the caller's own.
  final Widget? content;

  /// The label of the primary button; null or empty shows no primary button.
  ///
  /// Only the full look draws it.
  final String? primaryLabel;

  /// The label of the secondary button; null or empty shows no secondary
  /// button.
  ///
  /// Only the full look draws it.
  final String? secondaryLabel;

  /// The label of the tertiary button; null or empty shows no tertiary button.
  ///
  /// Only the full look draws it.
  final String? tertiaryLabel;

  /// The label of the destructive button; null or empty shows no such button.
  ///
  /// Only the full look draws it.
  final String? negativeLabel;

  /// Whether the primary button closes the popover before it runs its
  /// callback.
  final bool primaryClosesPopover;

  /// Whether the secondary button closes the popover before it runs its
  /// callback.
  final bool secondaryClosesPopover;

  /// Whether the tertiary button closes the popover before it runs its
  /// callback.
  final bool tertiaryClosesPopover;

  /// Whether the destructive button closes the popover before it runs its
  /// callback.
  final bool negativeClosesPopover;

  /// Whether the buttons run primary, secondary, tertiary, negative instead of
  /// the Figma order negative, tertiary, secondary, primary.
  ///
  /// Tab and reading order follow the drawn order either way.
  final bool reverse;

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

  /// Runs when the primary button is pressed.
  final VoidCallback? onPrimaryPressed;

  /// Runs when the secondary button is pressed.
  final VoidCallback? onSecondaryPressed;

  /// Runs when the tertiary button is pressed.
  final VoidCallback? onTertiaryPressed;

  /// Runs when the destructive button is pressed.
  final VoidCallback? onNegativePressed;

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
        builder: (context, constraints) {
          final body = _hasBody(isFull: isFull)
              ? _body(context, theme, isFull: isFull)
              : null;
          final buttons = isFull && _hasButtons
              ? _inset(theme, _buttons(context, theme))
              : null;
          final bottom = isFull ? theme.space.md : 0.0;
          if (!constraints.hasBoundedHeight) {
            return _column([?body, ?buttons], bottom: bottom);
          }
          return _PopoverScrolls(
            body: body,
            buttons: buttons,
            mayHoldControls: _mayHoldControls,
            heightLimit: constraints.maxHeight,
            bottom: bottom,
          );
        },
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
        if (image case final image?)
          _inset(
            theme,
            Align(alignment: AlignmentDirectional.centerStart, child: image),
          ),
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
      ? image != null || link != null || content != null || _hasButtons
      : content != null;

  bool get _hasButtons =>
      _isShown(primaryLabel) ||
      _isShown(secondaryLabel) ||
      _isShown(tertiaryLabel) ||
      _isShown(negativeLabel);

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

  /// The shown buttons in the drawn order, so Tab and reading order follow it.
  ///
  /// On one line the secondary and primary share the room left equally and
  /// the negative and tertiary hug, but two buttons share it equally; when
  /// the buttons do not fit one line, each takes a full-width line.
  Widget _buttons(BuildContext context, StratumTheme theme) {
    final drawn = [
      for (final role in _ButtonRole.values)
        if (_button(context, role) case final button?) (button, role.fills),
    ];
    final shown = reverse ? drawn.reversed.toList() : drawn;
    final isPair = shown.length == 2;
    return BottomActionsRun(
      spacing: theme.space.sm,
      runSpacing: theme.space.xs2,
      leastWidth: 0,
      stacks: true,
      fills: [for (final (_, fills) in shown) isPair || fills],
      children: [for (final (button, _) in shown) button],
    );
  }

  /// The button of [role], which closes the popover this one sits in when its
  /// flag says so, then runs its callback, so a handler that pops the route is
  /// not refused by the open popover; with no callback it stays disabled.
  ///
  /// Keyed by its role, so focus and press state stay with the role when
  /// another button hides or the order flips. The negative button is passed
  /// over by the opening focus unless it is the only control.
  Widget? _button(BuildContext context, _ButtonRole role) {
    final (label, onPressed, closes) = switch (role) {
      _ButtonRole.negative => (
        negativeLabel,
        onNegativePressed,
        negativeClosesPopover,
      ),
      _ButtonRole.tertiary => (
        tertiaryLabel,
        onTertiaryPressed,
        tertiaryClosesPopover,
      ),
      _ButtonRole.secondary => (
        secondaryLabel,
        onSecondaryPressed,
        secondaryClosesPopover,
      ),
      _ButtonRole.primary => (
        primaryLabel,
        onPrimaryPressed,
        primaryClosesPopover,
      ),
    };
    if (label == null || label.isEmpty) return null;
    final button = StratumButton(
      key: ValueKey(role),
      label: label,
      style: role.style,
      themeMode: themeMode,
      onPressed: onPressed == null
          ? null
          : () {
              if (closes) StratumPopoverScope.maybeOf(context)?.close();
              onPressed();
            },
    );
    if (role != _ButtonRole.negative) return button;
    return OpeningFocusSkip(key: ValueKey(role), child: button);
  }

  static bool _isShown(String? text) => text != null && text.isNotEmpty;
}

/// The popover's parts in a column as tall as they are, [bottom] px above its
/// lower edge.
Widget _column(List<Widget> children, {required double bottom}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  style: WidgetStyle(padding: EdgeInsets.only(bottom: bottom)),
  children: children,
);

/// A popover button's role, in the Figma order, with its look and whether it
/// shares the room its line leaves.
enum _ButtonRole {
  negative(StratumButtonStyle.destructive, fills: false),
  tertiary(StratumButtonStyle.ghost, fills: false),
  secondary(StratumButtonStyle.outline, fills: true),
  primary(StratumButtonStyle.filledBrand, fills: true);

  new(this.style, {required this.fills});

  final StratumButtonStyle style;
  final bool fills;
}

/// The popover's scrolls under [heightLimit], and the focus on them.
///
/// The body scrolls in the room above the buttons, which stay pinned under it
/// while they take at most half of the limit, and otherwise scroll with it,
/// after it, so no part overflows.
///
/// The scroll that moves is the one that exists and owns the Tab stop, on
/// the platforms that give a scroll one: the body's own scroll while the
/// buttons are pinned or there are none; once they join, the outer scroll,
/// and the body drops its own scroll, never its controls. A flip, and buttons
/// added or removed, replace these scrolls: focus on one of them waits on the
/// content until the row is placed, then goes to the one that moves, else to
/// the first control the opening focus would pick, else to the popover itself.
/// A control or node that takes focus in between keeps it. A layout that
/// leaves the focused scroll unable to move hands it on by the same order, but
/// with no control focus stays. The first layout of a popover opened with
/// buttons may join them a frame after the opening focus picked its stop from
/// the pinned tree; focus still on that stop then goes to the outer scroll,
/// where it is one, so the arrows read the popover from the top. Otherwise the
/// body and the buttons keep their state and focus.
class _PopoverScrolls extends StatefulWidget {
  const new({
    required this.body,
    required this.buttons,
    required this.mayHoldControls,
    required this.heightLimit,
    required this.bottom,
  });

  final Widget? body;
  final Widget? buttons;

  /// Whether the popover may hold a control: without one it is read, never
  /// tabbed into, so its scroll takes no focus.
  final bool mayHoldControls;

  /// The most height the popover's content may take, in px.
  final double heightLimit;

  /// The inset in px under the last part, inside [heightLimit].
  final double bottom;

  @override
  State<_PopoverScrolls> createState() => _PopoverScrollsState();
}

class _PopoverScrollsState extends State<_PopoverScrolls> {
  /// Keeps the content's State while the outer scroll gains or loses its Tab
  /// stop, which rebuilds the widgets around the content.
  final GlobalKey _contentKey = GlobalKey();

  /// Keeps the body's State while its own scroll comes and goes.
  final GlobalKey _bodyKey = GlobalKey();

  /// Reaches the row's placement.
  final GlobalKey _rowKey = GlobalKey();

  /// Bounds the search for the outer scroll's stop, and holds focus while a
  /// scroll that had it is replaced; never a Tab stop.
  final FocusNode _outerGroup = FocusNode(
    debugLabel: 'Popover outer scroll',
    skipTraversal: true,
  );

  /// Sits right inside the outer scroll, around the content.
  final FocusNode _contentGroup = _group('Popover content');

  /// Sits right inside the body's own scroll, around the body.
  final FocusNode _bodyGroup = _group('Popover body');

  bool _isJoined = false;

  /// Whether the next build replaces the popover's scrolls: the row joins or
  /// leaves the outer scroll, or appears or goes.
  bool _isFlipPending = false;

  /// Whether the pending flip joins the row because of the first layout.
  bool _isOpeningJoin = false;

  /// Where focus waits for a due hand-over: [_outerGroup], off a scroll that a
  /// flip replaces, or the opening focus's stop. Null when none is due.
  FocusNode? _handOverFrom;

  /// Whether the popover still has the row, or the lack of one, that it opened
  /// with.
  bool _hasOpeningRow = true;

  static FocusNode _group(String label) =>
      FocusNode(debugLabel: label, canRequestFocus: false, skipTraversal: true);

  @override
  void didUpdateWidget(_PopoverScrolls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.buttons == null) == (oldWidget.buttons == null)) return;
    _isJoined = false;
    _isFlipPending = true;
    _isOpeningJoin = false;
    _hasOpeningRow = false;
  }

  @override
  void dispose() {
    _outerGroup.dispose();
    _contentGroup.dispose();
    _bodyGroup.dispose();
    super.dispose();
  }

  /// The Tab stop of the scroll right around [group], below [limit]: the
  /// first node above [group] that takes focus and a Tab stop. Null when that
  /// scroll is gone or the platform gives it no stop.
  static FocusNode? _stopAround(FocusNode group, FocusNode limit) {
    for (final node in group.ancestors) {
      if (identical(node, limit)) return null;
      if (node.canRequestFocus && !node.skipTraversal) return node;
    }
    return null;
  }

  /// The own node of the scroll right around [group], below [limit], a Tab
  /// stop or not: it may hold focus while its content fits.
  static FocusNode? _scrollNodeAround(FocusNode group, FocusNode limit) {
    final context = group.context;
    final node = context == null ? null : scrollFocusNodeOf(context);
    return node != null && node.ancestors.contains(limit) ? node : null;
  }

  FocusNode? get _outerStop => _stopAround(_contentGroup, _outerGroup);

  FocusNode? get _bodyStop => _stopAround(_bodyGroup, _contentGroup);

  FocusNode? get _outerScroll => _scrollNodeAround(_contentGroup, _outerGroup);

  FocusNode? get _bodyScroll => _scrollNodeAround(_bodyGroup, _contentGroup);

  /// The popover's own scroll that holds focus, with no request for another
  /// node waiting; null when none does.
  FocusNode? get _focusedScroll => [_bodyScroll, _outerScroll].nonNulls
      .where((node) => node.hasPrimaryFocus && _isLastAsked(node))
      .firstOrNull;

  /// Whether no other node was asked to take focus since [node] was: a request
  /// enters the scope history at once, and moves focus only later.
  static bool _isLastAsked(FocusNode node) {
    var child = node;
    for (var scope = child.enclosingScope; scope != null;) {
      if (scope.focusedChild != child) return false;
      child = scope;
      scope = child.enclosingScope;
    }
    return true;
  }

  /// The popover's scroll that can move, else its first control.
  FocusNode? get _liveStop =>
      (_isJoined ? _outerStop : _bodyStop) ?? _firstStop;

  /// The node around the popover's content that may take focus itself.
  FocusNode? get _popoverItself =>
      _outerGroup.ancestors.where((node) => node.canRequestFocus).firstOrNull;

  /// Whether the last layout placed the row as the tree has it; true with no
  /// row.
  bool get _isPlacementSettled {
    final row = _rowKey.currentContext?.findRenderObject();
    return row is! _RenderRowPlacement || row.isSettled;
  }

  /// The first Tab stop of the content in reading order outside an
  /// [OpeningFocusSkip], else the first stop, as the popover's opening focus
  /// picks it.
  FocusNode? get _firstStop {
    final stops = focusStopsInReadingOrder(
      _contentGroup,
      Directionality.of(context),
    );
    return stops.where((stop) => !OpeningFocusSkip.isAbove(stop)).firstOrNull ??
        stops.firstOrNull;
  }

  /// Follows the placement [_RowPlacement] reported after a layout.
  void _onPlaced(bool isJoined, {required bool isFirstLayout}) {
    if (!mounted || isJoined == _isJoined) return;
    setState(() {
      _isJoined = isJoined;
      _isFlipPending = true;
      _isOpeningJoin = _hasOpeningRow && isFirstLayout && isJoined;
    });
  }

  /// Makes a hand-over due, before the flip rebuilds the tree, when focus
  /// sits on a scroll of the popover's own, which it leaves for [_outerGroup]
  /// at once, or on the opening focus's stop as the first layout joins the row.
  ///
  /// It runs from build, after the focus changes queued with the placement
  /// report have applied, such as the popover's opening focus, and before the
  /// content asks for any of its own, which therefore wins.
  void _prepareHandOver() {
    if (!_isFlipPending) return;
    _isFlipPending = false;
    if (_focusedScroll != null) {
      _handOverFrom = _outerGroup..requestFocus();
    } else if (_isOpeningJoin) {
      final stop = _firstStop;
      if (stop?.hasPrimaryFocus ?? false) _handOverFrom = stop;
    }
    if (_handOverFrom == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _handOver());
  }

  /// Hands focus on once the row's placement is settled, if it still waits
  /// where [_prepareHandOver] left it. A layout that placed the row otherwise
  /// leads to another flip, which tries again, so the stop is picked from the
  /// tree that stays.
  void _handOver() {
    final from = _handOverFrom;
    if (!mounted || from == null || !_isPlacementSettled) return;
    _handOverFrom = null;
    // A request made in this frame is still queued.
    FocusManager.instance.applyFocusChangesIfNeeded();
    if (!from.hasPrimaryFocus) return;
    (_liveStop ?? _popoverItself)?.requestFocus();
  }

  /// Moves focus off a scroll of the popover's own that a layout left with
  /// nothing to move. Only that scroll's own metrics count, not those of a
  /// scroll view inside it. A pending flip hands focus over itself, once it has
  /// built the scroll that stays: until then the going one may look still.
  bool _handleMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0 &&
        !_isFlipPending &&
        (_focusedScroll?.skipTraversal ?? false)) {
      _liveStop?.requestFocus();
    }
    return false;
  }

  /// [scroll], one of the popover's own, watched for the loss of its range.
  Widget _watched(Widget scroll) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _handleMetrics,
        child: scroll,
      );

  @override
  Widget build(BuildContext context) {
    _prepareHandOver();
    final buttons = widget.buttons;
    return Focus(
      focusNode: _outerGroup,
      includeSemantics: false,
      child: buttons == null ? _bodyAlone() : _outerScrolling(buttons),
    );
  }

  /// The body scrolling in the popover's whole room, with no row under it.
  Widget _bodyAlone() {
    final body = widget.body;
    return Focus(
      focusNode: _contentGroup,
      includeSemantics: false,
      child: _column([
        if (body != null) Flexible(child: _bodySlot(body)),
      ], bottom: widget.bottom),
    );
  }

  /// The body and [buttons] in the outer scroll, which takes focus once they
  /// join it.
  Widget _outerScrolling(Widget buttons) {
    final body = widget.body;
    return _watched(
      CustomScrollViewLayout(
        shrinkWrap: true,
        focusable: _isJoined ? null : false,
        slivers: [
          SliverToBoxAdapter(
            child: ContainerLayout(
              key: _contentKey,
              style: WidgetStyle(
                padding: EdgeInsets.only(bottom: widget.bottom),
              ),
              child: Focus(
                focusNode: _contentGroup,
                includeSemantics: false,
                child: _RowPlacement(
                  key: _rowKey,
                  heightLimit: widget.heightLimit,
                  bottom: widget.bottom,
                  isJoined: _isJoined,
                  onPlaced: _onPlaced,
                  children: [if (body != null) _bodySlot(body), buttons],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// [body] in its own scroll while the buttons are pinned or there are none,
  /// and bare once they join the outer scroll, where it never scrolls by
  /// itself.
  Widget _bodySlot(Widget body) {
    final kept = KeyedSubtree(
      key: _bodyKey,
      child: Focus(focusNode: _bodyGroup, includeSemantics: false, child: body),
    );
    if (_isJoined) return kept;
    return ExcludeFocus(
      excluding: !widget.mayHoldControls,
      child: _watched(ContainerLayout(scroll: const Scroll(), child: kept)),
    );
  }
}

/// Takes whether the row joined, and whether the first layout placed it so.
typedef _PlacedCallback = void Function(
  bool isJoined, {
  required bool isFirstLayout,
});

/// Lays out the button row, its last child, under the body, its first child
/// when there are two.
///
/// A row of at most half of [heightLimit] stays pinned: the body gets the
/// room the row and the [bottom] inset leave and scrolls inside it. A taller
/// row lets the body take its full height, so both scroll in the scroll view
/// around this widget. A body built without its own scroll, while [isJoined],
/// always takes its full height, so it never overflows in the frame before
/// the caller follows a new placement.
class _RowPlacement extends MultiChildRenderObjectWidget {
  const new({
    super.key,
    required this.heightLimit,
    required this.bottom,
    required this.isJoined,
    required this.onPlaced,
    required super.children,
  });

  /// The most height the popover's content may take, in px.
  final double heightLimit;

  /// The inset in px under the row, inside [heightLimit].
  final double bottom;

  /// Whether the caller built the row joined, the body without its own
  /// scroll.
  final bool isJoined;

  /// Called after the frame when a layout places the row otherwise than
  /// [isJoined] says.
  final _PlacedCallback onPlaced;

  @override
  _RenderRowPlacement createRenderObject(BuildContext context) =>
      _RenderRowPlacement(
        heightLimit: heightLimit,
        bottom: bottom,
        isJoined: isJoined,
        onPlaced: onPlaced,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRowPlacement renderObject,
  ) {
    renderObject
      ..heightLimit = heightLimit
      ..bottom = bottom
      ..isJoined = isJoined
      ..onPlaced = onPlaced;
  }
}

class _RowPlacementParentData extends ContainerBoxParentData<RenderBox>;

class _RenderRowPlacement extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RowPlacementParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RowPlacementParentData> {
  new({
    required double heightLimit,
    required double bottom,
    required bool isJoined,
    required this.onPlaced,
  }) : _heightLimit = heightLimit,
       _bottom = bottom,
       _isJoined = isJoined;

  bool _isJoined;
  set isJoined(bool value) {
    if (_isJoined == value) return;
    _isJoined = value;
    markNeedsLayout();
  }

  _PlacedCallback onPlaced;
  bool _isReportPending = false;
  bool _placedJoined = false;
  bool _hasLaidOut = false;

  /// Whether the last layout placed the row as the caller built it.
  bool get isSettled => _placedJoined == _isJoined;

  double _heightLimit;
  set heightLimit(double value) {
    if (_heightLimit == value) return;
    _heightLimit = value;
    markNeedsLayout();
  }

  double _bottom;
  set bottom(double value) {
    if (_bottom == value) return;
    _bottom = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RowPlacementParentData) {
      child.parentData = _RowPlacementParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final row = lastChild;
    if (row == null) {
      size = constraints.smallest;
      return;
    }
    row.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    final rowHeight = row.size.height;
    final body = row == firstChild ? null : firstChild;
    final isPinned = rowHeight <= _heightLimit / 2;
    _report(isJoined: !isPinned, isFirstLayout: !_hasLaidOut);
    _hasLaidOut = true;
    var bodyHeight = 0.0;
    if (body != null) {
      final room = isPinned && !_isJoined
          ? math.max(0.0, _heightLimit - _bottom - rowHeight)
          : double.infinity;
      body.layout(
        BoxConstraints(minWidth: width, maxWidth: width, maxHeight: room),
        parentUsesSize: true,
      );
      bodyHeight = body.size.height;
    }
    (row.parentData! as _RowPlacementParentData).offset = Offset(0, bodyHeight);
    size = constraints.constrain(Size(width, bodyHeight + rowHeight));
  }

  /// Tells [onPlaced] after the frame when the row's placement differs from
  /// how the caller built it, once per frame, with the last placement of
  /// that frame.
  void _report({required bool isJoined, required bool isFirstLayout}) {
    _placedJoined = isJoined;
    if (isJoined == _isJoined || _isReportPending) return;
    _isReportPending = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isReportPending = false;
      if (attached && _placedJoined != _isJoined) {
        onPlaced(_placedJoined, isFirstLayout: isFirstLayout);
      }
    });
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
