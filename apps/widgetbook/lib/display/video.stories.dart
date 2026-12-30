import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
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
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'image_knobs.dart';
import 'sample_load.dart';
import 'video_knobs.dart';

part 'video.stories.g.dart';
part 'video.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumVideo(
  poster: AssetImage('assets/sample_image.png'),
  semanticLabel: 'Product tour',
  ratio: StratumMediaRatio.r16x9,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=56458-7864',
  ),
  usage: _$usage,
  dos: [
    'Give every clip a name that says what it shows, and provide captions '
        'for its speech.',
    'Pass any ImageProvider as the poster: an asset, a StratumNetworkImage '
        'for a web address that keeps a copy on the device, or bytes in '
        'memory.',
  ],
  donts: [
    'Use it for a still picture; use Image instead.',
    'Expect it to play: it holds the poster only, and a player goes in its '
        'child.',
  ],
  accessibility: [
    'A screen reader reads the kind word and the name once, as an image; with '
        'a child it reads one group and then reaches the child\'s own controls.',
    'The box keeps the ratio\'s shape whether the poster loads, shows, is '
        'missing, or fails.',
  ],
);

const meta = Meta(StratumVideo.new, argsType: VideoKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Video',
  path: CatalogFolder.imageAndVideoPlaceholder,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width every story's box draws at, in px.
const _boxWidth = 240.0;

const _tourLabel = SampleText(th: 'ทัวร์ผลิตภัณฑ์', en: 'Product tour');

/// A poster that fails to load: no bytes decode to a picture.
final _brokenPoster = MemoryImage(Uint8List(0));

/// A fresh set of knobs: one per constructor param the page shows, in
/// constructor order.
VideoKnobsArgs _knobs() => VideoKnobsArgs(
  poster: presetKnob('poster', posterPresets),
  thumbHash: presetKnob('thumbHash', thumbHashPresets),
  ratio: EnumArg<StratumMediaRatio>(
    StratumMediaRatio.square,
    name: 'ratio',
    values: StratumMediaRatio.values,
  ),
  label: presetKnob('label', labelPresets),
  kindLabel: presetKnob('kindLabel', kindLabelPresets),
  removeLabel: presetKnob('removeLabel', removeLabelPresets),
  child: presetKnob('child', playerPresets),
  metrics: presetKnob('metrics', mediaMetricsPresets),
  spinnerMetrics: presetKnob('spinnerMetrics', mediaSpinnerMetricsPresets),
  customStyle: presetKnob('customStyle', imageStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
VideoKnobsArgs _fixedKnobs() => VideoKnobsArgs.fixed(
  poster: imagePresets.first,
  thumbHash: thumbHashPresets.first,
  label: labelPresets.first,
  kindLabel: kindLabelPresets.first,
  removeLabel: removeLabelPresets.first,
  child: playerPresets.first,
  metrics: mediaMetricsPresets.first,
  spinnerMetrics: mediaSpinnerMetricsPresets.first,
  customStyle: imageStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumVideo _frameChild(BuildContext context, VideoKnobsArgs args) =>
    const StratumVideo(
      poster: AssetImage(samplePicturePath),
      semanticLabel: 'Product tour',
    );

StratumVideo _clip(
  BuildContext context, {
  ImageProvider? poster = const AssetImage(samplePicturePath),
  StratumMediaRatio ratio = StratumMediaRatio.r16x9,
  bool portrait = false,
  bool loading = false,
}) => StratumVideo(
  poster: poster,
  semanticLabel: _tourLabel.of(context),
  ratio: ratio,
  portrait: portrait,
  loading: loading,
);

/// The clip the Accessibility scenarios draw, at the 16:9 ratio.
Widget _sceneClip(BuildContext context) =>
    SizedBox(width: _boxWidth, child: _clip(context));

/// The width of one clip of the Variants story, in px.
const _variantWidth = 120.0;

/// [clip] in a box of the Variants story's width.
Widget _variantBox(Widget clip) => SizedBox(width: _variantWidth, child: clip);

/// Every ratio, landscape then portrait, then the empty, failed, and loading
/// looks.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final portrait in [false, true])
      VariantSection(
        title: portrait ? 'portrait' : 'landscape',
        cells: [
          for (final ratio in StratumMediaRatio.values)
            VariantCell(
              caption: ratio.name,
              child: _variantBox(
                _clip(context, ratio: ratio, portrait: portrait),
              ),
            ),
        ],
      ),
    VariantSection(
      title: 'looks',
      cells: [
        VariantCell(
          caption: 'empty',
          child: _variantBox(_clip(context, poster: null)),
        ),
        VariantCell(
          caption: 'failed',
          child: _variantBox(_clip(context, poster: _brokenPoster)),
        ),
        VariantCell(
          caption: 'loading',
          child: _variantBox(_clip(context, poster: null, loading: true)),
        ),
        VariantCell(
          caption: 'busy',
          child: _variantBox(_clip(context, loading: true)),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumVideo(
    poster: sampleLoads.apply(args.load, args.poster.build(context)),
    semanticLabel: args.semanticLabel,
    thumbHash: args.thumbHash.build(context),
    ratio: args.ratio,
    portrait: args.portrait,
    showIcon: args.showIcon,
    label: args.label.build(context),
    kindLabel: args.kindLabel.build(context),
    loadingLook: args.loadingLook,
    loading: args.loading,
    themeMode: args.themeMode,
    onRemove: args.removable ? reportCallback(context, 'onRemove') : null,
    removeLabel: args.removeLabel.build(context),
    metrics: args.metrics.build(context),
    spinnerMetrics: args.spinnerMetrics.build(context),
    customStyle: args.customStyle.build(context),
    child: args.child.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _sceneClip),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _foodScenario = 'Food delivery: recipe clip on a menu card';
const _travelScenario = 'Travel: destination tour in a trip list';
const _shopScenario = 'E-commerce: product demo in a catalog';

const _dishName = SampleText(th: 'ข้าวมันไก่ทอด', en: 'Fried chicken rice');
const _dishDetail = SampleText(th: 'วิดีโอสูตร · 2 นาที', en: 'Recipe · 2 min');
const _dishLabel = SampleText(
  th: 'วิธีทำข้าวมันไก่ทอดทีละขั้น',
  en: 'How to cook fried chicken rice, step by step',
);
const _tripName = SampleText(
  th: 'เชียงใหม่ 3 วัน 2 คืน',
  en: 'Chiang Mai, 3 days',
);
const _tripDetail = SampleText(th: 'ทัวร์ · 4 นาที', en: 'Tour · 4 min');
const _tripLabel = SampleText(
  th: 'ทัวร์วัดบนดอยยามเช้า',
  en: 'A morning tour of a hilltop temple',
);
const _productName = SampleText(th: 'ผ้าไหมทอมือ', en: 'Handwoven silk scarf');
const _productDetail = SampleText(th: 'รีวิว · 1 นาที', en: 'Review · 1 min');
const _productLabel = SampleText(
  th: 'รีวิวผ้าพันคอไหมสีฟ้า',
  en: 'A review of the blue silk scarf',
);

/// A clip over its [name] and [detail], as a listing card draws them.
Widget _card(
  BuildContext context, {
  required SampleText label,
  required SampleText name,
  required SampleText detail,
  required StratumMediaRatio ratio,
  bool portrait = false,
  double width = _boxWidth,
}) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.xs,
    style: WidgetStyle(
      width: width,
      padding: EdgeInsets.all(context.theme.space.md),
    ),
    children: [
      StratumVideo(
        poster: const AssetImage(samplePicturePath),
        semanticLabel: label.of(context),
        ratio: ratio,
        portrait: portrait,
      ),
      Text(name.of(context)),
      Text(detail.of(context)),
    ],
  ),
);

Widget _foodScene(BuildContext context) => _card(
  context,
  label: _dishLabel,
  name: _dishName,
  detail: _dishDetail,
  ratio: StratumMediaRatio.r4x3,
);

Widget _travelScene(BuildContext context) => _card(
  context,
  label: _tripLabel,
  name: _tripName,
  detail: _tripDetail,
  ratio: StratumMediaRatio.r16x9,
);

Widget _shopScene(BuildContext context) => _card(
  context,
  label: _productLabel,
  name: _productName,
  detail: _productDetail,
  ratio: StratumMediaRatio.r3x2,
  portrait: true,
  width: 200,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _foodScenario, scene: _foodScene),
    ExampleScenario(name: _travelScenario, scene: _travelScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
