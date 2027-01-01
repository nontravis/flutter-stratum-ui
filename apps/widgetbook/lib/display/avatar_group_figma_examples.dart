import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_member.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';
import 'image_knobs.dart' show samplePicturePath;

// MARK: - Examples

/// The Figma examples of the avatar group, in Figma order.
final List<GalleryExample> avatarGroupExamples = [
  (
    caption: 'People on a project',
    build: (context) => _group(
      context,
      label: _onProject,
      total: 13,
      members: [
        _initials(context, _ben, 'BR', StratumBadgeColor.blue),
        _initials(context, _lisa, 'LS', StratumBadgeColor.red),
        _pictured(context, _jane),
        _pictured(context, _alex),
      ],
    ),
  ),
  (
    caption: 'People in a meeting',
    build: (context) => _group(
      context,
      label: _inMeeting,
      members: [
        _initials(context, _ben, 'BR', StratumBadgeColor.blue),
        _pictured(context, _jane),
        _pictured(context, _alex),
      ],
    ),
  ),
  (
    caption: 'Followers of a page',
    build: (context) => _group(
      context,
      label: _followers,
      total: 132,
      members: [
        _pictured(context, _mia),
        _pictured(context, _jane),
        _initials(context, _lisa, 'LS', StratumBadgeColor.red),
        _pictured(context, _alex),
      ],
    ),
  ),
];

// MARK: - Texts

const _onProject = SampleText(
  th: '13 คนในโปรเจกต์',
  en: '13 people on the project',
);
const _inMeeting = SampleText(
  th: '3 คนในประชุม',
  en: '3 people in the meeting',
);
const _followers = SampleText(th: 'ผู้ติดตาม 132 คน', en: '132 followers');

const _ben = SampleText(th: 'บุญเรือง รักดี', en: 'Ben Rogers');
const _lisa = SampleText(th: 'ลลิตา สายใจ', en: 'Lisa Stone');
const _jane = SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper');
const _alex = SampleText(th: 'อรุณ มีสุข', en: 'Alex Morgan');
const _mia = SampleText(th: 'มาลี ศรีสุข', en: 'Mia Clark');

// MARK: - Drawings

StratumAvatarGroupMember _initials(
  BuildContext context,
  SampleText name,
  String initials,
  StratumBadgeColor color,
) => StratumAvatarGroupMember(
  name: name.of(context),
  initials: initials,
  style: StratumAvatarStyle.filled,
  color: color,
);

StratumAvatarGroupMember _pictured(BuildContext context, SampleText name) =>
    StratumAvatarGroupMember(
      name: name.of(context),
      image: const AssetImage(samplePicturePath),
    );

/// A large group that shows all of [members]; its count button, drawn when
/// [total] passes them, reports its press.
Widget _group(
  BuildContext context, {
  required SampleText label,
  required List<StratumAvatarGroupMember> members,
  int? total,
}) => StratumAvatarGroup(
  members: members,
  total: total,
  maxAvatars: members.length,
  label: label.of(context),
  size: WidgetSize.large,
  onPressed: total == null ? null : reportCallback(context, 'onPressed'),
);
