import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../display/image_knobs.dart' show sampleSunsetPath;
import '../display/open_in_stage.dart';
import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart' show exampleSetup;
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'rich_tooltip_knobs.dart';

part 'rich_tooltip.stories.g.dart';
part 'rich_tooltip.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumRichTooltip(
  title: 'Share a view',
  description: 'Send a read-only link.',
  primaryActionLabel: 'Copy link',
  tailSide: StratumOverlaySide.bottom,
  onPrimaryPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=55581-31099',
  ),
  usage: _$usage,
  dos: [
    'Use it to introduce a feature that needs a sentence of context and a '
        'call to action.',
    'Write the title in one short phrase under about 50 characters, in '
        'sentence case, and the body in one or two plain sentences.',
    'Give each action a verb label, and at most two actions.',
  ],
  donts: [
    'Use it when one short phrase is enough; that takes the simple tooltip.',
    'Use it when the user works in the panel; that takes the popover.',
    'Put an important action behind a long-press: touch users find it hard.',
  ],
  accessibility: [
    'With no action and no picture that opens, the bubble is hidden from the '
        'screen reader: its text names or describes the trigger, which '
        'carries the label.',
    'A picture that opens takes a Tab stop and makes the bubble a region, as '
        'an action does.',
    'With actions, each action reads as a button named by its label and takes '
        'a Tab stop in reading order.',
    'The bubble holds no tap target of its own: each action keeps the hit '
        'size of its button.',
    'The text wraps at a larger text scale, and the bubble grows with it.',
    'The bubble draws no color-only meaning: its presence alone shows open '
        'and closed.',
  ],
);

