import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/emoji_button/emoji_button.dart';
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
import 'emoji_button_knobs.dart';

part 'emoji_button.stories.g.dart';
part 'emoji_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumEmojiButton(
  emoji: '👍',
  semanticLabel: 'React with thumbs up',
  onPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3266-16560',
  ),
  usage: _$usage,
  dos: [
    'Name the reaction, such as "React with thumbs up": the emoji is hidden '
        'from a screen reader, so the name is all it hears.',
    'Use one emoji that carries the whole action, as in a reaction row.',
  ],
  donts: [
    'Use it for a standard action such as edit or share; that takes the '
        'IconButton.',
    'Use it when the action needs a text label; that takes the Button.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one button '
        'node, with its enabled, disabled, and focused states; the emoji adds '
        'no node.',
    'A pointer rest, keyboard focus, or a long press shows the name as a '
        'tooltip, even while disabled or loading.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button.',
    'The target grows to the platform minimum around the drawn size, and '
        'the emoji keeps its side at any text scale.',
    'While loading, the button keeps its place, size, and Tab stop but runs '
        'nothing on a tap, Enter, or Space; a screen reader reads the name, '
        'then the loading label, or the percent once progress shows.',
    'The hover and press change jumps when motion is reduced, and the '
        'spinner stops on a still frame.',
  ],
);

const meta = Meta(StratumEmojiButton.new, argsType: EmojiButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Emoji button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The styles the Figma EmojiButton set draws.
const _emojiStyles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

/// The sizes the Figma EmojiButton set draws; the button has no other step.
const _emojiSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

const _savingLabel = SampleText(th: 'กำลังส่ง', en: 'Sending');
const _thumbsUpLabel = SampleText(th: 'กดถูกใจ', en: 'React with thumbs up');
const _heartLabel = SampleText(th: 'ส่งหัวใจ', en: 'React with heart');
const _laughLabel = SampleText(th: 'หัวเราะ', en: 'React with laughing');
const _clapLabel = SampleText(th: 'ปรบมือ', en: 'React with clapping');
const _tipLabel = SampleText(th: 'ให้ทิป', en: 'Send a tip');
const _giftLabel = SampleText(th: 'ส่งของขวัญ', en: 'Send a gift');
final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sending', (context) => _savingLabel.of(context)),
];

const _tooltipDetail = SampleText(th: 'กดถูกใจโพสต์นี้', en: 'Like this post');

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

