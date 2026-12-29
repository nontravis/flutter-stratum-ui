import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/feedback/placeholder_page/placeholder_page.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'placeholder_page_knobs.dart';

part 'placeholder_page.stories.g.dart';
part 'placeholder_page.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => StratumPlaceholderPage(
  title: 'Coming soon',
  message: 'This screen arrives in the next release.',
  icon: Icon(PhosphorIconsRegular.hammer),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Put it where a screen is not built yet, in place of the whole screen.',
    'Give the icon its own color when the theme default does not fit.',
  ],
  donts: [
    'Use it as an empty or error state; those are the app\'s own pages.',
    'Add a back action of your own; the page has none by design.',
  ],
  accessibility: [
    'The title reads to a screen reader, in the toolbar language when it '
        'keeps its default.',
    'The icon is skipped by a screen reader; the title carries the meaning.',
    'The page scrolls and its text wraps at 200% text scale.',
  ],
);

const meta = Meta(
  StratumPlaceholderPage.new,
  argsType: PlaceholderPageKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Placeholder page',
  path: CatalogSection.feedback.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The slot name of the `icon` param.
const _iconSlot = 'icon';

final _titles = <Preset<String>>[
  const Preset.none(),
  Preset('Title', (context) => SampleTexts.title.of(context)),
];

final _messages = <Preset<String>>[
  const Preset.none(),
  Preset('Message', (context) => SampleTexts.message.of(context)),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
PlaceholderPageKnobsArgs _knobs() => PlaceholderPageKnobsArgs(
  title: presetKnob('title', _titles),
  message: presetKnob('message', _messages),
  icon: EnumArg<SlotPreset>(
    SlotPreset.icon,
    name: 'icon',
    values: SlotPreset.values,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
PlaceholderPageKnobsArgs _fixedKnobs() => PlaceholderPageKnobsArgs.fixed(
  title: _titles.first,
  message: _messages.first,
  icon: SlotPreset.icon,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumPlaceholderPage _frameChild(
  BuildContext context,
  PlaceholderPageKnobsArgs args,
) => const StratumPlaceholderPage();

/// One [StratumPlaceholderPage] with [title], [message], and [icon] each on
/// or off as the three flags say.
Widget _variantOf(
  BuildContext context, {
  bool title = true,
  bool message = true,
  bool icon = true,
}) => StratumPlaceholderPage(
  title: title ? _titles.last.build(context) : null,
  message: message ? _messages.last.build(context) : null,
  icon: icon ? slotFor(context, SlotPreset.icon, name: _iconSlot) : null,
);

/// [page] in a box of fixed height: the page fills the height its parent
/// gives it.
Widget _boxed(Widget page) => fixedBox(height: 360, child: page);

/// The width of one page of the Variants story, in px.
const _variantWidth = 280.0;

/// Whether a Variants page keeps its [title], [message], and [icon].
typedef _Kept = ({bool title, bool message, bool icon});

const _keptCombinations = <_Kept>[
  (title: true, message: true, icon: true),
  (title: false, message: true, icon: true),
  (title: true, message: false, icon: true),
  (title: true, message: true, icon: false),
  (title: false, message: false, icon: true),
  (title: false, message: true, icon: false),
  (title: true, message: false, icon: false),
];

/// Every with-and-without of `title`, `message`, and `icon`, each labelled
/// by the params it keeps.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'title, message, icon',
      cells: [
        for (final kept in _keptCombinations)
          VariantCell(
            caption: [
              if (kept.title) 'title',
              if (kept.message) 'message',
              if (kept.icon) 'icon',
            ].join(' + '),
            child: fixedBox(
              width: _variantWidth,
              height: 360,
              child: _variantOf(
                context,
                title: kept.title,
                message: kept.message,
                icon: kept.icon,
              ),
            ),
          ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) => StratumPlaceholderPage(
    title: args.title.build(context),
    message: args.message.build(context),
    icon: slotFor(context, args.icon, name: _iconSlot),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _boxed(_variantOf(context)),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _bankScenario = 'Banking: investment tab is coming soon';
const _shopScenario = 'E-commerce: live shopping opens next month';
const _fitnessScenario = 'Fitness: coach booking is not ready yet';

/// The height of the phone-sized screen each Example scene draws; the page
/// fills the height its parent gives it.
const double _sceneHeight = 480;

const _bankGreeting = SampleText(th: 'สวัสดี คุณสมศรี', en: 'Hello, Somsri');
const _bankBalance = SampleText(
  th: 'ยอดคงเหลือ ฿12,450',
  en: 'Balance ฿12,450',
);
const _investTitle = SampleText(
  th: 'การลงทุนเร็ว ๆ นี้',
  en: 'Investing is coming soon',
);
const _investMessage = SampleText(
  th: 'แท็บลงทุนจะเปิดให้ใช้งานในเวอร์ชันถัดไป',
  en: 'The Invest tab opens in the next version',
);
const _tabBarPart = 'bottom tab bar';

const _shopName = SampleText(th: 'ร้านผ้าไหมบ้านนา', en: 'Baan Na Silk Shop');
const _shopProduct = SampleText(
  th: 'ผ้าซิ่นไหมมัดหมี่ ฿1,250',
  en: 'Mudmee silk skirt cloth ฿1,250',
);
const _liveTitle = SampleText(
  th: 'ไลฟ์ช้อปปิ้งเปิดเดือนหน้า',
  en: 'Live shopping opens next month',
);
const _liveMessage = SampleText(
  th: 'ชมสินค้าสดและสั่งซื้อระหว่างไลฟ์ได้เร็ว ๆ นี้',
  en: 'Watch products live and order during the stream',
);

const _coachesTitle = SampleText(th: 'โค้ชของฉัน', en: 'My coaches');
const _bookingTitle = SampleText(
  th: 'การจองโค้ชยังไม่พร้อม',
  en: 'Coach booking is not ready yet',
);
const _bookingMessage = SampleText(
  th: 'เรากำลังเตรียมตารางเวลาโค้ชให้คุณ ลองกลับมาใหม่ภายหลัง',
  en: 'We are preparing coach schedules; check back later',
);
const _headerPart = 'screen header';

/// A phone-sized screen: [top] over [page], which takes the rest, over
/// [bottom] when set.
Widget _screen({required Widget top, required Widget page, Widget? bottom}) =>
    fixedBox(
      height: _sceneHeight,
      child: ColumnLayout(
        children: [
          top,
          Expanded(child: page),
          ?bottom,
        ],
      ),
    );

Widget _bankScene(BuildContext context) => _screen(
  top: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.xs,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [Text(_bankGreeting.of(context)), Text(_bankBalance.of(context))],
  ),
  page: StratumPlaceholderPage(
    title: _investTitle.of(context),
    message: _investMessage.of(context),
    icon: const Icon(PhosphorIconsRegular.chartLineUp),
  ),
  bottom: const StratumSlot(name: _tabBarPart),
);

Widget _shopScene(BuildContext context) => _screen(
  top: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.xs,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [Text(_shopName.of(context)), Text(_shopProduct.of(context))],
  ),
  page: StratumPlaceholderPage(
    title: _liveTitle.of(context),
    message: _liveMessage.of(context),
    icon: const Icon(PhosphorIconsRegular.video),
  ),
);

Widget _fitnessScene(BuildContext context) => _screen(
  top: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const StratumSlot(name: _headerPart),
      ColumnLayout(
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
        children: [Text(_coachesTitle.of(context))],
      ),
    ],
  ),
  page: StratumPlaceholderPage(
    title: _bookingTitle.of(context),
    message: _bookingMessage.of(context),
    icon: const Icon(PhosphorIconsRegular.calendar),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _fitnessScenario, scene: _fitnessScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
