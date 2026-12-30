import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
import 'shortcut_knobs.dart';

part 'shortcut.stories.g.dart';
part 'shortcut.stories.usage.g.dart';

/// A hint beside a menu item.
@UsageExample.show()
Widget _menuHint(BuildContext context) =>
    const StratumShortcut(keyboardKey: StratumKey.character('K'));

/// A cap that sinks while the user holds Command.
@UsageExample.show()
Widget _pressingKey(BuildContext context) => const StratumShortcut(
  keyboardKey: StratumKey.command(),
  pressesOnKey: true,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000314-134973',
  ),
  usage: _$usage,
  dos: [
    'Write the key as printed on the keyboard, such as "Enter" or "K", with '
        'named keys in title case.',
    'Turn on pressesOnKey on a screen that teaches a shortcut, so the cap '
        'answers the key the user holds.',
    'Give a key its own label, such as "Ctrl", to change what the cap shows '
        'and reads; the hardware key it follows stays the same.',
  ],
  donts: [
    'Show a key the platform lacks, such as Command on Windows.',
    'Turn on pressesOnKey for hints in a menu beside a text field, unless the '
        'caps should sink while the user types the same letter.',
    'Bind the shortcut through the cap: the app\'s own Shortcuts and Actions '
        'run it.',
  ],
  accessibility: [
    'Reads the key name in words, such as "Command" for ⌘; semanticLabel '
        'or the key\'s label replaces it.',
    'The pressed look is never announced, and the cap never takes a key '
        'event from the app.',
    'With onPressed it reads as a button that Tab reaches and Enter, Space, '
        'or a tap runs, with a platform-size target.',
    'An empty semanticLabel stops a debug build; wrap the widget in '
        'ExcludeSemantics for no screen-reader node.',
    'The sink jumps when motion is reduced, and the cap grows with text.',
  ],
);

const _commandKey = StratumKey.command();
const _shiftKey = StratumKey.shift();

