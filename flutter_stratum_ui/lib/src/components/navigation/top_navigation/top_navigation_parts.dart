import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kDebugMode, listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_ends_at_parent.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_trailing_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of the box that holds the icon.
const double _iconSide = 24;

/// The width of the sub menu caret box.
const double _caretWidth = 16;

/// The height of the sub menu caret box.
const double _caretHeight = 40;

/// The side of the minimize button the design draws.
const double _minimizeSide = 40;

/// The start inset of the drawn minimize button inside its cell.
const double _minimizeInset = 8;

/// The end inset after the back control of a search bar.
const double _searchBackInset = 6;

/// Below this much, a width is zero.
const double _tolerance = 0.5;

/// Where every report of a misused bar starts.
const String _reportPrefix = 'StratumTopNavigation: ';

/// Which nested parts a bar look draws.
class TopNavigationPartPlan {
  /// Creates a plan that draws exactly the parts set to true.
  const new({
    this.title = false,
    this.left = false,
    this.center = false,
    this.back = false,
    this.titleInset = false,
    this.icon = false,
    this.brandLogo = false,
    this.brandSpot = false,
    this.searchField = false,
    this.titleExtras = false,
    this.breadcrumbs = false,
    this.minimize = false,
    this.searchControl = false,
    this.actions = false,
    this.caret = false,
  });

  /// Whether the title shows.
  final bool title;

  /// Whether the left slot shows.
  final bool left;

  /// Whether the center slot shows.
  final bool center;

  /// Whether the back control shows.
  final bool back;

  /// Whether the title cluster keeps an inline inset, as on a mobile title.
  final bool titleInset;

  /// Whether the 24 px icon shows before the title.
  final bool icon;

  /// Whether the brand shows as the 24 px logo before the title.
  final bool brandLogo;

  /// Whether the brand shows in the left spot in place of the left slot.
  final bool brandSpot;

  /// Whether the search field shows between the start and end cells.
  final bool searchField;

  /// Whether the badge and the info control show after the title.
  final bool titleExtras;

  /// Whether the breadcrumbs show before the title.
  final bool breadcrumbs;

  /// Whether the minimize button shows at the start of the bar.
  final bool minimize;

  /// Whether the search control shows among the trailing actions.
  final bool searchControl;

  /// Whether the sort, filter, more, and close buttons show.
  final bool actions;

  /// Whether the sub menu caret shows at the row's end.
  final bool caret;
}

/// Returns the parts a look draws; the position applies to desktop only.
TopNavigationPartPlan topNavigationPartPlanOf({
  required TopNavigationPlatform platform,
  required StratumTopNavigationType type,
  required StratumTopNavigationPosition position,
}) {
  final isMobile = platform == TopNavigationPlatform.mobile;
  final isRightSide =
      !isMobile && position == StratumTopNavigationPosition.rightSide;
  final isRoomy = isMobile || isRightSide;
  final hasCenter = !isRoomy;
  return switch (type) {
    StratumTopNavigationType.base => TopNavigationPartPlan(
      left: true,
      center: !isRightSide,
      minimize: !isMobile && !isRightSide,
    ),
    StratumTopNavigationType.brand when isMobile => const TopNavigationPartPlan(
      title: true,
      brandLogo: true,
      titleExtras: true,
      searchControl: true,
      actions: true,
      caret: true,
    ),
    StratumTopNavigationType.brand => TopNavigationPartPlan(
      left: true,
      center: hasCenter,
      brandSpot: true,
      minimize: !isRightSide,
    ),
    StratumTopNavigationType.search => TopNavigationPartPlan(
      back: true,
      searchField: true,
      actions: true,
      caret: isRoomy,
    ),
    StratumTopNavigationType.title when isRoomy => const TopNavigationPartPlan(
      title: true,
      back: true,
      titleInset: true,
      icon: true,
      titleExtras: true,
      searchControl: true,
      actions: true,
      caret: true,
    ),
    StratumTopNavigationType.title => const TopNavigationPartPlan(
      title: true,
      center: true,
      back: true,
      icon: true,
      titleExtras: true,
      breadcrumbs: true,
      minimize: true,
    ),
  };
}

/// Returns the name of a look in a report, such as `desktop title at the
/// right side`.
String topNavigationLookName({
  required TopNavigationPlatform platform,
  required StratumTopNavigationType type,
  required StratumTopNavigationPosition position,
}) {
  final name = '${platform.name} ${type.name}';
  final isRightSide =
      position == StratumTopNavigationPosition.rightSide &&
      platform == TopNavigationPlatform.desktop;
  return isRightSide ? '$name at the right side' : name;
}

