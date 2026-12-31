import 'package:flutter/foundation.dart' show kDebugMode;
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
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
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

/// The role of a part of the end cell, which keys it: its state and focus stay
/// while a neighbor comes or goes. No app key can equal one.
enum _EndRole { search, sort, filter, more, close, caret }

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
  /// close, and the caret, each its own part so the row clips them one by one.
  Widget endCell({required Widget? right}) => TopNavigationEnd(
    leading: [
      ?_endPart(_EndRole.search, searchButton),
      ?_endPart(_EndRole.sort, _hitOnly(sortButton)),
      ?_endPart(_EndRole.filter, _hitOnly(filterButton)),
    ],
    slot: right ?? const SizedBox.shrink(),
    trailing: [
      ?_endPart(_EndRole.more, moreButton),
      ?_endPart(_EndRole.close, _hitOnly(closeButton)),
      ?_endPart(_EndRole.caret, showSubMenu ? _caret() : null),
    ],
  );

  Widget? _hitOnly(Widget? control) =>
      control == null ? null : TopNavigationHitOnlyControl(child: control);

  Widget? _endPart(_EndRole role, Widget? child) =>
      child == null ? null : KeyedSubtree(key: ValueKey(role), child: child);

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
