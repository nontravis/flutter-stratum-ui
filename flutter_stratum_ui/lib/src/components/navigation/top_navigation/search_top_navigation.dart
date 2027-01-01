/// @docImport 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_back.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_report.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_shell.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The end inset after the Back control.
const double _backInset = 6;

/// The header of a search page: Back, one search field, and the actions on the
/// results, such as sort and filter.
///
/// The bar spans the width of its parent, which must be bounded: inside a
/// `Row`, wrap it in `Expanded`.
///
/// ## Use when
///
/// - The search field takes the place of the page title on a phone or in a side
///   panel
///
/// ## Don't use when
///
/// - Search is one action beside a title; give the search button to
///   [StratumTitleTopNavigation] instead
class StratumSearchTopNavigation extends StratumStatelessWidget {
  /// Creates the header of a search page.
  const new({
    super.key,
    required this.searchField,
    this.backLabel,
    this.actions,
    this.position = StratumTopNavigationPosition.normal,
    this.fullWidth = false,
    this.primary = true,
    super.windowSize,
    super.themeMode,
    this.onBack,
  });

  /// The search field, drawn as the app built it; use the outline style and
  /// the medium size.
  ///
  /// The screen reader names it from its `label`, never from `placeholder`.
  final StratumTextInput searchField;

  /// The name of the Back control in place of the built-in Back label.
  final String? backLabel;

  /// The actions at the end of the row; their search button is not shown.
  final StratumTopNavigationActions? actions;

  /// Where the bar sits. At [StratumTopNavigationPosition.normal] every window
  /// draws the phone look; a phone window ignores the right side.
  final StratumTopNavigationPosition position;

  /// Whether the row fills the bar; false stops it at the theme's content
  /// width and centres it.
  final bool fullWidth;

  /// Whether the bar sits at the top of the screen; false, as inside a modal
  /// or sheet, trims the top inset to 12 px and the floor to 64 px.
  final bool primary;

  /// Runs when the user presses the Back control; null shows none.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => TopNavigationKeep(builder: _bar);

  Widget _bar(BuildContext context, TopNavigationKeys keys) {
    final window = resolveWindowSize(context);
    // There is no desktop look: a search bar is a phone bar unless it sits
    // above a side drawer.
    final look =
        topNavigationLookOf(window, position: position) ==
            TopNavigationLook.rightSide
        ? TopNavigationLook.rightSide
        : TopNavigationLook.phone;
    assert(
      reportTopNavigation('StratumSearchTopNavigation', [
        ...searchFieldNotes(searchField),
        if (actions?.searchButton != null)
          'searchButton is not shown in a search bar.',
      ]),
      'Reporting a misuse always succeeds.',
    );
    final back = topNavigationBack(
      context,
      keys,
      look: look,
      onBack: onBack,
      backLabel: backLabel,
    );
    return TopNavigationShell(
      look: look,
      windowSize: window,
      primary: primary,
      fullWidth: fullWidth,
      hasHairline: false,
      rowBuilder: (context, _) => _row(context, back),
    );
  }

  Widget _row(BuildContext context, Widget? back) {
    final space = StratumTheme.of(context).space;
    final actions = this.actions;
    return TopNavigationSlots(
      gap: 0,
      centerHoldsLeast: true,
      giveWay: topNavigationSearchGiveWay,
      start: TopNavigationLead(
        fixed: back == null
            ? const SizedBox.shrink()
            : TopNavigationClipFocus(
                child: ContainerLayout(
                  style: const WidgetStyle(
                    padding: EdgeInsetsDirectional.only(end: _backInset),
                  ),
                  child: back,
                ),
              ),
        slot: const SizedBox.shrink(),
      ),
      center: ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsetsDirectional.only(start: space.xs4, end: space.xs2),
        ),
        child: searchField,
      ),
      end: actions == null
          ? const TopNavigationEnd()
          : TopNavigationActionsScope(hidesSearch: true, child: actions),
    );
  }
}
