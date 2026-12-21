import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/rendering.dart';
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
      if (title != null && crumbs == null) title,
      if (title != null && crumbs != null)
        TopNavigationTitleFloor(style: titleStyle!, child: title),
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
    return ContainerLayout(
      style: WidgetStyle(
        padding: plan.titleInset
            ? EdgeInsetsDirectional.symmetric(horizontal: theme.space.xs)
            : null,
      ),
      child: crumbs != null && group != null
          ? TopNavigationTitleSplit(
              gap: theme.space.xs4,
              fillsRow: !(plan.center && center != null),
              breadcrumbs: crumbs,
              separator: BreadcrumbTrailingSeparator(trail: crumbs),
              title: group,
            )
          : RowLayout(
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

/// Lays out the start, center, and end cells of a bar row the way Flutter's
/// navigation toolbar does: the end cell at its own width, the start cell at
/// its own width in the room the end leaves less the [centerFloor], then the
/// center in the room left, on the row's middle when it fits between the two,
/// else right after the start cell.
///
/// Needs a bounded width; the row is as high as its highest cell.
class TopNavigationSlots extends MultiChildRenderObjectWidget {
  /// Creates the row of [start], [center], and [end], [gap] px apart.
  new({
    super.key,
    required this.gap,
    this.centerFloor = 0,
    required Widget start,
    required Widget center,
    required Widget end,
  }) : super(children: [start, center, end]);

  /// The least space in px between two neighbor cells.
  final double gap;

  /// The width in px the start cell leaves the center, or all the room the end
  /// cell leaves when that is less.
  final double centerFloor;

  @override
  RenderTopNavigationSlots createRenderObject(BuildContext context) =>
      RenderTopNavigationSlots(
        gap: gap,
        centerFloor: centerFloor,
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

/// The render object of [TopNavigationSlots]: its children are the start,
/// center, and end cells in that order.
class RenderTopNavigationSlots extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotParentData> {
  new({
    required double gap,
    required double centerFloor,
    required TextDirection textDirection,
  }) : _gap = gap,
       _centerFloor = centerFloor,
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

  /// Lays out the end cell at its own width, then the start cell in the room
  /// the end leaves less the center floor, then the center in the room both
  /// leave; no cell is asked for an intrinsic size, so a cell may hold a layout
  /// builder or a viewport.
  _SlotSizes _plan(BoxConstraints constraints, ChildLayouter layoutChild) {
    final loose = BoxConstraints(
      maxWidth: constraints.maxWidth,
      maxHeight: constraints.maxHeight,
    );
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
    _plan(constraints, ChildLayoutHelper.dryLayoutChild),
    constraints,
  );

  @override
  void performLayout() {
    final sizes = _plan(constraints, ChildLayoutHelper.layoutChild);
    size = _sizeOf(sizes, constraints);
    final centerWidth = sizes.center.width;
    final latestCenter = size.width - sizes.end.width - _gap - centerWidth;
    final earliestCenter = sizes.start.width + _gap;
    final centerStart = math.max(
      earliestCenter,
      math.min((size.width - centerWidth) / 2, latestCenter),
    );
    _place(_start, sizes.start, 0);
    _place(_center, sizes.center, centerStart);
    _place(_end, sizes.end, size.width - sizes.end.width);
  }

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
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
