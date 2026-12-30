import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kDebugMode, listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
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
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of the box that holds the icon on a touch look.
const double _touchIconSide = 24;

/// The side of the box that holds the icon on a desktop look.
const double _desktopIconSide = 20;

/// The padding of the frame around the icon on a touch look.
const EdgeInsetsDirectional _iconFramePadding = EdgeInsetsDirectional.only(
  start: 6,
  end: 2,
);

/// The padding before the title text in its frame on a desktop look.
const double _desktopTitlePad = 6;

/// The side of the box that holds the mobile brand logo.
const double _logoSide = 40;

/// The width of the sub menu caret box.
const double _caretWidth = 16;

/// The height of the sub menu caret box.
const double _caretHeight = 40;

/// The start inset of the drawn minimize button inside its cell.
const double _minimizeInset = 8;

/// The end inset after the back control of a search bar.
const double _searchBackInset = 6;

/// Below this much, a width is zero.
const double _tolerance = 0.5;

/// Where every report of a misused bar starts.
const String _reportPrefix = 'StratumTopNavigation: ';

/// Runs the control below it in hit-only mode: it keeps its drawn size and
/// grows its tap area and screen-reader node to the platform minimum, which
/// the bar's own `HitOnlyRegion` reaches.
class TopNavigationHitOnlyControl extends StatelessWidget {
  /// Creates a scope that sets [child]'s tap area to hit-only.
  const new({super.key, this.iconForeground, required this.child});

  /// The glyph color the control draws in every state; null keeps its look.
  final Color? iconForeground;

  /// The control kept at its drawn size.
  final Widget child;

  @override
  Widget build(BuildContext context) => ButtonBarScope(
    tapTargetSize: TapTargetSize.hitOnly,
    ghostBlurs: ButtonBarScope.ghostBlursOf(context),
    iconForeground: iconForeground,
    child: child,
  );
}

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
    this.sortAndFilter = false,
    this.caret = false,
    this.centered = false,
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

  /// Whether the brand shows as the 40 px logo before the title.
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

  /// Whether the more and close buttons show.
  final bool actions;

  /// Whether the sort and filter buttons show.
  final bool sortAndFilter;

  /// Whether the sub menu caret shows at the row's end.
  final bool caret;

  /// Whether the center part sits in the middle of the bar.
  final bool centered;
}

/// Returns whether the design draws a look of [platform] and [type] with its
/// center part in the middle of the bar.
bool topNavigationDrawsCenter(
  TopNavigationPlatform platform,
  StratumTopNavigationType type,
) =>
    platform == TopNavigationPlatform.mobile &&
    (type == StratumTopNavigationType.base ||
        type == StratumTopNavigationType.title);

