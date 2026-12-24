import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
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
/// - It carries its own hero controller, as a Navigator hides the app's from
///   its subtree, so a hero flies between a story and a route it opens.
/// - It places a `HitOnlyRegion` over the navigator, as `StratumApplication`
///   does, so a surface whose hit area grows past its box can mount.
/// - It gives the navigator the modal page header that `StratumApplication`
///   gives an app, so a sheet opened on it can show a page past the first.
class StageAddon extends BuilderAddon {
  StageAddon() : super(name: 'Stage', builder: _stage);

  static Widget _stage(BuildContext context, Widget child) =>
      _Stage(child: child);
}

class _Stage extends StatefulWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  State<_Stage> createState() => _StageState();
}

class _StageState extends State<_Stage> {
  final _heroController = MaterialApp.createMaterialHeroController();

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  // `pages` rather than `onGenerateRoute`, so the page tracks the story on
  // every rebuild instead of capturing its first build.
  @override
  Widget build(BuildContext context) => ModalPageHeaderScope(
    builder: buildModalPageHeader,
    child: HeroControllerScope(
      controller: _heroController,
      child: HitOnlyRegion(
        child: Navigator(
          onDidRemovePage: (_) {},
          pages: [MaterialPage<void>(child: widget.child)],
        ),
      ),
    ),
  );
}
