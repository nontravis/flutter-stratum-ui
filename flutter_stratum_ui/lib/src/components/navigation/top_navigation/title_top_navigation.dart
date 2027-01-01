/// @docImport 'package:flutter_stratum_ui/src/components/navigation/top_navigation/search_top_navigation.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
library;

import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_ends_at_parent.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_trailing_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_back.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_report.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_shell.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slot_text.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of the box that holds the icon on a touch look.
const double _touchIconSide = 24;

/// The side of the box that holds the icon on the desktop look.
const double _desktopIconSide = 20;

/// The padding of the frame around the icon on a touch look.
const EdgeInsetsDirectional _iconFramePadding = EdgeInsetsDirectional.only(
  start: 6,
  end: 2,
);

/// The padding before the title text in its frame on the desktop look.
const double _desktopTitlePad = 6;

/// The gap between the cells of the row on the desktop look.
const double _desktopRowGap = 12;

/// The width in px a center slot keeps before the start cell takes room.
const double _centerFloor = 200;

/// The header of one page: Back, the page's icon and title, and the actions of
/// that page. Also called title bar or app bar.
///
/// The bar spans the width of its parent, which must be bounded: inside a
/// `Row`, wrap it in `Expanded`.
///
/// ## Use when
///
/// - The bar names the page a person is on
///
/// ## Don't use when
///
/// - The bar holds the brand or the app's own navigation; use
///   [StratumTopNavigation] instead
/// - A search field takes the place of the title; use
///   [StratumSearchTopNavigation] instead
class StratumTitleTopNavigation extends StratumStatelessWidget {
  /// Creates the header of a page; a part left out takes no space.
  const new({
    super.key,
    this.backLabel,
    this.forwardLabel,
    this.breadcrumbs,
    this.icon,
    this.title,
    this.badge,
    this.infoButton,
    this.center,
    this.actions,
    this.minimizeButton,
    this.position = StratumTopNavigationPosition.normal,
    this.align = StratumTopNavigationAlign.start,
    this.fullWidth = false,
    this.primary = true,
    super.windowSize,
    super.themeMode,
    this.onBack,
    this.onForward,
  });

  /// The name of the Back control in place of the built-in Back label.
  final String? backLabel;

  /// The name of the forward half of the desktop back and forward pair in
  /// place of the built-in Next label.
  final String? forwardLabel;

  /// The parent pages' trail, drawn before the title on the desktop look only
  /// and followed by one separator. Every item, the last included, is a link
  /// when it has an `onPressed`.
  final StratumBreadcrumb? breadcrumbs;

  /// The icon before the title, drawn in a 24 px box on the phone and
  /// right-side looks and a 20 px box on the desktop look.
  final Widget? icon;

  /// The page title, read as a heading and cut to one line with an ellipsis;
  /// an empty one draws nothing.
  final String? title;

  /// The badge after the title.
  final StratumBadge? badge;

  /// The info control after the title.
  final Widget? infoButton;

  /// The content in the middle of the row, on the desktop look only. Its plain
  /// text draws on one line ending in an ellipsis.
  final Widget? center;

  /// The actions at the end of the row.
  final StratumTopNavigationActions? actions;

  /// The minimize button at the start of the bar, on the desktop look only.
  final StratumIconButton? minimizeButton;

  /// Where the bar sits; a phone window ignores it.
  final StratumTopNavigationPosition position;

  /// Where the icon, title, badge, and info control sit, on the phone look
  /// only. A centered title shows no sort or filter button.
  final StratumTopNavigationAlign align;

  /// Whether the row fills the bar; false stops it at the theme's content
  /// width and centres it.
  final bool fullWidth;

  /// Whether the bar sits at the top of the screen; false, as inside a modal
  /// or sheet, trims the top inset of the phone and right-side looks to 12 px
  /// and their floor to 64 px.
  final bool primary;

  /// Runs when the user presses the Back control; null shows none.
  final VoidCallback? onBack;

  /// Runs when the user presses forward on the desktop back and forward pair;
  /// null draws forward disabled. Without [onBack] no pair shows.
  final VoidCallback? onForward;

  @override
  Widget build(BuildContext context) => TopNavigationKeep(builder: _bar);

