import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_variant.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_indicator.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_rectangle_flags.g.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';
import 'image_knobs.dart' show samplePicturePath;

// MARK: - Examples

/// The Figma examples of the badge, in Figma order.
final List<GalleryExample> badgeExamples = [
  _badge(
    'A sale price',
    _sale,
    StratumBadgeVariant.filled,
    StratumBadgeColor.violet,
    icon: const Icon(PhosphorIconsFill.currencyCircleDollar),
  ),
  _badge(
    'A finished task',
    _done,
    StratumBadgeVariant.filled,
    StratumBadgeColor.green,
    icon: const Icon(PhosphorIconsFill.checkCircle),
  ),
  _badge(
    'A dish many people order',
    _hot,
    StratumBadgeVariant.subtle,
    StratumBadgeColor.red,
    icon: const Icon(PhosphorIconsFill.fire),
  ),
  _badge(
    'A feature in beta',
    _beta,
    StratumBadgeVariant.filled,
    StratumBadgeColor.black,
  ),
  _badge(
    'Growth since last month',
    _growth,
    StratumBadgeVariant.subtle,
    StratumBadgeColor.green,
    icon: const Icon(PhosphorIconsRegular.trendUp),
  ),
  _badge(
    'Work in progress',
    _inProgress,
    StratumBadgeVariant.subtle,
    StratumBadgeColor.amber,
    icon: const Icon(PhosphorIconsRegular.timer),
  ),
  (
    caption: 'A country',
    build: (context) => StratumBadge(
      label: _spain.of(context),
      variant: StratumBadgeVariant.subtle,
      color: StratumBadgeColor.black,
      size: WidgetSize.large,
      icon: const StratumArtworkImage.decorative(
        StratumRectangleFlags.spain,
        size: _flagSize,
      ),
    ),
  ),
  _badge(
    'A connected account',
    _connected,
    StratumBadgeVariant.outline,
    StratumBadgeColor.green,
    icon: const Icon(PhosphorIconsRegular.checkCircle),
  ),
  (
    caption: 'A sales lead',
    build: (_) => _Removable(
      builder: (context, onRemove) => StratumBadge(
        label: _coldLead.of(context),
        color: StratumBadgeColor.blue,
        size: WidgetSize.large,
        icon: const Icon(PhosphorIconsRegular.snowflake),
        onRemove: onRemove,
      ),
    ),
  ),
  _badge(
    'Views of a post',
    _views,
    StratumBadgeVariant.subtle,
    StratumBadgeColor.black,
    icon: const Icon(PhosphorIconsRegular.eye),
  ),
];

/// The Figma examples of the tag, in Figma order.
final List<GalleryExample> tagExamples = [
  _tag(
    'A person in a field',
    _jane,
    lead: (context) => StratumIconContent.circleAvatar(
      initials: _janeInitials.of(context),
      image: const AssetImage(samplePicturePath),
    ),
  ),
  _tag('A skill on a profile', _photography),
  _tag('A recipient of an email', _recipient),
];

/// The Figma examples of the status indicator, in Figma order.
final List<GalleryExample> statusIndicatorExamples = [
  _status('A canceled order', _canceled, ColorEnum.red),
  _status('A delivered order', _delivered, ColorEnum.green),
  _status('An order waiting for payment', _awaiting, ColorEnum.amber),
];

// MARK: - Texts

const _sale = SampleText(th: 'ลด 25%', en: '25% off');
const _done = SampleText(th: 'เสร็จแล้ว', en: 'Done');
const _hot = SampleText(th: 'ยอดฮิต', en: 'Hot');
const _beta = SampleText(th: 'เบต้า', en: 'BETA');
const _growth = SampleText(th: '43%', en: '43%');
const _inProgress = SampleText(th: 'กำลังดำเนินการ', en: 'In progress');
const _spain = SampleText(th: 'สเปน', en: 'Spain');
const _connected = SampleText(th: 'เชื่อมต่อแล้ว', en: 'Connected');
const _coldLead = SampleText(th: 'ลูกค้ายังไม่สนใจ', en: 'Cold lead');
const _views = SampleText(th: '8.4 พัน', en: '8.4k');

const _jane = SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper');
const _janeInitials = SampleText(th: 'สจ', en: 'JC');
const _photography = SampleText(th: 'การถ่ายภาพ', en: 'Photography');
const _recipient = SampleText(th: 'malee@example.com', en: 'malee@example.com');

const _canceled = SampleText(th: 'ยกเลิกแล้ว', en: 'Canceled');
const _delivered = SampleText(th: 'จัดส่งแล้ว', en: 'Delivered');
const _awaiting = SampleText(th: 'รอชำระเงิน', en: 'Awaiting payment');

const _showAgain = SampleText(th: 'แสดงอีกครั้ง', en: 'Show again');

// MARK: - Drawings

/// The side of the flag on the country badge, in px.
const _flagSize = 20.0;

GalleryExample _badge(
  String caption,
  SampleText label,
  StratumBadgeVariant variant,
  StratumBadgeColor color, {
  Widget? icon,
}) => (
  caption: caption,
  build: (context) => StratumBadge(
    label: label.of(context),
    variant: variant,
    color: color,
    size: WidgetSize.large,
    icon: icon,
  ),
);

GalleryExample _tag(
  String caption,
  SampleText label, {
  StratumIconContent Function(BuildContext context)? lead,
}) => (
  caption: caption,
  build: (_) => _Removable(
    builder: (context, onRemove) => StratumTag(
      label: label.of(context),
      lead: lead?.call(context),
      variant: StratumTagVariant.outline,
      size: WidgetSize.large,
      onRemove: onRemove,
    ),
  ),
);

GalleryExample _status(String caption, SampleText label, ColorEnum color) => (
  caption: caption,
  build: (context) => StratumStatusIndicator(
    label: label.of(context),
    color: color,
    size: WidgetSize.large,
  ),
);

/// The part [builder] draws, replaced once it is removed by a button that
/// draws it again.
class _Removable extends StatefulWidget {
  const new({required this.builder});

  final Widget Function(BuildContext context, VoidCallback onRemove) builder;

  @override
  State<_Removable> createState() => _RemovableState();
}

class _RemovableState extends State<_Removable> {
  bool _isRemoved = false;

  @override
  Widget build(BuildContext context) => _isRemoved
      ? StratumButton(
          label: _showAgain.of(context),
          style: StratumButtonStyle.ghost,
          size: WidgetSize.medium,
          onPressed: () => setState(() => _isRemoved = false),
        )
      : widget.builder(context, () => setState(() => _isRemoved = true));
}
