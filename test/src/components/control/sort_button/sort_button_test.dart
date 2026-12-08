import 'package:flutter_stratum_ui/src/src.dart';

import '../filter_button/counted_button_suite.dart';

void main() {
  countedButtonSuite(
    widgetName: 'StratumSortButton',
    subjectType: StratumSortButton,
    glyph: StratumIcons.sortAscending,
    build: (spec) => StratumSortButton(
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
      customStyle: spec.customStyle,
      metrics: spec.metrics,
    ),
    bare: (label) => StratumSortButton(semanticLabel: label, onPressed: () {}),
  );
}
