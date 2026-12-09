import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_emoji_rating_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/emoji_rating.dart';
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
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'emoji_rating_knobs.dart';

part 'emoji_rating.stories.g.dart';
part 'emoji_rating.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumEmojiRating(score: 4);

@UsageExample.show()
Widget _collectExample(BuildContext context) => StratumEmojiRating(
  size: WidgetSize.medium,
  semanticLabel: 'How was your order?',
  onChanged: (score) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=918-12334',
  ),
  usage: _$usage,
  dos: [
    'Ask how an experience felt at the end of a flow, such as after a '
        'purchase, a support chat, or onboarding.',
    'Give an onChanged callback and a semanticLabel that names the question '
        'to collect a feeling.',
    'Use it to show the feeling a user picked earlier.',
  ],
  donts: [
    'Use it for a calculated score such as "4.1 out of 5"; that takes the '
        'Rating.',
    'Collect a feeling at the small size: its 16 px faces only show.',
    'Add a number beside the faces: the faces carry the meaning.',
  ],
  accessibility: [
    'A row that only shows reads as one phrase naming the picked feeling; '
        'semanticLabel replaces the phrase.',
    'A row that collects is a radio group named by semanticLabel, and each '
        'face reads its feeling, never the emoji name; itemLabels replaces '
        'the feelings.',
    'Tab reaches the picked face, else the first, as one stop; the arrow '
        'keys move and select, and Space selects.',
    'The focus ring shows after a key press, never after a pointer press.',
    'The picked face differs from the others by fill color, and each face '
        'differs by its shape.',
    'The fill and border crossfade jump when motion is reduced.',
  ],
);