  Widget _bar(BuildContext context, TopNavigationKeys keys) {
    final window = resolveWindowSize(context);
    final look = topNavigationLookOf(window, position: position);
    final isDesktop = look == TopNavigationLook.desktop;
    final isCentered =
        look == TopNavigationLook.phone &&
        align == StratumTopNavigationAlign.center;
    assert(
      reportTopNavigation('StratumTitleTopNavigation', [
        if (isDesktop) ...minimizeButtonNotes(minimizeButton),
        if (isCentered) ..._hiddenActionNotes(),
      ]),
      'Reporting a misuse always succeeds.',
    );
    final back = topNavigationBack(
      context,
      keys,
      look: look,
      onBack: onBack,
      onForward: onForward,
      backLabel: backLabel,
      forwardLabel: forwardLabel,
    );
    return TopNavigationShell(
      look: look,
      windowSize: window,
      primary: primary,
      fullWidth: fullWidth,
      hasHairline: isDesktop,
      minimizeButton: minimizeButton,
      rowBuilder: (context, minimize) => _row(
        context,
        keys,
        look: look,
        isCentered: isCentered,
        back: back,
        minimize: minimize,
      ),
    );
  }

  List<String> _hiddenActionNotes() => [
    for (final (name, button) in [
      ('sortButton', actions?.sortButton),
      ('filterButton', actions?.filterButton),
    ])
      if (button != null) '$name is not shown on a centered phone title.',
  ];

  Widget _row(
    BuildContext context,
    TopNavigationKeys keys, {
    required TopNavigationLook look,
    required bool isCentered,
    required Widget? back,
    required Widget? minimize,
  }) {
    final theme = StratumTheme.of(context);
    final isDesktop = look == TopNavigationLook.desktop;
    final slot = this.center;
    // The centered title is the bar's own text, so it takes no slot default.
    final center = isCentered
        ? _centerCluster(context, theme, keys)
        : isDesktop && slot != null
        ? TopNavigationSlotText(child: slot)
        : null;
    final actions = this.actions;
    return TopNavigationSlots(
      gap: isDesktop ? _desktopRowGap : 0,
      centerFloor: isDesktop ? _centerFloor : 0,
      giveWay: isCentered
          ? topNavigationCenteredTitleGiveWay
          : topNavigationTitleGiveWay,
      hasCenter: center != null,
      centerHugs: isCentered,
      start: isCentered
          ? TopNavigationStart(
              gap: 0,
              inset: 0,
              cluster: TopNavigationClipFocus(
                child: back ?? const SizedBox.shrink(),
              ),
            )
          : _startCell(
              context,
              theme,
              keys,
              isDesktop: isDesktop,
              back: back,
              minimize: minimize,
            ),
      center: center ?? const SizedBox.shrink(),
      end: actions == null
          ? const TopNavigationEnd()
          : TopNavigationActionsScope(
              hidesSortAndFilter: isCentered,
              child: actions,
            ),
    );
  }

  /// The title, or null when it is empty, so an empty title draws nothing.
  String? get _drawnTitle {
    final title = this.title;
    return title == null || title.isEmpty ? null : title;
  }

