import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' show Component;

/// The catalog pages that draw only in a browser: `webview_flutter` has no
/// platform implementation on the VM, so they are tested in their own
/// browser files instead.
const _browserOnlyPages = {'Utility/Web view'};

/// The longest close time of a notice a scene opens, pumped past so no timer
/// outlives the test.
const noticeCloseTime = Duration(seconds: 10);

/// The catalog pages whose component animates without end on purpose (a
/// spinner, a shimmer, a chart that shows its loading state), so a scene of theirs never comes to rest.
final _loopingPages = <String>{
  '${CatalogFolder.loading}/Spinner',
  '${CatalogFolder.loading}/Spinner indeterminate',
  '${CatalogFolder.loading}/Indeterminate progress bar',
  '${CatalogFolder.loading}/Buffering bar',
  '${CatalogFolder.loading}/Loading more',
  '${CatalogFolder.loading}/Skeleton',
  '${CatalogFolder.loading}/Text skeleton',
  '${CatalogFolder.loading}/Square skeleton',
  '${CatalogFolder.loading}/Oval skeleton',
  '${CatalogFolder.loading}/List skeleton',
  '${CatalogFolder.buttons}/Button',
  '${CatalogFolder.buttons}/Icon button',
  '${CatalogFolder.buttons}/Emoji button',
  '${CatalogFolder.buttons}/Split button',
  '${CatalogFolder.buttons}/Vertical button',
  '${CatalogFolder.buttons}/Social button',
  '${CatalogFolder.buttons}/Connect wallet button',
  '${CatalogFolder.toggle}/Toggle',
  '${CatalogFolder.toggle}/Left toggle',
  '${CatalogFolder.toggle}/Right toggle',
  '${CatalogFolder.toggle}/Card toggle',
  '${CatalogFolder.toggle}/Tile toggle',
  '${CatalogFolder.toggle}/Toggle group',
  '${CatalogSection.navigation.label}/Tree view',
  '${CatalogFolder.accordion}/Accordion',
  '${CatalogFolder.accordion}/Text accordion',
  '${CatalogFolder.chartAndGraphs}/Bar chart',
  '${CatalogFolder.chartAndGraphs}/Chart bar item',
  '${CatalogFolder.chartAndGraphs}/Chart legend',
  '${CatalogFolder.chartAndGraphs}/Line chart',
  '${CatalogFolder.chartAndGraphs}/Pie chart',
};

/// The catalog pages whose High contrast scenario alone draws a loading look
/// that loops on purpose beside the other states it names (the chat view's
/// first-load skeleton, the comment form's posting spinner); every other
/// scenario of theirs still comes to rest.
final _loopingHighContrastPages = <String>{
  '${CatalogSection.control.label}/Chat view',
  '${CatalogSection.control.label}/Comment form',
};

/// Whether the component of the catalog page at [path] animates without end
/// on purpose in its Accessibility [scenario].
bool loopsOnPurpose(String path, String scenario) =>
    _loopingPages.contains(path) ||
    (scenario == StoryNames.highContrast &&
        _loopingHighContrastPages.contains(path));

/// Whether [component] sits under the Foundation section, which has no story
/// set.
bool isFoundation(Component component) =>
    component.path.split('/').first == CatalogSection.foundation.label;

/// Whether the catalog page or story at [path] draws only in a browser.
bool needsBrowser(String path) =>
    _browserOnlyPages.any((page) => path == page || path.startsWith('$page/'));
