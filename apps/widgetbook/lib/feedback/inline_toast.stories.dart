import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show MyHomePage, undoSave;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/slot_preset.dart';
import '../kit/style_presets.dart';
import '../shell/catalog_section.dart';
import 'inline_toast_knobs.dart';
import 'message_knobs.dart';
import 'toast_story_parts.dart';

part 'inline_toast.stories.g.dart';
part 'inline_toast.stories.usage.g.dart';

/// The slot name the Playground's stand-in app carries.
const _appSlot = 'app';

/// Mounts the toast host that a Run example needs above its button.
Widget _toastHost(BuildContext context, Widget child) =>
    StratumToastHost(child: child);

@UsageExample.setup()
Widget _hostApp() => MaterialApp(
  builder: (context, child) => StratumToastHost(child: child!),
  home: MyHomePage(),
);

/// Anywhere below the host:
@UsageExample.run(host: _toastHost)
void _showSaved(BuildContext context) => context.showToast(
  message: 'Saved',
  kind: FeedbackState.positive,
  layout: StratumToastLayout.inline,
  primaryButton: StratumButton(label: 'Undo', onPressed: undoSave),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=935-17178',
  ),
  usage: _$usage,
  dos: [
    'Use it when the result fits one row: a short message, at most one '
        'button, and no title.',
    'Mount one host in `MaterialApp.builder` and pass '
        '`layout: StratumToastLayout.inline` per call.',
    'Give a notice a button when the user may need more than 4 seconds to '
        'act on it.',
    'Use a busy notice (`isBusy: true`) for work that takes time, and always '
        'end it with `update` or `close`.',
  ],
  donts: [
    'Use the inline layout for a long message; the row cuts it, so use the '
        'card layout.',
    'Put a secret or personal data in `message`; the host shows and '
        'announces it as is.',
    'Use a notice as the only place a result shows; it closes by itself.',
  ],
  accessibility: [
    'The host announces each notice with its kind name and message.',
    'Each changed message is read aloud.',
    'A notice with a button stays open while a screen reader runs; one '
        'without closes after 4 seconds, unless it is busy.',
    'Hover, touch, and focus inside a notice pause its close timer.',
    'The focus shortcut moves focus into the newest notice; Esc closes it.',
    'Every kind differs by icon as well as color.',
  ],
);

const meta = Meta(StratumToastHost.new, argsType: InlineToastKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Inline toast',
  path: CatalogFolder.toast,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per host param, then one per `showToast` param.
InlineToastKnobsArgs _knobs() => InlineToastKnobsArgs(
  child: EnumArg<SlotPreset>(
    SlotPreset.slot,
    name: 'child',
    values: SlotPreset.values,
  ),
  builder: presetKnob('builder', toastBuilders),
  closeButtonLabel: presetKnob('closeButtonLabel', toastCloseLabels),
  kindLabels: presetKnob('kindLabels', toastKindLabelSets),
  focusShortcuts: presetKnob('focusShortcuts', toastFocusShortcuts),
  focusShortcutHint: presetKnob('focusShortcutHint', toastShortcutHints),
  message: requiredPresetKnob('message', toastMessages),
  title: presetKnob('title', messageTitles),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: messageSizes),
  primaryButton: presetKnob('primaryButton', messagePrimaryButtons),
  secondaryButton: presetKnob('secondaryButton', messageSecondaryButtons),
  link: presetKnob('link', messageLinkTexts),
  icon: presetKnob('icon', toastIcons),
  placement: presetKnob('placement', toastPlacements),
  customStyle: presetKnob('customStyle', widgetStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
InlineToastKnobsArgs _fixedKnobs() => InlineToastKnobsArgs.fixed(
  child: SlotPreset.slot,
  builder: toastBuilders.first,
  closeButtonLabel: toastCloseLabels.first,
  kindLabels: toastKindLabelSets.first,
  focusShortcuts: toastFocusShortcuts.first,
  focusShortcutHint: toastShortcutHints.first,
  message: toastMessages.first,
  title: messageTitles.first,
  primaryButton: messagePrimaryButtons.first,
  secondaryButton: messageSecondaryButtons.first,
  link: messageLinkTexts.first,
  icon: toastIcons.first,
  placement: toastPlacements.first,
  customStyle: widgetStylePresets.first,
);

/// The `Show toast` trigger: one `showToast` call with the knobs' values.
Widget _trigger(BuildContext context, InlineToastKnobsArgs args) => TextButton(
  onPressed: () => context.showToast(
    message: args.message.valueOf(context),
    title: args.title.build(context),
    kind: args.kind,
    accent: args.accent,
    layout: args.layout,
    size: args.size,
    primaryButton: args.primaryButton.build(context),
    secondaryButton: args.secondaryButton.build(context),
    link: args.link.build(context),
    icon: args.icon.build(context),
    showIcon: args.showIcon,
    showCloseable: args.showCloseable,
    isBusy: args.isBusy,
    placement: args.placement.build(context),
    customStyle: args.customStyle.build(context),
  ),
  child: Text(toastShowText.of(context)),
);

/// The app the host wraps: the trigger beside the `child` knob's slot.
Widget _app(InlineToastKnobsArgs args) => Builder(
  builder: (context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: 8,
    children: [
      _trigger(context, args),
      ?slotFor(context, args.child, name: _appSlot),
    ],
  ),
);

/// The whole host, every knob as passed.
StratumToastHost _hostOf(BuildContext context, InlineToastKnobsArgs args) =>
    StratumToastHost(
      builder: args.builder.build(context),
      closeButtonLabel: args.closeButtonLabel.build(context),
      kindLabels: args.kindLabels.build(context),
      focusShortcuts: args.focusShortcuts.build(context),
      focusShortcutHint: args.focusShortcutHint.build(context),
      child: _app(args),
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumToastHost _frameChild(BuildContext context, InlineToastKnobsArgs args) =>
    const StratumToastHost(child: SizedBox.shrink());

/// The component of an Accessibility scenario: a host of its own, nested
/// under the scenario's root host; the kit's stage gives it the [Overlay] its
/// notice draws in, under that stage's window size, text scale, and
/// direction.
Widget _frame(BuildContext context) => StratumToastHost(
  child: Builder(builder: (context) => _trigger(context, _fixedKnobs())),
);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: _hostOf,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => toastVariantsGrid(StratumToastLayout.inline),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _frame,
    wrap: (context, child) => StratumToastHost(child: child!),
    motionTrigger: toastNoticeTrigger(
      layout: StratumToastLayout.inline,
      trigger: (context) => _trigger(context, _fixedKnobs()),
    ),
    states: toastKindStates(StratumToastLayout.inline),
    gestureAlternatives: const [toastSwipeAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    for (final MapEntry(:key, :value) in toastExampleScenes(
      StratumToastLayout.inline,
    ).entries)
      ExampleScenario(name: key, scene: value, needsWholeStage: true),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
