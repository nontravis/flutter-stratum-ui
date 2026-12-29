import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip_container.dart';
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
import 'rich_tooltip_container_knobs.dart';
import 'rich_tooltip_knobs.dart' show RichTooltipTexts;

part 'rich_tooltip_container.stories.g.dart';
part 'rich_tooltip_container.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumRichTooltipContainer(
  triggerLabel: 'Share',
  side: StratumOverlaySide.bottom,
  tooltip: StratumRichTooltip(
    title: 'Share a view',
    description: 'Send a read-only link.',
    primaryActionLabel: 'Copy link',
    onPrimaryPressed: () {},
  ),
  child: StratumButton(
    label: 'Share',
    leadingIcon: PhosphorIconsRegular.shareNetwork,
    onPressed: () {},
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000335-17908',
  ),
  usage: _$usage,
  dos: [
    'Use it when a hint with a title, a body, an image, or an action must '
        'point at a specific control.',
    'Pass the control\'s name as the trigger label: a screen reader reads it '
        'once, and a hint with no action and no picture that opens reads as '
        'its description.',
    'Build the bubble as a rich tooltip and hand it over: the container '
        'takes no title, body, or action of its own.',
  ],
  donts: [
    'Use it when the hint is one short phrase; that takes the simple tooltip '
        'container.',
    'Use it when the user opens a panel to work in; that takes the popover.',
    'Use it for a guided tour; that takes the tutorial.',
    'Put an important action only behind a long-press: touch users find it '
        'hard.',
  ],
  accessibility: [
    'The trigger label names the control; a bubble with no action and no '
        'picture that opens reads as its description and stays hidden from '
        'the screen reader.',
    'With an action or a picture that opens, the trigger reads as expanded '
        'while the tooltip is open, and the bubble reads as a region.',
    'The tooltip opens on keyboard focus at once; Tab moves through a '
        'picture that opens and the actions, Tab past the last one closes it, '
        'and Escape returns focus to the trigger.',
    'With an action or a picture that opens, a touch opens it with no '
        'timeout, and an outside tap or back closes it.',
    'A press on the picture keeps the tooltip open, and it is still there '
        'when the viewer closes.',
    'The container adds no tap target: the control keeps its own.',
  ],
);

const meta = Meta(
  StratumRichTooltipContainer.new,
  argsType: RichTooltipContainerKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Rich tooltip container',
  path: CatalogFolder.tooltip,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
RichTooltipContainerKnobsArgs _knobs() => RichTooltipContainerKnobsArgs(
  child: requiredPresetKnob('child', richTooltipContainerChildPresets),
  triggerLabel: requiredPresetKnob(
    'triggerLabel',
    richTooltipContainerTriggerLabelPresets,
  ),
  tooltip: requiredPresetKnob('tooltip', richTooltipContainerTooltipPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
RichTooltipContainerKnobsArgs _fixedKnobs() =>
    RichTooltipContainerKnobsArgs.fixed(
      child: richTooltipContainerChildPresets.first,
      triggerLabel: richTooltipContainerTriggerLabelPresets.first,
      tooltip: richTooltipContainerTooltipPresets.first,
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRichTooltipContainer _frameChild(
  BuildContext context,
  RichTooltipContainerKnobsArgs args,
) => _container(context);

void _noop() {}

/// A bubble with the parts the arguments name; with no action and no picture
/// that opens it is a hint.
StratumRichTooltip _bubble(
  BuildContext context, {
  SampleText? title = RichTooltipTexts.title,
  SampleText? description = RichTooltipTexts.description,
  SampleText? primary,
  SampleText? secondary,
  StratumMediaPreview? image,
}) => StratumRichTooltip(
  image: image,
  title: title?.of(context),
  description: description?.of(context),
  primaryActionLabel: primary?.of(context),
  secondaryActionLabel: secondary?.of(context),
  onPrimaryPressed: _noop,
  onSecondaryPressed: _noop,
);

/// A button with a leading icon wrapped by the container, with the bubble and side the
/// arguments name.
StratumRichTooltipContainer _container(
  BuildContext context, {
  StratumRichTooltip? tooltip,
  StratumOverlaySide side = StratumOverlaySide.top,
  IconData icon = PhosphorIconsRegular.shareNetwork,
  SampleText name = RichTooltipContainerTexts.share,
}) => StratumRichTooltipContainer(
  triggerLabel: name.of(context),
  tooltip:
      tooltip ??
      _bubble(
        context,
        primary: RichTooltipTexts.primaryAction,
        secondary: RichTooltipTexts.secondaryAction,
      ),
  side: side,
  child: StratumButton(
    label: name.of(context),
    leadingIcon: icon,
    onPressed: _noop,
  ),
);

/// The four sides, then a hint, a bubble with one action, and a bubble with
/// none of its content; open one at a time by hovering, focusing, or
/// long-pressing it.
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
        title: 'Bubble',
        cells: [
          VariantCell(
            caption: 'hint',
            child: _container(context, tooltip: _bubble(context)),
          ),
          VariantCell(
            caption: 'one action',
            child: _container(
              context,
              tooltip: _bubble(
                context,
                primary: RichTooltipTexts.primaryAction,
              ),
            ),
          ),
          VariantCell(
            caption: 'two actions',
            child: _container(
              context,
              tooltip: _bubble(
                context,
                primary: RichTooltipTexts.primaryAction,
                secondary: RichTooltipTexts.secondaryAction,
              ),
            ),
          ),
          VariantCell(
            caption: 'no title',
            child: _container(
              context,
              tooltip: _bubble(
                context,
                title: null,
                primary: RichTooltipTexts.primaryAction,
              ),
            ),
          ),
          VariantCell(
            caption: 'no content',
            child: _container(context, tooltip: const StratumRichTooltip()),
          ),
        ],
      ),
    ],
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumRichTooltipContainer(
    triggerLabel: args.triggerLabel.valueOf(context),
    tooltip: args.tooltip.valueOf(context),
    side: args.side,
    touchTrigger: args.touchTrigger,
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

const _toolbarScenario = 'Editor - a feature hint under a toolbar button';
const _sidebarScenario = 'Workspace - a hint beside a sidebar item';
const _cardScenario = 'Board - a hint above a card action';
const _offScenario = 'Notes - a hint kept off for a moment';
const _pictureScenario = 'Photos - a picture in a feature hint';

const _toolbarTitle = SampleText(th: 'เอกสารฉบับร่าง', en: 'Draft document');
const _sidebarInfo = SampleText(th: 'ข้อมูล', en: 'Info');
const _sidebarItem = SampleText(th: 'ตัวกรองที่บันทึกไว้', en: 'Saved filters');
const _sidebarBody = SampleText(
  th: 'บันทึกตัวกรองไว้ใช้ซ้ำ',
  en: 'Save a filter to reuse it.',
);
const _cardTitle = SampleText(th: 'การ์ดงาน', en: 'Task card');
const _cardHint = SampleText(th: 'ปักหมุดการ์ด', en: 'Pin this card');
const _cardBody = SampleText(
  th: 'การ์ดที่ปักหมุดอยู่บนสุดเสมอ',
  en: 'A pinned card stays on top.',
);

const _photoTitle = SampleText(th: 'รูปปกเอกสาร', en: 'Document cover');
const _cropName = SampleText(th: 'ครอบรูป', en: 'Crop');
const _cropTitle = SampleText(th: 'ครอบรูปภาพ', en: 'Crop a picture');
const _cropBody = SampleText(
  th: 'แตะภาพเพื่อดูตัวอย่างแบบเต็มจอ',
  en: 'Tap the picture to see an example in full.',
);
const _cropPictureLabel = SampleText(
  th: 'ตัวอย่างภาพที่ครอบแล้ว',
  en: 'Example of a cropped picture',
);

/// [children] in a padded column, with room around them for the bubble.
Widget _stage(BuildContext context, List<Widget> children) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.xl)),
  gap: context.theme.space.md,
  children: children,
);

