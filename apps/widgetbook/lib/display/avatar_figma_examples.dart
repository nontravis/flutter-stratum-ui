import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';
import 'avatar_knobs.dart';
import 'image_knobs.dart' show samplePicturePath;

// MARK: - Examples

/// The room around an avatar for the count and the ring it paints outside its
/// box, in px.
const _markRoom = 8.0;

/// [examples] with [_markRoom] around each, so the stage cuts no mark.
List<GalleryExample> _roomy(List<GalleryExample> examples) => [
  for (final (:caption, :build) in examples)
    (
      caption: caption,
      build: (context) => Padding(
        padding: const EdgeInsets.all(_markRoom),
        child: Builder(builder: build),
      ),
    ),
];

/// The Figma examples of the circle avatar, in Figma order.
final List<GalleryExample> circleAvatarExamples = _roomy([
  (
    caption: _newMessagesCaption,
    build: (context) => StratumCircleAvatar(
      name: _jane.of(context),
      image: _picture,
      badgeCount: 6,
      badgeLabel: avatarNewMessages.of(context),
      size: WidgetSize.large,
    ),
  ),
  (
    caption: _onlineCaption,
    build: (context) => StratumCircleAvatar(
      name: _alex.of(context),
      image: _picture,
      statusDotColor: ColorEnum.green,
      statusLabel: avatarOnline.of(context),
      size: WidgetSize.large,
    ),
  ),
  (
    caption: _noPictureCaption,
    build: (context) => StratumCircleAvatar(
      name: _ben.of(context),
      initials: 'BR',
      style: StratumAvatarStyle.filled,
      color: StratumBadgeColor.blue,
      size: WidgetSize.large,
    ),
  ),
  (
    caption: _guestCaption,
    build: (context) => StratumCircleAvatar(
      name: _kim.of(context),
      initials: 'KY',
      style: StratumAvatarStyle.subtle,
      color: StratumBadgeColor.gray,
      size: WidgetSize.large,
    ),
  ),
  (
    caption: _callCaption,
    build: (context) => StratumCircleAvatar(
      name: _mia.of(context),
      image: _picture,
      statusRingColor: StratumBadgeColor.violet,
      statusLabel: _inCall.of(context),
      size: WidgetSize.large,
    ),
  ),
]);

/// The Figma examples of the squared avatar, in Figma order.
final List<GalleryExample> squaredAvatarExamples = _roomy([
  (
    caption: _teamMessagesCaption,
    build: (context) => StratumSquaredAvatar(
      name: _designTeam.of(context),
      image: _picture,
      badgeCount: 6,
      badgeLabel: avatarNewMessages.of(context),
      size: WidgetSize.large,
    ),
  ),
  (
    caption: _botOnlineCaption,
    build: (context) => StratumSquaredAvatar(
      name: _supportBot.of(context),
      image: _picture,
      statusDotColor: ColorEnum.green,
      statusLabel: avatarOnline.of(context),
      size: WidgetSize.large,
    ),
  ),
  (
    caption: _teamNoLogoCaption,
    build: (context) => StratumSquaredAvatar(
      name: _brandTeam.of(context),
      initials: 'BR',
      style: StratumAvatarStyle.filled,
      color: StratumBadgeColor.blue,
      size: WidgetSize.large,
    ),
  ),
  (
    caption: _workspaceNoLogoCaption,
    build: (context) => StratumSquaredAvatar(
      name: _kyotoOffice.of(context),
      initials: 'KY',
      style: StratumAvatarStyle.subtle,
      color: StratumBadgeColor.gray,
      size: WidgetSize.large,
    ),
  ),
  (
    caption: _teamCallCaption,
    build: (context) => StratumSquaredAvatar(
      name: _salesTeam.of(context),
      image: _picture,
      statusRingColor: StratumBadgeColor.violet,
      statusLabel: _inCall.of(context),
      size: WidgetSize.large,
    ),
  ),
]);

// MARK: - Texts

const _newMessagesCaption = 'New messages from a person';
const _onlineCaption = 'A person who is online';
const _noPictureCaption = 'A person with no picture';
const _guestCaption = 'A guest with no picture';
const _callCaption = 'A person in a call';

const _teamMessagesCaption = 'New messages in a team';
const _botOnlineCaption = 'A bot that is online';
const _teamNoLogoCaption = 'A team with no logo';
const _workspaceNoLogoCaption = 'A workspace with no logo';
const _teamCallCaption = 'A team in a call';

const _jane = SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper');
const _alex = SampleText(th: 'อรุณ มีสุข', en: 'Alex Morgan');
const _ben = SampleText(th: 'บุญเรือง รักดี', en: 'Ben Rogers');
const _kim = SampleText(th: 'กิตติ ยอดเยี่ยม', en: 'Kim Young');
const _mia = SampleText(th: 'มาลี ศรีสุข', en: 'Mia Clark');

const _designTeam = SampleText(th: 'ทีมออกแบบ', en: 'Design team');
const _supportBot = SampleText(th: 'บอตช่วยเหลือ', en: 'Support bot');
const _brandTeam = SampleText(th: 'ทีมแบรนด์', en: 'Brand team');
const _kyotoOffice = SampleText(th: 'สำนักงานเกียวโต', en: 'Kyoto office');
const _salesTeam = SampleText(th: 'ทีมขาย', en: 'Sales team');

const _inCall = SampleText(th: 'อยู่ในสาย', en: 'in a call');

const _picture = AssetImage(samplePicturePath);