const meta = Meta(StratumRichTooltip.new, argsType: RichTooltipKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Rich tooltip',
  path: CatalogFolder.tooltip,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
RichTooltipKnobsArgs _knobs() => RichTooltipKnobsArgs(
  title: presetKnob('title', richTooltipTitlePresets),
  description: presetKnob('description', richTooltipDescriptionPresets),
  image: presetKnob('image', richTooltipImagePresets),
  shortcut: presetKnob('shortcut', richTooltipShortcutPresets),
  primaryActionLabel: presetKnob(
    'primaryActionLabel',
    richTooltipPrimaryActionPresets,
  ),
  secondaryActionLabel: presetKnob(
    'secondaryActionLabel',
    richTooltipSecondaryActionPresets,
  ),
  customWidth: presetKnob('customWidth', richTooltipCustomWidthPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
RichTooltipKnobsArgs _fixedKnobs() => RichTooltipKnobsArgs.fixed(
  title: richTooltipTitlePresets.first,
  description: richTooltipDescriptionPresets.first,
  image: richTooltipImagePresets.first,
  shortcut: richTooltipShortcutPresets.first,
  primaryActionLabel: richTooltipPrimaryActionPresets.first,
  secondaryActionLabel: richTooltipSecondaryActionPresets.first,
  customWidth: richTooltipCustomWidthPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRichTooltip _frameChild(
  BuildContext context,
  RichTooltipKnobsArgs args,
) => StratumRichTooltip(title: RichTooltipTexts.title.of(context));

void _noop() {}

/// The bubble with the parts the arguments name; `null` leaves a part out.
///
/// [onPress] runs each action.
Widget _bubble(
  BuildContext context, {
  SampleText? title = RichTooltipTexts.title,
  SampleText? description = RichTooltipTexts.description,
  bool image = false,
  StratumKeyboardShortcut? shortcut,
  SampleText? primary,
  SampleText? secondary,
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
  double? width,
  VoidCallback onPress = _noop,
}) => StratumRichTooltip(
  title: title?.of(context),
  description: description?.of(context),
  image: image
      ? sampleRichTooltipImage(
          context,
          onPressed: openInStage(context, sampleRichTooltipItem),
        )
      : null,
  shortcut: shortcut,
  primaryActionLabel: primary?.of(context),
  secondaryActionLabel: secondary?.of(context),
  tailSide: tailSide,
  tailOffset: tailOffset,
  customWidth: width,
  onPrimaryPressed: onPress,
  onSecondaryPressed: onPress,
);

/// The tail positions the Figma set draws: each side at its start, middle,
/// and end, and the bubble with no tail.
const _tailOffsets = [(0.15, 'start'), (0.5, 'middle'), (0.85, 'end')];

/// The bubble's parts one by one, then each side's three tail positions.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      VariantSection(
        title: 'Parts',
        cells: [
          VariantCell(caption: 'text only', child: _bubble(context)),
          VariantCell(caption: 'image', child: _bubble(context, image: true)),
          VariantCell(
            caption: 'shortcut',
            child: _bubble(context, shortcut: richTooltipShareShortcut),
          ),
          VariantCell(
            caption: 'one action',
            child: _bubble(context, primary: RichTooltipTexts.primaryAction),
          ),
          VariantCell(
            caption: 'two actions',
            child: _bubble(
              context,
              primary: RichTooltipTexts.primaryAction,
              secondary: RichTooltipTexts.secondaryAction,
            ),
          ),
          VariantCell(
            caption: 'no title',
            child: _bubble(context, title: null),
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
);

/// [playgroundSetup] with every shortcut preset declared in a scope around the
/// bubble.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => playgroundSetup(
  context,
  reportShortcuts(richTooltipShortcuts, child: child),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => StratumRichTooltip(
    title: args.title.build(context),
    description: args.description.build(context),
    image: args.image.build(context),
    shortcut: args.shortcut.build(context),
    primaryActionLabel: args.primaryActionLabel.build(context),
    secondaryActionLabel: args.secondaryActionLabel.build(context),
    tailSide: args.tailSide,
    tailOffset: args.tailOffset,
    customWidth: args.customWidth.build(context),
    themeMode: args.themeMode,
    onPrimaryPressed: reportCallback(context, 'onPrimaryPressed'),
    onSecondaryPressed: reportCallback(context, 'onSecondaryPressed'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) =>
      shortcutReport([richTooltipShareShortcut], child: _variantsGrid()),
);

/// Wide enough that the text-scale scene's doubled text fits the stage's
/// height.
const _accessibilityWidth = 260.0;

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _bubble(
      context,
      primary: RichTooltipTexts.primaryAction,
      secondary: RichTooltipTexts.secondaryAction,
      tailSide: StratumOverlaySide.bottom,
      width: _accessibilityWidth,
    ),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _premiumTitle = SampleText(th: 'ฟีเจอร์พรีเมียม', en: 'Premium feature');
const _premiumDescription = SampleText(
  th:
      'คลิกที่นี่แล้วคุยกับผู้เชี่ยวชาญของ Stratum วันนี้ '
      'เพื่ออัปเกรดและปลดล็อกฟีเจอร์นี้',
  en:
      'Click here and talk to a Stratum specialist today to upgrade and '
      'unlock this feature.',
);
const _premiumImageAlt = SampleText(
  th: 'ตัวอย่างฟีเจอร์พรีเมียม',
  en: 'Premium feature preview',
);
const _premiumItem = MediaViewerItem.image(
  AssetImage(sampleSunsetPath),
  tag: 'rich-tooltip-premium',
);
const _upgradeLabel = SampleText(th: 'อัปเกรด', en: 'Upgrade');

const _searchTitle = SampleText(
  th: 'เปิดการค้นหาด่วน',
  en: 'Open quick search',
);
const _searchDescription = SampleText(
  th: 'หากต้องการค้นหาจากที่ไหนก็ได้ คุณสามารถเรียกการค้นหาด้วยคีย์ลัดได้เช่นกัน',
  en:
      'To start the search from anywhere, you can also call the search with '
      'an abbreviation.',
);
const _tryItLabel = SampleText(th: 'ลองเลย', en: 'Try it');
const _dismissLabel = SampleText(th: 'ปิด', en: 'Dismiss');

/// As wide as the hint above it.
const _searchWidth = 180.0;

const _searchLabel = SampleText(th: 'ค้นหา', en: 'Search');
const _searchHint = SampleText(th: 'ค้นหาโปรเจกต์', en: 'Search projects');

/// The quick search hint, whose keys open a search field under it, ready to
/// type in.
class _QuickSearchScene extends StatefulWidget {
  const _QuickSearchScene();

  @override
  State<_QuickSearchScene> createState() => _QuickSearchSceneState();
}

class _QuickSearchSceneState extends State<_QuickSearchScene> {
  bool _isOpen = false;
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  late final _searchShortcut = StratumKeyboardShortcut(
    id: 'search',
    keys: const [StratumKey.primary(), StratumKey.character('S')],
    onInvoked: _openSearch,
  );

  void _openSearch() {
    setState(() => _isOpen = true);
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StratumShortcutScope(
    shortcuts: [_searchShortcut],
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StratumRichTooltip(
          title: _searchTitle.of(context),
          description: _searchDescription.of(context),
          shortcut: _searchShortcut,
          primaryActionLabel: _tryItLabel.of(context),
          secondaryActionLabel: _dismissLabel.of(context),
          tailSide: StratumOverlaySide.bottom,
          onPrimaryPressed: reportCallback(context, 'onPrimaryPressed'),
          onSecondaryPressed: reportCallback(context, 'onSecondaryPressed'),
        ),
        if (_isOpen)
          StratumTextInput(
            controller: _controller,
            focusNode: _focusNode,
            label: _searchLabel.of(context),
            placeholder: _searchHint.of(context),
            leftItem: const StratumTextInputLeftItem.icon(
              icon: PhosphorIconsRegular.magnifyingGlass,
            ),
            customWidth: _searchWidth,
          ),
      ],
    ),
  );
}

/// The two Figma examples, in Figma order.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'Premium feature',
    build: (context) => StratumRichTooltip(
      title: _premiumTitle.of(context),
      description: _premiumDescription.of(context),
      image: StratumMediaPreview(
        item: _premiumItem,
        semanticLabel: _premiumImageAlt.of(context),
        ratio: StratumMediaRatio.r16x10,
        onPressed: openInStage(context, _premiumItem),
      ),
      primaryActionLabel: _upgradeLabel.of(context),
      secondaryActionLabel: _dismissLabel.of(context),
      tailSide: StratumOverlaySide.start,
      onPrimaryPressed: reportCallback(context, 'onPrimaryPressed'),
      onSecondaryPressed: reportCallback(context, 'onSecondaryPressed'),
    ),
  ),
  (caption: 'Quick search', build: (_) => const _QuickSearchScene()),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
