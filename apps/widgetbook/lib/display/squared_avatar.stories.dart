import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show openTeam, team;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'avatar_knobs.dart';
import 'image_knobs.dart' show samplePicturePath;
import 'avatar_figma_examples.dart';
import '../kit/example_gallery.dart';

part 'squared_avatar.stories.g.dart';
part 'squared_avatar.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumSquaredAvatar(
  name: 'Acme Studio',
  image: AssetImage('assets/sample_image.png'),
  badgeCount: team.unread,
  onPressed: () => openTeam(team),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=56296-12990',
  ),
  usage: _$usage,
  dos: [
    'Pass the full `name` even with a picture: the initials stand in while '
        'it loads or fails, and a screen reader reads the name.',
    'Use the squared avatar for an organization, team, or bot; a person '
        'takes the circle avatar.',
    'Give a status ring or dot its `statusLabel`, such as `online`, so the '
        'status never rests on color alone.',
    'Use `StratumSquaredAvatar.decorative` on a plain avatar when the name '
        'already sits beside it, so a screen reader reads it once.',
    'Keep pressable avatars apart, or give the row one tap target instead: '
        'the tap area is exactly the box and never grows.',
  ],
  donts: [
    'Show a photo that is content, such as a picture in a post; the image '
        'takes those.',
    'Show a count with no avatar; the counter takes that.',
    'Make a `StratumSquaredAvatar.decorative` pressable: it takes no `onPressed`, so '
        'put the press on the control beside the name.',
    'Wrap an avatar in your own tap handler; `onPressed` brings the overlay, '
        'the focus ring, and the button role.',
  ],
  accessibility: [
    'A screen reader reads the name, the status words, and the count phrase '
        'as one image, or as one button with `onPressed`.',
    'With `onPressed` the avatar is one Tab stop; Enter and Space press it, '
        'and its focus ring follows the rounded square.',
    'The tap area is exactly the box at every size, a custom size included; '
        'a small box is under the platform tap-target minimums by design.',
    'The hover and press overlay jumps under reduced motion.',
    'The initials keep their size at 200% text scale; the name reaches the '
        'screen reader in full.',
  ],
);

