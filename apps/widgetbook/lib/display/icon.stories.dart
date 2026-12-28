import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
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
import 'icon_knobs.dart';

part 'icon.stories.g.dart';
part 'icon.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumIcon(
  content: StratumIconContent.icon(
    PhosphorIconsRegular.gear,
    filled: PhosphorIconsFill.gear,
  ),
  label: 'Settings',
  style: StratumIconStyle.subtle,
  size: WidgetSize.large,
);

@UsageExample.show()
Widget _decorative(BuildContext context) => StratumIcon.decorative(
  content: StratumIconContent.icon(PhosphorIconsRegular.bell),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3349-5806',
  ),
  usage: _$usage,
  dos: [
    'Pass `filled` the fill weight of the same glyph as the regular one, so a '
        'tile style draws the heavier weight.',
    'Use a single emoji, and a country code of two uppercase letters, such '
        'as `TH`.',
    'Use `StratumIcon.decorative` for a row lead whose label already sits '
        'beside it.',
  ],
  donts: [
    'Place a bare glyph next to text in a tile; place the glyph alone.',
    'Stand in for a real flag; the flags take those.',
    'Show a person or an organization on its own; the avatars take those.',
    'Make the icon the tap target; the row that holds it owns the tap.',
  ],
  accessibility: [
    'The main form reads as one image named by `label`; it has no built-in '
        'name, so the label is required.',
    'The decorative form adds no screen reader node.',
    'The glyph, the emoji, and the avatar initials are never read on their '
        'own; the label stands for them.',
    'The tile and its emoji keep their size at 200% text scale.',
    'The icon takes no tap, focus, or hover.',
  ],
);

