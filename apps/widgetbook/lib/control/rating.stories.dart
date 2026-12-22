import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_style.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating.dart';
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
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'rating_knobs.dart';

part 'rating.stories.g.dart';
part 'rating.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    const StratumRating(score: 4, label: '4.1');

@UsageExample.show()
Widget _collectExample(BuildContext context) => StratumRating(
  size: WidgetSize.medium,
  semanticLabel: 'Rate this recipe',
  onChanged: (score) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=918-12334',
  ),
  usage: _$usage,
  dos: [
    'Show the real value with one decimal in label, such as "4.1".',
    'Give an onChanged callback and a semanticLabel to collect a score from '
        '1 to 5, such as in a review form.',
    'Use the medium or large size to collect a score.',
  ],
  donts: [
    'Pass a placeholder label such as "0.0": it reads as a real score.',
    'Collect a score at the small size: its boxes are under 24 px high, so '
        'they only show.',
    'Use it to collect a feeling in a survey; that takes the EmojiRating.',
  ],
  accessibility: [
    'A row that only shows reads as one phrase, "Rated 4.1 out of 5", and no '
        'symbol reads alone; semanticLabel replaces the phrase.',
    'A row that collects is one slider named by semanticLabel; its value '
        'reads as the score, and a screen reader raises or lowers it by one.',
    'Tab reaches the row as one stop; the arrow keys raise and lower the '
        'score by one without wrapping, and Space selects nothing.',
    'The focus ring shows after a key press, never after a pointer press.',
    'The selected and unselected symbols differ by fill color; the number '
        'beside them and the one phrase carry the score as well.',
    'The label grows with the text scale and the symbols keep their size.',
    'The fill and border crossfade jump when motion is reduced.',
  ],
);

