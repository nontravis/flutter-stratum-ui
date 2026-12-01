import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'avatar_knobs.dart';
import 'image_knobs.dart' show samplePicturePath;
import 'sample_load.dart';

part 'avatar.stories.g.dart';

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55630-41410',
  ),
  usage: '''
StratumCircleAvatar(
  name: 'Jane Cooper',
  image: NetworkImage(user.photoUrl),
  statusDotColor: ColorEnum.green,
  statusLabel: 'online',
  onPressed: () => openProfile(user),
)''',
  dos: [
    'Pass the full `name` even with a picture: the initials stand in while '
        'it loads or fails, and a screen reader reads the name.',
    'Use the circle for a person and the squared avatar for an '
        'organization, team, or bot.',
    'Give a status ring or dot its `statusLabel`, such as `online`, so the '
        'status never rests on color alone.',
    'Set `excludeSemantics` when the name already sits beside the avatar, '
        'so a screen reader reads it once.',
    'Keep pressable avatars apart, or give the row one tap target instead: '
        'the tap area is exactly the box and never grows.',
  ],
  donts: [
    'Show a photo that is content, such as a picture in a post; the image '
        'takes those.',
    'Show a count with no avatar; the counter takes that.',
    'Wrap an avatar in your own tap handler; `onPressed` brings the overlay, '
        'the focus ring, and the button role.',
  ],
  accessibility: [
    'A screen reader reads the name, the status words, and the count phrase '
        'as one image, or as one button with `onPressed`.',
    'With `onPressed` the avatar is one Tab stop; Enter and Space press it, '
        'and its focus ring follows the circle or the rounded square.',
    'The tap area is exactly the box at every size, 16 to 96 px; at the '
        'small sizes it is under the platform tap-target minimums by design.',
    'The hover and press overlay jumps under reduced motion.',
    'The initials keep their size at 200% text scale; the name reaches the '
        'screen reader in full.',
  ],
);

const meta = Meta(StratumCircleAvatar.new, argsType: AvatarKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Avatar',
  path: CatalogSection.display.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _jane = SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper');
const _acme = SampleText(th: 'บริษัท ฟ้าใส จำกัด', en: 'Acme Studio');
const _online = SampleText(th: 'ออนไลน์', en: 'online');
const _newMessages = SampleText(th: '6 ข้อความใหม่', en: '6 new messages');

/// The sample picture, which fails to load at once, so the initials show.
final _failingPicture = LoadingPicture(
  const AssetImage(samplePicturePath),
  SampleLoad.fails,
);

final _names = <Preset<String>>[
  Preset('Person', (context) => _jane.of(context)),
  Preset('Organization', (context) => _acme.of(context)),
  const Preset.none(),
];

final _initials = <Preset<String>>[
  const Preset.none(),
  Preset('Custom', (context) => 'AB'),
];

final _images = <Preset<ImageProvider>>[
  Preset('Picture', (context) => const AssetImage(samplePicturePath)),
  Preset('Fails', (context) => _failingPicture),
  const Preset.none(),
];

final _statusLabels = <Preset<String>>[
  Preset('Online', (context) => _online.of(context)),
  const Preset.none(),
];

final _badgeLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Messages', (context) => _newMessages.of(context)),
];

final _onPresseds = <Preset<VoidCallback>>[
  const Preset.none(),
  Preset('Report', (context) => reportCallback(context, 'onPressed')),
];

final _styles = <Preset<StratumChipStyle>>[
  const Preset.none(),
  Preset(
    'Dark initials',
    (context) =>
        StratumChipStyle(labelColor: context.theme.color.text.defaults.primary),
  ),
  Preset(
    'Brand box',
    (context) => StratumChipStyle(
      box: WidgetStyle(
        backgroundColor: context.theme.color.background.subtle.brand,
      ),
    ),
  ),
];

const _sizes = [
  WidgetSize.tiny,
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
  WidgetSize.extraHuge,
];