/// Gathers what the app gave a bar that the bar does not draw, so one debug
/// report names every such part and combination of a build.
///
/// A release build keeps no notes and builds no message.
class TopNavigationMisuse {
  /// Creates a collector for the look of [platform], [type], and [position].
  new({required this.platform, required this.type, required this.position})
    : _notes = kDebugMode ? <String>[] : null {
    final combination = _notes == null
        ? null
        : topNavigationUndrawnCombinationOf(
            platform: platform,
            type: type,
            position: position,
          );
    if (combination != null) _notes?.add(combination);
  }

  /// The platform of the look the bar draws.
  final TopNavigationPlatform platform;

  /// The type of the look the bar draws.
  final StratumTopNavigationType type;

  /// The position the app picked.
  final StratumTopNavigationPosition position;

  final List<String>? _notes;

  /// Returns [value] when its part is [drawn], else null, noting the drop.
  T? drop<T extends Object>(
    String part,
    T? value, {
    required bool drawn,
    String? why,
  }) {
    if (value == null || drawn) return value;
    _notes?.add(_dropNote(part, why));
    return null;
  }

  String _dropNote(String part, String? why) {
    final look = topNavigationLookName(
      platform: platform,
      type: type,
      position: position,
    );
    return '$part is not drawn by the $look look${why ?? ''}; it is dropped.';
  }

  /// Notes that [part] is drawn but should look otherwise.
  void flag(String part, String note) => _notes?.add('$part $note');

  /// Reports every note as one error, and returns true so an `assert` can
  /// call it; the bar keeps building its fallback look.
  bool report() {
    final notes = _notes;
    if (notes == null || notes.isEmpty) return true;
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: FlutterError('$_reportPrefix${notes.join(' ')}'),
        library: 'stratum_ui',
      ),
    );
    return true;
  }
}

/// Returns a note naming the combination of [platform], [type], and
/// [position] when the design does not draw it, else null.
String? topNavigationUndrawnCombinationOf({
  required TopNavigationPlatform platform,
  required StratumTopNavigationType type,
  required StratumTopNavigationPosition position,
}) {
  final isNormal = position == StratumTopNavigationPosition.normal;
  if (platform == TopNavigationPlatform.mobile) {
    return isNormal
        ? null
        : 'A mobile bar ignores position ${position.name}; it draws the '
              'normal position.';
  }
  return switch (type) {
    StratumTopNavigationType.search when isNormal =>
      'A desktop search bar at the normal position is not drawn; it takes '
          'the desktop title layout with the search field in the center.',
    StratumTopNavigationType.base || StratumTopNavigationType.brand
        when !isNormal =>
      'A desktop ${type.name} bar at the right side is not drawn; it takes '
          'the right side spacing.',
    _ => null,
  };
}

/// The nested parts the app passes to the bar, placed by a
/// [TopNavigationPartPlan].
class TopNavigationParts {
  /// Creates the holder of the parts the app passed.
  const new({
    this.title,
    this.left,
    this.center,
    this.icon,
    this.brand,
    this.searchField,
    this.badge,
    this.breadcrumbs,
    this.sortButton,
    this.filterButton,
    this.closeButton,
    this.minimizeButton,
    this.searchButton,
    this.infoButton,
    this.moreButton,
    this.showSubMenu = false,
  });

  /// The page title.
  final String? title;

  /// The left slot.
  final Widget? left;

  /// The center slot.
  final Widget? center;

  /// The icon before the title.
  final Widget? icon;

  /// The brand part, as a logo or in the left spot by the plan.
  final Widget? brand;

  /// The search field between the start and end cells.
  final StratumTextInput? searchField;

  /// The badge after the title.
  final StratumBadge? badge;

  /// The breadcrumbs before the title.
  final StratumBreadcrumb? breadcrumbs;

  /// The sort button in the trailing actions.
  final StratumSortButton? sortButton;

  /// The filter button in the trailing actions.
  final StratumFilterButton? filterButton;

  /// The close button in the trailing actions.
  final StratumCloseButton? closeButton;

  /// The minimize button at the start of the bar.
  final StratumIconButton? minimizeButton;

  /// The search control in the trailing actions.
  final Widget? searchButton;

  /// The info control after the title.
  final Widget? infoButton;

  /// The more control in the trailing actions.
  final Widget? moreButton;

  /// Whether a caret shows at the row's end.
  final bool showSubMenu;

