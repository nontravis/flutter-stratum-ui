import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
const _security = SampleText(th: 'ความปลอดภัย', en: 'Security');
const _cards = SampleText(th: 'บัตร', en: 'Cards');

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
}) => StratumIcon(
  content: content ?? StratumIconContent.icon(PhosphorIconsRegular.bell),
  label: _notifications.of(context),
  style: style,
  size: size,
);

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'size',
      cells: [
        for (final size in StratumIconMetrics.drawnSteps)
          VariantCell(
            caption: size.name,
            child: _tile(context, size: size),
          ),
      ],
    ),
    VariantSection(
      title: 'style',
      cells: [
        for (final style in StratumIconStyle.values)
          VariantCell(
            caption: style.name,
            child: _tile(
              context,
              style: style,
              content: StratumIconContent.icon(
                PhosphorIconsRegular.bell,
                filled: PhosphorIconsFill.bell,
              ),
            ),
          ),
      ],
    ),
    VariantSection(
      title: 'content',
      cells: [
        VariantCell(caption: 'glyph', child: _tile(context)),
        VariantCell(
          caption: 'emoji',
          child: _tile(context, content: StratumIconContent.emoji('🎉')),
        ),
        VariantCell(
          caption: 'square avatar',
          child: _tile(
            context,
            content: StratumIconContent.squareAvatar(initials: 'TH'),
          ),
        ),
        VariantCell(
          caption: 'circle avatar',
          child: _tile(
            context,
            content: StratumIconContent.circleAvatar(initials: 'TH'),
          ),
        ),
      ],
    ),
    VariantSection(
      title: 'avatar color',
      cells: [
        for (final color in StratumBadgeColor.values)
          VariantCell(
            caption: color.name,
            child: _tile(
              context,
              content: StratumIconContent.squareAvatar(
                initials: 'TH',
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

const _bankingScenario = 'Banking - settings categories';
const _deliveryScenario = 'Food delivery - featured action tile';
const _travelScenario = 'Travel - country stand-ins';
const _chatScenario = 'Chat - conversation menu';
const _eventScenario = 'Events - guest list marked by an emoji';

const _orderAgain = SampleText(th: 'สั่งซ้ำ', en: 'Order again');
const _lastOrder = SampleText(
  th: 'ข้าวมันไก่ 2 ชุด ฿120',
  en: '2 chicken rice sets ฿120',
);
const _thailand = SampleText(th: 'ประเทศไทย', en: 'Thailand');
const _japan = SampleText(th: 'ญี่ปุ่น', en: 'Japan');
const _brazil = SampleText(th: 'บราซิล', en: 'Brazil');
const _mute = SampleText(th: 'ปิดเสียงการแจ้งเตือน', en: 'Mute notifications');
const _pin = SampleText(th: 'ปักหมุดแชต', en: 'Pin chat');
const _search = SampleText(th: 'ค้นหาในแชต', en: 'Search in chat');
const _birthday = SampleText(th: 'งานวันเกิดคุณฝน', en: "Fon's birthday");
const _launch = SampleText(th: 'เปิดตัวแอปใหม่', en: 'App launch');
const _guests = SampleText(th: 'ผู้ร่วมงาน 24 คน', en: '24 guests');
const _categoryOf = SampleText(th: 'หมวด', en: 'Category');
const _reorderShortcut = SampleText(
  th: 'ทางลัดสั่งอาหารซ้ำ',
  en: 'Reorder shortcut',
);
const _countryCode = SampleText(th: 'รหัสประเทศ', en: 'Country code');
const _celebration = SampleText(th: 'งานฉลอง', en: 'Celebration');
const _productLaunch = SampleText(th: 'การเปิดตัว', en: 'Launch');

/// A surface the scene draws its rows on.
Widget _card(BuildContext context, {required List<Widget> children}) =>
    ContainerLayout(
      style: WidgetStyle(
        backgroundColor: context.theme.color.background.defaults.surface,
        borderRadius: BorderRadius.circular(context.theme.radius.lg),
        padding: SpaceDirectional.insetAll(context.theme.space.md),
      ),
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        children: children,
      ),
    );

/// An icon and the text beside it.
Widget _row(BuildContext context, Widget icon, SampleText text) => RowLayout(
  gap: context.theme.space.sm,
  crossAxisAlignment: CrossAxisAlignment.center,
  children: [
    icon,
    Flexible(child: Text(text.of(context))),
  ],
);

/// A settings tile with its name under it.
Widget _category(BuildContext context, IconData glyph, SampleText name) =>
    ColumnLayout(
      gap: 4,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        StratumIcon(
          content: StratumIconContent.icon(glyph),
          label: '${_categoryOf.of(context)} ${name.of(context)}',
          style: StratumIconStyle.subtle,
          size: WidgetSize.large,
        ),
        Text(name.of(context)),
      ],
    );

Widget _bankingScene(BuildContext context) => _card(
  context,
  children: [
    Text(_settings.of(context)),
    WrapLayout(
      gap: 16,
      runGap: 12,
      children: [
        _category(context, PhosphorIconsRegular.bell, _notifications),
        _category(context, PhosphorIconsRegular.lock, _security),
        _category(context, PhosphorIconsRegular.creditCard, _cards),
      ],
    ),
  ],
);

Widget _deliveryScene(BuildContext context) => _card(
  context,
  children: [
    _row(
      context,
      StratumIcon(
        content: StratumIconContent.icon(PhosphorIconsRegular.arrowsClockwise),
        label: _reorderShortcut.of(context),
        style: StratumIconStyle.filled,
        size: WidgetSize.huge,
      ),
      _orderAgain,
    ),
    Text(_lastOrder.of(context)),
  ],
);

Widget _travelScene(BuildContext context) => _card(
  context,
  children: [
    for (final (code, name) in const [
      ('TH', _thailand),
      ('JP', _japan),
      ('BR', _brazil),
    ])
      _row(
        context,
        StratumIcon(
          content: StratumIconContent.squareAvatar(initials: code),
          label: '${_countryCode.of(context)} $code',
          style: StratumIconStyle.subtle,
          size: WidgetSize.medium,
        ),
        name,
      ),
  ],
);

Widget _chatScene(BuildContext context) => _card(
  context,
  children: [
    for (final (glyph, text) in [
      (PhosphorIconsRegular.bellSlash, _mute),
      (PhosphorIconsRegular.pushPin, _pin),
      (PhosphorIconsRegular.chatCircle, _search),
    ])
      _row(
        context,
        StratumIcon.decorative(
          content: StratumIconContent.icon(glyph),
          size: WidgetSize.medium,
        ),
        text,
      ),
  ],
);

Widget _eventScene(BuildContext context) => _card(
  context,
  children: [
    for (final (emoji, kind, text) in const [
      ('🎉', _celebration, _birthday),
      ('🚀', _productLaunch, _launch),
    ])
      _row(
        context,
        StratumIcon(
          content: StratumIconContent.emoji(emoji),
          label: kind.of(context),
          size: WidgetSize.small,
        ),
        text,
      ),
    Text(_guests.of(context)),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _bankingScenario, scene: _bankingScene),
    ExampleScenario(name: _deliveryScenario, scene: _deliveryScene),
    ExampleScenario(name: _travelScenario, scene: _travelScene),
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _eventScenario, scene: _eventScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
