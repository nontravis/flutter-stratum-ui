import 'package:stratum_ui_widgetbook/overlay/base_popover.stories.dart'
    show StratumBasePopoverComponent;
import 'package:stratum_ui_widgetbook/overlay/popover.stories.dart'
    show StratumPopoverComponent;
import 'package:stratum_ui_widgetbook/overlay/popover_container.stories.dart'
    show StratumPopoverContainerComponent;
import 'package:stratum_ui_widgetbook/overlay/rich_tooltip.stories.dart'
    show StratumRichTooltipComponent;
import 'package:stratum_ui_widgetbook/overlay/rich_tooltip_container.stories.dart'
    show StratumRichTooltipContainerComponent;
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip.stories.dart'
    show StratumSimpleTooltipComponent;
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip_container.stories.dart'
    show StratumSimpleTooltipContainerComponent;
import 'package:widgetbook/widgetbook.dart' show Component;

/// The Overlay pages of the catalog, in catalog order.
final List<Component> overlayPages = [
  StratumBasePopoverComponent,
  StratumPopoverComponent,
  StratumPopoverContainerComponent,
  StratumRichTooltipComponent,
  StratumRichTooltipContainerComponent,
  StratumSimpleTooltipComponent,
  StratumSimpleTooltipContainerComponent,
];
