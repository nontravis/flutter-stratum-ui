import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'large_shortcut_knobs.dart';

part 'large_shortcut.stories.g.dart';
part 'large_shortcut.stories.usage.g.dart';

/// One key of a keyboard map in your own layout.
@UsageExample.show()
Widget _keyboardMap(BuildContext context) =>
    const StratumLargeShortcut(keyboardKey: StratumKey.character('K'));

/// A black cap on a dark surface that sinks while the user holds Command.
@UsageExample.show()
Widget _darkKey(BuildContext context) => const StratumLargeShortcut(
  keyboardKey: StratumKey.command(),
  darkKeys: true,
  pressesOnKey: true,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40001616-319550',
  ),
  usage: _$usage,
  dos: [
    'Lay several single caps in your own layout, such as a keyboard map.',
    'Write the key as printed on the keyboard, such as "Enter" or "K", with '
        'named keys in title case.',
    'Turn on pressesOnKey on a screen that teaches a key, so the cap answers '
        'the key the user holds.',
  ],
  donts: [
    'Place two or more caps to show one combination; use the Large shortcut '
        'group, which reads as one phrase.',
    'Use it beside a menu item or in a table cell; use the Shortcut there.',
    'Show a key the platform lacks, such as Command on Windows.',
  ],
  accessibility: [
    'Reads the key name in words, such as "Command" for the command glyph; '
        'semanticLabel or the key\'s label replaces it.',
    'The pressed look is never announced, and the cap never takes a key '
        'event from the app.',
    'With onPressed it reads as a button that Tab reaches and Enter, Space, '
        'or a tap runs, with a platform-size target.',
    'disabled dims the cap and reports it disabled; with onPressed it also '
        'refuses taps, keys, and focus.',
    'An empty semanticLabel stops a debug build; wrap the widget in '
        'ExcludeSemantics for no screen-reader node.',
    'The sink jumps when motion is reduced, and the cap grows with text.',
  ],
);

const _commandKey = StratumKey.command();

final _keys = <RequiredPreset<StratumKey>>[
  RequiredPreset('Command', (context) => _commandKey),
  RequiredPreset('Shift', (context) => const StratumKey.shift()),
  RequiredPreset('Control', (context) => const StratumKey.control()),
  RequiredPreset('Option', (context) => const StratumKey.option()),
  RequiredPreset('K', (context) => const StratumKey.character('K')),
  RequiredPreset('Esc', (context) => const StratumKey.character('Esc')),
  RequiredPreset(
    'Control labelled Ctrl',
    (context) => const StratumKey.control(label: 'Ctrl'),
  ),
];

const _commandKeyLabel = SampleText(th: 'ปุ่มคำสั่ง', en: 'Command key');

final _semanticLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _commandKeyLabel.of(context)),
];