/// A fresh set of knobs: one per constructor param, in constructor order,
/// after the catalog's shape knob.
AvatarKnobsArgs _knobs() => AvatarKnobsArgs(
  name: presetKnob('name', _names),
  initials: presetKnob('initials', _initials),
  image: presetKnob('image', _images),
  color: NullableEnumArg<StratumBadgeColor>(
    null,
    values: StratumBadgeColor.values,
  ),
  size: NullableEnumArg<WidgetSize>(null, values: _sizes),
  statusRingColor: NullableEnumArg<StratumBadgeColor>(
    null,
    values: StratumBadgeColor.values,
  ),
  statusDotColor: NullableEnumArg<ColorEnum>(null, values: ColorEnum.values),
  statusLabel: presetKnob('statusLabel', _statusLabels),
  badgeLabel: presetKnob('badgeLabel', _badgeLabels),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  onPressed: presetKnob('onPressed', _onPresseds),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
AvatarKnobsArgs _fixedKnobs() => AvatarKnobsArgs.fixed(
  name: _names.first,
  initials: _initials.first,
  image: _images.first,
  statusLabel: _statusLabels.first,
  badgeLabel: _badgeLabels.first,
  onPressed: _onPresseds.first,
  customStyle: _styles.first,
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
  statusLabel: _online.of(context),
  badgeCount: 6,
  onPressed: () {},
);

/// An avatar of [shape] with the given look, pressable so a state shows.
Widget _avatar(
  AvatarShapeKnob shape, {
  required String name,
  StratumAvatarStyle style = StratumAvatarStyle.subtle,
  StratumBadgeColor? color,
  WidgetSize? size,
  ImageProvider? image,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
}) => switch (shape) {
  AvatarShapeKnob.circle => StratumCircleAvatar(
    name: name,
    style: style,
    color: color,
    size: size,
    image: image,
    state: state,
    disabled: disabled,
    onPressed: onPressed,
  ),
  AvatarShapeKnob.squared => StratumSquaredAvatar(
    name: name,
    style: style,
    color: color,
    size: size,
    image: image,
    state: state,
    disabled: disabled,
    onPressed: onPressed,
  ),
};

/// The sections of one shape: each style in every color, each style at every
/// size, then the states.
List<VariantSection> _variantSections(
  BuildContext context,
  AvatarShapeKnob shape,
) {
  final name = (shape == AvatarShapeKnob.circle ? _jane : _acme).of(context);
  return [
    for (final style in [StratumAvatarStyle.subtle, StratumAvatarStyle.filled])
      VariantSection(
        title: '${shape.name} ${style.name} color',
        cells: [
          for (final color in StratumBadgeColor.values)
            VariantCell(
              caption: color.name,
              onColor:
                  color == StratumBadgeColor.white &&
                  style == StratumAvatarStyle.subtle,
              child: _avatar(shape, name: name, style: style, color: color),
            ),
        ],
      ),
    for (final style in StratumAvatarStyle.values)
      VariantSection(
        title: '${shape.name} ${style.name} size',
        cells: [
          for (final size in _sizes)
            VariantCell(
              caption: size.name,
              child: _avatar(
                shape,
                name: name,
                style: style,
                size: size,
                image: const AssetImage(samplePicturePath),
              ),
            ),
        ],
      ),
    VariantSection(
      title: '${shape.name} state',
      cells: [
        for (final state in [
          FullWidgetState.normal,
          FullWidgetState.hovered,
          FullWidgetState.pressed,
        ])
          VariantCell(
            caption: state.name,
            child: _avatar(
              shape,
              name: name,
              size: WidgetSize.huge,
              state: state,
              onPressed: () {},
            ),
          ),
        VariantCell(
          caption: 'disabled',
          child: _avatar(
            shape,
            name: name,
            size: WidgetSize.huge,
            disabled: true,
            onPressed: () {},
          ),
        ),
      ],
    ),
  ];
}

/// The status marks at each size: a ring, a dot, and a count.
VariantSection _marksSection(BuildContext context) => VariantSection(
  title: 'status ring, dot, and count',
  cells: [
    for (final size in _sizes)
      VariantCell(
        caption: size.name,
        child: StratumCircleAvatar(
          name: _jane.of(context),
          style: StratumAvatarStyle.subtle,
          size: size,
          statusRingColor: StratumBadgeColor.brand,
          statusDotColor: ColorEnum.green,
          statusLabel: _online.of(context),
          badgeCount: 6,
        ),
      ),
  ],
);

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final shape in AvatarShapeKnob.values)
      ..._variantSections(context, shape),
    _marksSection(context),
  ],
);