/// Returns the parts a look draws; the position applies to desktop only, and
/// [align] to a phone's base and title looks only.
TopNavigationPartPlan topNavigationPartPlanOf({
  required TopNavigationPlatform platform,
  required StratumTopNavigationType type,
  required StratumTopNavigationPosition position,
  StratumTopNavigationAlign align = StratumTopNavigationAlign.start,
}) {
  final isMobile = platform == TopNavigationPlatform.mobile;
  final centered =
      align == StratumTopNavigationAlign.center &&
      topNavigationDrawsCenter(platform, type);
  final isRightSide =
      !isMobile && position == StratumTopNavigationPosition.rightSide;
  final isRoomy = isMobile || isRightSide;
  final hasCenter = !isRoomy;
  return switch (type) {
    StratumTopNavigationType.base => TopNavigationPartPlan(
      left: true,
      center: !isRightSide,
      minimize: !isMobile && !isRightSide,
      centered: centered,
    ),
    StratumTopNavigationType.brand when isMobile => const TopNavigationPartPlan(
      title: true,
      brandLogo: true,
      titleExtras: true,
      searchControl: true,
      actions: true,
      sortAndFilter: true,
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
      sortAndFilter: true,
      caret: isRoomy,
    ),
    StratumTopNavigationType.title when isRoomy => TopNavigationPartPlan(
      title: true,
      back: true,
      titleInset: true,
      icon: true,
      titleExtras: true,
      searchControl: true,
      actions: true,
      sortAndFilter: !centered,
      caret: true,
      centered: centered,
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
  /// Creates a collector for the look of [platform], [type], and [position],
  /// noting an [align] the look does not draw.
  new({
    required this.platform,
    required this.type,
    required this.position,
    this.align = StratumTopNavigationAlign.start,
  }) : _notes = kDebugMode ? <String>[] : null {
    final combination = _notes == null
        ? null
        : topNavigationUndrawnCombinationOf(
            platform: platform,
            type: type,
            position: position,
          );
    if (combination != null) _notes?.add(combination);
    if (align == StratumTopNavigationAlign.center &&
        !topNavigationDrawsCenter(platform, type)) {
      final look = topNavigationLookName(
        platform: platform,
        type: type,
        position: position,
      );
      _notes?.add(
        'A $look bar with align center is not drawn; it takes the start '
        'align.',
      );
    }
  }

  /// The platform of the look the bar draws.
  final TopNavigationPlatform platform;

  /// The type of the look the bar draws.
  final StratumTopNavigationType type;

  /// The position the app picked.
  final StratumTopNavigationPosition position;

  /// The align the app picked.
  final StratumTopNavigationAlign align;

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
    final minimizeDrawn = misuse.drop(
      'minimizeButton',
      minimizeButton,
      drawn: plan.minimize,
    );
    if (minimizeDrawn != null) _flagMinimizeLook(minimizeDrawn, misuse);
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
      sortButton: misuse.drop(
        'sortButton',
        sortButton,
        drawn: plan.sortAndFilter,
        why: plan.centered ? ' with align center' : null,
      ),
      filterButton: misuse.drop(
        'filterButton',
        filterButton,
        drawn: plan.sortAndFilter,
        why: plan.centered ? ' with align center' : null,
      ),
      closeButton: misuse.drop('closeButton', closeButton, drawn: plan.actions),
      minimizeButton: minimizeDrawn,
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

  void _flagMinimizeLook(StratumIconButton button, TopNavigationMisuse misuse) {
    if (button.style != StratumButtonStyle.ghost) {
      misuse.flag(
        'minimizeButton',
        'uses style ${button.style.name}; it should use the ghost style.',
      );
    }
    final size = button.size;
    if (size != WidgetSize.large) {
      misuse.flag(
        'minimizeButton',
        'uses size ${size?.name ?? 'the default'}; it should use the large '
            'size.',
      );
    }
  }

  /// The minimize button in its cell, or null when none shows; the button
  /// draws 8 px from the cell start whatever its tap target.
  Widget? minimizeCell(StratumTheme theme) {
    final button = minimizeButton;
    if (button == null) return null;
    return ContainerLayout(
      style: const WidgetStyle(
        padding: EdgeInsetsDirectional.only(start: _minimizeInset),
      ),
      child: TopNavigationHitOnlyControl(
        iconForeground: theme.color.icon.defaults.tertiary,
        child: button,
      ),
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

  /// The icon box and the brand logo box the look draws before the title, in
  /// drawn order; empty when it draws neither.
  List<Widget> titleLead(StratumTheme theme, TopNavigationPartPlan plan) {
    final icon = this.icon;
    final logo = plan.brandLogo ? brand : null;
    return [
      if (icon != null && !plan.titleInset)
        _iconBox(theme, icon, _desktopIconSide),
      if (logo != null) _logoBox(logo),
    ];
  }

  /// The icon in its padded frame on a touch look, which draws it ahead of
  /// the title inset, or null when the look draws no such icon.
  Widget? framedIcon(StratumTheme theme, TopNavigationPartPlan plan) {
    final icon = this.icon;
    if (icon == null || !plan.titleInset) return null;
    return ContainerLayout(
      style: const WidgetStyle(padding: _iconFramePadding),
      child: _iconBox(theme, icon, _touchIconSide),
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
    final lead = title == null ? <Widget>[] : titleLead(theme, plan);
    final leadGap = plan.brandLogo
        ? theme.space.xs2 + theme.space.xs4
        : theme.space.xs4 +
              (icon != null && !plan.titleInset ? _desktopTitlePad : 0);
    final crumbs = switch (breadcrumbs) {
      final trail? when trail.items.isNotEmpty => breadcrumbEndingAtParent(
        trail,
      ),
      _ => null,
    };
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
                else if (index == lead.length)
                  leadGap
                else if (index < lead.length)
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
              gap: theme.space.sm,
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

  /// The end cell of a row: search, sort, and filter, then [right], then more,
  /// close, and the caret, each group its own entry so the row can clip one
  /// before the other.
  Widget endCell({required Widget? right}) => TopNavigationEnd(
    before: _row([
      ?searchButton,
      ?_hitOnly(sortButton),
      ?_hitOnly(filterButton),
    ]),
    slot: right ?? const SizedBox.shrink(),
    after: _row([
      ?moreButton,
      ?_hitOnly(closeButton),
      if (showSubMenu) _caret(),
    ]),
  );

  Widget? _hitOnly(Widget? control) =>
      control == null ? null : TopNavigationHitOnlyControl(child: control);

  Widget _row(List<Widget> children) => children.isEmpty
      ? const SizedBox.shrink()
      : RowLayout(mainAxisSize: MainAxisSize.min, children: children);

  /// The search field filling the middle of a search bar, with the inset the
  /// design keeps on each side.
  Widget searchCenter(StratumTheme theme, StratumTextInput field) =>
      ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsetsDirectional.only(
            start: theme.space.xs4,
            end: theme.space.xs2,
          ),
        ),
        child: field,
      );

  /// [back] with the end inset a search bar keeps after it.
  Widget searchBack(Widget back) => ContainerLayout(
    style: const WidgetStyle(
      padding: EdgeInsetsDirectional.only(end: _searchBackInset),
    ),
    child: back,
  );

  Widget _logoBox(Widget logo) => ContainerLayout(
    style: const WidgetStyle(
      width: _logoSide,
      height: _logoSide,
      alignment: AlignmentDirectional.center,
    ),
    child: logo,
  );

  Widget _iconBox(StratumTheme theme, Widget icon, double side) => IconTheme(
    data: IconThemeData(color: theme.color.icon.defaults.primary, size: side),
    child: ContainerLayout(
      style: WidgetStyle(
        width: side,
        height: side,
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

  /// The right slot shrinks to nothing, clipping its content, with the end
  /// cell's controls whole.
  endSlot,

  /// The start cell's slot, the left slot, shrinks to nothing, clipping its
  /// content, with the cell's fixed parts whole.
  startSlot,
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

/// The order a row with no title gives up room in: the center, then the right
/// slot, then the left slot, each down to nothing; the end cell's controls
/// clip last.
const List<TopNavigationYield> topNavigationBareGiveWay = [
  TopNavigationYield.center,
  TopNavigationYield.endSlot,
  TopNavigationYield.startSlot,
  TopNavigationYield.endCell,
];

/// The order a centered title row gives up room in: the order of
/// [topNavigationTitleGiveWay], where the title is in the center cell, which
/// only its title entry narrows.
const List<TopNavigationYield> topNavigationCenteredTitleGiveWay = [
  TopNavigationYield.rightSlot,
  TopNavigationYield.title,
  TopNavigationYield.endCell,
];

/// The order a centered title row with no title gives up room in: the right
/// slot, then the badge and info control beside the icon, then the end cell.
const List<TopNavigationYield> topNavigationCenteredBareGiveWay = [
  TopNavigationYield.endSlot,
  TopNavigationYield.startSlot,
  TopNavigationYield.endCell,
];

/// The order a search row gives up room in: the right slot down to nothing,
/// then the end cell's controls clip. The search field, which sits in the
/// center cell, holds its least intrinsic width until then, so the row sets
/// `centerHoldsLeast`.
const List<TopNavigationYield> topNavigationSearchGiveWay = [
  TopNavigationYield.endSlot,
  TopNavigationYield.endCell,
];

/// Lays out the start, center, and end cells of a bar row.
///
/// Without a [giveWay] it works the way Flutter's navigation toolbar does: the
/// end cell at its own width, the start cell at its own width in the room the
/// end leaves less the [centerFloor], then the center in the room left, on the
/// row's middle when it fits between the two, else right after the start cell.
///
/// With a [giveWay] the start cell must be a [TopNavigationStart] or a
/// [TopNavigationLead] and the end cell a [TopNavigationEnd]. Every cell keeps
/// its own width while the row holds them, and the center takes the rest. A
/// row narrower than that takes room from the cells in the order [giveWay]
/// lists, each to its floor before the next moves, and the center holds
/// [centerFloor] until its turn comes.
///
/// Needs a bounded width; the row is as high as its highest cell.
class TopNavigationSlots extends MultiChildRenderObjectWidget {
  /// Creates the row of [start], [center], and [end], [gap] px apart.
  new({
    super.key,
    required this.gap,
    this.centerFloor = 0,
    this.centerHoldsLeast = false,
    this.giveWay,
    this.hasCenter = true,
    this.centerHugs = false,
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

  /// Whether the center holds its least intrinsic width, not [centerFloor],
  /// until its entry comes.
  final bool centerHoldsLeast;

  /// The order the cells give up room in, or null for the plain order above.
  final List<TopNavigationYield>? giveWay;

  /// Whether the center cell shows; a row without one has a single gap.
  final bool hasCenter;

  /// Whether the center keeps its own width, on the row's middle when it fits
  /// between the two sides, in place of filling the room they leave. With a
  /// [giveWay], its title entry then narrows the center, to the floor of a
  /// [TopNavigationStagedCell].
  final bool centerHugs;

  @override
  RenderTopNavigationSlots createRenderObject(BuildContext context) =>
      RenderTopNavigationSlots(
        gap: gap,
        centerFloor: centerFloor,
        centerHoldsLeast: centerHoldsLeast,
        giveWay: giveWay,
        hasCenter: hasCenter,
        centerHugs: centerHugs,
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
      ..centerHoldsLeast = centerHoldsLeast
      ..giveWay = giveWay
      ..hasCenter = hasCenter
      ..centerHugs = centerHugs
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
/// center, and end cells in that order. Each [TopNavigationClipFocus] below
/// it hears each of its layouts.
class RenderTopNavigationSlots extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotParentData>,
        TopNavigationClipper {
  new({
    required double gap,
    required double centerFloor,
    required bool centerHoldsLeast,
    required List<TopNavigationYield>? giveWay,
    required bool hasCenter,
    required bool centerHugs,
    required TextDirection textDirection,
  }) : _gap = gap,
       _centerFloor = centerFloor,
       _centerHoldsLeast = centerHoldsLeast,
       _giveWay = giveWay,
       _hasCenter = hasCenter,
       _centerHugs = centerHugs,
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

  bool _centerHoldsLeast;
  set centerHoldsLeast(bool value) {
    if (_centerHoldsLeast == value) return;
    _centerHoldsLeast = value;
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

  bool _centerHugs;
  set centerHugs(bool value) {
    if (_centerHugs == value) return;
    _centerHugs = value;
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
    if (!dry) _setShort(start: false, end: false);
    final TopNavigationCellWidths endWidths;
    final TopNavigationCellWidths startWidths;
    if (dry) {
      startWidths = start.dryWidths(loose);
      endWidths = end.dryWidths(loose);
    } else {
      layoutChild(_start, loose);
      layoutChild(_end, loose);
      startWidths = start.widths;
      endWidths = end.widths;
    }
    final widths = _allocate(
      loose.maxWidth,
      startWidths,
      endWidths,
      hugging: _centerHugs ? _huggingWidths(loose, layoutChild, dry) : null,
      centerFloor: _centerHugs || !_hasCenter
          ? 0
          : _centerHoldsLeast
          ? _center.getMinIntrinsicWidth(loose.maxHeight)
          : _centerFloor,
    );
    if (!dry) {
      _setShort(
        start: widths.start < startWidths.natural - _tolerance,
        end: widths.end < endWidths.natural - _tolerance,
      );
    }
    return _SlotSizes(
      start: layoutChild(_start, loose.copyWith(maxWidth: widths.start)),
      center: layoutChild(_center, loose.copyWith(maxWidth: widths.center)),
      end: layoutChild(_end, loose.copyWith(maxWidth: widths.end)),
    );
  }

  /// The widths of a center that keeps its own width: a staged cell's, else
  /// its width in the whole row, which it gives up down to nothing.
  TopNavigationCellWidths _huggingWidths(
    BoxConstraints loose,
    ChildLayouter layoutChild,
    bool dry,
  ) {
    final center = _center;
    if (center is TopNavigationStagedCell) {
      final staged = center as TopNavigationStagedCell;
      if (dry) return staged.dryWidths(loose);
      layoutChild(center, loose);
      return staged.widths;
    }
    final width = layoutChild(center, loose).width;
    return TopNavigationCellWidths(
      natural: width,
      floor: 0,
      scrolled: 0,
      relaxedOf: () => width,
    );
  }

  /// Tells the start and end cells, the ones that clip, whether the row holds
  /// them narrower than their own width. A change marks the cell for layout,
  /// which a parent may do to its children only inside a layout callback.
  void _setShort({required bool start, required bool end}) {
    invokeLayoutCallback<BoxConstraints>((_) {
      final startCell = _start;
      final endCell = _end;
      if (startCell is RenderTopNavigationEnd) startCell.isShort = start;
      if (endCell is RenderTopNavigationEnd) endCell.isShort = end;
    });
  }

  /// The gaps between the cells that show.
  double get _gaps => (_hasCenter ? 2 : 1) * _gap;

  /// Splits [rowWidth] among the cells: each at its own width while the row
  /// holds them all and the center at [_centerFloor], the center taking the
  /// rest, or at its own width when [hugging] gives it; else each entry of the
  /// give-way list in turn takes what the row lacks from its part, down to that
  /// part's floor.
  _SlotWidths _allocate(
    double rowWidth,
    TopNavigationCellWidths start,
    TopNavigationCellWidths end, {
    required double centerFloor,
    TopNavigationCellWidths? hugging,
  }) {
    final room = math.max(0.0, rowWidth - _gaps);
    var startWidth = start.natural;
    var endWidth = end.natural;
    var centerWidth = hugging?.natural ?? centerFloor;
    var lacking = startWidth + centerWidth + endWidth - room;
    if (lacking <= 0) {
      return _SlotWidths(
        start: startWidth,
        center: hugging != null
            ? centerWidth
            : _hasCenter
            ? room - startWidth - endWidth
            : 0,
        end: endWidth,
      );
    }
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
        case TopNavigationYield.title when hugging != null:
          final taken = math.min(lacking, centerWidth - hugging.floor);
          centerWidth -= taken;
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
        case TopNavigationYield.endSlot:
          final taken = math.min(lacking, endWidth - end.floor);
          endWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.startSlot when hugging != null:
          final taken = math.min(lacking, centerWidth - hugging.floor);
          centerWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.startSlot:
          final taken = math.min(lacking, startWidth - start.floor);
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
            centerStart + centerWidth > size.width + _tolerance ||
            endStart + sizes.end.width > size.width + _tolerance);
    reportLaidOut();
  }

  bool _clipsOverflow = false;

  /// Whether a part reaches past the row, so the row clips at its own bounds:
  /// only a row narrower than its start cell's floor does.
  bool get clipsOverflow => _clipsOverflow;

  @override
  Rect? clipOnScreenOf(RenderBox child) =>
      _clipsOverflow ? onScreen(Offset.zero & size) : null;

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

/// The end cell of a row: the controls before the right slot, the slot, then
/// the controls after it, each at its own width while the row holds them.
///
/// A cell narrower than all three clips the right slot to the room the controls
/// leave, at its least width, then the controls off the cell's end edge. A
/// part clipped to nothing leaves the semantics tree, and one whose focus
/// stops the cell or the row shows none of leaves the focus paths; a part
/// clipped in part keeps its semantics node, cut to what shows. Asks the right
/// slot for its least intrinsic width only when the row is too short for the
/// slot at its own width. Library-internal: the barrel never exports it.
class TopNavigationEnd extends StatelessWidget {
  /// Creates the cell of [before], [slot], and [after]; with [isFixedWhole]
  /// the two fixed parts never clip.
  const new({
    super.key,
    required this.before,
    required this.slot,
    required this.after,
    this.isFixedWhole = false,
  });

  /// The fixed part at the cell's start edge.
  final Widget before;

  /// The part that shrinks and clips first.
  final Widget slot;

  /// The fixed part after the slot, which clips off the cell's end edge only
  /// after the slot is gone, or never when [isFixedWhole].
  final Widget after;

  /// Whether [before] and [after] keep their width.
  final bool isFixedWhole;

  @override
  Widget build(BuildContext context) => _TopNavigationEndCell(
    isFixedWhole: isFixedWhole,
    children: TopNavigationClipFocus.each([before, slot, after]),
  );
}

/// The start cell of a row with no title: the parts that keep their size, the
/// start-edge controls, the brand, and the minimize button, then the left slot,
/// which shrinks and clips its content when the row is too narrow.
///
/// Asks the slot for its least intrinsic width only when the row is too short
/// for it at its own width. Library-internal: the barrel never exports it.
class TopNavigationLead extends StatelessWidget {
  /// Creates the cell of [fixed] and [slot].
  const new({super.key, required this.fixed, required this.slot});

  /// The parts that keep their size.
  final Widget fixed;

  /// The left slot, or the title-less cluster.
  final Widget slot;

  @override
  Widget build(BuildContext context) => TopNavigationEnd(
    before: fixed,
    slot: slot,
    after: const SizedBox.shrink(),
    isFixedWhole: true,
  );
}

class _TopNavigationEndCell extends MultiChildRenderObjectWidget {
  const new({required this.isFixedWhole, required super.children});

  final bool isFixedWhole;

  @override
  RenderTopNavigationEnd createRenderObject(BuildContext context) =>
      RenderTopNavigationEnd(
        isFixedWhole: isFixedWhole,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTopNavigationEnd renderObject,
  ) {
    renderObject
      ..isFixedWhole = isFixedWhole
      ..textDirection = Directionality.of(context);
  }
}

class _EndParentData extends ContainerBoxParentData<RenderBox>;

/// What a layout pass of the end cell decides.
class _EndPlan {
  const new({
    required this.before,
    required this.slot,
    required this.after,
    required this.visibleBefore,
    required this.visibleSlot,
    required this.visibleAfter,
    required this.size,
  });

  final Size before;
  final Size slot;
  final Size after;

  /// The width of each part that shows.
  final double visibleBefore;
  final double visibleSlot;
  final double visibleAfter;
  final Size size;

  double get fixedWidth => before.width + after.width;
}

/// The render object of [TopNavigationEnd] and [TopNavigationLead]: its
/// children are the part before the slot, the slot, and the part after it, in
/// the order the cell draws them.
class RenderTopNavigationEnd extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EndParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EndParentData>,
        TopNavigationClipper
    implements TopNavigationStagedCell {
  new({required bool isFixedWhole, required TextDirection textDirection})
    : _isFixedWhole = isFixedWhole,
      _textDirection = textDirection;

  bool _isFixedWhole;
  set isFixedWhole(bool value) {
    if (_isFixedWhole == value) return;
    _isFixedWhole = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool _isShort = false;

  /// Whether the row holds the cell narrower than its own width; only then may
  /// the cell ask the slot for its least intrinsic width. The row sets it
  /// before every layout of the cell, never in a dry layout; a change marks the
  /// cell for layout, so the row's next layout of it never reuses a pass made
  /// with the old value.
  bool get isShort => _isShort;
  set isShort(bool value) {
    if (_isShort == value) return;
    _isShort = value;
    markNeedsLayout();
  }

  TopNavigationCellWidths? _widths;
  _EndPlan? _laidOut;

  @override
  TopNavigationCellWidths get widths => _widths!;

  RenderBox get _before => firstChild!;
  RenderBox get _slot => childAfter(firstChild!)!;
  RenderBox get _after => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EndParentData) {
      child.parentData = _EndParentData();
    }
  }

  TopNavigationCellWidths _widthsOf(
    Size slot,
    double fixedWidth,
    double maxHeight,
  ) => TopNavigationCellWidths(
    natural: slot.width + fixedWidth,
    floor: fixedWidth,
    scrolled: fixedWidth,
    relaxedOf: () =>
        math.min(slot.width, _slot.getMinIntrinsicWidth(maxHeight)) +
        fixedWidth,
  );

  @override
  TopNavigationCellWidths dryWidths(BoxConstraints constraints) {
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    final before = _before.getDryLayout(loose);
    final after = _after.getDryLayout(loose);
    final fixedWidth = before.width + after.width;
    final slot = _slot.getDryLayout(
      loose.copyWith(
        maxWidth: math.max(0.0, constraints.maxWidth - fixedWidth),
      ),
    );
    return _widthsOf(slot, fixedWidth, constraints.maxHeight);
  }

  /// The fixed parts at their own width, the slot in the room they leave, held
  /// at its least width when it has less, and what of each shows.
  _EndPlan _plan(BoxConstraints constraints, ChildLayouter layoutChild) {
    final loose = constraints.loosen();
    final fixedConstraints = BoxConstraints(maxHeight: loose.maxHeight);
    final before = layoutChild(_before, fixedConstraints);
    final after = layoutChild(_after, fixedConstraints);
    final room = math.max(0.0, loose.maxWidth - before.width - after.width);
    var slot = layoutChild(_slot, loose.copyWith(maxWidth: room));
    if (isShort && slot.width >= room) {
      final least = _slot.getMinIntrinsicWidth(loose.maxHeight);
      if (least > room) {
        slot = layoutChild(_slot, loose.copyWith(maxWidth: least));
      }
    }
    final visibleSlot = math.min(slot.width, room);
    final visibleBefore = _isFixedWhole
        ? before.width
        : math.min(before.width, loose.maxWidth);
    final visibleAfter = _isFixedWhole
        ? after.width
        : (loose.maxWidth - before.width - visibleSlot).clamp(0.0, after.width);
    return _EndPlan(
      before: before,
      slot: slot,
      after: after,
      visibleBefore: visibleBefore,
      visibleSlot: visibleSlot,
      visibleAfter: visibleAfter,
      size: constraints.constrain(
        Size(
          visibleBefore + visibleSlot + visibleAfter,
          math.max(slot.height, math.max(before.height, after.height)),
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
    _widths = _widthsOf(plan.slot, plan.fixedWidth, constraints.maxHeight);
    for (final child in [_before, _slot, _after]) {
      _place(child, _sizeOf(child), _startOf(child));
    }
    reportLaidOut();
  }

  Size _sizeOf(RenderBox child) {
    final plan = _laidOut!;
    if (identical(child, _before)) return plan.before;
    return identical(child, _slot) ? plan.slot : plan.after;
  }

  double _shownOf(RenderBox child) {
    final plan = _laidOut!;
    if (identical(child, _before)) return plan.visibleBefore;
    return identical(child, _slot) ? plan.visibleSlot : plan.visibleAfter;
  }

  /// How far [child] sits from the cell's start edge.
  double _startOf(RenderBox child) {
    final plan = _laidOut!;
    if (identical(child, _before)) return 0;
    if (identical(child, _slot)) return plan.before.width;
    return plan.before.width + plan.visibleSlot;
  }

  bool _isShown(RenderBox child) =>
      _sizeOf(child).width <= _tolerance || _shownOf(child) > _tolerance;

  @override
  Rect? clipOnScreenOf(RenderBox child) {
    final clip = clipRectOf(child);
    return clip == null ? null : onScreen(clip);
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
    final shown = _shownOf(child);
    if (_sizeOf(child).width <= shown) return null;
    final start = _startOf(child);
    final left = _textDirection == TextDirection.ltr
        ? start
        : size.width - start - shown;
    return Rect.fromLTWH(left, 0, shown, size.height);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _before.getMinIntrinsicWidth(height) +
      _slot.getMinIntrinsicWidth(height) +
      _after.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _before.getMaxIntrinsicWidth(height) +
      _slot.getMaxIntrinsicWidth(height) +
      _after.getMaxIntrinsicWidth(height);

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
    for (final child in [_slot, _before, _after]) {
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
    for (final child in [_after, _before, _slot]) {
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
