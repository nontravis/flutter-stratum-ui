import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' show Component;

/// The catalog pages that draw only in a browser: `webview_flutter` has no
/// platform implementation on the VM, so the render test skips them.
const _browserOnlyPages = {'Utility/Web view'};

/// Every Accessibility scenario but Reduced motion, which stops a loading
/// look.
final _allButReducedMotion = {
  for (final scenario in StoryNames.accessibilityScenarios)
    if (scenario != StoryNames.reducedMotion) scenario,
};

/// [_allButReducedMotion] but High contrast, whose scene of these pages
/// shows the component at rest.
final _allButReducedMotionAndHighContrast = {
  for (final scenario in _allButReducedMotion)
    if (scenario != StoryNames.highContrast) scenario,
};

/// The Accessibility scenarios of one looping catalog page, and why its
/// scene never comes to rest.
class _Looping {
  const _Looping(this.scenarios, this.reason);

  final Set<String> scenarios;
  final String reason;
}

/// [_Looping] for each page of [reasons] (path to reason) in [scenarios].
Map<String, _Looping> _looping(
  Set<String> scenarios,
  Map<String, String> reasons,
) => {
  for (final entry in reasons.entries)
    entry.key: _Looping(scenarios, entry.value),
};

/// The Accessibility scenarios of each catalog page whose component animates
/// without end on purpose (a spinner, a shimmer, a bar showing progress it
/// cannot know), so a scene of theirs never comes to rest. Measured: every
/// other scenario of these pages still rests, and each listed scenario still
/// keeps a frame scheduled a second after it opens, which the render test
/// checks.
final _loopingScenarios = <String, _Looping>{
  ..._looping(_allButReducedMotion, {
    '${CatalogFolder.loading}/Spinner indeterminate':
        'a spinner turns without end',
    '${CatalogFolder.loading}/Loading more': 'its spinner turns without end',
    '${CatalogFolder.loading}/List skeleton':
        'its skeleton shimmers without end',
    '${CatalogFolder.loading}/Text skeleton':
        'its skeleton shimmers without end',
    '${CatalogFolder.loading}/Square skeleton':
        'its skeleton shimmers without end',
    '${CatalogFolder.loading}/Oval skeleton':
        'its skeleton shimmers without end',
  }),
  ..._looping(_allButReducedMotionAndHighContrast, {
    '${CatalogFolder.loading}/Spinner': 'a spinner turns without end',
    '${CatalogFolder.loading}/Indeterminate progress bar':
        'its bar shows progress it cannot know, without end',
    '${CatalogFolder.loading}/Buffering bar':
        'its bar shows buffering without end',
    '${CatalogFolder.loading}/Skeleton': 'its skeleton shimmers without end',
  }),
  // The High contrast scene shows the component once per state, and one of
  // those states loops on purpose beside the others.
  ..._looping(
    {StoryNames.highContrast},
    {
      '${CatalogFolder.buttons}/Button': 'its loading state spins',
      '${CatalogFolder.buttons}/Icon button': 'its loading state spins',
      '${CatalogFolder.buttons}/Emoji button': 'its loading state spins',
      '${CatalogFolder.buttons}/Split button': 'its loading state spins',
      '${CatalogFolder.buttons}/Vertical button': 'its loading state spins',
      '${CatalogFolder.buttons}/Social button': 'its loading state spins',
      '${CatalogFolder.buttons}/Connect wallet button':
          'its loading state spins',
      '${CatalogFolder.toast}/Toast': 'its busy notice spins',
      '${CatalogFolder.toast}/Inline toast': 'its busy notice spins',
      '${CatalogFolder.toast}/Compact toast': 'its busy notice spins',
      '${CatalogFolder.toggle}/Toggle': 'its loading state spins',
      '${CatalogFolder.toggle}/Left toggle': 'its loading state spins',
      '${CatalogFolder.toggle}/Right toggle': 'its loading state spins',
      '${CatalogFolder.toggle}/Card toggle': 'its loading state spins',
      '${CatalogFolder.toggle}/Tile toggle': 'its loading state spins',
      '${CatalogSection.navigation.label}/Tree view': 'a loading node spins',
      '${CatalogFolder.accordion}/Accordion': 'its loading state spins',
      '${CatalogFolder.accordion}/Text accordion': 'its loading state spins',
      '${CatalogFolder.chartAndGraphs}/Bar chart': 'its loading state shimmers',
      '${CatalogFolder.chartAndGraphs}/Chart bar item':
          'its loading state shimmers',
      '${CatalogFolder.chartAndGraphs}/Chart legend':
          'its loading state shimmers',
      '${CatalogFolder.chartAndGraphs}/Line chart':
          'its loading state shimmers',
      '${CatalogFolder.chartAndGraphs}/Pie chart': 'its loading state shimmers',
      '${CatalogFolder.chartAndGraphs}/Share bar': 'its loading state shimmers',
      '${CatalogFolder.chartAndGraphs}/Trend text':
          'its loading state shimmers',
      '${CatalogFolder.chat}/Chat view': 'a pending message loops',
      '${CatalogFolder.mediaPlayer}/Video player': 'its loading state spins',
      '${CatalogFolder.mediaPlayer}/Inline audio player':
          'its loading state spins',
      '${CatalogFolder.mediaPlayer}/Floated audio player':
          'its loading state spins',
      '${CatalogFolder.comment}/Comment form': 'its posting state spins',
      '${CatalogFolder.dropdown}/Dropdown': 'its loading state spins',
      '${CatalogFolder.dropdown}/Tag dropdown': 'its loading state spins',
      '${CatalogFolder.textInput}/Tag input': 'its loading state spins',
      '${CatalogFolder.mediaViewer}/Media viewer':
          'its PDF page waits, spinning once the wait is late, on an engine the '
          'test clock never runs',
      '${CatalogFolder.qrCodeAndBarcode}/QR code': 'its loading state shimmers',
      '${CatalogFolder.qrCodeAndBarcode}/Barcode': 'its loading state shimmers',
      '${CatalogFolder.textAndNumber}/Number text':
          'its loading state shimmers',
    },
  ),
};

/// The catalog pages [loopsOnPurpose] names, by page path.
Set<String> get loopingPagePaths => _loopingScenarios.keys.toSet();

/// The catalog pages [needsBrowser] names, by page path.
Set<String> get browserOnlyPagePaths => _browserOnlyPages;

/// Why the component of the catalog page at [path] animates without end on
/// purpose in its Accessibility [scenario], or null when it does not.
String? loopReason(String path, String scenario) {
  final looping = _loopingScenarios[path];
  return looping != null && looping.scenarios.contains(scenario)
      ? looping.reason
      : null;
}

/// Whether [component] is a page directly under the Foundation section (the
/// Tokens and WidgetStyle pages), which has no story set; the pages of its
/// folders keep one.
bool isFoundation(Component component) =>
    component.path == CatalogSection.foundation.label;

/// Whether the catalog page or story at [path] draws only in a browser.
bool needsBrowser(String path) =>
    _browserOnlyPages.any((page) => path == page || path.startsWith('$page/'));
