import 'package:stratum_ui_widgetbook/navigation/breadcrumb.stories.dart'
    show StratumBreadcrumbComponent;
import 'package:stratum_ui_widgetbook/navigation/tabs.stories.dart'
    show StratumTabsComponent;
import 'package:stratum_ui_widgetbook/navigation/tree_view.stories.dart'
    show StratumTreeViewComponent;
import 'package:widgetbook/widgetbook.dart' show Component;

/// The Navigation pages of the catalog, in catalog order.
final List<Component> navigationPages = [
  StratumBreadcrumbComponent,
  StratumTabsComponent,
  StratumTreeViewComponent,
];