  /// The parts [plan] draws; every other part is dropped and noted in
  /// [misuse].
  TopNavigationParts drawnBy(
    TopNavigationPartPlan plan,
    TopNavigationMisuse misuse,
  ) {
    final brandDrawn = plan.brandLogo || plan.brandSpot;
    final brandTakesLeft = plan.brandSpot && brand != null;
    final field = misuse.drop(
      'searchField',
      searchField,
      drawn: plan.searchField,
    );
    if (field != null) _flagFieldLook(field, misuse);
    return TopNavigationParts(
      title: misuse.drop('title', title, drawn: plan.title),
      left: misuse.drop(
        'left',
        left,
        drawn: plan.left && !brandTakesLeft,
        why: brandTakesLeft ? ' while brand is given' : null,
      ),
      center: misuse.drop('center', center, drawn: plan.center),
      icon: misuse.drop('icon', icon, drawn: plan.icon),
      brand: misuse.drop('brand', brand, drawn: brandDrawn),
      searchField: field,
      badge: misuse.drop('badge', badge, drawn: plan.titleExtras),
      breadcrumbs: misuse.drop(
        'breadcrumbs',
        breadcrumbs,
        drawn: plan.breadcrumbs,
      ),
      sortButton: misuse.drop('sortButton', sortButton, drawn: plan.actions),
      filterButton: misuse.drop(
        'filterButton',
        filterButton,
        drawn: plan.actions,
      ),
      closeButton: misuse.drop('closeButton', closeButton, drawn: plan.actions),
      minimizeButton: misuse.drop(
        'minimizeButton',
        minimizeButton,
        drawn: plan.minimize,
      ),
      searchButton: misuse.drop(
        'searchButton',
        searchButton,
        drawn: plan.searchControl,
      ),
      infoButton: misuse.drop(
        'infoButton',
        infoButton,
        drawn: plan.titleExtras,
      ),
      moreButton: misuse.drop('moreButton', moreButton, drawn: plan.actions),
      showSubMenu:
          misuse.drop(
            'showSubMenu',
            showSubMenu ? true : null,
            drawn: plan.caret,
          ) ??
          false,
    );
  }

  void _flagFieldLook(StratumTextInput field, TopNavigationMisuse misuse) {
    if (field.style != StratumFieldStyle.outline) {
      misuse.flag(
        'searchField',
        'uses style ${field.style.name}; it should use the outline style.',
      );
    }
    final size = field.size;
    if (size != null && size != WidgetSize.medium) {
      misuse.flag(
        'searchField',
        'uses size ${size.name}; it should use the medium size.',
      );
    }
  }

  /// The width of the minimize cell: the drawn inset and button, plus the
  /// part of the platform's tap target that reaches past the button's end.
  static double get minimizeCellWidth =>
      _minimizeInset + _minimizeSide + _minimizeOverhang;

  /// How far the platform's tap target reaches past each side of the drawn
  /// minimize button.
  static double get _minimizeOverhang =>
      math.max(0, (TapTargetSize.currentMinimum.width - _minimizeSide) / 2);