final _customStyles = <Preset<StratumIconButtonCustomStyle>>[
  const Preset.none(),
  Preset(
    'Larger',
    (context) => const StratumIconButtonCustomStyle(side: 64, glyphSide: 32),
  ),
  Preset(
    'Square corners',
    (context) =>
        const StratumIconButtonCustomStyle(borderRadius: BorderRadius.zero),
  ),
  Preset(
    'Brand colors',
    (context) => StratumIconButtonCustomStyle(
      background: context.theme.color.background.subtle.brand,
      foreground: context.theme.color.icon.color.brand,
      borderColor: context.theme.color.border.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
EmojiButtonKnobsArgs _knobs() => EmojiButtonKnobsArgs(
  style: EnumArg<StratumButtonStyle>(
    StratumButtonStyle.outline,
    name: 'style',
    values: _emojiStyles,
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _emojiSizes),
  customSize: presetKnob('customSize', emojiButtonCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  progress: NullableDoubleArg(
    null,
    name: 'progress',
    style: const SliderDoubleArgStyle(min: 0, max: 1, divisions: 100),
  ),
  tooltip: presetKnob('tooltip', _tooltips),
  customStyle: presetKnob('customStyle', _customStyles),
  metrics: presetKnob('metrics', emojiButtonMetricsPresets),
  spinnerMetrics: presetKnob(
    'spinnerMetrics',
    emojiButtonSpinnerMetricsPresets,
  ),
  progressBarMetrics: presetKnob(
    'progressBarMetrics',
    emojiButtonBarMetricsPresets,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
EmojiButtonKnobsArgs _fixedKnobs() => EmojiButtonKnobsArgs.fixed(
  customSize: emojiButtonCustomSizePresets.first,
  loadingLabel: _loadingLabels.first,
  tooltip: _tooltips.first,
  customStyle: _customStyles.first,
  metrics: emojiButtonMetricsPresets.first,
  spinnerMetrics: emojiButtonSpinnerMetricsPresets.first,
  progressBarMetrics: emojiButtonBarMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumEmojiButton _frameChild(
  BuildContext context,
  EmojiButtonKnobsArgs args,
) => const StratumEmojiButton(
  emoji: '👍',
  semanticLabel: 'React with thumbs up',
);

/// The button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumEmojiButton(
  emoji: '👍',
  semanticLabel: _thumbsUpLabel.of(context),
  onPressed: () {},
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumEmojiButton(
      emoji: '👍',
      semanticLabel: _thumbsUpLabel.of(context),
      disabled: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนอีโมจิ',
      en: 'The spinner shape in place of the emoji',
    ),
    build: (context) => StratumEmojiButton(
      emoji: '👍',
      semanticLabel: _thumbsUpLabel.of(context),
      loading: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ความคืบหน้า', en: 'Progress'),
    cue: const SampleText(th: 'ความยาวของแถบ 40%', en: 'The bar filled to 40%'),
    build: (context) => StratumEmojiButton(
      emoji: '👍',
      semanticLabel: _thumbsUpLabel.of(context),
      loading: true,
      progress: 0.4,
      onPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'วางตัวชี้บนปุ่ม',
    en: 'Rest the pointer on the button',
  ),
  build: (context, triggered) => StratumEmojiButton(
    emoji: '👍',
    semanticLabel: _thumbsUpLabel.of(context),
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// The states one Variants row draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  bool disabled,
  bool loading,
  double? progress,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    disabled: false,
    loading: false,
    progress: null,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    disabled: false,
    loading: false,
    progress: null,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    disabled: false,
    loading: false,
    progress: null,
  ),
  (
    name: 'loading',
    state: FullWidgetState.normal,
    disabled: false,
    loading: true,
    progress: null,
  ),
  (
    name: 'progress',
    state: FullWidgetState.normal,
    disabled: false,
    loading: true,
    progress: 0.4,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    disabled: true,
    loading: false,
    progress: null,
  ),
];

/// Every style at every size and state, one section per style and state.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in _emojiStyles)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _emojiSizes)
              VariantCell(
                caption: size.name,
                child: StratumEmojiButton(
                  emoji: '💰',
                  semanticLabel: _tipLabel.of(context),
                  style: style,
                  size: size,
                  state: variant.state,
                  disabled: variant.disabled,
                  loading: variant.loading,
                  progress: variant.progress,
                  onPressed: () {},
                ),
              ),
          ],
        ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumEmojiButton(
    emoji: args.emoji,
    semanticLabel: args.semanticLabel,
    style: args.style,
    size: args.size,
    customSize: args.customSize.build(context),
    state: args.state,
    disabled: args.disabled,
    loading: args.loading,
    loadingLabel: args.loadingLabel.build(context),
    progress: args.progress,
    tooltip: args.tooltip.build(context),
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
    spinnerMetrics: args.spinnerMetrics.build(context),
    progressBarMetrics: args.progressBarMetrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _button,
    motionTrigger: _hoverTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _chatScenario = 'Chat - reacting to a message';
const _feedScenario = 'Social - reacting to a post';
const _streamScenario = 'Live stream - tipping the host';

const _message = SampleText(
  th: 'ประชุมพรุ่งนี้เลื่อนเป็นบ่ายสองโมงนะ',
  en: 'Tomorrow’s meeting moved to 2 pm',
);
const _post = SampleText(
  th: 'วันนี้ไปเดินเล่นริมแม่น้ำ อากาศดีมาก',
  en: 'Took a walk by the river today, lovely weather',
);
const _host = SampleText(th: 'ช่องสดของมะลิ', en: 'Mali’s live channel');

StratumEmojiButton _reaction(
  BuildContext context, {
  required String emoji,
  required SampleText label,
  StratumButtonStyle style = StratumButtonStyle.outline,
  WidgetSize size = WidgetSize.medium,
}) => StratumEmojiButton(
  emoji: emoji,
  semanticLabel: label.of(context),
  style: style,
  size: size,
  onPressed: () {},
);

Widget _chatScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_message.of(context)),
    RowLayout(
      gap: context.theme.space.xs,
      children: [
        _reaction(
          context,
          emoji: '👍',
          label: _thumbsUpLabel,
          style: StratumButtonStyle.ghost,
          size: WidgetSize.small,
        ),
        _reaction(
          context,
          emoji: '❤️',
          label: _heartLabel,
          style: StratumButtonStyle.ghost,
          size: WidgetSize.small,
        ),
        _reaction(
          context,
          emoji: '😂',
          label: _laughLabel,
          style: StratumButtonStyle.ghost,
          size: WidgetSize.small,
        ),
      ],
    ),
  ],
);

Widget _feedScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_post.of(context)),
    RowLayout(
      gap: context.theme.space.xs,
      children: [
        _reaction(context, emoji: '👍', label: _thumbsUpLabel),
        _reaction(context, emoji: '❤️', label: _heartLabel),
        _reaction(context, emoji: '👏', label: _clapLabel),
      ],
    ),
  ],
);

Widget _streamScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_host.of(context)),
    RowLayout(
      gap: context.theme.space.xs,
      children: [
        _reaction(
          context,
          emoji: '💰',
          label: _tipLabel,
          style: StratumButtonStyle.shaded,
          size: WidgetSize.large,
        ),
        StratumEmojiButton(
          emoji: '🎁',
          semanticLabel: _giftLabel.of(context),
          style: StratumButtonStyle.shaded,
          size: WidgetSize.large,
          loading: true,
          progress: 0.6,
          onPressed: () {},
        ),
      ],
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _feedScenario, scene: _feedScene),
    ExampleScenario(name: _streamScenario, scene: _streamScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
