import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_member.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_style.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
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
import 'avatar_group_figma_examples.dart';
import '../kit/example_gallery.dart';

part 'avatar_group.stories.g.dart';
part 'avatar_group.stories.usage.g.dart';

const _assigneesLabel = SampleText(th: '12 ผู้รับผิดชอบ', en: '12 assignees');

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

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: avatarGroupExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
