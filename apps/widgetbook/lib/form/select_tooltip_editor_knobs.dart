import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:material_ui/material_ui.dart' show AdaptiveTextSelectionToolbar;

import '../kit/callback_report.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

const _translateLabel = SampleText(th: 'แปล', en: 'Translate');

/// The `selectionActionsBuilder` presets every editor page shares: `None`,
/// which opens the working actions as they are, an app action added at the
/// end, and Copy alone. The added action reports `onPressed called`.
final selectionActionsBuilderPresets = <Preset<SelectTooltipActionsBuilder>>[
  const Preset.none(),
  Preset(
    'Add Translate',
    (context) =>
        (menuContext, actions) => [
          ...actions,
          StratumSelectTooltipItem(
            action: StratumSelectTooltipAction.custom,
            label: _translateLabel.of(context),
            onPressed: CallbackReport.reporter(context, 'onPressed'),
          ),
        ],
  ),
  Preset(
    'Copy only',
    (context) =>
        (menuContext, actions) => [
          for (final item in actions)
            if (item.action == StratumSelectTooltipAction.copy) item,
        ],
  ),
];

/// The `contextMenuBuilder` presets every editor page shares: `None`, which
/// opens the select tooltip, and Flutter's own toolbar in its place.
final contextMenuBuilderPresets = <Preset<EditableTextContextMenuBuilder>>[
  const Preset.none(),
  Preset(
    'Flutter toolbar',
    (context) =>
        (menuContext, state) =>
            AdaptiveTextSelectionToolbar.editableText(editableTextState: state),
  ),
];
