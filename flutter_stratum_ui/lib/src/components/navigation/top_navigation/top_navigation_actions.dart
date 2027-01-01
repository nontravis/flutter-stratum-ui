/// @docImport 'package:flutter_stratum_ui/src/components/navigation/top_navigation/search_top_navigation.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slot_text.dart';
import 'package:material_ui/material_ui.dart';

/// The width of the sub menu caret box.
const double _caretWidth = 16;

/// The height of the sub menu caret box.
const double _caretHeight = 40;

/// The role of a part, which keys it: its state and focus stay while a
/// neighbor comes or goes. No app key can equal one.
enum _Role { search, sort, filter, more, close, caret }

/// What a bar leaves out of the actions below it. Internal: the barrel hides
/// it.
class TopNavigationActionsScope extends InheritedWidget {
  /// Creates a scope that leaves parts out of the actions below [child].
  const new({
    super.key,
    this.hidesSearch = false,
    this.hidesSortAndFilter = false,
    required super.child,
  });

  /// Whether the search button is left out.
  final bool hidesSearch;

  /// Whether the sort and filter buttons are left out.
  final bool hidesSortAndFilter;

  /// The nearest scope above [context], or null outside a bar.
  static TopNavigationActionsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TopNavigationActionsScope>();

  @override
  bool updateShouldNotify(TopNavigationActionsScope oldWidget) =>
      hidesSearch != oldWidget.hidesSearch ||
      hidesSortAndFilter != oldWidget.hidesSortAndFilter;
}

/// The icon actions at the end of a page or search header, in one fixed order:
/// search, sort, filter, the app's own items, more, close, and the sub menu
/// caret.
///
/// ## Use when
///
/// - Inside [StratumTitleTopNavigation] and [StratumSearchTopNavigation], or
///   in the right slot of [StratumTopNavigation] on a phone
///
/// ## Don't use when
///
/// - The actions finish a flow step at the bottom of the screen; use the bottom
///   actions instead
class StratumTopNavigationActions extends StratumStatelessWidget {
  /// Creates the actions from the parts given; a part left out takes no space.
  const new({
    super.key,
    this.searchButton,
    this.sortButton,
    this.filterButton,
    this.right,
    this.moreButton,
    this.closeButton,
    this.showSubMenu = false,
    super.disabled,
    super.themeMode,
  });

  /// The search control; it keeps its own tap target rule.
  final Widget? searchButton;

  /// The sort button.
  final StratumSortButton? sortButton;

  /// The filter button.
  final StratumFilterButton? filterButton;

  /// The app's own items, between the filter and more buttons. Their plain text
  /// draws on one line ending in an ellipsis. A row too short for it at its
  /// own width asks it for its least intrinsic width, so it holds no layout
  /// builder.
  final Widget? right;

  /// The more control; it keeps its own tap target rule.
  final Widget? moreButton;

  /// The close button.
  final StratumCloseButton? closeButton;

  /// Whether a caret, which takes no press, shows at the end.
  final bool showSubMenu;

  @override
  Widget build(BuildContext context) {
    final bar = TopNavigationActionsScope.maybeOf(context);
    final hidesSearch = bar?.hidesSearch ?? false;
    final hidesSortAndFilter = bar?.hidesSortAndFilter ?? false;
    return TopNavigationEnd(
      leading: [
        if (!hidesSearch) ?_part(_Role.search, searchButton),
        if (!hidesSortAndFilter) ...[
          ?_part(_Role.sort, _hitOnly(sortButton)),
          ?_part(_Role.filter, _hitOnly(filterButton)),
        ],
      ],
      slot: TopNavigationSlotText(child: right ?? const SizedBox.shrink()),
      trailing: [
        ?_part(_Role.more, moreButton),
        ?_part(_Role.close, _hitOnly(closeButton)),
        if (showSubMenu) ?_part(_Role.caret, _caret(context)),
      ],
    );
  }

  Widget? _part(_Role role, Widget? child) =>
      child == null ? null : KeyedSubtree(key: ValueKey(role), child: child);

  Widget? _hitOnly(Widget? control) =>
      control == null ? null : TopNavigationHitOnlyControl(child: control);

  Widget _caret(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: ContainerLayout(
        style: const WidgetStyle(
          width: _caretWidth,
          height: _caretHeight,
          alignment: AlignmentDirectional.center,
        ),
        child: StratumCaret(
          direction: StratumCaretDirection.end,
          style: StratumCaretGlyph.light,
          customSize: _caretWidth,
          customColor: resolveTheme(context).color.icon.defaults.secondary,
        ),
      ),
    ),
  );
}
