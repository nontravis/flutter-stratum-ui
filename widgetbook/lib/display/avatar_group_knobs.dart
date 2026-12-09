import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_member.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'avatar_knobs.dart' show avatarCustomSizePresets;
import 'image_knobs.dart' show samplePicturePath;

/// One field per `StratumAvatarGroup` constructor param, the `argsType` of its
/// stories.
class AvatarGroupKnobs {
  const AvatarGroupKnobs({
    required this.members,
    required this.total,
    required this.maxAvatars,
    this.showOverflow = true,
    required this.label,
    required this.overflowLabel,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    required this.customStyle,
    required this.metrics,
    this.pressable = false,
  });

  final RequiredPreset<List<StratumAvatarGroupMember>> members;
  final Preset<int> total;
  final Preset<int> maxAvatars;
  final bool showOverflow;
  final Preset<String> label;
  final Preset<String> overflowLabel;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final Preset<StratumAvatarGroupStyle> customStyle;
  final Preset<StratumAvatarGroupMetrics> metrics;

  /// Whether the group is given a press action, which makes the whole row one
  /// button.
  final bool pressable;
}

/// Twelve people, as a team's roster reads in each language.
const _people = [
  SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper'),
  SampleText(th: 'วิภา รัตนากร', en: 'Wipa Rattanakorn'),
  SampleText(th: 'ธนา สุขสวัสดิ์', en: 'Thana Suksawat'),
  SampleText(th: 'มาลี ศรีสุข', en: 'Malee Srisuk'),
  SampleText(th: 'อนันต์ ไชยสิทธิ์', en: 'Anan Chaiyasit'),
  SampleText(th: 'กัญญา บุญมี', en: 'Kanya Boonmee'),
  SampleText(th: 'ประเสริฐ วงศา', en: 'Prasert Wongsa'),
  SampleText(th: 'ณัฏฐา พรหมมา', en: 'Nattaya Phromma'),
  SampleText(th: 'สมศักดิ์ ทองดี', en: 'Somsak Thongdee'),
  SampleText(th: 'พิมพ์ชนก เลิศวิทย์', en: 'Pimchanok Lertwit'),
  SampleText(th: 'ไชยวัฒน์ สุขใจ', en: 'Chaiwat Sukjai'),
  SampleText(th: 'อรทัย มีชัย', en: 'Orathai Meechai'),
];

/// The first [count] of twelve sample people: every third one with a picture,
/// the rest as initials on a tint of a hue taken from the name.
///
/// [onPressed] builds each person's press action, or null for none.
List<StratumAvatarGroupMember> avatarGroupPeople(
  BuildContext context,
  int count, {
  VoidCallback Function(BuildContext context)? onPressed,
}) => [
  for (var i = 0; i < count; i++)
    if (i % 3 == 0)
      StratumAvatarGroupMember(
        name: _people[i].of(context),
        image: const AssetImage(samplePicturePath),
        onPressed: onPressed?.call(context),
      )
    else
      StratumAvatarGroupMember(
        name: _people[i].of(context),
        style: StratumAvatarStyle.subtle,
        color: StratumBadgeColor.fromSeed(_people[i].en),
        onPressed: onPressed?.call(context),
      ),
];

/// The `members` presets: a few under the cap, many past it, one, and none.
final avatarGroupMemberPresets =
    <RequiredPreset<List<StratumAvatarGroupMember>>>[
      RequiredPreset(
        'Three people',
        (context) => avatarGroupPeople(context, 3),
      ),
      RequiredPreset(
        'Twelve people',
        (context) => avatarGroupPeople(context, 12),
      ),
      RequiredPreset(
        'Three pressable people',
        (context) => avatarGroupPeople(
          context,
          3,
          onPressed: (context) => reportCallback(context, 'member onPressed'),
        ),
      ),
      RequiredPreset('One person', (context) => avatarGroupPeople(context, 1)),
      RequiredPreset('No one', (context) => const []),
    ];

/// The `total` presets: `None`, which counts the members, then a team, a
/// company, and a count a server reports far above the members.
///
/// Each is at least the twelve people the largest members preset holds.
final avatarGroupTotalPresets = <Preset<int>>[
  const Preset.none(),
  Preset('12', (context) => 12),
  Preset('48', (context) => 48),
  Preset('12,840', (context) => 12840),
];

/// The `maxAvatars` presets: unset, which fills the parent's width, then one,
/// three, five, and eight.
final avatarGroupMaxAvatarsPresets = <Preset<int>>[
  const Preset.none(),
  Preset('1', (context) => 1),
  Preset('3', (context) => 3),
  Preset('5', (context) => 5),
  Preset('8', (context) => 8),
];

/// A name for the group that holds for any count the knobs draw.
const avatarGroupName = SampleText(th: 'ผู้รับผิดชอบ', en: 'Assignees');

/// A name for the overflow button that holds for any count the knobs draw.
const avatarGroupOverflowName = SampleText(
  th: 'แสดงคนที่เหลือ',
  en: 'Show the other people',
);

/// The `label` presets: `None`, which reads the built-in name, then a sample.
final avatarGroupLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => avatarGroupName.of(context)),
];

/// The `overflowLabel` presets: `None`, then a sample.
final avatarGroupOverflowLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => avatarGroupOverflowName.of(context)),
];

/// `None`, which leaves the group on the ring and overlap its size picks, then
/// one model built by `copyWith` on the medium step: a thick ring, spaced.
final avatarGroupMetricsPresets = <Preset<StratumAvatarGroupMetrics>>[
  const Preset.none(),
  Preset(
    'Thick ring, apart',
    (context) =>
        StratumAvatarGroupMetrics.of(WidgetSize.medium)
            .copyWith(ringWidth: 4, gap: -4),
  ),
];

/// The `customWidth` presets: `None`, then 72, 132, and 240 px.
///
/// The narrow ones cut the row short of `maxAvatars`.
final avatarGroupCustomWidthPresets = customSizePresets(const [
  72.0,
  132.0,
  240.0,
]);

/// The `customHeight` presets: the avatar pages' own.
final avatarGroupCustomHeightPresets = avatarCustomSizePresets;

/// `None`, which keeps the theme's look, then one with a dark count.
final avatarGroupStylePresets = <Preset<StratumAvatarGroupStyle>>[
  const Preset.none(),
  Preset(
    'Dark count',
    (context) => StratumAvatarGroupStyle(
      overflowTextColor: context.theme.color.text.defaults.primary,
    ),
  ),
];

/// The sizes the group takes, smallest first: extra tiny through extra huge.
const avatarGroupSizes = WidgetSize.values;
