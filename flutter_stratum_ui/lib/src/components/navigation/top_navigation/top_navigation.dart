import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_fill.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_height.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_parts.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The bottom edge line of the bar.
const double _hairlineWidth = 0.5;

/// The lowest height of the bar where the design draws it 64 px high.
const double _shortFloor = 64;

/// The lowest height of the bar where the design draws it 72 px high.
const double _tallFloor = 72;

/// The height of the controls the design measures the bar's insets to.
const double _controlSide = 40;

/// The top and bottom inset of the row on a desktop page.
const double _desktopRowInset = 12;

/// The side of the ghost large minimize button the bar asserts.
const double _minimizeSide = 48;

/// The gap between the slots of the row on a desktop page.
const double _desktopRowGap = 12;

/// The width in px a center slot keeps before the start cell takes room, on
/// the desktop looks.
const double _centerFloor = 200;

/// The top bar of a page, holding page-level controls in a start, a center,
/// and an end slot.
///
/// Also called: Navbar, App Bar. The bar spans the width of its parent, which
/// must be bounded (inside a `Row`, wrap it in `Expanded`), and is at least
/// as high as its look draws it. The drawn bar follows its content in any
/// parent, bounded or not; a tight parent (`Expanded`, `Positioned.fill`) gives
/// the box the parent's height, with the bar drawn at its top. A slot child
/// that forces an infinite height raises a layout error.
///
/// A window of watch or mobile size draws the mobile look and a larger window
/// draws the desktop look, from [windowSize] or the nearest window size
/// scope. The bar keeps its look while the content under it scrolls and
/// runs no animation of its own.
///
/// ## Use when
///
/// - Every page needs one consistent top bar for its page-level controls
///
/// ## Don't use when
///
/// - The main navigation lives in a side panel; use the side navigation
///   instead
class StratumTopNavigation extends StratumStatelessWidget {
  /// Creates a bar that places [left], [center], and [right] in its row.
  const new({
    super.key,
    this.left,
    this.center,
    this.right,
    this.title,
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
    this.primary = true,
    this.backLabel,
    this.forwardLabel,
    this.position = StratumTopNavigationPosition.normal,
    this.align = StratumTopNavigationAlign.start,
    this.fullWidth = false,
    super.windowSize,
    this.type = StratumTopNavigationType.base,
    super.themeMode,
    this.onBack,
    this.onForward,
  });

  /// The content at the start of the row; null hides it.
  ///
  /// A row too short for it at its own width shrinks it to its content's least
  /// intrinsic width, so it must answer an intrinsic width query there: no
  /// layout builder.
  final Widget? left;

  /// The content in the middle of the row; null hides it.
  final Widget? center;

  /// The content at the end of the row; null hides it.
  ///
  /// A row too short for it at its own width shrinks it to its content's least
  /// intrinsic width, so it must answer an intrinsic width query there: no
  /// layout builder.
  final Widget? right;

  /// The page title shown after [left], read as a heading and cut to one
  /// line with an ellipsis; null hides it.
  final String? title;

  /// The icon before the title, drawn in a 24 px box on the mobile and
  /// right-side looks and a 20 px box on the desktop look, in the icon color;
  /// null hides it.
  final Widget? icon;

  /// The brand part: the left spot of a desktop brand bar in place of
  /// [left], or the 40 px logo before the title of a mobile brand bar; null
  /// hides it.
  final Widget? brand;

  /// The search field of a search bar, kept as the caller built it; its style
  /// is outline and its size medium. Null hides it.
  final StratumTextInput? searchField;

  /// The badge after the title; null hides it.
  final StratumBadge? badge;

  /// The parent pages' breadcrumb trail, drawn before the title and followed
  /// by one separator; null hides it. Every item, the last included, is a
  /// link when it has an `onPressed`.
  final StratumBreadcrumb? breadcrumbs;

  /// The sort button among the trailing actions; null hides it.
  final StratumSortButton? sortButton;

  /// The filter button among the trailing actions; null hides it.
  final StratumFilterButton? filterButton;

  /// The close button among the trailing actions; null hides it.
  final StratumCloseButton? closeButton;

  /// The minimize button at the start of the bar; null hides it.
  final StratumIconButton? minimizeButton;

