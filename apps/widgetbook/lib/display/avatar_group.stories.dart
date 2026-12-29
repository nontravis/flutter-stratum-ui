import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_member.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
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
import '../kit/docs/usage_stand_ins.dart' show openTeam, team;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'avatar_group_knobs.dart';

part 'avatar_group.stories.g.dart';
part 'avatar_group.stories.usage.g.dart';

@UsageExample.show()
Widget _assignees(BuildContext context) => StratumAvatarGroup(
  members: [
    StratumAvatarGroupMember(name: 'Jane Cooper'),
    StratumAvatarGroupMember(name: 'Wipa Rattanakorn'),
    StratumAvatarGroupMember(name: 'Thana Suksawat'),
  ],
  total: 12,
  size: WidgetSize.small,
  label: '12 assignees',
  onPressed: () => openTeam(team),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55637-38897',
  ),
  usage: _$usage,
  dos: [
    'Pass `total` when the group holds more people than you load: the '
        'overflow button counts the rest.',
    'Pass `label` with the context, such as `5 assignees`, so a screen '
        'reader names what the group is.',
    'Give `onPressed` the full list of people, so every name stays reachable '
        'from the overflow button.',
    'Leave `maxAvatars` unset to fill the parent\'s width, or set it low in a '
        'dense row; the row also cuts by its parent\'s width and counts every '
        'hidden person.',
  ],
  donts: [
    'Show one person; use a circle avatar.',
    'Use the group where the viewer must scan each person by name or rank.',
    'Hide the overflow button when the count matters; `showOverflow: false` '
        'still reads the count to a screen reader, but draws none.',
    'Put your own tap handler around the group; `onPressed` brings the '
        'button role and focus ring.',
  ],
  accessibility: [
    'The group reads as one node named by `label`, else `{n} people`.',
    'Each shown avatar reads its member\'s name; the overflow button reads '
        '`overflowLabel`, else `Show {n} more people`.',
    "Where a member's own tap area would fall under 24 px, as at extra tiny, "
        'tiny, and small, a group `onPressed` makes the whole row one button, '
        'one Tab stop; elsewhere the overflow button and each member with an '
        '`onPressed` take Tab.',
    'The overflow button and the one-button row keep a tap area of at least '
        '24 × 24 px.',
    'A disabled group takes no press and no focus, and reads each avatar as '
        'disabled.',
  ],
);

