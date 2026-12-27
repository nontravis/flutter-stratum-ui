import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_addon.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_caption_place.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Examples

/// The Figma examples of the dividers, in Figma order.
final List<GalleryExample> dividerExamples = [
  _horizontal('Two parts of a page', (_) => null),
  _horizontal(
    'A time in a conversation',
    (context) => const StratumDividerAddon.caption(
      '17:50',
      place: StratumDividerCaptionPlace.start,
    ),
  ),
  _horizontal(
    'Add a section here',
    (context) => _buttonAddon(
      context,
      _addSection,
      StratumButtonStyle.shaded,
      icon: PhosphorIconsRegular.arrowDown,
    ),
  ),
  _horizontal(
    'A date in a conversation',
    (context) => StratumDividerAddon.caption(_march23.of(context)),
  ),
  _horizontal(
    'More of a long list',
    (context) => _buttonAddon(context, _seeMore, StratumButtonStyle.outline),
  ),
  _horizontal(
    'Remove a row',
    (context) =>
        _buttonAddon(context, _removeRow, StratumButtonStyle.destructive),
  ),
  _horizontal(
    'Where a reader is in a list',
    (context) => StratumDividerAddon.caption(
      _page3Of12.of(context),
      place: StratumDividerCaptionPlace.end,
    ),
  ),
  (caption: 'Two groups of tools', build: _toolsRow),
  (caption: 'Two ways to sign in', build: _signInRow),
];

// MARK: - Texts

const _addSection = SampleText(th: 'เพิ่มส่วน', en: 'Add section');
const _march23 = SampleText(th: '23 มีนาคม', en: 'March 23');
const _seeMore = SampleText(th: 'ดูเพิ่มเติม', en: 'See more');
const _removeRow = SampleText(th: 'ลบแถว', en: 'Remove row');
const _page3Of12 = SampleText(th: '3 จาก 12', en: '3 of 12');
const _or = SampleText(th: 'หรือ', en: 'or');
const _useEmail = SampleText(th: 'ใช้อีเมล', en: 'Use email');
const _scanCode = SampleText(th: 'สแกนโค้ด', en: 'Scan a code');
const _bold = SampleText(th: 'ตัวหนา', en: 'Bold');
const _italic = SampleText(th: 'ตัวเอียง', en: 'Italic');
const _bulletedList = SampleText(th: 'รายการหัวข้อ', en: 'Bulleted list');
const _numberedList = SampleText(th: 'รายการลำดับเลข', en: 'Numbered list');

// MARK: - Drawings

/// The width of the horizontal dividers, in px.
const _lineWidth = 280.0;

/// The gap between the tools and the line between their two groups, in px.
const _toolGap = 8.0;

/// The height of the line between the two groups of tools, in px.
const _toolLineHeight = 24.0;

/// The gap on either side of the line between the two ways to sign in, in px.
const _signInGap = 24.0;

/// The height of the two ways to sign in, in px.
const _signInHeight = 120.0;

/// A horizontal divider with the addon [addonOf] gives, [_lineWidth] wide, or
/// as wide as its button when large text makes that wider: a divider keeps its
/// slot at the slot's own size, so a fixed width would overflow.
GalleryExample _horizontal(
  String caption,
  StratumDividerAddon? Function(BuildContext) addonOf,
) => (
  caption: caption,
  build: (context) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: _lineWidth),
    child: IntrinsicWidth(child: StratumDivider(addon: addonOf(context))),
  ),
);

/// A medium button, which changes nothing when pressed.
Widget _button(
  BuildContext context,
  SampleText label,
  StratumButtonStyle style, {
  IconData? icon,
}) => StratumButton(
  label: label.of(context),
  style: style,
  size: WidgetSize.medium,
  leadingIcon: icon,
  onPressed: () {},
);

StratumDividerAddon _buttonAddon(
  BuildContext context,
  SampleText label,
  StratumButtonStyle style, {
  IconData? icon,
}) => StratumDividerAddon.slot(_button(context, label, style, icon: icon));

Widget _tool(BuildContext context, IconData icon, SampleText label) =>
    StratumIconButton(
      icon: icon,
      semanticLabel: label.of(context),
      style: StratumButtonStyle.ghost,
      size: WidgetSize.medium,
      onPressed: () {},
    );

Widget _toolsRow(BuildContext context) => RowLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: _toolGap,
  children: [
    _tool(context, PhosphorIconsRegular.textB, _bold),
    _tool(context, PhosphorIconsRegular.textItalic, _italic),
    const SizedBox(
      height: _toolLineHeight,
      child: StratumDivider(axis: Axis.vertical),
    ),
    _tool(context, PhosphorIconsRegular.listBullets, _bulletedList),
    _tool(context, PhosphorIconsRegular.listNumbers, _numberedList),
  ],
);

Widget _signInRow(BuildContext context) => SizedBox(
  height: _signInHeight,
  child: RowLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    gap: _signInGap,
    children: [
      _button(context, _useEmail, StratumButtonStyle.outline),
      StratumDivider(
        axis: Axis.vertical,
        addon: StratumDividerAddon.caption(_or.of(context)),
      ),
      _button(context, _scanCode, StratumButtonStyle.outline),
    ],
  ),
);