const meta = Meta(StratumLargeShortcut.new, argsType: LargeShortcutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Large shortcut',
  path: CatalogFolder.shortcut,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
LargeShortcutKnobsArgs _knobs() => LargeShortcutKnobsArgs(
  keyboardKey: requiredPresetKnob('keyboardKey', _keys),
  customHeight: presetKnob('customHeight', largeShortcutCustomHeightPresets),
  customWidth: presetKnob('customWidth', largeShortcutCustomWidthPresets),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  customStyle: presetKnob('customStyle', widgetStylePresets),
  metrics: presetKnob('metrics', largeShortcutMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
LargeShortcutKnobsArgs _fixedKnobs() => LargeShortcutKnobsArgs.fixed(
  keyboardKey: _keys.first,
  customHeight: largeShortcutCustomHeightPresets.first,
  customWidth: largeShortcutCustomWidthPresets.first,
  semanticLabel: _semanticLabels.first,
  customStyle: widgetStylePresets.first,
  metrics: largeShortcutMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumLargeShortcut _frameChild(
  BuildContext context,
  LargeShortcutKnobsArgs args,
) => const StratumLargeShortcut(keyboardKey: _commandKey);

/// A key the Variants story draws, with the name its caption shows.
final class _NamedKey {
  const _NamedKey(this.name, this.key);

  final String name;
  final StratumKey key;
}

const _figmaKeys = [
  _NamedKey('Shift', StratumKey.shift()),
  _NamedKey('Control', StratumKey.control()),
  _NamedKey('Option', StratumKey.option()),
  _NamedKey('Command', StratumKey.command()),
  _NamedKey('K', StratumKey.character('K')),
];

/// Every darkKeys and state value of the Figma set on each key, the dark
/// caps on the brand surface, then a disabled tappable cap.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final darkKeys in const [false, true])
      for (final state in const [
        FullWidgetState.normal,
        FullWidgetState.pressed,
      ])
        VariantSection(
          title: 'darkKeys: $darkKeys, ${state.name}',
          onColor: darkKeys,
          cells: [
            for (final named in _figmaKeys)
              VariantCell(
                caption: named.name,
                child: StratumLargeShortcut(
                  keyboardKey: named.key,
                  darkKeys: darkKeys,
                  state: state,
                ),
              ),
          ],
        ),
    VariantSection(
      title: 'disabled, with onPressed',
      cells: [
        VariantCell(
          caption: 'Command',
          child: StratumLargeShortcut(
            keyboardKey: _commandKey,
            onPressed: () {},
            disabled: true,
          ),
        ),
      ],
    ),
  ],
);

/// A tappable cap that also listens to its key.
Widget _component(BuildContext context) => StratumLargeShortcut(
  keyboardKey: _commandKey,
  pressesOnKey: true,
  onPressed: () {},
);

const _pressLabel = SampleText(th: 'กดปุ่ม', en: 'Press the cap');

/// The Reduced motion trigger: the cap sinks after a press of the button.
final _sinkTrigger = MotionTrigger(
  label: _pressLabel,
  build: (context, triggered) => StratumLargeShortcut(
    keyboardKey: _commandKey,
    state: triggered ? FullWidgetState.pressed : FullWidgetState.normal,
  ),
);

const _restName = SampleText(th: 'ปกติ', en: 'At rest');
const _restCue = SampleText(
  th: 'ปุ่มยกขึ้นพร้อมเงาด้านล่าง',
  en: 'Raised, with a shadow below',
);
const _pressedName = SampleText(th: 'ถูกกด', en: 'Pressed');
const _pressedCue = SampleText(
  th: 'ปุ่มเลื่อนลงและไม่มีเงา',
  en: 'Moved down, with no shadow',
);

final _states = [
  AccessibilityState(
    name: _restName,
    cue: _restCue,
    build: (context) => const StratumLargeShortcut(keyboardKey: _commandKey),
  ),
  AccessibilityState(
    name: _pressedName,
    cue: _pressedCue,
    build: (context) => const StratumLargeShortcut(
      keyboardKey: _commandKey,
      state: FullWidgetState.pressed,
    ),
  ),
];

/// The cap's only gesture is the tap.
const _tapAlternative = GestureAlternative(
  gesture: SampleText(th: 'แตะที่ปุ่ม', en: 'Tap the cap'),
  alternative: SampleText(
    th: 'กด Enter หรือ Space เมื่อโฟกัสอยู่ที่ปุ่ม',
    en: 'press Enter or Space while the cap has focus',
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumLargeShortcut(
    keyboardKey: args.keyboardKey.valueOf(context),
    darkKeys: args.darkKeys,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    state: args.state,
    disabled: args.disabled,
    pressesOnKey: args.pressesOnKey,
    onPressed: args.pressable ? reportCallback(context, 'onPressed') : null,
    semanticLabel: args.semanticLabel.build(context),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _component,
    motionTrigger: _sinkTrigger,
    states: _states,
    gestureAlternatives: const [_tapAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _gameScenario = 'Game: key map on the controls screen';
const _typingScenario = 'Typing tutor: the next key to press';
const _designScenario = 'Design tool: tap a cap to try its shortcut';

const _gameTitle = SampleText(th: 'ปุ่มควบคุมตัวละคร', en: 'Move your hero');
const _moveUp = SampleText(th: 'เดินหน้า', en: 'Forward');
const _moveLeft = SampleText(th: 'เลี้ยวซ้าย', en: 'Left');
const _moveDown = SampleText(th: 'ถอยหลัง', en: 'Back');
const _moveRight = SampleText(th: 'เลี้ยวขวา', en: 'Right');

const _typingPrompt = SampleText(th: 'กดปุ่มที่จมลง', en: 'Press the sunk key');

const _designHint = SampleText(
  th: 'แตะปุ่มเพื่อรันคีย์ลัด',
  en: 'Tap a cap to run its shortcut',
);
const _designCanvas = 'design canvas';

/// One WASD cap with its [label] beneath it.
Widget _moveKey(BuildContext context, String character, SampleText label) =>
    ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      gap: context.theme.space.xs,
      children: [
        StratumLargeShortcut(
          keyboardKey: StratumKey.character(character),
          pressesOnKey: true,
        ),
        Text(label.of(context)),
      ],
    );

Widget _gameScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(
      _gameTitle.of(context),
      style: StratumTextStyle.header.s18.build(context),
    ),
    WrapLayout(
      gap: context.theme.space.md,
      runGap: context.theme.space.md,
      children: [
        _moveKey(context, 'W', _moveUp),
        _moveKey(context, 'A', _moveLeft),
        _moveKey(context, 'S', _moveDown),
        _moveKey(context, 'D', _moveRight),
      ],
    ),
  ],
);

Widget _typingScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_typingPrompt.of(context)),
    RowLayout(
      mainAxisSize: MainAxisSize.min,
      gap: context.theme.space.xs,
      children: const [
        StratumLargeShortcut(keyboardKey: StratumKey.character('F')),
        StratumLargeShortcut(
          keyboardKey: StratumKey.character('J'),
          state: FullWidgetState.pressed,
          pressesOnKey: true,
        ),
        StratumLargeShortcut(keyboardKey: StratumKey.character('K')),
      ],
    ),
  ],
);

Widget _designScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    const StratumSlot(name: _designCanvas),
    Text(_designHint.of(context)),
    RowLayout(
      mainAxisSize: MainAxisSize.min,
      gap: context.theme.space.xs,
      children: [
        StratumLargeShortcut(keyboardKey: _commandKey, onPressed: () {}),
        StratumLargeShortcut(
          keyboardKey: const StratumKey.character('D'),
          onPressed: () {},
        ),
      ],
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _gameScenario, scene: _gameScene),
    ExampleScenario(name: _typingScenario, scene: _typingScene),
    ExampleScenario(name: _designScenario, scene: _designScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
