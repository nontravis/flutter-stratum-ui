import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// Gives the story its own navigator, innermost and off the toolbar, so a
/// route or overlay entry it opens builds under every toolbar setting.
///
/// - A route pushed with `rootNavigator: true` still lands on Widgetbook's
///   own app navigator, the outermost one above every story.
/// - It has no field, so Widgetbook leaves it off the toolbar.
/// - It gives the navigator the modal page header that `StratumApplication`
///   gives an app, so a sheet opened on it can show a page past the first.
class StageAddon extends BuilderAddon {
  StageAddon() : super(name: 'Stage', builder: _stage);

  // `pages` rather than `onGenerateRoute`, so the page tracks the story on
  // every rebuild instead of capturing its first build.
  static Widget _stage(BuildContext context, Widget child) =>
      ModalPageHeaderScope(
        builder: buildModalPageHeader,
        child: Navigator(
          onDidRemovePage: (_) {},
          pages: [MaterialPage<void>(child: child)],
        ),
      );
}