  /// The search control among the trailing actions; null hides it.
  final Widget? searchButton;

  /// The info control after the title; null hides it.
  final Widget? infoButton;

  /// The more control among the trailing actions; null hides it.
  final Widget? moreButton;

  /// Whether a caret shows at the row's end; it takes no press.
  final bool showSubMenu;

  /// Whether the bar sits at the top of the screen; false, as inside a modal
  /// or sheet, trims the top inset of the mobile and right-side looks to 12 px
  /// and their floor to 64 px.
  final bool primary;

  /// The name of the back control in place of the built-in Back label.
  final String? backLabel;

  /// The name of the forward half of the desktop back and forward pair in
  /// place of the built-in Next label.
  final String? forwardLabel;

  /// Where the bar sits; a mobile window ignores it.
  final StratumTopNavigationPosition position;

  /// Where the center slot, or the title with its icon, badge, and info
  /// control, sits on a phone's base or title bar. Any other look draws
  /// [StratumTopNavigationAlign.start].
  final StratumTopNavigationAlign align;

  /// Whether the row fills the bar; false stops it at the theme's content
  /// width and centres it.
  final bool fullWidth;

  /// What the bar holds besides its slots.
  final StratumTopNavigationType type;

  /// Runs when the user presses the back control; null shows no back control.
  final VoidCallback? onBack;

  /// Runs when the user presses forward on the desktop back and forward pair;
  /// null draws forward disabled.
  final VoidCallback? onForward;

  @override
  Widget build(BuildContext context) => _PartKeys(builder: _bar);