const meta = Meta(StratumSquaredAvatar.new, argsType: AvatarKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Squared avatar',
  path: CatalogFolder.avatar,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _acme = SampleText(th: 'บริษัท ฟ้าใส จำกัด', en: 'Acme Studio');

final _names = <Preset<String>>[
  Preset('Organization', (context) => _acme.of(context)),
  const Preset.none(),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
AvatarKnobsArgs _knobs() => AvatarKnobsArgs(
  name: presetKnob('name', _names),
  initials: presetKnob('initials', avatarInitials),
  image: presetKnob('image', avatarImages),
  color: NullableEnumArg<StratumBadgeColor>(
    null,
    values: StratumBadgeColor.values,
  ),
  size: NullableEnumArg<WidgetSize>(null, values: avatarSizes),
  customSize: presetKnob('customSize', avatarCustomSizePresets),
  statusRingColor: NullableEnumArg<StratumBadgeColor>(
    null,
    values: StratumBadgeColor.values,
  ),
  statusDotColor: NullableEnumArg<ColorEnum>(null, values: ColorEnum.values),
  statusLabel: presetKnob('statusLabel', avatarStatusLabels),
  badgeLabel: presetKnob('badgeLabel', avatarBadgeLabels),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', avatarStyles),
  metrics: presetKnob('metrics', avatarMetricsPresets),
  counterMetrics: presetKnob('counterMetrics', avatarCounterMetricsPresets),
  imageMetrics: presetKnob('imageMetrics', avatarImageMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
AvatarKnobsArgs _fixedKnobs() => AvatarKnobsArgs.fixed(
  name: _names.first,
  initials: avatarInitials.first,
  image: avatarImages.first,
  customSize: avatarCustomSizePresets.first,
  statusLabel: avatarStatusLabels.first,
  badgeLabel: avatarBadgeLabels.first,
  customStyle: avatarStyles.first,
  metrics: avatarMetricsPresets.first,
  counterMetrics: avatarCounterMetricsPresets.first,
  imageMetrics: avatarImageMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSquaredAvatar _frameChild(BuildContext context, AvatarKnobsArgs args) =>
    const StratumSquaredAvatar(name: 'Acme Studio');

/// The avatar of an Accessibility scenario: pressable, online, with a count.
Widget _pressable(BuildContext context) => StratumSquaredAvatar(
  name: _acme.of(context),
  style: StratumAvatarStyle.subtle,
  size: WidgetSize.large,
  statusDotColor: ColorEnum.green,
  statusLabel: avatarOnline.of(context),
  badgeCount: 6,
  onPressed: () {},
);

/// A squared avatar with the given look, pressable so a state shows.
Widget _avatar(
  BuildContext context, {
  StratumAvatarStyle style = StratumAvatarStyle.subtle,
  StratumBadgeColor? color,
  WidgetSize? size,
  ImageProvider? image,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
}) => StratumSquaredAvatar(
  name: _acme.of(context),
  style: style,
  color: color,
  size: size,
  image: image,
  state: state,
  disabled: disabled,
  onPressed: onPressed,
);

/// The sections of the squared avatar: each style in every color, each style at every
/// size, then the states.
List<VariantSection> _variantSections(BuildContext context) => [
  for (final style in [StratumAvatarStyle.subtle, StratumAvatarStyle.filled])
    VariantSection(
      title: '${style.name} color',
      cells: [
        for (final color in StratumBadgeColor.values)
          VariantCell(
            caption: color.name,
            onColor:
                color == StratumBadgeColor.white &&
                style == StratumAvatarStyle.subtle,
            child: _avatar(context, style: style, color: color),
          ),
      ],
    ),
  for (final style in StratumAvatarStyle.values)
    VariantSection(
      title: '${style.name} size',
      cells: [
        for (final size in avatarSizes)
          VariantCell(
            caption: size.name,
            child: _avatar(
              context,
              style: style,
              size: size,
              image: const AssetImage(samplePicturePath),
            ),
          ),
      ],
    ),
  VariantSection(
    title: 'state',
    cells: [
      for (final state in [
        FullWidgetState.normal,
        FullWidgetState.hovered,
        FullWidgetState.pressed,
      ])
        VariantCell(
          caption: state.name,
          child: _avatar(
            context,
            size: WidgetSize.huge,
            state: state,
            onPressed: () {},
          ),
        ),
      VariantCell(
        caption: 'disabled',
        child: _avatar(
          context,
          size: WidgetSize.huge,
          disabled: true,
          onPressed: () {},
        ),
      ),
    ],
  ),
];

/// The status marks at each size: a ring, a dot, and a count.
VariantSection _marksSection(BuildContext context) => VariantSection(
  title: 'status ring, dot, and count',
  cells: [
    for (final size in avatarSizes)
      VariantCell(
        caption: size.name,
        child: StratumSquaredAvatar(
          name: _acme.of(context),
          style: StratumAvatarStyle.subtle,
          size: size,
          statusRingColor: StratumBadgeColor.brand,
          statusDotColor: ColorEnum.green,
          statusLabel: avatarOnline.of(context),
          badgeCount: 6,
        ),
      ),
  ],
);

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [..._variantSections(context), _marksSection(context)],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) {
    // A pressable avatar cannot be decorative, so a press action wins.
    if (args.decorative && !args.pressable) {
      return StratumSquaredAvatar.decorative(
        name: args.name.build(context),
        initials: args.initials.build(context),
        image: args.image.build(context),
        style: args.style,
        color: args.color,
        size: args.size,
        statusRingColor: args.statusRingColor,
        statusDotColor: args.statusDotColor,
        statusLabel: args.statusLabel.build(context),
        badgeCount: args.badgeCount,
        badgeLabel: args.badgeLabel.build(context),
        state: args.state,
        disabled: args.disabled,
        customStyle: args.customStyle.build(context),
        metrics: args.metrics.build(context),
        counterMetrics: args.counterMetrics.build(context),
        imageMetrics: args.imageMetrics.build(context),
      );
    }
    return StratumSquaredAvatar(
      name: args.name.build(context),
      initials: args.initials.build(context),
      image: args.image.build(context),
      style: args.style,
      color: args.color,
      size: args.size,
      customSize: args.customSize.build(context),
      statusRingColor: args.statusRingColor,
      statusDotColor: args.statusDotColor,
      statusLabel: args.statusLabel.build(context),
      badgeCount: args.badgeCount,
      badgeLabel: args.badgeLabel.build(context),
      state: args.state,
      disabled: args.disabled,
      onPressed: args.pressable ? reportCallback(context, 'onPressed') : null,
      customStyle: args.customStyle.build(context),
      metrics: args.metrics.build(context),
      counterMetrics: args.counterMetrics.build(context),
      imageMetrics: args.imageMetrics.build(context),
    );
  },
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _pressable,
    gestureAlternatives: const [
      GestureAlternative(
        gesture: SampleText(th: 'แตะรูปประจำทีม', en: 'Tap the avatar'),
        alternative: SampleText(
          th: 'กด Tab ไปที่รูปประจำทีม แล้วกด Enter หรือ Space',
          en: 'Tab to the avatar, then press Enter or Space',
        ),
      ),
    ],
    states: [
      AccessibilityState(
        name: avatarOnline,
        cue: const SampleText(
          th: 'จุดสถานะ และคำว่าออนไลน์ที่โปรแกรมอ่านหน้าจออ่าน',
          en: 'The status dot, and the word online a screen reader reads',
        ),
        build: (context) => StratumSquaredAvatar(
          name: _acme.of(context),
          style: StratumAvatarStyle.subtle,
          size: WidgetSize.large,
          statusDotColor: ColorEnum.green,
          statusLabel: avatarOnline.of(context),
        ),
      ),
      AccessibilityState(
        name: avatarNewMessages,
        cue: const SampleText(
          th: 'ตัวเลข 6 ในตัวนับมุมบน',
          en: 'The digit 6 in the counter at the top corner',
        ),
        build: (context) => StratumSquaredAvatar(
          name: _acme.of(context),
          style: StratumAvatarStyle.subtle,
          size: WidgetSize.large,
          badgeCount: 6,
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: squaredAvatarExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