  /// The minimize button in its cell, or null when none shows; the button
  /// draws 8 px from the cell start whatever its tap target.
  Widget? minimizeCell() {
    final button = minimizeButton;
    if (button == null) return null;
    return ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsetsDirectional.only(
          start: math.max(0, _minimizeInset - _minimizeOverhang),
        ),
      ),
      child: button,
    );
  }

  /// The brand in the left spot, with no frame of its own, or null when
  /// [plan] draws it elsewhere.
  Widget? brandSpot(StratumTheme theme, TopNavigationPartPlan plan) {
    final brand = this.brand;
    if (brand == null || !plan.brandSpot) return null;
    return IconTheme.merge(
      data: IconThemeData(color: theme.color.icon.color.brand),
      child: brand,
    );
  }

  /// The breadcrumbs, one separator, then the icon or brand logo, [title],
  /// badge, and info control in drawn order, or null when none of them shows.
  /// The trail ends at a parent link: its last section is a link too.
  ///
  /// With a title the cluster is the title split or the title group and holds
  /// no inset; the start cell of the title row puts it in.
  Widget? titleCluster(
    StratumTheme theme,
    TopNavigationPartPlan plan, {
    required Widget? title,
    required TextStyle? titleStyle,
  }) {
    final icon = this.icon;
    final logo = plan.brandLogo ? brand : null;
    final crumbs = switch (breadcrumbs) {
      final trail? => breadcrumbEndingAtParent(trail),
      null => null,
    };
    final lead = <Widget>[
      if (icon != null) _iconBox(theme, icon),
      if (logo != null) _logoBox(logo),
    ];
    final children = <Widget>[
      ...lead,
      if (title != null)
        TopNavigationTitleFloor(
          text: this.title!,
          style: titleStyle!,
          child: title,
        ),
      ...[?badge, ?infoButton],
    ];
    if (children.isEmpty && crumbs == null) return null;
    final group = children.isEmpty
        ? null
        : TopNavigationTitleGroup(
            gaps: [
              for (var index = 0; index < children.length; index++)
                if (index == 0)
                  0
                else if (index <= lead.length)
                  theme.space.xs4
                else
                  theme.space.xs2,
            ],
            titleIndex: title == null ? null : lead.length,
            children: children,
          );
    if (title != null) {
      return crumbs == null
          ? group
          : TopNavigationTitleSplit(
              gap: theme.space.xs4,
              fillsRow: !(plan.center && center != null),
              breadcrumbs: crumbs,
              separator: BreadcrumbTrailingSeparator(trail: crumbs),
              title: group!,
            );
    }
    return ContainerLayout(
      style: WidgetStyle(
        padding: plan.titleInset
            ? EdgeInsetsDirectional.symmetric(horizontal: theme.space.xs)
            : null,
      ),
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        gap: theme.space.xs4,
        children: [
          if (crumbs != null) Flexible(child: crumbs),
          if (group != null) Flexible(child: group),
        ],
      ),
    );
  }

  /// [right], then the action buttons and the caret, or null when none shows.
  Widget? endCluster({required Widget? right}) {
    final children = <Widget>[
      ?right,
      ?searchButton,
      ?sortButton,
      ?filterButton,
      ?moreButton,
      ?closeButton,
      if (showSubMenu) _caret(),
    ];
    if (children.isEmpty) return null;
    if (children.length == 1 && right != null) return right;
    return RowLayout(mainAxisSize: MainAxisSize.min, children: children);
  }

  /// The end cell of a row that shows a title: [right], then the action
  /// buttons and the caret, each its own entry so the row can clip one before
  /// the other.
  Widget endCell({required Widget? right}) => TopNavigationEnd(
    right: right ?? const SizedBox.shrink(),
    controls: _controls() ?? const SizedBox.shrink(),
  );

  Widget? _controls() {
    final children = <Widget>[
      ?searchButton,
      ?sortButton,
      ?filterButton,
      ?moreButton,
      ?closeButton,
      if (showSubMenu) _caret(),
    ];
    if (children.isEmpty) return null;
    return RowLayout(mainAxisSize: MainAxisSize.min, children: children);
  }

  /// The row of a search bar: [start], the search field filling the middle,
  /// then [end].
  List<Widget> searchCells(
    StratumTheme theme,
    StratumTextInput field, {
    required Widget? start,
    required Widget? end,
  }) => [
    ?start,
    Expanded(
      child: ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsetsDirectional.only(
            start: theme.space.xs4,
            end: theme.space.xs2,
          ),
        ),
        child: field,
      ),
    ),
    ?end,
  ];

  /// [back] with the end inset a search bar keeps after it.
  Widget searchBack(Widget back) => ContainerLayout(
    style: const WidgetStyle(
      padding: EdgeInsetsDirectional.only(end: _searchBackInset),
    ),
    child: back,
  );

  Widget _logoBox(Widget logo) => ContainerLayout(
    style: const WidgetStyle(
      width: _iconSide,
      height: _iconSide,
      alignment: AlignmentDirectional.center,
    ),
    child: logo,
  );

  Widget _iconBox(StratumTheme theme, Widget icon) => IconTheme(
    data: IconThemeData(
      color: theme.color.icon.defaults.primary,
      size: _iconSide,
    ),
    child: ContainerLayout(
      style: const WidgetStyle(
        width: _iconSide,
        height: _iconSide,
        alignment: AlignmentDirectional.center,
      ),
      child: icon,
    ),
  );

  Widget _caret() => const ExcludeSemantics(
    child: IgnorePointer(
      child: ContainerLayout(
        style: WidgetStyle(
          width: _caretWidth,
          height: _caretHeight,
          alignment: AlignmentDirectional.center,
        ),
        child: StratumCaret(
          direction: StratumCaretDirection.end,
          style: StratumCaretGlyph.light,
          customSize: _caretWidth,
        ),
      ),
    ),
  );
}

/// What a row gives up, in the order a look's [TopNavigationSlots] lists it.
enum TopNavigationYield {
  /// The trail of breadcrumbs shrinks from its own width to its least.
  breadcrumbs,

  /// The center shrinks from its floor to 0.
  center,

  /// The right slot shrinks from its own width to its content's least width,
  /// with nothing clipped.
  rightSlot,

  /// The title shrinks from its own width to its floor.
  title,

  /// The end cell clips: the right slot first, then the controls off the row's
  /// end edge.
  endCell,

  /// The start cell narrows below its floor: the trail scrolls.
  scroll,
}

/// The order a row that shows a title gives up room in: each part goes to its
/// own floor before the next moves, and the end cell clips only when the row
/// is under the sum of every floor.
const List<TopNavigationYield> topNavigationTitleGiveWay = [
  TopNavigationYield.breadcrumbs,
  TopNavigationYield.center,
  TopNavigationYield.rightSlot,
  TopNavigationYield.title,
  TopNavigationYield.endCell,
  TopNavigationYield.scroll,
];