/// The Playground's circle avatar, from the knobs.
StratumCircleAvatar _playgroundCircle(
  BuildContext context,
  AvatarKnobsArgs args,
) => StratumCircleAvatar(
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
  excludeSemantics: args.excludeSemantics,
  state: args.state,
  disabled: args.disabled,
  onPressed: args.onPressed.build(context),
  customStyle: args.customStyle.build(context),
);

/// The Playground's squared avatar, from the same knobs.
StratumSquaredAvatar _playgroundSquared(
  BuildContext context,
  AvatarKnobsArgs args,
) => StratumSquaredAvatar(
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
  excludeSemantics: args.excludeSemantics,
  state: args.state,
  disabled: args.disabled,
  onPressed: args.onPressed.build(context),
  customStyle: args.customStyle.build(context),
);

/// The Playground's setup: [playgroundSetup] around the circle Widgetbook's
/// builder draws, or around the squared avatar when the shape knob picks it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  AvatarKnobsArgs args,
) => playgroundSetup(context, switch (args.shape) {
  AvatarShapeKnob.circle => child,
  AvatarShapeKnob.squared => _playgroundSquared(context, args),
}, args);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: _playgroundCircle,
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
        name: _online,
        cue: const SampleText(
          th: 'จุดสถานะ และคำว่าออนไลน์ที่โปรแกรมอ่านหน้าจออ่าน',
          en: 'The status dot, and the word online a screen reader reads',
        ),
        build: (context) => StratumCircleAvatar(
          name: _jane.of(context),
          style: StratumAvatarStyle.subtle,
          size: WidgetSize.large,
          statusDotColor: ColorEnum.green,
          statusLabel: _online.of(context),
        ),
      ),
      AccessibilityState(
        name: _newMessages,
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
const _projectScenario = 'Project tool - team picked in a filter';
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

const _teamsTitle = SampleText(th: 'งานของทีม', en: 'Tasks by team');
const _teams = [
  SampleText(th: 'ทีมออกแบบ', en: 'Design team'),
  SampleText(th: 'ทีมการตลาด', en: 'Marketing team'),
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
          statusLabel: chat.isOnline ? _online.of(context) : null,
          badgeCount: chat.unread,
          onPressed: () {},
        ),
        chat.name.of(context),
        chat.last.of(context),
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
            avatar: StratumSquaredAvatar(
              name: team.of(context),
              style: StratumAvatarStyle.filled,
              color: StratumBadgeColor.fromSeed(team.en),
              size: WidgetSize.tiny,
              excludeSemantics: true,
            ),
            onRemove: () {},
          ),
      ],
    ),
  ],
);

Widget _socialScene(BuildContext context) => _card(
  context,
  children: [
    _row(
      context,
      StratumCircleAvatar(
        name: _poster.of(context),
        image: _failingPicture,
        size: WidgetSize.medium,
        excludeSemantics: true,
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
          StratumCircleAvatar(
            name: payee.of(context),
            style: StratumAvatarStyle.subtle,
            size: WidgetSize.medium,
            excludeSemantics: true,
          ),
          payee.of(context),
          '฿1,200',
        ),
    ],
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _projectScenario, scene: _projectScene),
    ExampleScenario(name: _socialScenario, scene: _socialScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
