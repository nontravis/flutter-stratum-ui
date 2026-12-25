import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../display/media_viewer_knobs.dart' show MediaSample, mediaImageSample;
import '../display/open_in_stage.dart';
import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'popover_container_knobs.dart';
import 'popover_knobs.dart' show PopoverTexts;

part 'popover_container.stories.g.dart';
part 'popover_container.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumPopoverContainer(
  triggerLabel: 'Filters',
  side: StratumOverlaySide.bottom,
  popover: StratumPopover(
    title: 'Filters',
    description: 'Narrow the list to what you need.',
    primaryLabel: 'Apply',
    secondaryLabel: 'Reset',
    onPrimaryPressed: () {},
    onSecondaryPressed: () {},
  ),
  child: StratumIconButton(
    icon: PhosphorIconsRegular.funnel,
    semanticLabel: 'Filters',
    onPressed: () {},
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000335-13253',
  ),
  usage: _$usage,
  dos: [
    'Use it when a click or tap opens a panel to read or work in, and the '
        'design must show where it attaches.',
    'Pass the control\'s name as the trigger label: the panel reads as a '
        'region named by its title, or by that label when it has none.',
    'Build the panel as a popover and hand it over: the container takes no '
        'title, body, or button of its own.',
    'Set the container\'s disabled beside the control\'s own flag.',
  ],
  donts: [
    'Use it when the content is a hint that closes on its own; that takes a '
        'tooltip container.',
    'Use it for a guided tour; that takes the tutorial.',
    'Use it for a plain list of options or a long task that blocks the page; '
        'that takes a menu or a modal.',
  ],
  accessibility: [
    'The trigger reads the label and whether it opens a popup and is '
        'expanded.',
    'Enter or Space on the trigger opens the popover and moves focus into '
        'it; Escape closes it and returns focus to the trigger; focus is '
        'never trapped.',
    'A tap or click opens it, and a long-press can replace the tap on '
        'touch; a pointer resting on the trigger opens nothing.',
    'A disabled container opens nothing, and the control keeps its own '
        'cursor and hit size.',
    'The popover fades in and out, and jumps under reduced motion.',
  ],
);