/// Lays out the start, center, and end cells of a bar row.
///
/// Without a [giveWay] it works the way Flutter's navigation toolbar does: the
/// end cell at its own width, the start cell at its own width in the room the
/// end leaves less the [centerFloor], then the center in the room left, on the
/// row's middle when it fits between the two, else right after the start cell.
///
/// With a [giveWay] the start cell must be a [TopNavigationStart] and the end
/// cell a [TopNavigationEnd]. Every cell keeps its own width while the row
/// holds them, and the center takes the rest. A row narrower than that takes
/// room from the cells in the order [giveWay] lists, each to its floor before
/// the next moves, and the center holds [centerFloor] until its turn comes.
///
/// Needs a bounded width; the row is as high as its highest cell.
class TopNavigationSlots extends MultiChildRenderObjectWidget {
  /// Creates the row of [start], [center], and [end], [gap] px apart.
  new({
    super.key,
    required this.gap,
    this.centerFloor = 0,
    this.giveWay,
    this.hasCenter = true,
    required Widget start,
    required Widget center,
    required Widget end,
  }) : super(children: [start, center, end]);

  /// The least space in px between two neighbor cells.
  final double gap;

  /// The width in px the start cell leaves the center, or all the room the end
  /// cell leaves when that is less; with a [giveWay], the width the center
  /// holds until its entry comes.
  final double centerFloor;

  /// The order the cells give up room in, or null for the plain order above.
  final List<TopNavigationYield>? giveWay;

  /// Whether the center cell shows; a row without one has a single gap.
  final bool hasCenter;

  @override
  RenderTopNavigationSlots createRenderObject(BuildContext context) =>
      RenderTopNavigationSlots(
        gap: gap,
        centerFloor: centerFloor,
        giveWay: giveWay,
        hasCenter: hasCenter,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTopNavigationSlots renderObject,
  ) {
    renderObject
      ..gap = gap
      ..centerFloor = centerFloor
      ..giveWay = giveWay
      ..hasCenter = hasCenter
      ..textDirection = Directionality.of(context);
  }
}

class _SlotParentData extends ContainerBoxParentData<RenderBox>;

/// The sizes of the three cells of a [RenderTopNavigationSlots].
class _SlotSizes {
  const new({required this.start, required this.center, required this.end});

  final Size start;
  final Size center;
  final Size end;

  double get height =>
      math.max(start.height, math.max(center.height, end.height));
}

/// The widths a row gives its three cells.
class _SlotWidths {
  const new({required this.start, required this.center, required this.end});

  final double start;
  final double center;
  final double end;
}

/// The render object of [TopNavigationSlots]: its children are the start,
/// center, and end cells in that order.
class RenderTopNavigationSlots extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotParentData> {
  new({
    required double gap,
    required double centerFloor,
    required List<TopNavigationYield>? giveWay,
    required bool hasCenter,
    required TextDirection textDirection,
  }) : _gap = gap,
       _centerFloor = centerFloor,
       _giveWay = giveWay,
       _hasCenter = hasCenter,
       _textDirection = textDirection;

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _centerFloor;
  set centerFloor(double value) {
    if (_centerFloor == value) return;
    _centerFloor = value;
    markNeedsLayout();
  }

  List<TopNavigationYield>? _giveWay;
  set giveWay(List<TopNavigationYield>? value) {
    if (listEquals(_giveWay, value)) return;
    _giveWay = value;
    markNeedsLayout();
  }

