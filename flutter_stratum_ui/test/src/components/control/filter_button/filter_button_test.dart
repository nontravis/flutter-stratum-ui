import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';

import 'counted_button_suite.dart';

void main() {
  countedButtonSuite(
    widgetName: 'StratumFilterButton',
    subjectType: StratumFilterButton,
    glyph: PhosphorIconsRegular.funnelSimple,
    build: (spec) => StratumFilterButton(
      semanticLabel: spec.semanticLabel,
      count: spec.count,
      size: spec.size,
      style: spec.style,
      showLeadingSpace: spec.showLeadingSpace,
      showTrailingSpace: spec.showTrailingSpace,
      customSize: spec.customSize,
      state: spec.state,
      disabled: spec.disabled,
      themeMode: spec.themeMode,
      onPressed: spec.onPressed,
      tooltip: spec.tooltip,
      customStyle: spec.customStyle,
      metrics: spec.metrics,
    ),
    bare: (label) =>
        StratumFilterButton(semanticLabel: label, onPressed: () {}),
  );
}