const meta = Meta(StratumAvatarGroup.new, argsType: AvatarGroupKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Avatar group',
  path: CatalogSection.display.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
AvatarGroupKnobsArgs _knobs() => AvatarGroupKnobsArgs(
  members: requiredPresetKnob('members', avatarGroupMemberPresets),
  total: presetKnob('total', avatarGroupTotalPresets),
  maxAvatars: presetKnob('maxAvatars', avatarGroupMaxAvatarsPresets),
  size: NullableEnumArg<WidgetSize>(null, values: avatarGroupSizes),
  label: presetKnob('label', avatarGroupLabelPresets),
  overflowLabel: presetKnob('overflowLabel', avatarGroupOverflowLabelPresets),
  customWidth: presetKnob('customWidth', avatarGroupCustomWidthPresets),
  customHeight: presetKnob('customHeight', avatarGroupCustomHeightPresets),
  customStyle: presetKnob('customStyle', avatarGroupStylePresets),
  metrics: presetKnob('metrics', avatarGroupMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
AvatarGroupKnobsArgs _fixedKnobs() => AvatarGroupKnobsArgs.fixed(
  members: avatarGroupMemberPresets.first,
  total: avatarGroupTotalPresets.first,
  maxAvatars: avatarGroupMaxAvatarsPresets.first,
  label: avatarGroupLabelPresets.first,
  overflowLabel: avatarGroupOverflowLabelPresets.first,
  customWidth: avatarGroupCustomWidthPresets.first,
  customHeight: avatarGroupCustomHeightPresets.first,
  customStyle: avatarGroupStylePresets.first,
  metrics: avatarGroupMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumAvatarGroup _frameChild(
  BuildContext context,
  AvatarGroupKnobsArgs args,
) => const StratumAvatarGroup(members: [StratumAvatarGroupMember(name: 'A')]);

/// A group of [count] people, the form every story below varies.
Widget _group(
  BuildContext context, {
  int count = 5,
  int? total,
  int maxAvatars = 5,
  WidgetSize? size,
  bool showOverflow = true,
  String? label,
  VoidCallback? onPressed,
  bool disabled = false,
}) => StratumAvatarGroup(
  members: avatarGroupPeople(context, count),
  total: total,
  maxAvatars: maxAvatars,
  size: size,
  showOverflow: showOverflow,
  label: label,
  onPressed: onPressed,
  disabled: disabled,
);

/// The group of an Accessibility scenario: large, pressable, with hidden
/// people.
Widget _pressable(BuildContext context) => _group(
  context,
  count: 8,
  total: 12,
  size: WidgetSize.large,
  label: _assigneesLabel.of(context),
  onPressed: () {},
);

/// Every size of the Figma set, as one section.
VariantSection _sizeSection(BuildContext context) => VariantSection(
  title: 'size',
  cells: [
    for (final size in avatarGroupSizes)
      VariantCell(
        caption: size.name,
        child: _group(context, total: 12, size: size),
      ),
  ],
);

/// How many people the row holds and shows.
VariantSection _membersSection(BuildContext context) => VariantSection(
  title: 'members',
  cells: [
    VariantCell(
      caption: 'one',
      child: _group(context, count: 1, size: WidgetSize.large),
    ),
    VariantCell(
      caption: 'two',
      child: _group(context, count: 2, size: WidgetSize.large),
    ),
    VariantCell(
      caption: 'past the cap',
      child: _group(context, count: 12, size: WidgetSize.large),
    ),
    VariantCell(
      caption: 'total above members',
      child: _group(context, count: 3, total: 12840, size: WidgetSize.large),
    ),
  ],
);

/// The states the group has at the large size.
VariantSection _stateSection(BuildContext context) => VariantSection(
  title: 'state',
  cells: [
    VariantCell(
      caption: 'normal',
      child: _group(context, total: 12, size: WidgetSize.large),
    ),
    VariantCell(
      caption: 'pressable',
      child: _group(
        context,
        total: 12,
        size: WidgetSize.large,
        onPressed: () {},
      ),
    ),
    VariantCell(
      caption: 'overflow hidden',
      child: _group(
        context,
        total: 12,
        size: WidgetSize.large,
        showOverflow: false,
      ),
    ),
    VariantCell(
      caption: 'disabled',
      child: _group(
        context,
        total: 12,
        size: WidgetSize.large,
        onPressed: () {},
        disabled: true,
      ),
    ),
  ],
);

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    _sizeSection(context),
    _membersSection(context),
    _stateSection(context),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumAvatarGroup(
    members: args.members.valueOf(context),
    total: args.total.build(context),
    maxAvatars: args.maxAvatars.build(context),
    size: args.size,
    showOverflow: args.showOverflow,
    label: args.label.build(context),
    overflowLabel: args.overflowLabel.build(context),
    onPressed: args.pressable ? reportCallback(context, 'onPressed') : null,
    disabled: args.disabled,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
  ),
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
        gesture: SampleText(
          th: 'แตะปุ่มจำนวนที่เหลือ',
          en: 'Tap the overflow button',
        ),
        alternative: SampleText(
          th: 'กด Tab ไปที่ปุ่ม แล้วกด Enter หรือ Space',
          en: 'Tab to the button, then press Enter or Space',
        ),
      ),
    ],
    states: [
      AccessibilityState(
        name: const SampleText(th: 'ซ่อนปุ่มจำนวน', en: 'Overflow hidden'),
        cue: const SampleText(
          th: 'จำนวนที่ซ่อนอยู่ที่โปรแกรมอ่านหน้าจออ่านหลังสมาชิกคนสุดท้าย',
          en: 'The hidden count a screen reader reads after the last member',
        ),
        build: (context) => _group(
          context,
          count: 3,
          total: 12,
          size: WidgetSize.large,
          showOverflow: false,
        ),
      ),
      AccessibilityState(
        name: const SampleText(
          th: 'แถวเดียวเป็นเป้าหมายเดียว',
          en: 'One target',
        ),
        cue: const SampleText(
          th: 'ขนาดเล็กทั้งแถวเป็นปุ่มเดียวที่อ่านด้วยชื่อกลุ่ม และกด Tab หยุดครั้งเดียว',
          en:
              'At a small size the whole row is one button read by the '
              "group's name, with one Tab stop",
        ),
        build: (context) => _group(
          context,
          count: 3,
          total: 12,
          size: WidgetSize.small,
          label: _assigneesLabel.of(context),
          onPressed: () {},
        ),
      ),
      AccessibilityState(
        name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
        cue: const SampleText(
          th: 'ปุ่มจำนวนที่เหลืออ่านว่าปุ่มที่ปิดใช้งาน และแต่ละรูปอ่านว่าปิดใช้งาน',
          en: 'The count reads as a disabled button, and each avatar reads as disabled',
        ),
        build: (context) => _group(
          context,
          count: 3,
          total: 12,
          size: WidgetSize.large,
          onPressed: () {},
          disabled: true,
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _trackerScenario = 'Project tracker: assignees on a task card';
const _callScenario = 'Video call: everyone in the room fits';
const _docScenario = 'Document workspace: collaborators in a narrow toolbar';
const _feedScenario = 'Social feed: friends who liked a post';
const _adminScenario = 'Admin console: team beside each campaign budget';

const _taskTitle = SampleText(
  th: 'ออกแบบหน้าชำระเงิน',
  en: 'Design the checkout page',
);
const _taskDue = SampleText(th: 'ครบกำหนด 15 ธ.ค.', en: 'Due 15 Dec');
const _assigneesLabel = SampleText(th: '12 ผู้รับผิดชอบ', en: '12 assignees');

const _callTitle = SampleText(
  th: 'ประชุมทีมประจำสัปดาห์',
  en: 'Weekly team sync',
);
const _callLabel = SampleText(th: '4 คนในห้อง', en: '4 people in the room');

const _docTitle = SampleText(th: 'รายงานไตรมาส 3', en: 'Q3 report');
const _docLabel = SampleText(th: '10 ผู้แก้ไข', en: '10 editors');

const _postText = SampleText(
  th: 'ข้าวซอยร้านนี้อร่อยมาก ราคา ฿80 เท่านั้น',
  en: 'The khao soi here is great, only ฿80',
);
const _likesLabel = SampleText(
  th: 'ถูกใจโดย 12,840 คน',
  en: 'Liked by 12,840 people',
);

const _campaignRows = [
  (SampleText(th: 'แคมเปญปีใหม่', en: 'New Year campaign'), '฿45,000', 5),
  (SampleText(th: 'ร้านกาแฟเนินหมอก', en: 'Misty Hill Coffee'), '฿12,500', 4),
];

/// A surface the scene draws its content on.
Widget _card(BuildContext context, {required List<Widget> children}) =>
    ContainerLayout(
      style: WidgetStyle(
        backgroundColor: context.theme.color.background.defaults.surface,
        borderRadius: BorderRadius.circular(context.theme.radius.lg),
        padding: SpaceDirectional.insetAll(context.theme.space.md),
      ),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: context.theme.space.sm,
        children: children,
      ),
    );

Widget _trackerScene(BuildContext context) => _card(
  context,
  children: [
    Text(_taskTitle.of(context)),
    Text(
      _taskDue.of(context),
      style: StratumTextStyle.body.s12.colorSecondary.build(context),
    ),
    _group(
      context,
      count: 3,
      total: 12,
      size: WidgetSize.small,
      label: _assigneesLabel.of(context),
      onPressed: () {},
    ),
  ],
);

Widget _callScene(BuildContext context) => _card(
  context,
  children: [
    Text(_callTitle.of(context)),
    _group(
      context,
      count: 4,
      size: WidgetSize.medium,
      showOverflow: false,
      label: _callLabel.of(context),
    ),
  ],
);

/// The width of the toolbar's collaborator slot, in px: it holds fewer
/// avatars than the group has people.
const _toolbarSlotWidth = 132.0;

Widget _docScene(BuildContext context) => _card(
  context,
  children: [
    RowLayout(
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: context.theme.space.sm,
      children: [
        Expanded(child: Text(_docTitle.of(context))),
        ContainerLayout(
          style: const WidgetStyle(width: _toolbarSlotWidth),
          child: _group(
            context,
            count: 10,
            maxAvatars: 10,
            size: WidgetSize.medium,
            label: _docLabel.of(context),
            onPressed: () {},
          ),
        ),
      ],
    ),
  ],
);

Widget _feedScene(BuildContext context) => _card(
  context,
  children: [
    Text(_postText.of(context)),
    RowLayout(
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: context.theme.space.sm,
      children: [
        _group(
          context,
          count: 3,
          total: 12840,
          size: WidgetSize.small,
          label: _likesLabel.of(context),
        ),
      ],
    ),
  ],
);

Widget _adminScene(BuildContext context) => _card(
  context,
  children: [
    for (final (name, budget, people) in _campaignRows)
      ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name.of(context)),
          WrapLayout(
            gap: context.theme.space.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(budget),
              _group(
                context,
                count: people,
                size: WidgetSize.tiny,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _trackerScenario, scene: _trackerScene),
    ExampleScenario(name: _callScenario, scene: _callScene),
    ExampleScenario(name: _docScenario, scene: _docScene),
    ExampleScenario(name: _feedScenario, scene: _feedScene),
    ExampleScenario(name: _adminScenario, scene: _adminScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
