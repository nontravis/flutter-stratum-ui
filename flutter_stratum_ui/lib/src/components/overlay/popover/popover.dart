import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show clampDouble, precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/focus_group.dart';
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
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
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
/// - A tall popover opens at its top: with its first control out of view, focus
///   starts on the popover itself on Android and iOS, and on its scroll on web
///   and desktop
/// - Inside a container the title names the popover's region, so the title
///   text itself is not read a second time
/// - The popover adds no tap target of its own
/// - Wraps its text and grows with it at a larger text scale; with too little
///   height its content scrolls above the buttons, and buttons taller than
///   half its room scroll after the content, so nothing overflows
/// - Moves nothing itself but its scroll when a key scrolls it, which jumps
///   under reduced motion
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
            liveButtons: {..._ButtonRole.values.where(_isLive)},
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

  /// Whether the button of [role] shows and can take focus.
  bool _isLive(_ButtonRole role) => switch (role) {
    _ButtonRole.negative =>
      _isShown(negativeLabel) && onNegativePressed != null,
    _ButtonRole.tertiary =>
      _isShown(tertiaryLabel) && onTertiaryPressed != null,
    _ButtonRole.secondary =>
      _isShown(secondaryLabel) && onSecondaryPressed != null,
    _ButtonRole.primary => _isShown(primaryLabel) && onPrimaryPressed != null,
  };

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

/// The popover's one scroll under [heightLimit], its button row, and the focus
/// on them.
///
/// The body always sits in the scroll. A button row of at most half the limit
/// stays pinned beside the scroll, under it; a taller one joins it, after the
/// body, so no part overflows. Only the row moves between the two places, so
/// the scroll keeps its offset and its focus through every change. A row that
/// just appeared or changed its height may stand one frame in its old place,
/// where it takes at most half the limit.
///
/// The popover opens at the top of its content, with focus on its first
/// control while that control shows there, else on the scroll while it can take
/// focus and move, else on the popover itself. Where the platform gives the
/// scroll focus, a popover too tall for its room whose buttons joined always
/// opens on the scroll. The scroll stores no offset between openings.
///
/// Later, focus on a button of the row that goes or turns disabled moves to the
/// scroll while it can take focus and move, else to the popover itself, never
/// to another control, which a second Enter would press. With no control left,
/// focus moves to the popover itself from anywhere inside. Focus on a scroll
/// that can no longer move goes to the first control. While a dialog or another
/// window has focus, it moves once focus comes back. A node another widget asks
/// for wins. A control that showed its focus scrolls back in when a layout puts
/// it out of view.
class _PopoverScrolls extends StatefulWidget {
  const new({
    required this.body,
    required this.buttons,
    required this.mayHoldControls,
    required this.liveButtons,
    required this.heightLimit,
    required this.bottom,
  });

  final Widget? body;
  final Widget? buttons;

  /// Whether the popover may hold a control: without one it is read, never
  /// tabbed into, so its scroll takes no focus.
  final bool mayHoldControls;

  /// The roles in [buttons] whose button can take focus.
  final Set<_ButtonRole> liveButtons;

  /// The most height the popover's content may take, in px.
  final double heightLimit;

  /// The inset in px under the last part, inside [heightLimit].
  final double bottom;

  @override
  State<_PopoverScrolls> createState() => _PopoverScrollsState();
}

class _PopoverScrollsState extends State<_PopoverScrolls> {
  /// The controller the trigger above gives the popover; null with none.
  PopoverScrollController? _givenController;

  /// The scroll's controller without [_givenController].
  PopoverScrollController? _ownController;

  /// Reaches the body's box, and keeps its State when it moves in the column.
  final GlobalKey _bodyKey = GlobalKey();

  /// Keeps the row's State and focus while it joins or leaves the scroll.
  final GlobalKey _rowKey = GlobalKey();

  /// Sits around the scroll and the pinned row.
  final FocusNode _contentGroup = _group('Popover content');

