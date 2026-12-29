import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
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
const _fareScenario = 'Travel - long fare rules with more actions on request';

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

const _fareName = SampleText(th: 'เงื่อนไขตั๋ว', en: 'Fare rules');
const _fareAccept = SampleText(th: 'ยอมรับเงื่อนไข', en: 'Accept');
const _fareCompare = SampleText(th: 'เทียบราคาตั๋ว', en: 'Compare fares');
const _fareAsk = SampleText(th: 'ถามเจ้าหน้าที่', en: 'Ask an agent');
const _fareCancel = SampleText(th: 'ยกเลิกการจอง', en: 'Cancel booking');
const _fareMore = SampleText(
  th: 'แสดงตัวเลือกเพิ่มเติม',
  en: 'Show more actions',
);
const _fareFewer = SampleText(
  th: 'ซ่อนตัวเลือกเพิ่มเติม',
  en: 'Show fewer actions',
);

/// The fare rules, each a heading and its text.
const _fareRules = [
  (
    SampleText(th: 'การเปลี่ยนเที่ยวบิน', en: 'Changing your flight'),
    SampleText(
      th:
          'เปลี่ยนวันหรือเวลาเดินทางได้จนถึง 24 ชั่วโมงก่อนเครื่องออก '
          'โดยมีค่าธรรมเนียม 1,000 บาทต่อคนต่อเที่ยว '
          'และต้องจ่ายส่วนต่างหากเที่ยวบินใหม่ราคาสูงกว่า '
          'ภายใน 24 ชั่วโมงก่อนเครื่องออกจะเปลี่ยนไม่ได้',
      en:
          'You can change the date or time until 24 hours before departure. '
          'Each change costs 1,000 baht per person per flight, and you pay '
          'the difference when the new flight costs more. No change is '
          'possible in the last 24 hours.',
    ),
  ),
  (
    SampleText(th: 'การคืนเงิน', en: 'Refunds'),
    SampleText(
      th:
          'ตั๋วใบนี้คืนเงินค่าโดยสารไม่ได้ แต่ขอคืนภาษีสนามบินได้ '
          'ภายใน 90 วันหลังวันเดินทาง '
          'เงินจะกลับเข้าบัตรที่ใช้จ่ายภายใน 30 วันทำการ '
          'หากสายการบินยกเลิกเที่ยวบิน เราคืนเงินให้เต็มจำนวน',
      en:
          'The fare itself is not refundable. You can ask for the airport '
          'tax back within 90 days of the travel date, and it returns to the '
          'card you paid with in 30 working days. When the airline cancels '
          'the flight, we refund the full price.',
    ),
  ),
  (
    SampleText(th: 'สัมภาระ', en: 'Baggage'),
    SampleText(
      th:
          'ถือขึ้นเครื่องได้ 1 ชิ้น หนักไม่เกิน 7 กิโลกรัม '
          'และโหลดใต้เครื่องได้ 20 กิโลกรัม '
          'ซื้อน้ำหนักเพิ่มทางออนไลน์ได้จนถึง 4 ชั่วโมงก่อนเครื่องออก '
          'น้ำหนักที่ซื้อที่สนามบินมีราคาสูงกว่า',
      en:
          'The fare includes one cabin bag of up to 7 kg and 20 kg of checked '
          'baggage. Buy more weight online until 4 hours before departure. '
          'Weight bought at the airport costs more.',
    ),
  ),
  (
    SampleText(th: 'ที่นั่ง', en: 'Seats'),
    SampleText(
      th:
          'ระบบเลือกที่นั่งให้ฟรีตอนเช็กอิน '
          'หากต้องการเลือกเองมีค่าบริการตั้งแต่ 150 บาท '
          'ที่นั่งแถวทางออกฉุกเฉินสำหรับผู้โดยสารอายุ 15 ปีขึ้นไป '
          'ที่ช่วยเหลือลูกเรือได้',
      en:
          'We pick a seat for you at check-in at no charge. Choosing your own '
          'starts at 150 baht. Exit row seats are for passengers aged 15 or '
          'over who can help the crew.',
    ),
  ),
  (
    SampleText(th: 'เด็กและทารก', en: 'Children and infants'),
    SampleText(
      th:
          'ทารกอายุต่ำกว่า 2 ปีนั่งตักผู้ใหญ่ได้ 1 คนต่อผู้ใหญ่ 1 คน '
          'เด็กอายุ 2 ถึง 11 ปีต้องมีที่นั่งของตัวเอง '
          'และเดินทางพร้อมผู้ใหญ่ในการจองเดียวกัน',
      en:
          'An infant under 2 sits on an adult\'s lap, one per adult. A child '
          'from 2 to 11 needs a seat of their own and travels with an adult '
          'on the same booking.',
    ),
  ),
  (
    SampleText(th: 'การเช็กอิน', en: 'Check-in'),
    SampleText(
      th:
          'เช็กอินออนไลน์ได้ตั้งแต่ 48 ชั่วโมงจนถึง 1 ชั่วโมงก่อนเครื่องออก '
          'เคาน์เตอร์ปิดรับ 45 นาทีก่อนเครื่องออก '
          'และประตูขึ้นเครื่องปิด 15 นาทีก่อนเครื่องออก '
          'ผู้โดยสารที่มาไม่ทันจะเสียสิทธิ์ในตั๋วทั้งใบ',
      en:
          'Online check-in opens 48 hours before departure and closes 1 hour '
          'before it. The counter closes 45 minutes before departure and the '
          'gate 15 minutes before. A passenger who arrives late loses the '
          'whole ticket.',
    ),
  ),
];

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