  bool _hasCenter;
  set hasCenter(bool value) {
    if (_hasCenter == value) return;
    _hasCenter = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _start => firstChild!;
  RenderBox get _center => childAfter(_start)!;
  RenderBox get _end => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SlotParentData) {
      child.parentData = _SlotParentData();
    }
  }

  _SlotSizes _plan(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    required bool dry,
  }) {
    final loose = BoxConstraints(
      maxWidth: constraints.maxWidth,
      maxHeight: constraints.maxHeight,
    );
    if (_giveWay != null) return _giveWayPlan(loose, layoutChild, dry: dry);
    return _plainPlan(loose, layoutChild);
  }

  /// Lays out the end cell at its own width, then the start cell in the room
  /// the end leaves less the center floor, then the center in the room both
  /// leave; no cell is asked for an intrinsic size, so a cell may hold a layout
  /// builder or a viewport.
  _SlotSizes _plainPlan(BoxConstraints loose, ChildLayouter layoutChild) {
    final end = layoutChild(_end, loose);
    final room = math.max(0.0, _within(loose, end.width).maxWidth);
    final start = layoutChild(
      _start,
      loose.copyWith(maxWidth: room - math.min(_centerFloor, room)),
    );
    final center = layoutChild(
      _center,
      _within(loose, end.width + start.width),
    );
    return _SlotSizes(start: start, center: center, end: end);
  }

  /// Measures the start and end cells in full, hands each the room [_allocate]
  /// leaves it, and lays the center out in the rest.
  _SlotSizes _giveWayPlan(
    BoxConstraints loose,
    ChildLayouter layoutChild, {
    required bool dry,
  }) {
    final start = _start as TopNavigationStagedCell;
    final end = _end as TopNavigationStagedCell;
    final TopNavigationCellWidths startWidths;
    final TopNavigationCellWidths endWidths;
    final probeEnd = _end;
    if (probeEnd is RenderTopNavigationEnd) probeEnd.isShort = false;
    if (dry) {
      startWidths = start.dryWidths(loose);
      endWidths = end.dryWidths(loose);
    } else {
      layoutChild(_start, loose);
      layoutChild(_end, loose);
      startWidths = start.widths;
      endWidths = end.widths;
    }
    final widths = _allocate(loose.maxWidth, startWidths, endWidths);
    final endCell = _end;
    if (endCell is RenderTopNavigationEnd) {
      endCell.isShort = widths.end < endWidths.natural - _tolerance;
    }
    return _SlotSizes(
      start: layoutChild(_start, loose.copyWith(maxWidth: widths.start)),
      center: layoutChild(_center, loose.copyWith(maxWidth: widths.center)),
      end: layoutChild(_end, loose.copyWith(maxWidth: widths.end)),
    );
  }

  /// The gaps between the cells that show.
  double get _gaps => (_hasCenter ? 2 : 1) * _gap;

  /// Splits [rowWidth] among the cells: each at its own width while the row
  /// holds them all and the center at [_centerFloor], the center taking the
  /// rest; else each entry of the give-way list in turn takes what the row
  /// lacks from its part, down to that part's floor.
  _SlotWidths _allocate(
    double rowWidth,
    TopNavigationCellWidths start,
    TopNavigationCellWidths end,
  ) {
    final room = math.max(0.0, rowWidth - _gaps);
    final centerFloor = _hasCenter ? _centerFloor : 0.0;
    var startWidth = start.natural;
    var endWidth = end.natural;
    var lacking = startWidth + centerFloor + endWidth - room;
    if (lacking <= 0) {
      return _SlotWidths(
        start: startWidth,
        center: _hasCenter ? room - startWidth - endWidth : 0,
        end: endWidth,
      );
    }
    var centerWidth = centerFloor;
    for (final entry in _giveWay!) {
      if (lacking <= 0) break;
      switch (entry) {
        case TopNavigationYield.breadcrumbs:
          final taken = math.min(lacking, startWidth - start.relaxed);
          startWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.center:
          final taken = math.min(lacking, centerWidth);
          centerWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.rightSlot:
          final taken = math.min(lacking, endWidth - end.relaxed);
          endWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.title:
          final taken = math.min(lacking, startWidth - start.floor);
          startWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.endCell:
          final taken = math.min(lacking, endWidth);
          endWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.scroll:
          final taken = math.min(lacking, startWidth - start.scrolled);
          startWidth -= taken;
          lacking -= taken;
      }
    }
    return _SlotWidths(start: startWidth, center: centerWidth, end: endWidth);
  }

  /// [loose] narrowed to the room [taken] px of cells and both gaps leave.
  BoxConstraints _within(BoxConstraints loose, double taken) =>
      loose.copyWith(maxWidth: math.max(0, loose.maxWidth - taken - 2 * _gap));

  Size _sizeOf(_SlotSizes sizes, BoxConstraints constraints) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : sizes.start.width + sizes.center.width + sizes.end.width + 2 * _gap;
    return constraints.constrain(Size(width, sizes.height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeOf(
    _plan(constraints, ChildLayoutHelper.dryLayoutChild, dry: true),
    constraints,
  );

  @override
  void performLayout() {
    final sizes = _plan(constraints, ChildLayoutHelper.layoutChild, dry: false);
    size = _sizeOf(sizes, constraints);
    final centerWidth = sizes.center.width;
    final latestCenter = size.width - sizes.end.width - _gap - centerWidth;
    final earliestCenter = sizes.start.width + _gap;
    final centerStart = math.max(
      earliestCenter,
      math.min((size.width - centerWidth) / 2, latestCenter),
    );
    final endStart = _giveWay == null
        ? size.width - sizes.end.width
        : math.max(
            size.width - sizes.end.width,
            sizes.start.width + sizes.center.width + _gaps,
          );
    _place(_start, sizes.start, 0);
    _place(_center, sizes.center, centerStart);
    _place(_end, sizes.end, endStart);
    _clipsOverflow =
        _giveWay != null &&
        (sizes.start.width > size.width + _tolerance ||
            endStart + sizes.end.width > size.width + _tolerance);
  }

  bool _clipsOverflow = false;

  /// Whether a part reaches past the row, so the row clips at its own bounds:
  /// only a row narrower than its start cell's floor does.
  bool get clipsOverflow => _clipsOverflow;

  @override
  Rect? describeSemanticsClip(RenderObject? child) =>
      _clipsOverflow ? Offset.zero & size : null;

  /// Sets [child]'s offset from its [start] edge in the row's direction,
  /// centered on the row's height.
  void _place(RenderBox child, Size childSize, double start) {
    final x = _textDirection == TextDirection.ltr
        ? start
        : size.width - start - childSize.width;
    (child.parentData! as _SlotParentData).offset = Offset(
      x,
      (size.height - childSize.height) / 2,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _start.getMinIntrinsicWidth(height) +
      _center.getMinIntrinsicWidth(height) +
      _end.getMinIntrinsicWidth(height) +
      2 * _gap;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _start.getMaxIntrinsicWidth(height) +
      _center.getMaxIntrinsicWidth(height) +
      _end.getMaxIntrinsicWidth(height) +
      2 * _gap;

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_clipsOverflow) {
      defaultPaint(context, offset);
      return;
    }
    context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      defaultPaint,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The end cell of a row that shows a title: the right slot, then the
/// controls, each at its own width while the row holds them.
///
/// A cell narrower than both clips the right slot to the room the controls
/// leave, at its least width, then the controls off the cell's end edge. A
/// part clipped to nothing leaves the focus order and the semantics tree; a
/// part clipped in part keeps both, with its semantic bounds cut to what shows.
/// Asks the right slot for its least intrinsic width only when the row is too
/// short for the slot at its own width. Library-internal: the barrel never
/// exports it.
class TopNavigationEnd extends StatefulWidget {
  /// Creates the cell of [right] and [controls].
  const new({super.key, required this.right, required this.controls});

  /// The right slot.
  final Widget right;

  /// The action controls and the caret.
  final Widget controls;

  @override
  State<TopNavigationEnd> createState() => _TopNavigationEndState();
}

class _TopNavigationEndState extends State<TopNavigationEnd> {
  bool _isRightShown = true;
  bool _areControlsShown = true;

  void _onShown({required bool right, required bool controls}) {
    if (!mounted || (right == _isRightShown && controls == _areControlsShown)) {
      return;
    }
    setState(() {
      _isRightShown = right;
      _areControlsShown = controls;
    });
  }

  @override
  Widget build(BuildContext context) => _TopNavigationEndCell(
    onShown: _onShown,
    children: [
      ExcludeFocus(excluding: !_isRightShown, child: widget.right),
      ExcludeFocus(excluding: !_areControlsShown, child: widget.controls),
    ],
  );
}

class _TopNavigationEndCell extends MultiChildRenderObjectWidget {
  const new({required this.onShown, required super.children});

  final void Function({required bool right, required bool controls}) onShown;

  @override
  RenderTopNavigationEnd createRenderObject(BuildContext context) =>
      RenderTopNavigationEnd(
        textDirection: Directionality.of(context),
        onShown: onShown,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTopNavigationEnd renderObject,
  ) {
    renderObject
      ..textDirection = Directionality.of(context)
      ..onShown = onShown;
  }
}

class _EndParentData extends ContainerBoxParentData<RenderBox>;

/// What a layout pass of the end cell decides.
class _EndPlan {
  const new({
    required this.right,
    required this.controls,
    required this.visibleRight,
    required this.visibleControls,
    required this.size,
  });

  final Size right;
  final Size controls;

  /// The width of the right slot that shows, and of the controls.
  final double visibleRight;
  final double visibleControls;
  final Size size;
}

/// The render object of [TopNavigationEnd]: its first child is the right
/// slot and its second the controls.
class RenderTopNavigationEnd extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EndParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EndParentData>
    implements TopNavigationStagedCell {
  new({
    required TextDirection textDirection,
    required void Function({required bool right, required bool controls})
    onShown,
  }) : _textDirection = textDirection,
       onShown = onShown;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// Hears which of the two parts show anything, after a layout that changed
  /// it.
  void Function({required bool right, required bool controls}) onShown;

  /// Whether the row holds the cell narrower than its own width; only then may
  /// the cell ask the right slot for its least intrinsic width. The row sets
  /// it before every layout of the cell.
  bool isShort = false;

  bool _reportedRight = true;
  bool _reportedControls = true;

  TopNavigationCellWidths? _widths;
  _EndPlan? _laidOut;

  @override
  TopNavigationCellWidths get widths => _widths!;

  RenderBox get _right => firstChild!;
  RenderBox get _controls => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EndParentData) {
      child.parentData = _EndParentData();
    }
  }

  TopNavigationCellWidths _widthsOf(
    Size right,
    Size controls,
    double maxHeight,
  ) => TopNavigationCellWidths(
    natural: right.width + controls.width,
    floor: 0,
    scrolled: 0,
    relaxedOf: () =>
        math.min(right.width, _right.getMinIntrinsicWidth(maxHeight)) +
        controls.width,
  );

  @override
  TopNavigationCellWidths dryWidths(BoxConstraints constraints) {
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    final controls = _controls.getDryLayout(loose);
    final right = _right.getDryLayout(
      loose.copyWith(
        maxWidth: math.max(0.0, constraints.maxWidth - controls.width),
      ),
    );
    return _widthsOf(right, controls, constraints.maxHeight);
  }

  /// The controls at their own width, the right slot in the room they leave,
  /// held at its least width when it has less, and what of each shows.
  _EndPlan _plan(BoxConstraints constraints, ChildLayouter layoutChild) {
    final loose = constraints.loosen();
    final controls = layoutChild(
      _controls,
      BoxConstraints(maxHeight: loose.maxHeight),
    );
    final room = math.max(0.0, loose.maxWidth - controls.width);
    var right = layoutChild(_right, loose.copyWith(maxWidth: room));
    if (isShort && room > 0 && right.width >= room) {
      final least = _right.getMinIntrinsicWidth(loose.maxHeight);
      if (least > room) {
        right = layoutChild(_right, loose.copyWith(maxWidth: least));
      }
    }
    final visibleRight = math.min(right.width, room);
    final visibleControls = math.min(
      controls.width,
      loose.maxWidth - visibleRight,
    );
    return _EndPlan(
      right: right,
      controls: controls,
      visibleRight: visibleRight,
      visibleControls: visibleControls,
      size: constraints.constrain(
        Size(
          visibleRight + visibleControls,
          math.max(right.height, controls.height),
        ),
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _plan(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final plan = _plan(constraints, ChildLayoutHelper.layoutChild);
    _laidOut = plan;
    size = plan.size;
    _widths = _widthsOf(plan.right, plan.controls, constraints.maxHeight);
    _place(_right, plan.right, 0);
    _place(_controls, plan.controls, plan.visibleRight);
    _reportShown();
  }

  bool _isShown(RenderBox child) {
    final plan = _laidOut!;
    final isRight = identical(child, _right);
    final width = isRight ? plan.right.width : plan.controls.width;
    final shown = isRight ? plan.visibleRight : plan.visibleControls;
    return width <= _tolerance || shown > _tolerance;
  }

  void _reportShown() {
    final right = _isShown(_right);
    final controls = _isShown(_controls);
    if (right == _reportedRight && controls == _reportedControls) return;
    _reportedRight = right;
    _reportedControls = controls;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => onShown(right: _reportedRight, controls: _reportedControls),
    );
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_isShown(child)) visitor(child);
    }
  }

  @override
  Rect? describeSemanticsClip(RenderObject? child) =>
      child is RenderBox ? clipRectOf(child) : null;

  /// Sets [child]'s offset [start] from the cell's start edge, centered on its
  /// height.
  void _place(RenderBox child, Size childSize, double start) {
    final x = _textDirection == TextDirection.ltr
        ? start
        : size.width - start - childSize.width;
    (child.parentData! as _EndParentData).offset = Offset(
      x,
      (size.height - childSize.height) / 2,
    );
  }

  /// The part of the cell [child] paints in, in the cell's own coordinates, or
  /// null when it fits whole.
  Rect? clipRectOf(RenderBox child) {
    final plan = _laidOut!;
    final isRight = identical(child, _right);
    final childWidth = isRight ? plan.right.width : plan.controls.width;
    final shown = isRight ? plan.visibleRight : plan.visibleControls;
    if (childWidth <= shown) return null;
    final start = isRight ? 0.0 : plan.visibleRight;
    final left = _textDirection == TextDirection.ltr
        ? start
        : size.width - start - shown;
    return Rect.fromLTWH(left, 0, shown, size.height);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _right.getMinIntrinsicWidth(height) +
      _controls.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _right.getMaxIntrinsicWidth(height) +
      _controls.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [_right, _controls]) {
      final clip = clipRectOf(child);
      final childOffset = (child.parentData! as _EndParentData).offset;
      if (clip == null) {
        context.paintChild(child, offset + childOffset);
        continue;
      }
      context.pushClipRect(
        needsCompositing,
        offset,
        clip,
        (inner, innerOffset) =>
            inner.paintChild(child, innerOffset + childOffset),
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_controls, _right]) {
      if (!(clipRectOf(child)?.contains(position) ?? true)) continue;
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as _EndParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}