  Widget _bar(BuildContext context, _Keys keys) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final platform = topNavigationPlatformOf(resolveWindowSize(context));
    final isMobile = platform == TopNavigationPlatform.mobile;
    final isRightSide =
        !isMobile && position == StratumTopNavigationPosition.rightSide;
    final isTall = isMobile || isRightSide;
    final plan = topNavigationPartPlanOf(
      platform: platform,
      type: type,
      position: position,
      align: align,
    );
    final misuse = TopNavigationMisuse(
      platform: platform,
      type: type,
      position: position,
      align: align,
    );
    final onBack = misuse.drop('onBack', this.onBack, drawn: plan.back);
    final drawsPair = plan.back && !isMobile && !isRightSide;
    final pairWhy = drawsPair && onBack == null ? ' without onBack' : null;
    final pair = _PairInputs(
      onForward: misuse.drop(
        'onForward',
        onForward,
        drawn: drawsPair && onBack != null,
        why: pairWhy,
      ),
      forwardLabel: misuse.drop(
        'forwardLabel',
        forwardLabel,
        drawn: drawsPair && onBack != null,
        why: pairWhy,
      ),
    );
    final parts = _parts(keys).drawnBy(plan, misuse);
    assert(misuse.report(), 'Reporting a misuse always succeeds.');
    final minimizeBeside = !fullWidth ? parts.minimizeCell(theme) : null;
    final row = _row(
      context,
      theme,
      plan,
      parts,
      onBack: onBack,
      pair: pair,
      platform: platform,
      isRightSide: isRightSide,
      minimize: fullWidth ? parts.minimizeCell(theme) : null,
      keys: keys,
    );
    final barPadding = _barPadding(theme, isTall: isTall, isMobile: isMobile);
    return TopNavigationHeight(
      child: HitOnlyRegion(
        child: Semantics(
          container: true,
          child: ContainerLayout(
            style: WidgetStyle(
              backgroundColor:
                  TopNavigationFill.maybeOf(context) ??
                  theme.color.background.defaults.normal,
              minHeight: _floorOf(isTall),
              padding: minimizeBeside == null
                  ? barPadding
                  : barPadding.copyWith(start: 0, end: 0),
              border: _hasHairline(isMobile: isMobile, isRightSide: isRightSide)
                  ? Border(
                      bottom: BorderSide(
                        color: theme.color.border.defaults.normal,
                        width: _hairlineWidth,
                      ),
                    )
                  : null,
            ),
            child: minimizeBeside == null
                ? RowLayout(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Flexible(child: row)],
                  )
                : _besideMinimize(
                    minimizeBeside,
                    row,
                    barPadding.horizontal / 2,
                  ),
          ),
        ),
      ),
    );
  }

  /// A capped [row] with the minimize cell in Figma's spot, 8 px from the
  /// bar box's own start edge, outside the bar padding, which [inset] keeps
  /// around the row. The row stays centred while the room beside it holds the
  /// cell, else moves toward the end just enough to clear it. The tree keeps
  /// one shape at every width, so a resize keeps focus and slot state.
  Widget _besideMinimize(Widget minimize, Widget row, double inset) =>
      TopNavigationSlots(
        gap: 0,
        start: minimize,
        center: ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsetsDirectional.symmetric(horizontal: inset),
          ),
          child: row,
        ),
        end: const SizedBox.shrink(),
      );

  /// The row of start, center, and end cells, capped at the content width
  /// unless [fullWidth]; [minimize] leads the start cell when given and
  /// reaches into the row's vertical inset, so the bar keeps its height.
  Widget _row(
    BuildContext context,
    StratumTheme theme,
    TopNavigationPartPlan plan,
    TopNavigationParts parts, {
    required VoidCallback? onBack,
    required _PairInputs pair,
    required TopNavigationPlatform platform,
    required bool isRightSide,
    required Widget? minimize,
    required _Keys keys,
  }) {
    final isTall = platform == TopNavigationPlatform.mobile || isRightSide;
    final backControl = _backControl(
      context,
      onBack,
      pair,
      platform,
      isRightSide: isRightSide,
    );
    keys.keepBackFocus(backControl?.runtimeType);
    final back = backControl == null
        ? null
        : KeyedSubtree(
            key: keys.back,
            child: Focus(
              focusNode: keys.backFocus,
              includeSemantics: false,
              child: TopNavigationHitOnlyControl(child: backControl),
            ),
          );
    final centeredTitle =
        plan.centered && type == StratumTopNavigationType.title;
    final start = centeredTitle
        ? TopNavigationLead(
            fixed: back ?? const SizedBox.shrink(),
            slot: const SizedBox.shrink(),
          )
        : _startCell(
            context,
            theme,
            plan,
            parts,
            back: back,
            platform: platform,
            isRightSide: isRightSide,
            minimize: minimize,
          );
    final isTitled = parts.title != null;
    final field = parts.searchField;
    final gap = isTall ? 0.0 : _desktopRowGap;
    final center = centeredTitle
        ? _titleCenter(context, theme, plan, parts)
        : parts.center;
    return ContainerLayout(
      style: WidgetStyle(
        maxWidth: fullWidth ? null : theme.layouts.maxWidthContent,
        minHeight: _controlSide,
        padding: isTall
            ? EdgeInsetsDirectional.symmetric(
                horizontal: isRightSide
                    ? theme.spaceAt(WindowSize.mobile).pageSpaceHalf
                    : theme.space.pageSpaceHalf,
              )
            : EdgeInsetsDirectional.symmetric(
                horizontal: theme.space.pageSpace,
                vertical: minimize == null
                    ? _desktopRowInset
                    : _desktopRowInset - (_minimizeSide - _controlSide) / 2,
              ),
      ),
      child: TopNavigationSlots(
        gap: gap,
        centerFloor: isTall || field != null ? 0 : _centerFloor,
        centerHoldsLeast: field != null,
        giveWay: centeredTitle
            ? isTitled
                  ? topNavigationCenteredTitleGiveWay
                  : topNavigationCenteredBareGiveWay
            : isTitled
            ? topNavigationTitleGiveWay
            : field == null
            ? topNavigationBareGiveWay
            : topNavigationSearchGiveWay,
        hasCenter: field != null || center != null,
        centerHugs: plan.centered,
        start: start,
        center: field == null
            ? center ?? const SizedBox.shrink()
            : parts.searchCenter(theme, field),
        end: parts.endCell(right: right),
      ),
    );
  }

  TopNavigationParts _parts(_Keys keys) => TopNavigationParts(
    title: _drawnTitle,
    left: left,
    center: center,
    icon: _keyed(keys.icon, icon),
    brand: brand,
    searchField: searchField,
    badge: badge,
    breadcrumbs: breadcrumbs,
    sortButton: sortButton,
    filterButton: filterButton,
    closeButton: closeButton,
    minimizeButton: minimizeButton,
    searchButton: searchButton,
    infoButton: _keyed(keys.info, infoButton),
    moreButton: moreButton,
    showSubMenu: showSubMenu,
  );

  Widget? _keyed(GlobalKey key, Widget? child) =>
      child == null ? null : KeyedSubtree(key: key, child: child);

  /// The title, or null when it is empty, so an empty title draws nothing.
  String? get _drawnTitle {
    final title = this.title;
    return title == null || title.isEmpty ? null : title;
  }

  double _floorOf(bool isTall) {
    if (isTall && !primary) return _shortFloor;
    if (isTall || type == StratumTopNavigationType.brand) return _tallFloor;
    return _shortFloor;
  }

  EdgeInsetsDirectional _barPadding(
    StratumTheme theme, {
    required bool isTall,
    required bool isMobile,
  }) {
    final space = theme.space;
    if (isTall) {
      return EdgeInsetsDirectional.only(
        top: primary ? space.lg : space.sm,
        bottom: space.sm,
        start: isMobile && type == StratumTopNavigationType.brand
            ? space.pageSpaceHalf
            : 0,
      );
    }
    final titleLook =
        type == StratumTopNavigationType.title ||
        type == StratumTopNavigationType.search;
    return EdgeInsetsDirectional.symmetric(
      horizontal: titleLook && !fullWidth ? space.xs2 : space.xs,
    );
  }

  bool _hasHairline({required bool isMobile, required bool isRightSide}) {
    if (isMobile) {
      return type == StratumTopNavigationType.base && fullWidth;
    }
    return !isRightSide;
  }

  /// The center cell of a centered title bar: the icon, then the title, badge,
  /// and info control, as wide as they are.
  Widget _titleCenter(
    BuildContext context,
    StratumTheme theme,
    TopNavigationPartPlan plan,
    TopNavigationParts parts,
  ) {
    final title = parts.title;
    final titleStyle = title == null
        ? null
        : _titleStyle(context, isDesktopTitle: false);
    final cluster = parts.titleCluster(
      theme,
      plan,
      title: title == null ? null : _title(title, titleStyle!),
      titleStyle: titleStyle,
    );
    final framedIcon = parts.framedIcon(theme, plan);
    final icon = framedIcon == null
        ? null
        : TopNavigationClipFocus(child: framedIcon);
    if (title == null) {
      return TopNavigationLead(
        fixed: icon ?? const SizedBox.shrink(),
        slot: cluster ?? const SizedBox.shrink(),
      );
    }
    return TopNavigationStart(
      gap: 0,
      inset: theme.space.xs,
      lead: icon,
      cluster: cluster!,
    );
  }

  /// The start cell in drawn order: [minimize] when the row holds it, the
  /// [back] control, the left part, and the title cluster.
  Widget _startCell(
    BuildContext context,
    StratumTheme theme,
    TopNavigationPartPlan plan,
    TopNavigationParts parts, {
    required Widget? back,
    required TopNavigationPlatform platform,
    required bool isRightSide,
    required Widget? minimize,
  }) {
    final title = parts.title;
    final isDesktopTitle =
        platform == TopNavigationPlatform.desktop && !isRightSide;
    final titleStyle = title == null
        ? null
        : _titleStyle(context, isDesktopTitle: isDesktopTitle);
    final cluster = parts.titleCluster(
      theme,
      plan,
      title: title == null ? null : _title(title, titleStyle!),
      titleStyle: titleStyle,
    );
    final brandSpot = parts.brandSpot(theme, plan);
    if (title != null) {
      final leftPart = brandSpot ?? parts.left;
      final framedIcon = parts.framedIcon(theme, plan);
      final leadParts = back == null && minimize == null && leftPart == null
          ? null
          : RowLayout(
              mainAxisSize: MainAxisSize.min,
              gap: theme.space.xs4,
              children: TopNavigationClipFocus.each([
                ?minimize,
                ?back,
                ?leftPart,
              ]),
            );
      return TopNavigationStart(
        gap: framedIcon != null
            ? 0
            : isDesktopTitle
            ? _desktopRowGap
            : theme.space.xs4,
        inset: plan.titleInset ? theme.space.xs : 0,
        lead: framedIcon == null
            ? leadParts
            : RowLayout(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ?leadParts,
                  TopNavigationClipFocus(child: framedIcon),
                ],
              ),
        cluster: cluster!,
      );
    }
    final fixed = [
      ?minimize,
      ?(back != null && plan.searchField ? parts.searchBack(back) : back),
      ?brandSpot,
      ...parts.titleLead(theme, plan),
    ];
    final framedIcon = parts.framedIcon(theme, plan);
    final fixedRow = fixed.isEmpty
        ? null
        : RowLayout(
            mainAxisSize: MainAxisSize.min,
            gap: theme.space.xs4,
            children: TopNavigationClipFocus.each(fixed),
          );
    final slot = parts.left ?? cluster;
    return TopNavigationLead(
      fixed: framedIcon == null
          ? fixedRow ?? const SizedBox.shrink()
          : RowLayout(
              mainAxisSize: MainAxisSize.min,
              children: [
                ?fixedRow,
                TopNavigationClipFocus(child: framedIcon),
              ],
            ),
      slot: slot == null
          ? const SizedBox.shrink()
          : fixedRow == null && framedIcon == null
          ? slot
          : ContainerLayout(
              style: WidgetStyle(
                padding: EdgeInsetsDirectional.only(start: theme.space.xs4),
              ),
              child: slot,
            ),
    );
  }

  /// The back control the look draws, or null when [onBack] is null.
  Widget? _backControl(
    BuildContext context,
    VoidCallback? onBack,
    _PairInputs pair,
    TopNavigationPlatform platform, {
    required bool isRightSide,
  }) {
    if (onBack == null) return null;
    final labels = builtInLabelsOf(context);
    final back = backLabel ?? labels.backLabel;
    if (isRightSide) {
      return StratumCloseDrawerButton(
        semanticLabel: back,
        edge: StratumDrawerEdge.end,
        style: StratumButtonStyle.ghost,
        onPressed: onBack,
      );
    }
    if (platform == TopNavigationPlatform.mobile) {
      return StratumBackButton(
        semanticLabel: back,
        style: StratumButtonStyle.ghost,
        onPressed: onBack,
      );
    }
    return StratumBackForwardButton(
      previousSemanticLabel: back,
      nextSemanticLabel: pair.forwardLabel ?? labels.nextLabel,
      style: StratumButtonStyle.ghost,
      onPreviousPressed: onBack,
      onNextPressed: pair.onForward,
    );
  }

  TextStyle _titleStyle(BuildContext context, {required bool isDesktopTitle}) {
    final size = isDesktopTitle
        ? StratumTextStyle.header.s18
        : StratumTextStyle.header.s20;
    final mode = themeMode;
    final style = mode == null ? size : size.themeMode(mode);
    return style.colorPrimary.build(context);
  }

  Widget _title(String title, TextStyle style) => Semantics(
    container: true,
    header: true,
    child: Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    ),
  );
}