const meta = Meta(StratumIcon.new, argsType: IconKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Icon',
  path: CatalogFolder.iconsAndLogos,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _settings = SampleText(th: 'การตั้งค่า', en: 'Settings');
const _notifications = SampleText(th: 'การแจ้งเตือน', en: 'Notifications');
const _noodles = SampleText(th: 'ก๋วยเตี๋ยว', en: 'Noodles');
const _anong = SampleText(th: 'อนงค์ ก.', en: 'Anong K.');

final _labels = <RequiredPreset<String>>[
  RequiredPreset('Settings', (context) => _settings.of(context)),
  RequiredPreset('Notifications', (context) => _notifications.of(context)),
];

/// A fresh set of knobs: one per constructor param, in constructor order, then
/// the helper knobs.
IconKnobsArgs _knobs() => IconKnobsArgs(
  label: requiredPresetKnob('label', _labels),
  size: NullableEnumArg<WidgetSize>(
    null,
    values: StratumIconMetrics.drawnSteps,
  ),
  customSize: presetKnob('customSize', iconCustomSizePresets),
  customStyle: presetKnob('customStyle', iconStylePresets),
  metrics: presetKnob('metrics', iconMetricsPresets),
  glyph: requiredPresetKnob('glyph', iconGlyphPresets),
  filledGlyph: presetKnob('filledGlyph', iconFilledGlyphPresets),
  emoji: requiredPresetKnob('emoji', iconEmojiPresets),
  initials: requiredPresetKnob('initials', iconInitialsPresets),
  image: presetKnob('image', iconImagePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
IconKnobsArgs _fixedKnobs() => IconKnobsArgs.fixed(
  label: _labels.first,
  customSize: iconCustomSizePresets.first,
  customStyle: iconStylePresets.first,
  metrics: iconMetricsPresets.first,
  glyph: iconGlyphPresets.first,
  filledGlyph: iconFilledGlyphPresets.first,
  emoji: iconEmojiPresets.first,
  initials: iconInitialsPresets.first,
  image: iconImagePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumIcon _frameChild(BuildContext context, IconKnobsArgs args) =>
    StratumIcon.decorative(
      content: StratumIconContent.icon(PhosphorIconsRegular.bell),
    );

/// The content the Playground's `content` knob picks, filled from the helper
/// knobs of that kind.
StratumIconContent _content(BuildContext context, IconKnobsArgs args) =>
    switch (args.content) {
      IconContentKind.glyph => StratumIconContent.icon(
        args.glyph.valueOf(context),
        filled: args.filledGlyph.build(context),
      ),
      IconContentKind.emoji => StratumIconContent.emoji(
        args.emoji.valueOf(context),
      ),
      IconContentKind.squareAvatar => StratumIconContent.squareAvatar(
        initials: args.initials.valueOf(context),
        image: args.image.build(context),
        color: args.avatarColor,
      ),
      IconContentKind.circleAvatar => StratumIconContent.circleAvatar(
        initials: args.initials.valueOf(context),
        image: args.image.build(context),
        color: args.avatarColor,
      ),
    };

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => args.decorative
      ? StratumIcon.decorative(
          content: _content(context, args),
          style: args.style,
          size: args.size,
          customSize: args.customSize.build(context),
          customStyle: args.customStyle.build(context),
          metrics: args.metrics.build(context),
        )
      : StratumIcon(
          content: _content(context, args),
          label: args.label.valueOf(context),
          style: args.style,
          size: args.size,
          customSize: args.customSize.build(context),
          customStyle: args.customStyle.build(context),
          metrics: args.metrics.build(context),
        ),
);

/// A tile of the given look; the label is the same on every cell.
Widget _tile(
  BuildContext context, {
  StratumIconContent? content,
  StratumIconStyle style = StratumIconStyle.subtle,
  WidgetSize size = WidgetSize.large,
  SampleText label = _notifications,
}) => StratumIcon(
  content: content ?? StratumIconContent.icon(PhosphorIconsRegular.bell),
  label: label.of(context),
  style: style,
  size: size,
);

/// The words a screen reader reads for the tile of a variant.
const _circle = SampleText(th: 'วงกลม', en: 'Circle');

/// The glyph, emoji, and initials Figma writes in its variants.
const _variantGlyph = StratumIconContent.icon(
  PhosphorIconsRegular.circle,
  filled: PhosphorIconsFill.circle,
);
const _variantEmoji = '💰';
const _variantInitials = 'BR';

/// The tile of a Figma variant.
Widget _variantTile(
  BuildContext context, {
  StratumIconContent content = _variantGlyph,
  StratumIconStyle style = StratumIconStyle.subtle,
  WidgetSize size = WidgetSize.large,
}) =>
    _tile(context, content: content, style: style, size: size, label: _circle);

/// The node id of the subtle glyph variant at each size.
const _sizeNodes = {
  WidgetSize.tiny: '4077:8221',
  WidgetSize.small: '40002403:350152',
  WidgetSize.medium: '4077:8203',
  WidgetSize.large: '4077:8211',
  WidgetSize.huge: '4077:8215',
  WidgetSize.extraHuge: '40002403:354031',
};

/// The node id of the large glyph variant at each style.
const _styleNodes = {
  StratumIconStyle.ghost: '3349:5829',
  StratumIconStyle.subtle: '4077:8211',
  StratumIconStyle.filled: '4077:11382',
};

/// Figma's name of the large subtle variant of [content] at [node].
String _contentCaption(String content, String node) =>
    '📐 size=LARGE, 🕶️ style=SUBTLE, 🏞️ content=$content · $node';

/// Figma's name of [size], such as `EXTRA_HUGE`.
String _figmaSize(WidgetSize size) =>
    size == WidgetSize.extraHuge ? 'EXTRA_HUGE' : size.name.toUpperCase();

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'size',
      cells: [
        for (final size in StratumIconMetrics.drawnSteps)
          VariantCell(
            caption:
                '📐 size=${_figmaSize(size)}, 🕶️ style=SUBTLE, '
                '🏞️ content=ICON · ${_sizeNodes[size]}',
            child: _variantTile(context, size: size),
          ),
      ],
    ),
    VariantSection(
      title: 'style',
      cells: [
        for (final style in StratumIconStyle.values)
          VariantCell(
            caption:
                '📐 size=LARGE, 🕶️ style=${style.name.toUpperCase()}, '
                '🏞️ content=ICON · ${_styleNodes[style]}',
            child: _variantTile(context, style: style),
          ),
      ],
    ),
    VariantSection(
      title: 'content',
      cells: [
        VariantCell(
          caption: _contentCaption('ICON', '4077:8211'),
          child: _variantTile(context),
        ),
        VariantCell(
          caption: _contentCaption('EMOJI', '4077:8207'),
          child: _variantTile(
            context,
            content: const StratumIconContent.emoji(_variantEmoji),
          ),
        ),
        VariantCell(
          caption: _contentCaption('SQUARE_AVATAR', '4077:8213'),
          child: _variantTile(
            context,
            content: const StratumIconContent.squareAvatar(
              initials: _variantInitials,
            ),
          ),
        ),
        VariantCell(
          caption: _contentCaption('CIRCLE_AVATAR', '40002400:41240'),
          child: _variantTile(
            context,
            content: const StratumIconContent.circleAvatar(
              initials: _variantInitials,
            ),
          ),
        ),
      ],
    ),
    VariantSection(
      title: 'avatar color',
      cells: [
        for (final color in StratumBadgeColor.values)
          VariantCell(
            caption: color == StratumBadgeColor.blue
                ? _contentCaption('SQUARE_AVATAR', '4077:8213')
                : color.name,
            child: _variantTile(
              context,
              content: StratumIconContent.squareAvatar(
                initials: _variantInitials,
                color: color,
              ),
            ),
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

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: (context) => _tile(context)),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [
    ExampleGalleryScenario(
      examples: [
        (
          caption: 'A row in settings',
          build: (context) => _tile(
            context,
            content: StratumIconContent.icon(
              PhosphorIconsRegular.bell,
              filled: PhosphorIconsFill.bell,
            ),
            size: WidgetSize.medium,
          ),
        ),
        (
          caption: 'A food category',
          build: (context) => StratumIcon(
            content: StratumIconContent.emoji('🍜'),
            label: _noodles.of(context),
            style: StratumIconStyle.subtle,
            size: WidgetSize.large,
          ),
        ),
        (
          caption: 'A person with no picture',
          build: (context) => StratumIcon(
            content: StratumIconContent.circleAvatar(initials: 'AK'),
            label: _anong.of(context),
            style: StratumIconStyle.subtle,
            size: WidgetSize.large,
          ),
        ),
      ],
    ),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
