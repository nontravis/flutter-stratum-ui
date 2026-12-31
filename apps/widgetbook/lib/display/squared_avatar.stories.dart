import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_initials.dart'
    as initials;
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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

const _projectScenario = 'Project tool - team picked in a filter';
const _chatScenario = 'Team chat - workspace switcher';
const _shopScenario = 'Food delivery - shop logo that fails to load';

/// One workspace of the switcher scene.
class _Workspace {
  const _Workspace({
    required this.name,
    required this.members,
    required this.unread,
  });

  final SampleText name;
  final SampleText members;
  final int unread;
}

const _workspaces = [
  _Workspace(
    name: SampleText(th: 'บริษัท ฟ้าใส จำกัด', en: 'Acme Studio'),
    members: SampleText(th: 'สมาชิก 12 คน', en: '12 members'),
    unread: 5,
  ),
  _Workspace(
    name: SampleText(th: 'ทีมพัฒนาแอป', en: 'App team'),
    members: SampleText(th: 'สมาชิก 4 คน', en: '4 members'),
    unread: 0,
  ),
  _Workspace(
    name: SampleText(th: 'ร้านกาแฟดอยช้าง', en: 'Doi Chang Coffee'),
    members: SampleText(th: 'สมาชิก 28 คน', en: '28 members'),
    unread: 24,
  ),
];

const _teamsTitle = SampleText(th: 'งานของทีม', en: 'Tasks by team');
const _teams = [
  SampleText(th: 'ทีมออกแบบ', en: 'Design team'),
  SampleText(th: 'ทีมการตลาด', en: 'Marketing team'),
];

/// One shop of the delivery scene; [hasLogo] picks a logo that fails to load.
class _Shop {
  const _Shop({
    required this.name,
    required this.detail,
    required this.hasLogo,
  });

  final SampleText name;
  final SampleText detail;
  final bool hasLogo;
}

const _shopsTitle = SampleText(th: 'ร้านใกล้คุณ', en: 'Shops near you');
const _shops = [
  _Shop(
    name: SampleText(th: 'ข้าวมันไก่เจ๊จิ๋ม', en: 'Jim Chicken Rice'),
    detail: SampleText(th: 'ส่งใน 25 นาที · ฿80', en: '25 min · ฿80'),
    hasLogo: true,
  ),
  _Shop(
    name: SampleText(th: 'ผลไม้บ้านสวน', en: 'Baan Suan Fruits'),
    detail: SampleText(th: 'ส่งใน 40 นาที · ฿120', en: '40 min · ฿120'),
    hasLogo: false,
  ),
];

/// A surface the scene draws its rows on.
Widget _card(BuildContext context, {required List<Widget> children}) =>
    ContainerLayout(
      style: WidgetStyle(
        backgroundColor: context.theme.color.background.defaults.surface,
        borderRadius: BorderRadius.circular(context.theme.radius.lg),
        padding: SpaceDirectional.insetAll(context.theme.space.md),
      ),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        children: children,
      ),
    );

/// One row: [leading], then [title] over [subtitle].
Widget _row(
  BuildContext context,
  Widget leading,
  String title,
  String subtitle,
) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: context.theme.space.sm,
  children: [
    leading,
    Flexible(
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          Text(
            subtitle,
            style: StratumTextStyle.body.s12.colorSecondary.build(context),
          ),
        ],
      ),
    ),
  ],
);

Widget _projectScene(BuildContext context) => _card(
  context,
  children: [
    Text(_teamsTitle.of(context)),
    WrapLayout(
      gap: 8,
      runGap: 8,
      children: [
        for (final team in _teams)
          StratumTag(
            label: team.of(context),
            lead: StratumIconContent.squareAvatar(
              initials: initials.avatarInitials(
                team.of(context),
                single: false,
              ),
              color: StratumBadgeColor.fromSeed(team.en),
            ),
            leadStyle: StratumIconStyle.filled,
            onRemove: () {},
          ),
      ],
    ),
  ],
);

Widget _chatScene(BuildContext context) => _card(
  context,
  children: [
    for (final workspace in _workspaces)
      _row(
        context,
        StratumSquaredAvatar(
          name: workspace.name.of(context),
          style: StratumAvatarStyle.filled,
          color: StratumBadgeColor.fromSeed(workspace.name.en),
          size: WidgetSize.large,
          badgeCount: workspace.unread,
          onPressed: () {},
        ),
        workspace.name.of(context),
        workspace.members.of(context),
      ),
  ],
);

Widget _shopScene(BuildContext context) => _card(
  context,
  children: [
    Text(_shopsTitle.of(context)),
    for (final shop in _shops)
      _row(
        context,
        StratumSquaredAvatar.decorative(
          name: shop.name.of(context),
          image: shop.hasLogo ? avatarFailingPicture : null,
          style: StratumAvatarStyle.subtle,
          color: StratumBadgeColor.fromSeed(shop.name.en),
          size: WidgetSize.large,
        ),
        shop.name.of(context),
        shop.detail.of(context),
      ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _projectScenario, scene: _projectScene),
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