/// The keys and focus of the parts a switch of look or align moves or swaps.
class _Keys {
  final GlobalKey<State<StatefulWidget>> back = GlobalKey();
  final GlobalKey<State<StatefulWidget>> icon = GlobalKey();
  final GlobalKey<State<StatefulWidget>> info = GlobalKey();

  /// Holds no focus itself; tells whether the back control holds it.
  final FocusNode backFocus = FocusNode(
    debugLabel: 'StratumTopNavigation.back',
    canRequestFocus: false,
    skipTraversal: true,
  );

  Type? _drawnBack;

  /// Gives focus to the [drawn] back control when it replaces a focused one;
  /// on the back and forward pair, to its previous half.
  void keepBackFocus(Type? drawn) {
    final isSwap = _drawnBack != null && drawn != null && drawn != _drawnBack;
    _drawnBack = drawn;
    if (!isSwap || !backFocus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      backFocus.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  void dispose() => backFocus.dispose();
}

/// Holds the keys that keep the state and focus of those parts.
class _PartKeys extends StatefulWidget {
  const new({required this.builder});

  final Widget Function(BuildContext context, _Keys keys) builder;

  @override
  State<_PartKeys> createState() => _PartKeysState();
}

class _PartKeysState extends State<_PartKeys> {
  final _keys = _Keys();

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _keys);
}

/// The forward half's inputs that survive the look's drops.
class _PairInputs {
  const new({required this.onForward, required this.forwardLabel});

  final VoidCallback? onForward;
  final String? forwardLabel;
}