const meta = Meta(StratumRating.new, argsType: RatingKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Rating',
  path: CatalogFolder.rating,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma Rating set draws; the row has no other step.
const _ratingSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The smallest height of a symbol box, in logical px, that takes input.
const _minCollectSide = 24.0;

const _groupName = SampleText(th: 'คะแนนสินค้า', en: 'Product rating');
const _itemWords = [
  SampleText(th: 'แย่มาก', en: 'Very poor'),
  SampleText(th: 'แย่', en: 'Poor'),
  SampleText(th: 'พอใช้', en: 'Fair'),
  SampleText(th: 'ดี', en: 'Good'),
  SampleText(th: 'ดีเยี่ยม', en: 'Excellent'),
];

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _labels = <Preset<String>>[
  Preset('4.1', (context) => '4.1'),
  const Preset.none(),
  Preset('3.0', (context) => '3.0'),
];
final _semanticLabels = <Preset<String>>[
  const Preset.none(),
  _sample(_groupName),
];
final _itemLabels = <Preset<List<String>>>[
  const Preset.none(),
  Preset(
    'Quality words',
    (context) => [for (final word in _itemWords) word.of(context)],
  ),
];

/// A fresh set of knobs: one per constructor param but the change callback,
/// then the helper that switches it.
RatingKnobsArgs _knobs() => RatingKnobsArgs(
  score: IntArg(
    4,
    name: 'score',
    style: const SliderIntArgStyle(min: 0, max: 5, divisions: 5),
  ),
  label: presetKnob('label', _labels),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  itemLabels: presetKnob('itemLabels', _itemLabels),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _ratingSizes),
  customSize: presetKnob('customSize', ratingCustomSizePresets),
  customStyle: presetKnob('customStyle', ratingCustomStylePresets),
  metrics: presetKnob('metrics', ratingMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
RatingKnobsArgs _fixedKnobs() => RatingKnobsArgs.fixed(
  label: _labels.first,
  semanticLabel: _semanticLabels.first,
  itemLabels: _itemLabels.first,
  customSize: ratingCustomSizePresets.first,
  customStyle: ratingCustomStylePresets.first,
  metrics: ratingMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRating _frameChild(BuildContext context, RatingKnobsArgs args) =>
    const StratumRating(score: 4, label: '4.1');

/// Keeps the score a collecting row shows, as an app does, and hands it to
/// [builder]; a changed [initial] replaces the score.
class _Picked extends StatefulWidget {
  const _Picked({required this.initial, required this.builder});

  final int initial;
  final Widget Function(
    BuildContext context,
    int score,
    ValueChanged<int> onChanged,
  )
  builder;

  @override
  State<_Picked> createState() => _PickedState();
}

class _PickedState extends State<_Picked> {
  late int _score = widget.initial;

  @override
  void didUpdateWidget(_Picked oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initial != oldWidget.initial) _score = widget.initial;
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _score, (next) => setState(() => _score = next));
}

/// The Playground's row for the knobs in [args], at [score]; it collects only
/// when `selectable` is on and the symbol box is 24 px or more high.
StratumRating _playgroundRating(
  BuildContext context,
  RatingKnobsArgs args, {
  required int score,
  required ValueChanged<int> onChanged,
}) {
  final metrics = args.metrics.build(context);
  final side =
      args.customSize.build(context) ??
      metrics?.side ??
      StratumRatingMetrics.sideOf(args.size ?? context.theme.defaultWidgetSize);
  final collects = args.selectable && side >= _minCollectSide;
  return StratumRating(
    score: score,
    label: args.label.build(context),
    semanticLabel:
        args.semanticLabel.build(context) ??
        (collects ? _groupName.of(context) : null),
    itemLabels: args.itemLabels.build(context),
    style: args.style,
    size: args.size,
    customSize: args.customSize.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
    onChanged: collects ? onChanged : null,
    customStyle: args.customStyle.build(context),
    metrics: metrics,
  );
}

/// The Playground's stage: a host that keeps the score the user picks until a
/// knob changes `score`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  RatingKnobsArgs args,
) => playgroundSetup(
  context,
  _Picked(
    initial: args.score,
    builder: (context, score, onChanged) {
      final report = reportValue<int>(context, 'onChanged');
      return _playgroundRating(
        context,
        args,
        score: score,
        onChanged: (next) {
          onChanged(next);
          report(next);
        },
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) =>
      _playgroundRating(context, args, score: args.score, onChanged: (_) {}),
);

/// A row of [style] at [size] showing a score of 3.
Widget _shown(
  StratumRatingStyle style,
  WidgetSize size, {
  bool disabled = false,
}) => StratumRating(
  score: 3,
  label: '3.0',
  style: style,
  size: size,
  disabled: disabled,
);

/// Every style at every size, one section per style, then a disabled section.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumRatingStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          for (final size in _ratingSizes)
            VariantCell(caption: size.name, child: _shown(style, size)),
        ],
      ),
    VariantSection(
      title: 'disabled',
      cells: [
        for (final size in _ratingSizes)
          VariantCell(
            caption: size.name,
            child: _shown(StratumRatingStyle.star, size, disabled: true),
          ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

/// The row at its defaults that collects, the Accessibility scenarios'
/// component.
Widget _collecting(BuildContext context) => _Picked(
  initial: 4,
  builder: (context, score, onChanged) => StratumRating(
    score: score,
    label: '4.1',
    size: WidgetSize.medium,
    semanticLabel: _groupName.of(context),
    onChanged: onChanged,
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the fill color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'แสดงคะแนน', en: 'Shown score'),
    cue: const SampleText(
      th: 'ตัวเลข 4.1 ข้างสัญลักษณ์',
      en: 'The number 4.1 beside the symbols',
    ),
    build: (context) => const StratumRating(score: 4, label: '4.1'),
  ),
  AccessibilityState(
    name: const SampleText(th: 'แบบจุด', en: 'Dot style'),
    cue: const SampleText(
      th: 'ตัวเลข 3.0 ข้างจุด',
      en: 'The number 3.0 beside the dots',
    ),
    build: (context) => const StratumRating(
      score: 3,
      label: '3.0',
      style: StratumRatingStyle.dot,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) =>
        const StratumRating(score: 2, label: '2.0', disabled: true),
  ),
];

final _scoreTrigger = MotionTrigger(
  label: const SampleText(
    th: 'เปลี่ยนคะแนนเป็น 4',
    en: 'Change the score to 4',
  ),
  build: (context, triggered) =>
      StratumRating(score: triggered ? 4 : 2, label: triggered ? '4.0' : '2.0'),
);

const _tapAlternative = GestureAlternative(
  gesture: SampleText(th: 'แตะสัญลักษณ์', en: 'Tap a symbol'),
  alternative: SampleText(
    th: 'กดปุ่มลูกศรเพื่อเพิ่มหรือลดคะแนนทีละหนึ่ง',
    en: 'Press an arrow key to raise or lower the score by one',
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _collecting,
    motionTrigger: _scoreTrigger,
    states: _contrastStates,
    gestureAlternatives: const [_tapAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _starScore = SampleText(th: '4.1', en: '4.1');
const _dotScore = SampleText(th: '4.9', en: '4.9');
const _heartScore = SampleText(th: '2.1', en: '2.1');

/// The three Figma examples, in Figma order.
final List<GalleryExample> _figmaExamples = [
  (
    caption: "A product's review average",
    build: (context) => StratumRating(
      score: 4,
      label: _starScore.of(context),
      size: WidgetSize.large,
    ),
  ),
  (
    caption: 'A step-like score with no symbol meaning',
    build: (context) => StratumRating(
      score: 5,
      label: _dotScore.of(context),
      style: StratumRatingStyle.dot,
      size: WidgetSize.large,
    ),
  ),
  (
    caption: 'A favorites score',
    build: (context) => StratumRating(
      score: 2,
      label: _heartScore.of(context),
      style: StratumRatingStyle.heart,
      size: WidgetSize.large,
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
