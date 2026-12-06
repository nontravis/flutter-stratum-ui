import 'package:stratum_ui_widgetbook/disclosure/accordion.stories.dart'
    show StratumAccordionComponent;
import 'package:stratum_ui_widgetbook/disclosure/accordion_group.stories.dart'
    show StratumAccordionGroupComponent;
import 'package:stratum_ui_widgetbook/disclosure/text_accordion.stories.dart'
    show TextAccordionPageComponent;
import 'package:widgetbook/widgetbook.dart' show Component;

/// The Disclosure pages of the catalog, in catalog order.
final List<Component> disclosurePages = [
  StratumAccordionComponent,
  StratumAccordionGroupComponent,
  TextAccordionPageComponent,
];
