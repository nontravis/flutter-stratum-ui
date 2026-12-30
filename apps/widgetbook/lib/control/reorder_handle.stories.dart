import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/reorder_handle/reorder_handle.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart'
    show SettingTile, ref, settings, settingsProvider;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'icon_button_knobs.dart'
    show iconButtonCustomSizePresets, iconButtonMetricsPresets;
import 'reorder_handle_knobs.dart';

part 'reorder_handle.stories.g.dart';
part 'reorder_handle.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => ReorderableListViewLayout.builder(
  itemCount: settings.length,
  itemBuilder: (context, index) => RowLayout(
    key: ValueKey(settings[index].id),
    children: [
      const StratumReorderHandle(),
      Flexible(child: SettingTile(setting: settings[index])),
    ],
  ),
  onReorderItem: (oldIndex, newIndex) =>
      ref.read(settingsProvider).reorder(oldIndex, newIndex),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Place one handle in each item the list builds; it reads the item\'s '
        'moves from the list, so it needs no index.',
    'Key every item by its data, not its index, so a moved item keeps its '
        'State and focus.',
    'Keep the handle for lists whose items move by a drag or a menu pick; '
        'pass `longPressDrag: false` to drag from handles only.',
  ],
  donts: [
    'Place it outside an item of a ReorderableListViewLayout; a debug build '
        'asserts and a release build draws it disabled.',
    'Pass an empty semanticLabel; pass null for the built-in label.',
    'Wire the tap yourself; the tap opens the menu and fires no drag '
        'callback.',
  ],
  accessibility: [
    'A screen reader reads one button inside the item, named by the label '
        'and enabled or disabled.',
    'The handle is a Tab stop in the row; Enter or Space opens the menu of '
        'the moves the item can take, and Esc or a pick returns focus to it.',
    'The menu hides a move past an end instead of showing it disabled; a '
        'pick moves the item as the list\'s own move actions do and the move '
        'is spoken.',
    'A mouse on the handle shows the grab cursor, the grabbing cursor while '
        'it drags, and the forbidden cursor while disabled.',
    'With one item in the list the handle reads disabled, opens no menu, and '
        'starts no drag.',
    'The target grows to the platform minimum around the drawn size.',
  ],
);

const meta = Meta(StratumReorderHandle.new, argsType: ReorderHandleKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Reorder handle',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes of the icon button the handle draws; it has no other step.
const _handleSizes = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

/// The width of the list a handle sits in.
const _listWidth = 360.0;

/// The width of a Variants cell's list.
const _cellListWidth = 240.0;

const _customLabel = SampleText(th: 'ย้ายงาน', en: 'Move task');

/// `None`, which reads the built-in label, then one name the caller sets.
final _semanticLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Custom label', (context) => _customLabel.of(context)),
];

final _customStyles = <Preset<StratumIconButtonCustomStyle>>[
  const Preset.none(),
  Preset(
    'Larger',
    (context) => const StratumIconButtonCustomStyle(side: 64, glyphSide: 32),
  ),
  Preset(
    'Square corners',
    (context) =>
        const StratumIconButtonCustomStyle(borderRadius: BorderRadius.zero),
  ),
  Preset(
    'Brand colors',
    (context) => StratumIconButtonCustomStyle(
      background: context.theme.color.background.subtle.brand,
      foreground: context.theme.color.icon.color.brand,
      borderColor: context.theme.color.border.color.brand,
    ),
  ),
];

/// A row of a sample list: [title] with an optional [detail] under it.
final class _Entry {
  const _Entry(this.title, [this.detail]);

  final SampleText title;
  final SampleText? detail;
}

/// A list of [entries] with a handle from [handle] in each row, that applies
/// every move to its own order, so a menu pick or a drag shows on the page.
class _HandleList extends StatefulWidget {
  const _HandleList({
    required this.entries,
    required this.handle,
    this.width = _listWidth,
  });

  final List<_Entry> entries;
  final WidgetBuilder handle;
  final double width;

  @override
  State<_HandleList> createState() => _HandleListState();
}

class _HandleListState extends State<_HandleList> {
  late final List<_Entry> _order = [...widget.entries];

  void _move(int from, int to) =>
      setState(() => _order.insert(to, _order.removeAt(from)));

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: ReorderableListViewLayout.builder(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _order.length,
      itemBuilder: (context, index) => ContainerLayout(
        key: ValueKey(_order[index].title.en),
        style: WidgetStyle(
          padding: EdgeInsets.symmetric(vertical: context.theme.space.xs),
        ),
        child: RowLayout(
          gap: context.theme.space.md,
          children: [
            widget.handle(context),
            Flexible(child: _row(context, _order[index])),
          ],
        ),
      ),
      onReorderItem: _move,
    ),
  );

  Widget _row(BuildContext context, _Entry entry) {
    final detail = entry.detail;
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(entry.title.of(context)),
        if (detail != null) Text(detail.of(context)),
      ],
    );
  }
}

const _todo = [
  _Entry(SampleText(th: 'ซื้อนม', en: 'Buy milk')),
  _Entry(SampleText(th: 'โทรนัดหมอฟัน', en: 'Call the dentist')),
  _Entry(SampleText(th: 'รดน้ำต้นไม้', en: 'Water the plants')),
];

const _pair = [
  _Entry(SampleText(th: 'ซื้อนม', en: 'Buy milk')),
  _Entry(SampleText(th: 'รดน้ำต้นไม้', en: 'Water the plants')),
];