const meta = Meta(
  StratumPopoverContainer.new,
  argsType: PopoverContainerKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Popover container',
  path: CatalogFolder.popover,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
PopoverContainerKnobsArgs _knobs() => PopoverContainerKnobsArgs(
  child: requiredPresetKnob('child', popoverContainerChildPresets),
  triggerLabel: requiredPresetKnob(
    'triggerLabel',
    popoverContainerTriggerLabelPresets,
  ),
  popover: requiredPresetKnob('popover', popoverContainerPopoverPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
PopoverContainerKnobsArgs _fixedKnobs() => PopoverContainerKnobsArgs.fixed(
  child: popoverContainerChildPresets.first,
  triggerLabel: popoverContainerTriggerLabelPresets.first,
  popover: popoverContainerPopoverPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumPopoverContainer _frameChild(
  BuildContext context,
  PopoverContainerKnobsArgs args,
) => _container(context);

void _noop() {}

/// A panel with the parts the arguments name.
StratumPopover _panel(
  BuildContext context, {
  SampleText? title = PopoverTexts.title,
  SampleText? description = PopoverTexts.description,
  SampleText? primary = PopoverTexts.primary,
  SampleText? secondary,
  Widget? image,
}) => StratumPopover(
  image: image,
  title: title?.of(context),
  description: description?.of(context),
  primaryLabel: primary?.of(context),
  secondaryLabel: secondary?.of(context),
  onPrimaryPressed: _noop,
  onSecondaryPressed: _noop,
);

/// An icon button wrapped by the container, with the panel and side the
/// arguments name.
StratumPopoverContainer _container(
  BuildContext context, {
  StratumPopover? popover,
  StratumOverlaySide side = StratumOverlaySide.bottom,
  IconData icon = PhosphorIconsRegular.funnel,
  SampleText name = PopoverContainerTexts.filters,
  bool disabled = false,
}) => StratumPopoverContainer(
  triggerLabel: name.of(context),
  popover: popover ?? _panel(context, secondary: PopoverTexts.secondary),
  side: side,
  disabled: disabled,
  child: StratumIconButton(
    icon: icon,
    semanticLabel: name.of(context),
    onPressed: _noop,
  ),
);

/// The four sides, then the panels the container takes; open one by tapping
/// it.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      VariantSection(
        title: 'Side',
        cells: [
          for (final side in StratumOverlaySide.values)
            VariantCell(
              caption: side.name,
              child: _container(context, side: side),
            ),
        ],
      ),
      VariantSection(
        title: 'Panel',
        cells: [
          VariantCell(
            caption: 'text and two buttons',
            child: _container(context),
          ),
          VariantCell(
            caption: 'title and body',
            child: _container(context, popover: _panel(context, primary: null)),
          ),
          VariantCell(
            caption: 'no title',
            child: _container(context, popover: _panel(context, title: null)),
          ),
        ],
      ),
      VariantSection(
        title: 'State',
        cells: [
          VariantCell(
            caption: 'disabled',
            child: _container(context, disabled: true),
          ),
        ],
      ),
    ],
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumPopoverContainer(
    triggerLabel: args.triggerLabel.valueOf(context),
    popover: args.popover.valueOf(context),
    side: args.side,
    touchTrigger: args.touchTrigger,
    disabled: args.disabled,
    themeMode: args.themeMode,
    child: args.child.valueOf(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _container(context, side: StratumOverlaySide.bottom),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _filterScenario = 'Shopping - a filter button opens a panel below it';
const _menuScenario = 'Dashboard - a menu button near the right edge';
const _helpScenario = 'Settings - a help icon opens a panel above it';
const _closedScenario = 'Profile - a popover kept closed';
const _tourScenario = 'Learning - a tour picture in a popover';

const _shopTitle = SampleText(th: 'สินค้าทั้งหมด', en: 'All products');
const _menuName = SampleText(th: 'เมนูรายงาน', en: 'Report menu');
const _menuTitle = SampleText(th: 'รายงานรายเดือน', en: 'Monthly report');
const _menuBody = SampleText(
  th: 'ส่งออกหรือแชร์รายงานของเดือนนี้',
  en: 'Export or share this month\'s report.',
);
const _helpName = SampleText(th: 'ความช่วยเหลือ', en: 'Help');
const _helpTitle = SampleText(th: 'เกี่ยวกับการแจ้งเตือน', en: 'About alerts');
const _helpBody = SampleText(
  th: 'เลือกว่าจะรับการแจ้งเตือนเมื่อใด',
  en: 'Choose when you hear from us.',
);
const _closedName = SampleText(th: 'ตัวเลือกขั้นสูง', en: 'Advanced options');
const _closedTitle = SampleText(th: 'ตัวเลือกขั้นสูง', en: 'Advanced options');

const _courseTitle = SampleText(th: 'คอร์สของฉัน', en: 'My course');
const _tourName = SampleText(th: 'ทัวร์แนะนำ', en: 'Tour');
const _tourTitle = SampleText(th: 'เริ่มทัวร์แนะนำ', en: 'Take the tour');
const _tourBody = SampleText(
  th: 'แตะภาพเพื่อดูบทเรียนแรกแบบเต็มจอ',
  en: 'Tap the picture to see the first lesson in full.',
);
const _tourNext = SampleText(th: 'ถัดไป', en: 'Next');
const _tourPictureLabel = SampleText(
  th: 'ภาพบทเรียนแรก',
  en: 'Picture of the first lesson',
);

/// [children] in a padded column, with room around them for the popover.
Widget _stage(BuildContext context, List<Widget> children) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.xl)),
  gap: context.theme.space.md,
  children: children,
);

Widget _filterScene(BuildContext context) => _stage(context, [
  Text(_shopTitle.of(context)),
  _container(
    context,
    popover: _panel(context, secondary: PopoverTexts.secondary),
  ),
]);

Widget _menuScene(BuildContext context) => _stage(context, [
  RowLayout(
    mainAxisSize: MainAxisSize.min,
    gap: context.theme.space.md,
    children: [
      Flexible(child: Text(_menuTitle.of(context))),
      _container(
        context,
        side: StratumOverlaySide.start,
        icon: PhosphorIconsRegular.dotsThreeVertical,
        name: _menuName,
        popover: _panel(
          context,
          title: _menuTitle,
          description: _menuBody,
          primary: PopoverTexts.primary,
        ),
      ),
    ],
  ),
]);

Widget _helpScene(BuildContext context) => _stage(context, [
  Text(_helpTitle.of(context)),
  _container(
    context,
    side: StratumOverlaySide.top,
    icon: PhosphorIconsRegular.question,
    name: _helpName,
    popover: _panel(
      context,
      title: _helpTitle,
      description: _helpBody,
      primary: null,
    ),
  ),
]);

Widget _closedScene(BuildContext context) => _stage(context, [
  Text(_closedTitle.of(context)),
  _container(
    context,
    icon: PhosphorIconsRegular.gear,
    name: _closedName,
    disabled: true,
  ),
]);

/// The picture of the tour, in the words of its bubble.
final _lessonSample = MediaSample(
  id: 'first-lesson',
  name: _tourPictureLabel,
  picture: mediaImageSample.picture,
  title: const SampleText(th: 'บทเรียนแรก', en: 'The first lesson'),
  caption: const SampleText(
    th: 'ภาพเต็มของบทเรียนแรกในทัวร์แนะนำ',
    en: 'The first lesson of the tour, in full',
  ),
  isLabelled: true,
);

Widget _tourScene(BuildContext context) {
  final item = _lessonSample.toItem(context, context);
  return _stage(context, [
    Text(_courseTitle.of(context)),
    _container(
      context,
      icon: PhosphorIconsRegular.graduationCap,
      name: _tourName,
      popover: _panel(
        context,
        title: _tourTitle,
        description: _tourBody,
        primary: _tourNext,
        image: StratumMediaPreview(
          item: item,
          ratio: StratumMediaRatio.r16x10,
          onPressed: openInStage(context, item),
        ),
      ),
    ),
  ]);
}

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _filterScenario, scene: _filterScene),
    ExampleScenario(name: _menuScenario, scene: _menuScene),
    ExampleScenario(name: _helpScenario, scene: _helpScene),
    ExampleScenario(name: _closedScenario, scene: _closedScene),
    ExampleScenario(name: _tourScenario, scene: _tourScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