final _keys = <RequiredPreset<StratumKey>>[
  RequiredPreset('Command', (context) => _commandKey),
  RequiredPreset('Shift', (context) => _shiftKey),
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

const meta = Meta(StratumShortcut.new, argsType: ShortcutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Shortcut',
  path: CatalogFolder.shortcut,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ShortcutKnobsArgs _knobs() => ShortcutKnobsArgs(
  keyboardKey: requiredPresetKnob('keyboardKey', _keys),
  customHeight: presetKnob('customHeight', shortcutCustomHeightPresets),
  customWidth: presetKnob('customWidth', shortcutCustomWidthPresets),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  customStyle: presetKnob('customStyle', widgetStylePresets),
  metrics: presetKnob('metrics', shortcutMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ShortcutKnobsArgs _fixedKnobs() => ShortcutKnobsArgs.fixed(
  keyboardKey: _keys.first,
  customHeight: shortcutCustomHeightPresets.first,
  customWidth: shortcutCustomWidthPresets.first,
  semanticLabel: _semanticLabels.first,
  customStyle: widgetStylePresets.first,
  metrics: shortcutMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumShortcut _frameChild(BuildContext context, ShortcutKnobsArgs args) =>
    const StratumShortcut(keyboardKey: _commandKey);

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

const _figmaSizes = [WidgetSize.large, WidgetSize.medium, WidgetSize.small];

/// The size of the disabled cap.
const _disabledSize = WidgetSize.medium;

/// One section of caps in [state], one per Figma key at each size.
VariantSection _variantSection(
  StratumShortcutStyle style,
  FullWidgetState state,
) => VariantSection(
  title: '${style.name} ${state.name}',
  cells: [
    for (final size in _figmaSizes)
      for (final named in _figmaKeys)
        VariantCell(
          caption: '${size.name} ${named.name}',
          child: StratumShortcut(
            keyboardKey: named.key,
            style: style,
            size: size,
            state: state,
          ),
        ),
  ],
);

/// Every style, size, and state of the Figma set on each key, then a
/// disabled tappable cap.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumShortcutStyle.values)
      for (final state in const [
        FullWidgetState.normal,
        FullWidgetState.pressed,
      ])
        _variantSection(style, state),
    VariantSection(
      title: 'disabled, with onPressed',
      cells: [
        VariantCell(
          caption: '${_disabledSize.name} Command',
          child: StratumShortcut(
            keyboardKey: _commandKey,
            size: _disabledSize,
            onPressed: () {},
            disabled: true,
          ),
        ),
      ],
    ),
  ],
);

/// A tappable cap that also listens to its key.
Widget _component(BuildContext context) => StratumShortcut(
  keyboardKey: _commandKey,
  pressesOnKey: true,
  onPressed: () {},
);

const _pressLabel = SampleText(th: 'กดปุ่ม', en: 'Press the cap');

/// The Reduced motion trigger: the cap sinks after a press of the button.
final _sinkTrigger = MotionTrigger(
  label: _pressLabel,
  build: (context, triggered) => StratumShortcut(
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
    build: (context) => const StratumShortcut(keyboardKey: _commandKey),
  ),
  AccessibilityState(
    name: _pressedName,
    cue: _pressedCue,
    build: (context) => const StratumShortcut(
      keyboardKey: _commandKey,
      state: FullWidgetState.pressed,
    ),
  ),
];

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumShortcut(
    keyboardKey: args.keyboardKey.valueOf(context),
    style: args.style,
    size: args.size,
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
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _notesScenario = 'Notes: menu with key hints';
const _videoScenario = 'Video player: keyboard tips';
const _photoScenario = 'Photo editor: learn the undo shortcut';

const _newNote = SampleText(th: 'โน้ตใหม่', en: 'New note');
const _search = SampleText(th: 'ค้นหาโน้ต', en: 'Search notes');
const _closeNote = SampleText(th: 'ปิดโน้ต', en: 'Close note');
const _notesTitle = SampleText(th: 'บันทึกประชุม 14:30', en: 'Meeting 14:30');

const _playPause = SampleText(th: 'เล่น / หยุด', en: 'Play / pause');
const _back = SampleText(th: 'ย้อนกลับ 10 วินาที', en: 'Back 10 seconds');
const _forward = SampleText(th: 'ข้ามไป 10 วินาที', en: 'Forward 10 seconds');
const _videoPart = 'video frame';

const _undoTip = SampleText(
  th: 'กด ⌘ ค้างไว้แล้วกด Z เพื่อย้อนการแก้ไข',
  en: 'Hold ⌘, then press Z to undo an edit',
);
const _photoName = SampleText(th: 'ทะเลหัวหิน.jpg', en: 'Hua Hin beach.jpg');
const _photoPart = 'photo canvas';

/// One menu row: [label] at the start and its key caps at the end.
Widget _menuRow(
  BuildContext context,
  SampleText label,
  List<StratumKey> keys,
) => RowLayout(
  gap: context.theme.space.md,
  children: [
    Expanded(child: Text(label.of(context))),
    RowLayout(
      gap: context.theme.space.xs,
      children: [
        for (final key in keys)
          StratumShortcut(
            keyboardKey: key,
            style: StratumShortcutStyle.subtle,
            size: WidgetSize.small,
          ),
      ],
    ),
  ],
);

/// The width of the notes menu, in px.
const _menuWidth = 280.0;

Widget _notesScene(BuildContext context) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: ContainerLayout(
    style: const WidgetStyle(width: _menuWidth),
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        Text(_notesTitle.of(context)),
        _menuRow(context, _newNote, const [
          StratumKey.command(),
          StratumKey.character('N'),
        ]),
        _menuRow(context, _search, const [
          StratumKey.command(),
          StratumKey.character('F'),
        ]),
        _menuRow(context, _closeNote, const [
          StratumKey.command(),
          StratumKey.character('W'),
        ]),
      ],
    ),
  ),
);

Widget _videoScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    const StratumSlot(name: _videoPart),
    for (final (label, key) in const [
      (_playPause, StratumKey.character('Space')),
      (_back, StratumKey.character('←')),
      (_forward, StratumKey.character('→')),
    ])
      RowLayout(
        gap: context.theme.space.sm,
        children: [
          StratumShortcut(keyboardKey: key),
          Expanded(child: Text(label.of(context))),
        ],
      ),
  ],
);

Widget _photoScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_photoName.of(context)),
    const StratumSlot(name: _photoPart),
    Text(_undoTip.of(context)),
    RowLayout(
      mainAxisSize: MainAxisSize.min,
      gap: context.theme.space.xs,
      children: const [
        StratumShortcut(
          keyboardKey: StratumKey.command(),
          size: WidgetSize.large,
          pressesOnKey: true,
        ),
        StratumShortcut(
          keyboardKey: StratumKey.character('Z'),
          size: WidgetSize.large,
          pressesOnKey: true,
        ),
      ],
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _notesScenario, scene: _notesScene),
    ExampleScenario(name: _videoScenario, scene: _videoScene),
    ExampleScenario(name: _photoScenario, scene: _photoScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