Widget _toolbarScene(BuildContext context) => _stage(context, [
  Text(_toolbarTitle.of(context)),
  _container(
    context,
    side: StratumOverlaySide.bottom,
    tooltip: _bubble(
      context,
      primary: RichTooltipTexts.primaryAction,
      secondary: RichTooltipTexts.secondaryAction,
    ),
  ),
]);

Widget _sidebarScene(BuildContext context) => _stage(context, [
  RowLayout(
    mainAxisSize: MainAxisSize.min,
    gap: context.theme.space.xs2,
    children: [
      Flexible(child: Text(_sidebarItem.of(context))),
      _container(
        context,
        side: StratumOverlaySide.end,
        icon: PhosphorIconsRegular.info,
        name: _sidebarInfo,
        tooltip: _bubble(
          context,
          title: _sidebarItem,
          description: _sidebarBody,
        ),
      ),
    ],
  ),
]);

Widget _cardScene(BuildContext context) => _stage(context, [
  Text(_cardTitle.of(context)),
  _container(
    context,
    icon: PhosphorIconsRegular.pushPin,
    name: _cardHint,
    tooltip: _bubble(
      context,
      title: _cardHint,
      description: _cardBody,
      primary: RichTooltipTexts.primaryAction,
    ),
  ),
]);

Widget _offScene(BuildContext context) => _stage(context, [
  Text(_cardTitle.of(context)),
  _container(context, tooltip: const StratumRichTooltip()),
]);

/// The example picture, in the words of its bubble.
final _cropSample = MediaSample(
  id: 'cropped-example',
  name: _cropPictureLabel,
  picture: mediaImageSample.picture,
  title: const SampleText(th: 'ตัวอย่างการครอบรูป', en: 'Cropping example'),
  caption: const SampleText(
    th: 'ภาพตัวอย่างหลังครอบแล้ว แบบเต็มจอ',
    en: 'An example picture after cropping, in full',
  ),
  isLabelled: true,
);

Widget _pictureScene(BuildContext context) {
  final item = _cropSample.toItem(context, context);
  return _stage(context, [
    Text(_photoTitle.of(context)),
    _container(
      context,
      side: StratumOverlaySide.bottom,
      icon: PhosphorIconsRegular.crop,
      name: _cropName,
      tooltip: _bubble(
        context,
        title: _cropTitle,
        description: _cropBody,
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
  scenarios: exampleScenarios([
    ExampleScenario(name: _toolbarScenario, scene: _toolbarScene),
    ExampleScenario(name: _sidebarScenario, scene: _sidebarScene),
    ExampleScenario(name: _cardScenario, scene: _cardScene),
    ExampleScenario(name: _offScenario, scene: _offScene),
    ExampleScenario(
      name: _pictureScenario,
      scene: _pictureScene,
      needsWholeStage: true,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