  /// The start cell in drawn order: [minimize], the [back] control, then the
  /// trail and the title group. The icon leads the title group on the desktop
  /// look and follows [back] on a touch look.
  Widget _startCell(
    BuildContext context,
    StratumTheme theme,
    TopNavigationKeys keys, {
    required bool isDesktop,
    required Widget? back,
    required Widget? minimize,
  }) {
    final icon = _icon(theme, keys, isDesktop: isDesktop);
    final controls = [?minimize, ?back];
    final controlRow = controls.isEmpty
        ? null
        : RowLayout(
            mainAxisSize: MainAxisSize.min,
            gap: theme.space.pageSpace,
            children: TopNavigationClipFocus.each(controls),
          );
    final framedIcon = isDesktop ? null : icon;
    final lead = framedIcon == null
        ? controlRow
        : RowLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?controlRow,
              TopNavigationClipFocus(child: framedIcon),
            ],
          );
    final cluster = _cluster(
      context,
      theme,
      keys,
      isDesktop: isDesktop,
      icon: isDesktop ? icon : null,
    );
    // On a touch look only the inset parts the title group from the way back.
    final double gap;
    if (!isDesktop) {
      gap = 0;
    } else if (minimize != null && back == null) {
      // With no cluster the row's own gap makes up the rest of the page space.
      gap = cluster != null
          ? theme.space.pageSpace
          : math.max(0, theme.space.pageSpace - _desktopRowGap);
    } else {
      gap = cluster == null ? 0 : _desktopRowGap;
    }
    return TopNavigationStart(
      gap: gap,
      inset: isDesktop || cluster == null ? 0 : theme.space.xs,
      lead: lead,
      cluster: cluster ?? const SizedBox.shrink(),
    );
  }

  /// The icon, then the title, badge, and info control, as the middle of a
  /// centered bar.
  Widget _centerCluster(
    BuildContext context,
    StratumTheme theme,
    TopNavigationKeys keys,
  ) {
    final icon = _icon(theme, keys, isDesktop: false);
    final cluster = _cluster(context, theme, keys, isDesktop: false);
    return TopNavigationStart(
      gap: 0,
      inset: cluster == null ? 0 : theme.space.xs,
      lead: icon == null ? null : TopNavigationClipFocus(child: icon),
      cluster: cluster ?? const SizedBox.shrink(),
    );
  }

  /// The icon in its box, padded on a touch look.
  Widget? _icon(
    StratumTheme theme,
    TopNavigationKeys keys, {
    required bool isDesktop,
  }) {
    final icon = this.icon;
    if (icon == null) return null;
    final side = isDesktop ? _desktopIconSide : _touchIconSide;
    final box = IconTheme(
      data: IconThemeData(color: theme.color.icon.defaults.primary, size: side),
      child: ContainerLayout(
        style: WidgetStyle(
          width: side,
          height: side,
          alignment: AlignmentDirectional.center,
        ),
        child: KeyedSubtree(key: keys.icon, child: icon),
      ),
    );
    if (isDesktop) return box;
    return ContainerLayout(
      style: const WidgetStyle(padding: _iconFramePadding),
      child: box,
    );
  }

  /// The trail, one separator, then [icon], the title, badge, and info control
  /// in drawn order, or null when none of them shows. The trail ends at a
  /// parent link: its last section is a link too.
  Widget? _cluster(
    BuildContext context,
    StratumTheme theme,
    TopNavigationKeys keys, {
    required bool isDesktop,
    Widget? icon,
  }) {
    final title = _drawnTitle;
    final infoButton = this.infoButton;
    final crumbs = switch (breadcrumbs) {
      final trail? when isDesktop && trail.items.isNotEmpty =>
        breadcrumbEndingAtParent(trail),
      _ => null,
    };
    final children = <Widget>[
      ?icon,
      if (title != null) _titleText(context, title, isDesktop: isDesktop),
      ?badge,
      if (infoButton != null) KeyedSubtree(key: keys.info, child: infoButton),
    ];
    final titleIndex = title == null ? null : (icon == null ? 0 : 1);
    if (children.isEmpty && crumbs == null) return null;
    final group = TopNavigationTitleGroup(
      gaps: [
        for (var index = 0; index < children.length; index++)
          if (index == 0 && isDesktop && icon == null)
            _desktopTitlePad
          else if (index == 0)
            0
          else if (icon != null && index == 1)
            theme.space.xs4 + _desktopTitlePad
          else
            theme.space.xs2,
      ],
      titleIndex: titleIndex,
      children: children,
    );
    if (crumbs == null) return group;
    return TopNavigationTitleSplit(
      gap: children.isEmpty ? 0 : theme.space.sm,
      breadcrumbs: crumbs,
      separator: title == null
          ? const SizedBox.shrink()
          : BreadcrumbTrailingSeparator(trail: crumbs),
      title: group,
    );
  }

  Widget _titleText(
    BuildContext context,
    String title, {
    required bool isDesktop,
  }) {
    final size = isDesktop
        ? StratumTextStyle.header.s18
        : StratumTextStyle.header.s20;
    final mode = themeMode;
    final style = (mode == null ? size : size.themeMode(mode)).colorPrimary
        .build(context);
    return TopNavigationTitleFloor(
      text: title,
      style: style,
      child: Semantics(
        container: true,
        header: true,
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ),
    );
  }
}
