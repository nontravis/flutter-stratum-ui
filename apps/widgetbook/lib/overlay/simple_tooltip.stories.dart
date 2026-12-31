import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_report.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart' show exampleSetup;
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'simple_tooltip_knobs.dart';

part 'simple_tooltip.stories.g.dart';
part 'simple_tooltip.stories.usage.g.dart';

/// Says under the live sample that its shortcut ran.
final _usageReport = UsageReport();

/// The action the shown usage code names; an app deletes the selection here.
void deleteSelection() => _usageReport.report('deleteSelection');

@UsageExample.show()
Widget _example(BuildContext context) {
  final deleteShortcut = StratumKeyboardShortcut(
    id: 'delete',
    keys: const [StratumKey.primary(), StratumKey.character('D')],
    onInvoked: deleteSelection,
  );
  return StratumShortcutScope(
    shortcuts: [deleteShortcut],
    child: StratumSimpleTooltip(
      text: 'Delete',
      shortcut: deleteShortcut,
      tailSide: StratumOverlaySide.bottom,
    ),
  );
}

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=55581-31201',
  ),
  usage: _usageReport.around(_$usage),
  dos: [
    'Use it to name an icon button or give a control a hint that fits in one '
        'phrase.',
    'Write the text in under about 60 characters, in sentence case, with no '
        'trailing period.',
    'Pass the shortcut as keys so it keeps the on-color look of the bubble.',
  ],
  donts: [
    'Use it when the hint needs a title, an image, or an action; that takes '
        'the rich tooltip.',
    'Use it when the user opens a panel to read or act in; that takes the '
        'popover.',
    'Hold information only in a tooltip: touch users reach it only by a '
        'long-press.',
  ],
  accessibility: [
    'The bubble is hidden from the screen reader: its text names or '
        'describes the trigger, which carries the label.',
    'The bubble adds no focus stop or tap target.',
    'The text wraps at a larger text scale, and the bubble grows with it.',
    'The bubble draws no color-only meaning: its presence alone shows open '
        'and closed.',
  ],
);

const meta = Meta(StratumSimpleTooltip.new, argsType: SimpleTooltipKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Simple tooltip',
  path: CatalogFolder.tooltip,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
SimpleTooltipKnobsArgs _knobs() => SimpleTooltipKnobsArgs(
  text: presetKnob('text', simpleTooltipTextPresets),
  shortcut: presetKnob('shortcut', simpleTooltipShortcutPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SimpleTooltipKnobsArgs _fixedKnobs() => SimpleTooltipKnobsArgs.fixed(
  text: simpleTooltipTextPresets.first,
  shortcut: simpleTooltipShortcutPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSimpleTooltip _frameChild(
  BuildContext context,
  SimpleTooltipKnobsArgs args,
) => StratumSimpleTooltip(text: SimpleTooltipTexts.name.of(context));

/// The bubble around [text], with the shortcut and the tail the arguments
/// name.
Widget _bubble(
  BuildContext context, {
  SampleText text = SimpleTooltipTexts.name,
  StratumKeyboardShortcut? shortcut,
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
}) => StratumSimpleTooltip(
  text: text.of(context),
  shortcut: shortcut,
  tailSide: tailSide,
  tailOffset: tailOffset,
);

/// The tail positions the Figma set draws: each side at its start, middle,
/// and end, and the bubble with no tail.
const _tailOffsets = [(0.15, 'start'), (0.5, 'middle'), (0.85, 'end')];

/// The bubble with no tail, with a shortcut, then each side's three tail
/// positions.
Widget _variantsGrid() => Builder(
  builder: (context) => shortcutReport(
    [simpleTooltipBoldShortcut],
    child: VariantsGrid(
      sections: [
        VariantSection(
          title: 'No tail',
          cells: [VariantCell(caption: 'none', child: _bubble(context))],
        ),
        VariantSection(
          title: 'With shortcut',
          cells: [
            VariantCell(
              caption: 'keys',
              child: _bubble(context, shortcut: simpleTooltipBoldShortcut),
            ),
          ],
        ),
        for (final side in StratumOverlaySide.values)
          VariantSection(
            title: 'Tail on ${side.name}',
            cells: [
              for (final (offset, caption) in _tailOffsets)
                VariantCell(
                  caption: caption,
                  child: _bubble(context, tailSide: side, tailOffset: offset),
                ),
            ],
          ),
      ],
    ),
  ),
);

/// [playgroundSetup] with every shortcut preset declared in a scope around the
/// bubble.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => playgroundSetup(
  context,
  reportShortcuts(simpleTooltipShortcuts, child: child),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => StratumSimpleTooltip(
    text: args.text.build(context),
    shortcut: args.shortcut.build(context),
    tailSide: args.tailSide,
    tailOffset: args.tailOffset,
    themeMode: args.themeMode,
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _bubble(
      context,
      shortcut: simpleTooltipBoldShortcut,
      tailSide: StratumOverlaySide.bottom,
    ),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, child, args) => shortcutReport([
    simpleTooltipBoldShortcut,
  ], child: accessibilitySetup(context, child, args)),
);

const _undoText = SampleText(th: 'เลิกทำ', en: 'Undo');
const _exportText = SampleText(
  th: 'การส่งออกเป็น PDF ต้องเลือกเฟรมหรือบอร์ดก่อน',
  en: 'PDF export needs a frame or board selection',
);
const _notificationText = SampleText(
  th: 'มีการแจ้งเตือนใหม่ 1 รายการ',
  en: '1 new notification',
);

const _restored = SampleText(
  th: 'กู้คืน "แผนงบประมาณ" แล้ว',
  en: 'Restored "Budget plan"',
);

/// The undo hint, with a line under it that names what the keys brought back.
class _UndoScene extends StatefulWidget {
  const _UndoScene();

  @override
  State<_UndoScene> createState() => _UndoSceneState();
}

class _UndoSceneState extends State<_UndoScene> {
  bool _isRestored = false;

  late final _undoShortcut = StratumKeyboardShortcut(
    id: 'undo',
    keys: const [StratumKey.primary(), StratumKey.character('Z')],
    onInvoked: () => setState(() => _isRestored = true),
  );

  @override
  Widget build(BuildContext context) => StratumShortcutScope(
    shortcuts: [_undoShortcut],
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _bubble(
          context,
          text: _undoText,
          shortcut: _undoShortcut,
          tailSide: StratumOverlaySide.top,
          tailOffset: 0.85,
        ),
        Semantics(
          liveRegion: true,
          child: Text(_isRestored ? _restored.of(context) : ''),
        ),
      ],
    ),
  );
}

/// The three Figma examples, in Figma order.
final List<GalleryExample> _figmaExamples = [
  (caption: 'Undo shortcut', build: (_) => const _UndoScene()),
  (
    caption: 'Export hint',
    build: (context) => _bubble(
      context,
      text: _exportText,
      tailSide: StratumOverlaySide.bottom,
    ),
  ),
  (
    caption: 'New notification',
    build: (context) => _bubble(
      context,
      text: _notificationText,
      tailSide: StratumOverlaySide.end,
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