const meta = Meta(StratumEmojiRating.new, argsType: EmojiRatingKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Emoji rating',
  path: CatalogSection.control.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma EmojiRating set draws; the row has no other step.
const _emojiSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The smallest face side, in logical px, that takes input.
const _minCollectSide = 24.0;

const _groupName = SampleText(
  th: 'ความรู้สึกต่อคำสั่งซื้อ',
  en: 'How was your order?',
);
const _itemWords = [
  SampleText(th: 'โกรธ', en: 'Angry'),
  SampleText(th: 'ไม่พอใจ', en: 'Unhappy'),
  SampleText(th: 'เฉย ๆ', en: 'Okay'),
  SampleText(th: 'พอใจ', en: 'Happy'),
  SampleText(th: 'พอใจมาก', en: 'Delighted'),
];

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _semanticLabels = <Preset<String>>[
  const Preset.none(),
  _sample(_groupName),
];
final _itemLabels = <Preset<List<String>>>[
  const Preset.none(),
  Preset(
    'Feeling words',
    (context) => [for (final word in _itemWords) word.of(context)],
  ),
];

/// A fresh set of knobs: one per constructor param but the change callback,
/// then the helper that switches it.
EmojiRatingKnobsArgs _knobs() => EmojiRatingKnobsArgs(
  score: IntArg(
    4,
    name: 'score',
    style: const SliderIntArgStyle(min: 0, max: 5, divisions: 5),
  ),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  itemLabels: presetKnob('itemLabels', _itemLabels),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _emojiSizes),
  customSize: presetKnob('customSize', emojiRatingCustomSizePresets),
  customStyle: presetKnob('customStyle', emojiRatingCustomStylePresets),
  metrics: presetKnob('metrics', emojiRatingMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
EmojiRatingKnobsArgs _fixedKnobs() => EmojiRatingKnobsArgs.fixed(
  semanticLabel: _semanticLabels.first,
  itemLabels: _itemLabels.first,
  customSize: emojiRatingCustomSizePresets.first,
  customStyle: emojiRatingCustomStylePresets.first,
  metrics: emojiRatingMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumEmojiRating _frameChild(
  BuildContext context,
  EmojiRatingKnobsArgs args,
) => const StratumEmojiRating(score: 4);

/// Keeps the face a collecting row shows, as an app does, and hands it to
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
/// when `selectable` is on and the faces are 24 px or more.
StratumEmojiRating _playgroundRating(
  BuildContext context,
  EmojiRatingKnobsArgs args, {
  required int score,
  required ValueChanged<int> onChanged,
}) {
  final metrics = args.metrics.build(context);
  final side =
      metrics?.side ??
      args.customSize.build(context) ??
      StratumRatingMetrics.sideOf(args.size ?? context.theme.defaultWidgetSize);
  final collects = args.selectable && side >= _minCollectSide;
  return StratumEmojiRating(
    score: score,
    semanticLabel:
        args.semanticLabel.build(context) ??
        (collects ? _groupName.of(context) : null),
    itemLabels: args.itemLabels.build(context),
    size: args.size,
    customSize: args.customSize.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
    onChanged: collects ? onChanged : null,
    customStyle: args.customStyle.build(context),
    metrics: metrics,
  );
}

/// The Playground's stage: a host that keeps the face the user picks until a
/// knob changes `score`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  EmojiRatingKnobsArgs args,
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

/// Every size, then every picked face, then a disabled row.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'size',
      cells: [
        for (final size in _emojiSizes)
          VariantCell(
            caption: size.name,
            child: StratumEmojiRating(score: 4, size: size),
          ),
      ],
    ),
    VariantSection(
      title: 'score',
      cells: [
        for (var score = 0; score <= 5; score++)
          VariantCell(
            caption: '$score',
            child: StratumEmojiRating(score: score, size: WidgetSize.medium),
          ),
      ],
    ),
    VariantSection(
      title: 'disabled',
      cells: [
        for (final size in _emojiSizes)
          VariantCell(
            caption: size.name,
            child: StratumEmojiRating(score: 2, size: size, disabled: true),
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
  builder: (context, score, onChanged) => StratumEmojiRating(
    score: score,
    size: WidgetSize.medium,
    semanticLabel: _groupName.of(context),
    onChanged: onChanged,
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the fill color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'เลือกแล้ว', en: 'Picked'),
    cue: const SampleText(
      th: 'รูปทรงของใบหน้าแต่ละแบบต่างกัน',
      en: 'Each face has its own shape',
    ),
    build: (context) => const StratumEmojiRating(score: 4),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => const StratumEmojiRating(score: 2, disabled: true),
  ),
];

final _faceTrigger = MotionTrigger(
  label: const SampleText(
    th: 'เปลี่ยนเป็นหน้าพอใจ',
    en: 'Change to the happy face',
  ),
  build: (context, triggered) => StratumEmojiRating(score: triggered ? 4 : 2),
);

const _tapAlternative = GestureAlternative(
  gesture: SampleText(th: 'แตะใบหน้า', en: 'Tap a face'),
  alternative: SampleText(
    th: 'กดปุ่มลูกศรเพื่อเลื่อน แล้วกดช่องว่างเพื่อเลือก',
    en: 'Press an arrow key to move, then Space to select',
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _collecting,
    motionTrigger: _faceTrigger,
    states: _contrastStates,
    gestureAlternatives: const [_tapAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _shopScenario = 'Shopping: a feedback question after checkout';
const _supportScenario = 'Support: the answer picked after a chat';
const _ordersScenario = 'Orders: a past answer in a history row';
const _onboardingScenario = 'Onboarding: a feedback question not available now';

const _checkoutQuestion = SampleText(
  th: 'ขั้นตอนชำระเงินเป็นอย่างไรบ้าง',
  en: 'How was checking out?',
);
const _chatQuestion = SampleText(
  th: 'แชทกับทีมซัพพอร์ตเป็นอย่างไรบ้าง',
  en: 'How was the chat with support?',
);
const _pastOrder = SampleText(
  th: 'คำสั่งซื้อเมื่อวันที่ 3 มี.ค.',
  en: 'Order of 3 March',
);
const _setupQuestion = SampleText(
  th: 'การตั้งค่าบัญชีเป็นอย่างไรบ้าง',
  en: 'How was setting up your account?',
);
const _setupNote = SampleText(
  th: 'ตอบได้หลังตั้งค่าเสร็จ',
  en: 'You can answer once setup is done',
);

/// A scene of a [title], an optional [note] line, and the [rating] under them.
Widget _scene(
  BuildContext context, {
  required SampleText title,
  SampleText? note,
  required Widget rating,
}) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(title.of(context)),
    ?(note == null ? null : Text(note.of(context))),
    rating,
  ],
);

Widget _shopScene(BuildContext context) => _scene(
  context,
  title: _checkoutQuestion,
  rating: _Picked(
    initial: 0,
    builder: (context, score, onChanged) => StratumEmojiRating(
      score: score,
      size: WidgetSize.large,
      semanticLabel: _checkoutQuestion.of(context),
      onChanged: onChanged,
    ),
  ),
);

Widget _supportScene(BuildContext context) => _scene(
  context,
  title: _chatQuestion,
  rating: _Picked(
    initial: 4,
    builder: (context, score, onChanged) => StratumEmojiRating(
      score: score,
      size: WidgetSize.large,
      semanticLabel: _chatQuestion.of(context),
      onChanged: onChanged,
    ),
  ),
);

Widget _ordersScene(BuildContext context) => _scene(
  context,
  title: _pastOrder,
  rating: const StratumEmojiRating(score: 2, size: WidgetSize.small),
);

Widget _onboardingScene(BuildContext context) => _scene(
  context,
  title: _setupQuestion,
  note: _setupNote,
  rating: StratumEmojiRating(
    size: WidgetSize.medium,
    semanticLabel: _setupQuestion.of(context),
    disabled: true,
    onChanged: (_) {},
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _supportScenario, scene: _supportScene),
    ExampleScenario(name: _ordersScenario, scene: _ordersScene),
    ExampleScenario(name: _onboardingScenario, scene: _onboardingScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
