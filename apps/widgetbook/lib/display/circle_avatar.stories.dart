import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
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
import '../kit/docs/usage_stand_ins.dart' show openProfile, user;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'avatar_knobs.dart';
import 'image_knobs.dart' show samplePicturePath;

part 'circle_avatar.stories.g.dart';
part 'circle_avatar.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCircleAvatar(
  name: 'Jane Cooper',
  image: AssetImage('assets/sample_image.png'),
  statusDotColor: ColorEnum.green,
  statusLabel: 'online',
  onPressed: () => openProfile(user),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55630-41410',
  ),
  usage: _$usage,
  dos: [
    'Pass the full `name` even with a picture: the initials stand in while '
        'it loads or fails, and a screen reader reads the name.',
    'Use the circle for a person; an organization, team, or bot takes the '
        'squared avatar.',
    'Give a status ring or dot its `statusLabel`, such as `online`, so the '
        'status never rests on color alone.',
    'Use `StratumCircleAvatar.decorative` on a plain avatar when the name '
        'already sits beside it, so a screen reader reads it once.',
    'Keep pressable avatars apart, or give the row one tap target instead: '
        'the tap area is exactly the box and never grows.',
  ],
  donts: [
    'Show a photo that is content, such as a picture in a post; the image '
        'takes those.',
    'Show a count with no avatar; the counter takes that.',
    'Make a `StratumCircleAvatar.decorative` pressable: it takes no `onPressed`, so '
        'put the press on the control beside the name.',
    'Wrap an avatar in your own tap handler; `onPressed` brings the overlay, '
        'the focus ring, and the button role.',
  ],
  accessibility: [
    'A screen reader reads the name, the status words, and the count phrase '
        'as one image, or as one button with `onPressed`.',
    'With `onPressed` the avatar is one Tab stop; Enter and Space press it, '
        'and its focus ring follows the circle.',
    'The tap area is exactly the box at every size, a custom size included; '
        'a small box is under the platform tap-target minimums by design.',
    'The hover and press overlay jumps under reduced motion.',
    'The initials keep their size at 200% text scale; the name reaches the '
        'screen reader in full.',
  ],
);

const meta = Meta(StratumCircleAvatar.new, argsType: AvatarKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Circle avatar',
  path: CatalogFolder.avatar,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _jane = SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper');

final _names = <Preset<String>>[
  Preset('Person', (context) => _jane.of(context)),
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
StratumCircleAvatar _frameChild(BuildContext context, AvatarKnobsArgs args) =>
    const StratumCircleAvatar(name: 'Jane Cooper');

/// The avatar of an Accessibility scenario: pressable, online, with a count.
Widget _pressable(BuildContext context) => StratumCircleAvatar(
  name: _jane.of(context),
  style: StratumAvatarStyle.subtle,
  size: WidgetSize.large,
  statusDotColor: ColorEnum.green,
  statusLabel: avatarOnline.of(context),
  badgeCount: 6,
  onPressed: () {},
);

/// A circle avatar with the given look, pressable so a state shows.
Widget _avatar(
  BuildContext context, {
  StratumAvatarStyle style = StratumAvatarStyle.subtle,
  StratumBadgeColor? color,
  WidgetSize? size,
  ImageProvider? image,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
}) => StratumCircleAvatar(
  name: _jane.of(context),
  style: style,
  color: color,
  size: size,
  image: image,
  state: state,
  disabled: disabled,
  onPressed: onPressed,
);

/// The sections of the circle: each style in every color, each style at every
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
        child: StratumCircleAvatar(
          name: _jane.of(context),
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
      return StratumCircleAvatar.decorative(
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
    return StratumCircleAvatar(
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
        gesture: SampleText(th: 'แตะรูปโปรไฟล์', en: 'Tap the avatar'),
        alternative: SampleText(
          th: 'กด Tab ไปที่รูปโปรไฟล์ แล้วกด Enter หรือ Space',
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
        build: (context) => StratumCircleAvatar(
          name: _jane.of(context),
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
        build: (context) => StratumCircleAvatar(
          name: _jane.of(context),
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

const _chatScenario = 'Chat - conversation list';
const _socialScenario = 'Social feed - profile picture that fails to load';
const _bankScenario = 'Banking - payee list while it loads';

/// One conversation of the chat scene.
class _Chat {
  const _Chat({
    required this.name,
    required this.last,
    required this.unread,
    required this.isOnline,
  });

  final SampleText name;
  final SampleText last;
  final int unread;
  final bool isOnline;
}

const _chats = [
  _Chat(
    name: SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper'),
    last: SampleText(
      th: 'พรุ่งนี้เจอกันที่ร้านนะ',
      en: 'See you at the shop tomorrow',
    ),
    unread: 3,
    isOnline: true,
  ),
  _Chat(
    name: SampleText(th: 'วิภา รัตนากร', en: 'Wipa Rattanakorn'),
    last: SampleText(th: 'โอนแล้วนะ ฿450', en: 'Sent you ฿450'),
    unread: 0,
    isOnline: false,
  ),
  _Chat(
    name: SampleText(th: 'ธนา สุขสวัสดิ์', en: 'Thana Suksawat'),
    last: SampleText(
      th: 'ได้รับเอกสารแล้วครับ',
      en: 'Got the documents, thanks',
    ),
    unread: 12,
    isOnline: true,
  ),
];

const _poster = SampleText(th: 'มาลี ศรีสุข', en: 'Malee Srisuk');
const _postTime = SampleText(th: '5 นาทีที่แล้ว', en: '5 min ago');
const _postText = SampleText(
  th: 'ข้าวซอยร้านนี้อร่อยมาก ราคา ฿80 เท่านั้น',
  en: 'The khao soi here is great, only ฿80',
);

const _payeesTitle = SampleText(th: 'ผู้รับเงินล่าสุด', en: 'Recent payees');
const _payees = [
  SampleText(th: 'ค่าไฟฟ้า', en: 'Electricity bill'),
  SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper'),
  SampleText(th: 'ร้านกาแฟดอยช้าง', en: 'Doi Chang Coffee'),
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

Widget _chatScene(BuildContext context) => _card(
  context,
  children: [
    for (final chat in _chats)
      _row(
        context,
        StratumCircleAvatar(
          name: chat.name.of(context),
          style: StratumAvatarStyle.subtle,
          color: StratumBadgeColor.fromSeed(chat.name.en),
          size: WidgetSize.large,
          statusDotColor: chat.isOnline ? ColorEnum.green : null,
          statusLabel: chat.isOnline ? avatarOnline.of(context) : null,
          badgeCount: chat.unread,
          onPressed: () {},
        ),
        chat.name.of(context),
        chat.last.of(context),
      ),
  ],
);

Widget _socialScene(BuildContext context) => _card(
  context,
  children: [
    _row(
      context,
      StratumCircleAvatar.decorative(
        name: _poster.of(context),
        image: avatarFailingPicture,
        size: WidgetSize.medium,
      ),
      _poster.of(context),
      _postTime.of(context),
    ),
    Text(_postText.of(context)),
  ],
);

Widget _bankScene(BuildContext context) => StratumSkeleton(
  child: _card(
    context,
    children: [
      Text(_payeesTitle.of(context)),
      for (final payee in _payees)
        _row(
          context,
          StratumCircleAvatar.decorative(
            name: payee.of(context),
            style: StratumAvatarStyle.subtle,
            size: WidgetSize.medium,
          ),
          payee.of(context),
          '฿1,200',
        ),
    ],
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _socialScenario, scene: _socialScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