  /// Sits right inside the scroll.
  final FocusNode _bodyGroup = _group('Popover body');

  /// The natural height of the row in its last layout; 0 with no row.
  double _rowHeight = 0;

  /// Whether the last build put the row in the scroll.
  bool _isJoined = false;

  /// Takes the place of a node that goes, in the focus history of the page, and
  /// passes the focus it gets on to [_restingPlace].
  ///
  /// A scope, since only a scope enters that history without taking focus from
  /// a dialog.
  final FocusScopeNode _standIn = FocusScopeNode(
    debugLabel: 'Popover stand-in',
    skipTraversal: true,
  );

  /// Whether a change waits for [_settle].
  bool _isSettling = false;

  /// The focused control that showed when the popover last settled, its reader
  /// last scrolled, or focus last moved.
  FocusNode? _shownControl;

  late final AppLifecycleListener _lifecycle;

  /// The page the popover sits on; null outside a navigator.
  ModalRoute<Object?>? _route;

  static FocusNode _group(String label) =>
      FocusNode(debugLabel: label, canRequestFocus: false, skipTraversal: true);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    FocusManager.instance.addListener(_onFocusMove);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    final primary = PrimaryScrollController.maybeOf(context);
    final given = primary is PopoverScrollController ? primary : null;
    if (given == _givenController) return;
    _leaveController();
    _givenController = given?..onOpened = _settleOpening;
  }

  void _leaveController() {
    final given = _givenController;
    if (given?.onOpened == _settleOpening) given?.onOpened = null;
  }

  @override
  void didUpdateWidget(_PopoverScrolls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.buttons == null) _rowHeight = 0;
    final holder = _holder;
    if (holder != null && _goes(holder) && _ownNode != null) {
      _contentGroup.enclosingScope?.setFirstFocus(_standIn);
    }
    _settleAfterFrame();
  }

  @override
  void dispose() {
    _leaveController();
    _lifecycle.dispose();
    FocusManager.instance.removeListener(_onFocusMove);
    _contentGroup.dispose();
    _bodyGroup.dispose();
    _standIn.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  bool get _shouldJoin => _rowHeight > widget.heightLimit / 2;

  bool get _isPlaced => _isJoined == _shouldJoin;

  RenderBox? get _body => _boxOf(_bodyKey);

  RenderBox? get _row => _boxOf(_rowKey);

  static RenderBox? _boxOf(GlobalKey key) =>
      key.currentContext?.findRenderObject() as RenderBox?;

  ScrollableState? get _scrollable {
    final context = _bodyGroup.context;
    return context == null ? null : Scrollable.maybeOf(context);
  }

  RenderBox? get _viewport =>
      _scrollable?.context.findRenderObject() as RenderBox?;

  /// The scroll's own focus node, a Tab stop or not; null where the platform
  /// gives the scroll no focus.
  FocusNode? get _scroll {
    final context = _bodyGroup.context;
    final node = context == null ? null : scrollFocusNodeOf(context);
    return node != null && node.ancestors.contains(_contentGroup) ? node : null;
  }

  /// The node around the popover's content that may take focus itself.
  FocusNode? get _popoverItself =>
      _contentGroup.ancestors.where((node) => node.canRequestFocus).firstOrNull;

  /// [_popoverItself] when it is a node its container gave it; null with no
  /// container, where it belongs to the page.
  ///
  /// [_standIn] needs it: a scope asked for focus hands it back to the newest
  /// node of its history, the stand-in itself.
  FocusNode? get _ownNode {
    final node = _popoverItself;
    final hasContainer = StratumPopoverScope.maybeOf(context) != null;
    return hasContainer && node is! FocusScopeNode ? node : null;
  }

  /// The popover's first control outside an [OpeningFocusSkip], else its first
  /// one, as its container picks the opening focus.
  FocusNode? get _firstStop {
    final stops = focusStopsInReadingOrder(
      _contentGroup,
      Directionality.of(context),
    );
    return stops.where((stop) => !OpeningFocusSkip.isAbove(stop)).firstOrNull ??
        stops.firstOrNull;
  }

  /// The node inside the popover that its nearest focus scope was asked for
  /// last, a request that moves focus later included; null when that node lies
  /// outside.
  ///
  /// It holds focus, or gets it back once a dialog closes or the window is
  /// active again. Only that scope counts: a navigator under the page rewrites
  /// the history above it without moving focus.
  FocusNode? get _holder {
    final newest = _contentGroup.enclosingScope?.focusedChild;
    return newest != null && newest.ancestors.contains(_contentGroup)
        ? newest
        : null;
  }

  /// Whether the new widget leaves [holder] no focus: any node with no control
  /// left, else a button of this popover's own row, not one of a popover inside
  /// its content.
  bool _goes(FocusNode holder) {
    if (!widget.mayHoldControls) return true;
    if (!_isInRow(holder)) return false;
    final key = holder.context
        ?.findAncestorWidgetOfExactType<StratumButton>()
        ?.key;
    return key is ValueKey<_ButtonRole> &&
        !widget.liveButtons.contains(key.value);
  }

  void _onStandInFocus(bool hasFocus) {
    if (hasFocus) _restingPlace?.requestFocus();
  }

  void _onFocusMove() {
    if (!_isSettling) _leaveStillScroll();
    _noteShownControl();
  }

  /// Hands focus back that the focus manager could not: it restores only the
  /// node it suspended, and that one may be gone.
  void _onResume() {
    final manager = FocusManager.instance..applyFocusChangesIfNeeded();
    final isUnclaimed = manager.rootScope.hasPrimaryFocus;
    final isOnTop = _route?.isCurrent ?? true;
    if (isUnclaimed && isOnTop && _holder == _standIn) _standIn.requestFocus();
  }

  /// Where focus rests with no control to hold it: on the scroll while it can
  /// take focus and move, else on the popover itself.
  FocusNode? get _restingPlace {
    final scroll = widget.mayHoldControls && _canMove ? _scroll : null;
    return scroll ?? _popoverItself;
  }

  /// Notes the control that holds focus when it shows.
  void _noteShownControl() {
    final node = _holder;
    final isShown = node != null && _isControl(node) && _shows(node);
    _shownControl = isShown ? node : null;
  }

  bool _isInRow(FocusNode node) => _rectIn(_row, node) != null;

  /// Whether [node] is in the row or the body, unlike the scroll itself and the
  /// controls of a popover opened from the body.
  bool _isControl(FocusNode node) =>
      _isInRow(node) || _rectIn(_body, node) != null;

  /// Whether [node], in the row or the body, shows whole where it stands, or
  /// its start when it is taller than the room.
  bool _shows(FocusNode node) {
    final isInRow = _isInRow(node);
    if (!isInRow && !_showsInNestedScrolls(node)) return false;
    final room = isInRow && !_isJoined ? _row : _viewport;
    final rect = _rectIn(room, node);
    return room != null &&
        rect != null &&
        _fits(rect.top, rect.height, room.size.height);
  }

  /// The box of [node] in the coordinates of [part]; null when [node] is not
  /// inside [part].
  static Rect? _rectIn(RenderBox? part, FocusNode node) {
    final box = node.context?.findRenderObject();
    if (part == null || box == null) return null;
    for (RenderObject? above = box; above != null; above = above.parent) {
      if (!identical(above, part)) continue;
      return MatrixUtils.transformRect(
        box.getTransformTo(part),
        box.semanticBounds,
      );
    }
    return null;
  }

  /// Moves the opening focus to where reading starts, in a popover its
  /// container just opened.
  ///
  /// It runs after the opening's first layout and after the container asked for
  /// the popover's first stop, whose request still waits, so focus moves once.
  void _settleOpening() {
    if (!mounted || StratumPopoverScope.maybeOf(context) == null) return;
    final first = _firstStop;
    if (first == null || _holder != first) return;
    final startsOnScroll = _shouldJoin && _canMove && _scroll != null;
    final keepsFirst = !startsOnScroll && _showsAtTop(first);
    (keepsFirst ? first : _restingPlace)?.requestFocus();
  }

  double get _bodyHeight => _body?.size.height ?? 0;

  /// The height the scroll gets, and the height it holds, once the row stands
  /// where its last height puts it.
  double get _room => _shouldJoin
      ? widget.heightLimit
      : math.max(0, widget.heightLimit - widget.bottom - _rowHeight);

  double get _contentHeight =>
      _bodyHeight + (_shouldJoin ? _rowHeight + widget.bottom : 0);

  bool get _canMove => _contentHeight - _room > precisionErrorTolerance;

  /// Whether [stop] shows whole at the top of the content, or its top when it
  /// is taller than the room, once the row stands where it belongs.
  bool _showsAtTop(FocusNode stop) {
    final inRow = _rectIn(_row, stop);
    if (inRow != null && !_shouldJoin) return true;
    final rect = inRow?.translate(0, _bodyHeight) ?? _rectIn(_body, stop);
    // The scroll itself is no part of its content.
    if (rect == null) return true;
    return _fits(rect.top, rect.height, _room) &&
        (inRow != null || _showsInNestedScrolls(stop));
  }

  /// Whether every scroll view of the body around [stop] shows it.
  bool _showsInNestedScrolls(FocusNode stop) {
    final body = _body;
    var above = stop.context?.findRenderObject()?.parent;
    for (; above != null && above != body; above = above.parent) {
      if (above is! RenderBox || above is! RenderAbstractViewport) continue;
      final rect = _rectIn(above, stop)!;
      final size = above.size;
      if (!_fits(rect.top, rect.height, size.height)) return false;
      if (!_fits(rect.left, rect.width, size.width)) return false;
    }
    return true;
  }

  /// Whether a part from [start] shows whole in [room], or its start when it is
  /// longer than the room.
  static bool _fits(double start, double extent, double room) {
    if (start < -precisionErrorTolerance) return false;
    return extent > room
        ? start < room
        : start + extent <= room + precisionErrorTolerance;
  }

  void _onRowHeight(double height) {
    _rowHeight = height;
    if (!_isPlaced) _settleAfterFrame();
  }

  void _settleAfterFrame() {
    if (_isSettling) return;
    _isSettling = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _settle());
  }

  /// Places the row by its last height, then, once a layout confirms the
  /// place, settles focus.
  void _settle() {
    _isSettling = false;
    if (!mounted) return;
    if (!_isPlaced) {
      setState(() {});
      return _settleAfterFrame();
    }
    // A request made in this frame is still queued.
    FocusManager.instance.applyFocusChangesIfNeeded();
    _followLayout();
  }

  void _followLayout() {
    _leaveStillScroll();
    _revealShownControl();
    _noteShownControl();
  }

  /// Moves focus off the scroll once it has nothing to move, to the first
  /// control when there is one.
  void _leaveStillScroll() {
    final scroll = _scroll;
    if (scroll == null || !scroll.hasPrimaryFocus || _holder != scroll) return;
    if (scroll.skipTraversal) _firstStop?.requestFocus();
  }

  /// Scrolls [_shownControl] back in, or its start when it is taller than the
  /// view, and nothing but this scroll, when a layout put it out of view while
  /// it shows its focus.
  ///
  /// Focus that shows no ring, as after a touch, holds no place: the reading
  /// place then stays.
  void _revealShownControl() {
    final control = _shownControl;
    final scrollable = _scrollable;
    if (control == null || scrollable == null || _holder != control) return;
    if (_shows(control) || !FocusVisibility.instance.value) return;
    final rect = _rectIn(_viewport, control);
    final position = scrollable.position;
    if (rect == null || rect.height <= position.viewportDimension) {
      return revealInViewports(control, levels: {scrollable});
    }
    position.jumpTo(
      clampDouble(
        position.pixels + rect.top,
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }

  /// Follows a layout that changed how far the scroll moves. Only the scroll's
  /// own metrics count, not those of a scroll view inside it. While the row
  /// waits for its place the scroll may look still, so [_settle] decides then.
  bool _handleMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0 && !_isSettling) _followLayout();
    return false;
  }

  /// Follows the reader's own scroll, of this scroll or of one inside it.
  bool _handleScroll(ScrollUpdateNotification notification) {
    if (!_isSettling) _noteShownControl();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    _isJoined = _shouldJoin;
    final body = widget.body;
    final row = _buttonRow();
    final content = Focus(
      focusNode: _contentGroup,
      includeSemantics: false,
      child: _column([
        Flexible(
          child: ExcludeFocus(
            excluding: !widget.mayHoldControls,
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: _handleMetrics,
              child: NotificationListener<ScrollUpdateNotification>(
                onNotification: _handleScroll,
                child: ContainerLayout(
                  scroll: const Scroll(primary: true),
                  child: Focus(
                    focusNode: _bodyGroup,
                    includeSemantics: false,
                    child: _column([
                      if (body != null)
                        KeyedSubtree(key: _bodyKey, child: body),
                      _rowSlot(_isJoined ? row : null),
                    ], bottom: _isJoined ? widget.bottom : 0),
                  ),
                ),
              ),
            ),
          ),
        ),
        _rowSlot(_isJoined ? null : row),
        FocusScope.withExternalFocusNode(
          focusScopeNode: _standIn,
          includeSemantics: false,
          onFocusChange: _onStandInFocus,
          child: const SizedBox.shrink(),
        ),
      ], bottom: _isJoined ? 0 : widget.bottom),
    );
    if (_givenController != null) return content;
    return PrimaryScrollController(
      controller: _ownController ??= PopoverScrollController(),
      child: content,
    );
  }

  /// One of the two places of the row, empty when [row] is null.
  ///
  /// It always holds a child: one frame can lay the popover out twice and move
  /// the row back, and Flutter reports its key as a duplicate in a place left
  /// with none.
  static Widget _rowSlot(Widget? row) =>
      SizedBox(child: row ?? const SizedBox.shrink());

  Widget? _buttonRow() {
    final buttons = widget.buttons;
    if (buttons == null) return null;
    final room = math.max(0.0, widget.heightLimit - widget.bottom);
    return _ButtonRow(
      key: _rowKey,
      heightCap: _isJoined
          ? double.infinity
          : math.min(widget.heightLimit / 2, room),
      onHeight: _onRowHeight,
      child: buttons,
    );
  }
}

/// Lays [child] out with no height limit and tells [onHeight] its height, then
/// takes and paints at most [heightCap] px of it.
class _ButtonRow extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.heightCap,
    required this.onHeight,
    required super.child,
  });

  /// The most height the row takes, in px, from its top.
  final double heightCap;

  /// Called during layout, so it must not rebuild.
  final ValueChanged<double> onHeight;

  @override
  _RenderButtonRow createRenderObject(BuildContext context) =>
      _RenderButtonRow(heightCap: heightCap, onHeight: onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderButtonRow renderObject) {
    renderObject
      ..heightCap = heightCap
      ..onHeight = onHeight;
  }
}

class _RenderButtonRow extends RenderProxyBox {
  new({required double heightCap, required this.onHeight})
    : _heightCap = heightCap;

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  ValueChanged<double> onHeight;

  double _heightCap;
  set heightCap(double value) {
    if (_heightCap == value) return;
    _heightCap = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final row = child!
      ..layout(constraints.widthConstraints(), parentUsesSize: true);
    final height = row.size.height;
    onHeight(height);
    size = constraints.constrain(
      Size(row.size.width, math.min(height, _heightCap)),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child!.size.height <= size.height) {
      _clip.layer = null;
      return super.paint(context, offset);
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