Widget _fareScene(BuildContext context) =>
    _stage(context, const [_FareRules()]);

/// Fare rules long enough to scroll; the link under each one adds or removes
/// two buttons while the popover stays open.
class _FareRules extends StatefulWidget {
  const _FareRules();

  @override
  State<_FareRules> createState() => _FareRulesState();
}

class _FareRulesState extends State<_FareRules> {
  bool _showsMore = false;

  void _toggle() => setState(() => _showsMore = !_showsMore);

  Widget _rule(BuildContext context, SampleText heading, SampleText text) =>
      ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.xs2,
        children: [
          Text(
            heading.of(context),
            style: StratumTextStyle.header.s14.colorPrimary.build(context),
          ),
          Text(
            text.of(context),
            style: StratumTextStyle.paragraph.s14.regular.colorSecondary.build(
              context,
            ),
          ),
          StratumLinkText(
            text: (_showsMore ? _fareFewer : _fareMore).of(context),
            onPressed: _toggle,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => _container(
    context,
    icon: PhosphorIconsRegular.airplaneTilt,
    name: _fareName,
    popover: StratumPopover(
      title: _fareName.of(context),
      content: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
        gap: context.theme.space.md,
        children: [
          for (final (heading, text) in _fareRules)
            _rule(context, heading, text),
        ],
      ),
      primaryLabel: _fareAccept.of(context),
      secondaryLabel: _fareCompare.of(context),
      tertiaryLabel: _showsMore ? _fareAsk.of(context) : null,
      negativeLabel: _showsMore ? _fareCancel.of(context) : null,
      onPrimaryPressed: _noop,
      onSecondaryPressed: _noop,
      onTertiaryPressed: _noop,
      onNegativePressed: _noop,
    ),
  );
}

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _filterScenario, scene: _filterScene),
    ExampleScenario(name: _menuScenario, scene: _menuScene),
    ExampleScenario(name: _helpScenario, scene: _helpScene),
    ExampleScenario(name: _closedScenario, scene: _closedScene),
    ExampleScenario(
      name: _tourScenario,
      scene: _tourScene,
      needsWholeStage: true,
    ),
    ExampleScenario(name: _fareScenario, scene: _fareScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
