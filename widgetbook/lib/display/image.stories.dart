import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/example_scenario.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../shell/catalog_section.dart';
import 'image_knobs.dart';
import 'sample_load.dart';

part 'image.stories.g.dart';

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55605-36142',
  ),
  usage: '''
StratumImage(
  image: NetworkImage(photoUrl),
  semanticLabel: 'Beach at dusk',
  ratio: StratumMediaRatio.r16x9,
)''',
  dos: [
    'Give every meaningful picture alt text that says what it shows.',
    'Pass any ImageProvider: an asset, a network address, bytes in memory, '
        'or the caching source the app already uses.',
  ],
  donts: [
    'Use it for a playable clip; use StratumVideo instead.',
    'Use it for a person\'s profile photo; use CircleAvatar or '
        'SquaredAvatar instead.',
  ],
  accessibility: [
    'A screen reader reads the alt text once, as an image.',
    'The box keeps the ratio\'s shape whether the picture loads, shows, is '
        'missing, or fails.',
  ],
);

const meta = Meta(StratumImage.new, argsType: ImageKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Image',
  path: CatalogSection.display.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width every story's box draws at, in px.
const _boxWidth = 240.0;

const _beachLabel = SampleText(th: 'ชายหาดยามเย็น', en: 'Beach at dusk');

/// A fresh set of knobs: one per constructor param the page shows, in
/// constructor order.
ImageKnobsArgs _knobs() => ImageKnobsArgs(
  image: presetKnob('image', imagePresets),
  thumbHash: presetKnob('thumbHash', thumbHashPresets),
  ratio: EnumArg<StratumMediaRatio>(
    StratumMediaRatio.square,
    name: 'ratio',
    values: StratumMediaRatio.values,
  ),
  label: presetKnob('label', labelPresets),
  placeholder: EnumArg<SlotPreset>(
    SlotPreset.none,
    name: 'placeholder',
    values: SlotPreset.values,
  ),
  removeLabel: presetKnob('removeLabel', removeLabelPresets),
  customStyle: presetKnob('customStyle', imageStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ImageKnobsArgs _fixedKnobs() => ImageKnobsArgs.fixed(
  image: imagePresets.first,
  thumbHash: thumbHashPresets.first,
  label: labelPresets.first,
  placeholder: SlotPreset.none,
  removeLabel: removeLabelPresets.first,
  customStyle: imageStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumImage _frameChild(BuildContext context, ImageKnobsArgs args) =>
    const StratumImage(
      image: AssetImage(samplePicturePath),
      semanticLabel: 'Beach at dusk',
    );

StratumImage _picture(
  BuildContext context, {
  StratumMediaRatio ratio = StratumMediaRatio.square,
  bool portrait = false,
}) => StratumImage(
  image: const AssetImage(samplePicturePath),
  semanticLabel: _beachLabel.of(context),
  ratio: ratio,
  portrait: portrait,
);

/// The story at the top start, [_boxWidth] wide: the page gives its story
/// tight constraints, which would stretch the box over the whole stage.
Widget _atTopStart(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => Align(
  alignment: AlignmentDirectional.topStart,
  child: SizedBox(
    width: _boxWidth,
    child: Story.defaultSetup(context, child, args),
  ),
);

/// [_atTopStart] with the report of the callbacks the story passes.
Widget _reportingAtTopStart(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => _atTopStart(context, CallbackReport(child: child), args);

/// The picture the Accessibility scenarios draw, at the 16:9 ratio.
Widget _scenePicture(BuildContext context) => SizedBox(
  width: _boxWidth,
  child: _picture(context, ratio: StratumMediaRatio.r16x9),
);

/// Every ratio, landscape then portrait, labelled with its name.
Widget _variantsGrid(BuildContext context) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: 24,
  children: [
    for (final portrait in [false, true])
      ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: 8,
        children: [
          Text(portrait ? 'portrait' : 'landscape'),
          WrapLayout(
            gap: 16,
            runGap: 16,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              for (final ratio in StratumMediaRatio.values)
                ColumnLayout(
                  gap: 4,
                  children: [
                    SizedBox(
                      width: 120,
                      child: _picture(
                        context,
                        ratio: ratio,
                        portrait: portrait,
                      ),
                    ),
                    Text(ratio.name),
                  ],
                ),
            ],
          ),
        ],
      ),
    ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: 8,
      children: [
        const Text('decorative'),
        SizedBox(
          width: 120,
          child: const StratumImage.decorative(
            image: AssetImage(samplePicturePath),
          ),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: _reportingAtTopStart,
  builder: (context, args) => args.decorative
      ? StratumImage.decorative(
          image: sampleLoads.apply(args.load, args.image.build(context)),
          thumbHash: args.thumbHash.build(context),
          ratio: args.ratio,
          portrait: args.portrait,
          label: args.label.build(context),
          showIcon: args.showIcon,
          placeholder: slotFor(context, args.placeholder, name: 'placeholder'),
          loadingLook: args.loadingLook,
          loading: args.loading,
          onRemove: args.removable ? reportCallback(context, 'onRemove') : null,
          removeLabel: args.removeLabel.build(context),
          customStyle: args.customStyle.build(context),
        )
      : StratumImage(
          image: sampleLoads.apply(args.load, args.image.build(context)),
          semanticLabel: args.semanticLabel,
          thumbHash: args.thumbHash.build(context),
          ratio: args.ratio,
          portrait: args.portrait,
          label: args.label.build(context),
          showIcon: args.showIcon,
          placeholder: slotFor(context, args.placeholder, name: 'placeholder'),
          loadingLook: args.loadingLook,
          loading: args.loading,
          onRemove: args.removable ? reportCallback(context, 'onRemove') : null,
          removeLabel: args.removeLabel.build(context),
          customStyle: args.customStyle.build(context),
        ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _scenePicture),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _foodScenario = 'Food delivery: dish on a menu card';
const _travelScenario = 'Travel: destination in a trip list';
const _shopScenario = 'E-commerce: product in a catalog';

const _dishName = SampleText(th: 'ข้าวมันไก่ทอด', en: 'Fried chicken rice');
const _dishPrice = SampleText(th: '฿60 · 15 นาที', en: '฿60 · 15 min');
const _dishLabel = SampleText(
  th: 'ข้าวมันไก่ทอดเสิร์ฟพร้อมน้ำจิ้ม',
  en: 'Fried chicken rice served with dipping sauce',
);
const _tripName = SampleText(
  th: 'เชียงใหม่ 3 วัน 2 คืน',
  en: 'Chiang Mai, 3 days',
);
const _tripDates = SampleText(th: '12 - 14 ธ.ค.', en: '12 - 14 Dec');
const _tripLabel = SampleText(
  th: 'วัดบนดอยยามเช้าท่ามกลางหมอก',
  en: 'A hilltop temple in morning mist',
);
const _productName = SampleText(th: 'ผ้าไหมทอมือ', en: 'Handwoven silk scarf');
const _productPrice = SampleText(th: '฿1,290', en: '฿1,290');
const _productLabel = SampleText(
  th: 'ผ้าพันคอไหมสีฟ้าพับวางบนโต๊ะ',
  en: 'A blue silk scarf folded on a table',
);

/// A picture over its [name] and [detail], as a listing card draws them.
Widget _card(
  BuildContext context, {
  required SampleText label,
  required SampleText name,
  required SampleText detail,
  required StratumMediaRatio ratio,
  bool portrait = false,
  double width = _boxWidth,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.xs,
  style: WidgetStyle(
    width: width,
    padding: EdgeInsets.all(context.theme.space.md),
  ),
  children: [
    StratumImage(
      image: const AssetImage(samplePicturePath),
      semanticLabel: label.of(context),
      ratio: ratio,
      portrait: portrait,
    ),
    Text(name.of(context)),
    Text(detail.of(context)),
  ],
);

Widget _foodScene(BuildContext context) => _card(
  context,
  label: _dishLabel,
  name: _dishName,
  detail: _dishPrice,
  ratio: StratumMediaRatio.r4x3,
);

Widget _travelScene(BuildContext context) => _card(
  context,
  label: _tripLabel,
  name: _tripName,
  detail: _tripDates,
  ratio: StratumMediaRatio.r16x9,
);

Widget _shopScene(BuildContext context) => _card(
  context,
  label: _productLabel,
  name: _productName,
  detail: _productPrice,
  ratio: StratumMediaRatio.r3x2,
  portrait: true,
  width: 200,
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _foodScenario, scene: _foodScene),
    ExampleScenario(name: _travelScenario, scene: _travelScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