const _single = [_Entry(SampleText(th: 'ซื้อนม', en: 'Buy milk'))];

/// The handle at its defaults in a three-row list, the Accessibility
/// scenarios' component.
Widget _handleList(BuildContext context) => _HandleList(
  entries: _todo,
  handle: (context) =>
      StratumReorderHandle(semanticLabel: _customLabel.of(context)),
);

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => _HandleList(
      entries: _pair,
      handle: (context) => const StratumReorderHandle(disabled: true),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'อยู่ลำพังในรายการ', en: 'Alone in the list'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => _HandleList(
      entries: _single,
      handle: (context) => const StratumReorderHandle(),
    ),
  ),
];

const _dragAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'ลากที่จับเพื่อยกแถวขึ้นมาย้าย',
    en: 'Drag the handle to lift the row',
  ),
  alternative: SampleText(
    th: 'แตะที่จับ แล้วเลือกการย้ายจากเมนู หรือกด Enter หรือ Space',
    en: 'Tap the handle and pick a move, or Enter or Space',
  ),
);

/// One Variants section per style: the handle enabled and disabled in a
/// two-row list.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumButtonStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          for (final disabled in const [false, true])
            VariantCell(
              caption: '${style.name} · ${disabled ? 'disabled' : 'enabled'}',
              child: _HandleList(
                entries: _pair,
                width: _cellListWidth,
                handle: (context) =>
                    StratumReorderHandle(style: style, disabled: disabled),
              ),
            ),
        ],
      ),
    VariantSection(
      title: 'one item',
      cells: [
        VariantCell(
          caption: 'ghost · alone in the list',
          child: _HandleList(
            entries: _single,
            width: _cellListWidth,
            handle: (context) => const StratumReorderHandle(),
          ),
        ),
      ],
    ),
  ],
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ReorderHandleKnobsArgs _knobs() => ReorderHandleKnobsArgs(
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _handleSizes),
  customSize: presetKnob('customSize', iconButtonCustomSizePresets),
  customStyle: presetKnob('customStyle', _customStyles),
  metrics: presetKnob('metrics', iconButtonMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ReorderHandleKnobsArgs _fixedKnobs() => ReorderHandleKnobsArgs.fixed(
  semanticLabel: _semanticLabels.first,
  customSize: iconButtonCustomSizePresets.first,
  customStyle: _customStyles.first,
  metrics: iconButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumReorderHandle _frameChild(
  BuildContext context,
  ReorderHandleKnobsArgs args,
) => const StratumReorderHandle();

/// The Playground's handle, which `setup` places in each row of a list: a
/// handle reads its item from the list, so it cannot stand alone.
final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => playgroundSetup(
    context,
    _HandleList(entries: _todo, handle: (_) => child),
    args,
  ),
  builder: (context, args) => StratumReorderHandle(
    semanticLabel: args.semanticLabel.build(context),
    style: args.style,
    size: args.size,
    customSize: args.customSize.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _handleList,
    states: _contrastStates,
    gestureAlternatives: const [_dragAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _todoScenario = 'Productivity: ordering a to-do list';
const _playlistScenario = 'Music: ordering a playlist';
const _actionsScenario = 'Settings: ordering the quick actions';

const _todoTitle = SampleText(th: 'งานวันนี้', en: 'Today');
const _playlistTitle = SampleText(th: 'เพลย์ลิสต์ขับรถ', en: 'Road trip');
const _actionsTitle = SampleText(th: 'ปุ่มลัด', en: 'Quick actions');

const _playlist = [
  _Entry(
    SampleText(th: 'Midnight Train', en: 'Midnight Train'),
    SampleText(th: 'วงลมหนาว', en: 'Cool Wind Band'),
  ),
  _Entry(
    SampleText(th: 'Golden Hour', en: 'Golden Hour'),
    SampleText(th: 'นางสาวมะลิ', en: 'Mali'),
  ),
  _Entry(
    SampleText(th: 'Riverside', en: 'Riverside'),
    SampleText(th: 'วงลมหนาว', en: 'Cool Wind Band'),
  ),
  _Entry(
    SampleText(th: 'Neon Rain', en: 'Neon Rain'),
    SampleText(th: 'ดีเจเมฆ', en: 'DJ Mek'),
  ),
];

const _quickActions = [
  _Entry(SampleText(th: 'สแกนคิวอาร์', en: 'Scan a code')),
  _Entry(SampleText(th: 'โอนเงิน', en: 'Transfer money')),
  _Entry(SampleText(th: 'จ่ายบิล', en: 'Pay a bill')),
  _Entry(SampleText(th: 'เติมเงิน', en: 'Top up')),
  _Entry(SampleText(th: 'ประวัติ', en: 'History')),
];

WidgetBuilder _scene(SampleText title, List<_Entry> entries) =>
    (context) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        Text(title.of(context)),
        _HandleList(
          entries: entries,
          handle: (context) => const StratumReorderHandle(),
        ),
      ],
    );

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _todoScenario, scene: _scene(_todoTitle, _todo)),
    ExampleScenario(
      name: _playlistScenario,
      scene: _scene(_playlistTitle, _playlist),
    ),
    ExampleScenario(
      name: _actionsScenario,
      scene: _scene(_actionsTitle, _quickActions),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
