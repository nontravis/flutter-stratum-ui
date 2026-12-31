import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_circle_flags.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Examples

/// The Figma examples of the horizontal tab bars, in Figma order.
final List<GalleryExample> horizontalTabsExamples = [
  _horizontal(
    'Project settings, the open tab closable',
    itemsOf: _projectSettings,
    style: StratumTabsStyle.underline,
  ),
  _horizontal(
    'A billing period with a discount',
    itemsOf: _billingPeriods,
    style: StratumTabsStyle.filled,
  ),
  _horizontal(
    'A preview and its code',
    itemsOf: _previewAndCode,
    style: StratumTabsStyle.shaded,
  ),
  _horizontal(
    'Countries with their flags',
    itemsOf: _countries,
    style: StratumTabsStyle.filled,
    selected: 2,
  ),
  _horizontal(
    'Kinds of stay, one not available',
    itemsOf: _staysWithMountainsDisabled,
    style: StratumTabsStyle.underline,
    iconPosition: StratumTabIconPosition.top,
  ),
  _horizontal(
    'An inbox filter',
    itemsOf: _inboxFilters,
    style: StratumTabsStyle.outline,
  ),
  _horizontal(
    'Chart types, icons alone',
    itemsOf: _chartTypeIcons,
    style: StratumTabsStyle.outline,
  ),
  _horizontal(
    'A workspace with three open tasks',
    itemsOf: _openTasks,
    style: StratumTabsStyle.filled,
    selected: 1,
  ),
  _horizontal(
    'A code repository with 30 open issues',
    itemsOf: _openIssues,
    style: StratumTabsStyle.underline,
  ),
  _horizontal(
    'A payment method at checkout',
    itemsOf: _paymentMethods,
    style: StratumTabsStyle.shaded,
    iconPosition: StratumTabIconPosition.top,
  ),
];

/// The Figma examples of the vertical tab bars, in Figma order.
final List<GalleryExample> verticalTabsExamples = [
  _vertical(
    'Project settings in a side column',
    itemsOf: _projectSettings,
    style: StratumTabsStyle.filled,
    width: 148,
  ),
  _vertical(
    'A code repository in a side column',
    itemsOf: _repository,
    style: StratumTabsStyle.shaded,
    width: 180,
  ),
  _vertical(
    'Countries in a side column',
    itemsOf: _countries,
    style: StratumTabsStyle.filled,
    width: 148,
    selected: 2,
  ),
  _vertical(
    'A workspace in a side column',
    itemsOf: _workspace,
    style: StratumTabsStyle.filled,
    width: 152,
    selected: 2,
  ),
  _vertical(
    'A billing period in a side column',
    itemsOf: _billingPeriods,
    style: StratumTabsStyle.filled,
    width: 168,
  ),
  _vertical(
    'Kinds of stay in a side column',
    itemsOf: _stays,
    style: StratumTabsStyle.outline,
    iconPosition: StratumTabIconPosition.top,
    width: 124,
  ),
  _vertical(
    'Payment methods in a side column',
    itemsOf: _paymentMethods,
    style: StratumTabsStyle.shaded,
    iconPosition: StratumTabIconPosition.top,
    width: 124,
  ),
  _vertical(
    'Chart types in a side column',
    itemsOf: _chartTypes,
    style: StratumTabsStyle.outline,
    width: 156,
  ),
  _vertical(
    'A preview and its code in a side column',
    itemsOf: _previewAndCode,
    style: StratumTabsStyle.shaded,
    width: 140,
  ),
  _vertical(
    'An inbox filter in a side column',
    itemsOf: _inboxFilters,
    style: StratumTabsStyle.outline,
  ),
  _vertical(
    'Code and issues in a side column',
    itemsOf: _codeAndIssues,
    style: StratumTabsStyle.filled,
    width: 160,
  ),
];

/// The examples of bars whose tabs share one width.
final List<GalleryExample> equalWidthTabsExamples = [
  (
    caption: 'A photo or file picker with equal tabs',
    build: (_) => const TabsFigmaExample(
      itemsOf: _attachmentSources,
      style: StratumTabsStyle.filled,
      equalWidth: true,
      customWidth: 328,
    ),
  ),
];

// MARK: - Live example

/// One live Tabs example of the gallery, drawn LARGE.
class TabsFigmaExample extends StatefulWidget {
  const TabsFigmaExample({
    super.key,
    required this.itemsOf,
    required this.style,
    this.direction = StratumTabsDirection.horizontal,
    this.iconPosition = StratumTabIconPosition.start,
    this.customWidth,
    this.equalWidth = false,
    this.selected = 0,
  });

  final List<StratumTabItem> Function(BuildContext context) itemsOf;
  final StratumTabsStyle style;
  final StratumTabsDirection direction;
  final StratumTabIconPosition iconPosition;
  final double? customWidth;
  final bool equalWidth;

  /// The index of the tab selected at the start.
  final int selected;

  @override
  State<TabsFigmaExample> createState() => _TabsFigmaExampleState();
}

class _TabsFigmaExampleState extends State<TabsFigmaExample> {
  /// The indexes, in the full list, of the tabs the user closed.
  final Set<int> _closed = {};
  late int _selected = widget.selected;

  @override
  Widget build(BuildContext context) {
    final all = widget.itemsOf(context);
    final open = [
      for (var i = 0; i < all.length; i++)
        if (!_closed.contains(i)) i,
    ];
    return StratumTabs(
      size: WidgetSize.large,
      style: widget.style,
      direction: widget.direction,
      iconPosition: widget.iconPosition,
      customWidth: widget.customWidth,
      equalWidth: widget.equalWidth,
      items: [for (final i in open) all[i]],
      selectedIndex: _selected,
      onSelected: (index) => setState(() => _selected = index),
      onClose: (index) => setState(() => _closed.add(open[index])),
    );
  }
}

GalleryExample _horizontal(
  String caption, {
  required List<StratumTabItem> Function(BuildContext context) itemsOf,
  required StratumTabsStyle style,
  StratumTabIconPosition iconPosition = StratumTabIconPosition.start,
  int selected = 0,
}) => (
  caption: caption,
  build: (_) => TabsFigmaExample(
    itemsOf: itemsOf,
    style: style,
    iconPosition: iconPosition,
    selected: selected,
  ),
);

GalleryExample _vertical(
  String caption, {
  required List<StratumTabItem> Function(BuildContext context) itemsOf,
  required StratumTabsStyle style,
  StratumTabIconPosition iconPosition = StratumTabIconPosition.start,
  double? width,
  int selected = 0,
}) => (
  caption: caption,
  build: (_) => TabsFigmaExample(
    itemsOf: itemsOf,
    style: style,
    direction: StratumTabsDirection.vertical,
    iconPosition: iconPosition,
    customWidth: width,
    selected: selected,
  ),
);

// MARK: - Texts

const _gallery = SampleText(th: 'แกลเลอรี', en: 'Gallery');
const _file = SampleText(th: 'ไฟล์', en: 'File');
const _general = SampleText(th: 'ทั่วไป', en: 'General');
const _domains = SampleText(th: 'โดเมน', en: 'Domains');
const _integrations = SampleText(th: 'การเชื่อมต่อ', en: 'Integrations');
const _webhooks = SampleText(th: 'เว็บฮุก', en: 'Webhooks');
const _code = SampleText(th: 'โค้ด', en: 'Code');
const _issues = SampleText(th: 'ปัญหา', en: 'Issues');
const _pullRequests = SampleText(th: 'คำขอดึง', en: 'Pull requests');
const _actions = SampleText(th: 'แอ็กชัน', en: 'Actions');
const _spain = SampleText(th: 'สเปน', en: 'Spain');
const _france = SampleText(th: 'ฝรั่งเศส', en: 'France');
const _belgium = SampleText(th: 'เบลเยียม', en: 'Belgium');
const _activity = SampleText(th: 'กิจกรรม', en: 'Activity');
const _emails = SampleText(th: 'อีเมล', en: 'Emails');
const _files = SampleText(th: 'ไฟล์', en: 'Files');
const _tasks = SampleText(th: 'งาน', en: 'Tasks');
const _yearly = SampleText(th: 'รายปี', en: 'Yearly');
const _monthly = SampleText(th: 'รายเดือน', en: 'Monthly');
const _beachfront = SampleText(th: 'ริมหาด', en: 'Beachfront');
const _cabins = SampleText(th: 'กระท่อม', en: 'Cabins');
const _boats = SampleText(th: 'เรือ', en: 'Boats');
const _castles = SampleText(th: 'ปราสาท', en: 'Castles');
const _mountains = SampleText(th: 'ภูเขา', en: 'Mountains');
const _creditCard = SampleText(th: 'บัตรเครดิต', en: 'Credit card');
const _bankDebit = SampleText(th: 'หักบัญชี', en: 'Bank debit');
const _barChart = SampleText(th: 'กราฟแท่ง', en: 'Bar chart');
const _pieChart = SampleText(th: 'กราฟพาย', en: 'Pie chart');
const _lineChart = SampleText(th: 'กราฟเส้น', en: 'Line chart');
const _preview = SampleText(th: 'ตัวอย่าง', en: 'Preview');
const _all = SampleText(th: 'ทั้งหมด', en: 'All');
const _mentions = SampleText(th: 'กล่าวถึง', en: 'Mentions');
const _requests = SampleText(th: 'คำขอ', en: 'Requests');

/// The side of a tab icon at the large size.
const _flagSize = 24.0;

// MARK: - Tab items

StratumTabItem _item(
  BuildContext context,
  SampleText label,
  IconData icon, {
  Widget? badge,
}) => StratumTabItem(label: label.of(context), icon: Icon(icon), badge: badge);

Widget _counter(int count, StratumCounterVariant variant) => StratumCounter(
  count: count,
  variant: variant,
  size: WidgetSize.small,
  color: StratumBadgeColor.black,
);

List<StratumTabItem> _projectSettings(BuildContext context) => [
  StratumTabItem(label: _general.of(context), closable: true),
  StratumTabItem(label: _domains.of(context)),
  StratumTabItem(label: _integrations.of(context)),
  StratumTabItem(label: _webhooks.of(context)),
];

List<StratumTabItem> _repository(BuildContext context) => [
  ..._codeAndIssues(context),
  ..._pullRequestsAndActions(context),
];

List<StratumTabItem> _openIssues(BuildContext context) => [
  _item(context, _code, PhosphorIconsRegular.codeSimple),
  _item(
    context,
    _issues,
    PhosphorIconsRegular.circlesThree,
    badge: _counter(30, StratumCounterVariant.subtle),
  ),
  ..._pullRequestsAndActions(context),
];

List<StratumTabItem> _pullRequestsAndActions(BuildContext context) => [
  _item(context, _pullRequests, PhosphorIconsRegular.gitPullRequest),
  _item(context, _actions, PhosphorIconsRegular.playCircle),
];

List<StratumTabItem> _codeAndIssues(BuildContext context) => [
  _item(context, _code, PhosphorIconsRegular.codeSimple),
  _item(
    context,
    _issues,
    PhosphorIconsRegular.circlesThree,
    badge: _counter(30, StratumCounterVariant.outline),
  ),
];

List<StratumTabItem> _countries(BuildContext context) => [
  for (final (name, flag) in const [
    (_spain, StratumCircleFlags.spain),
    (_france, StratumCircleFlags.france),
    (_belgium, StratumCircleFlags.belgium),
  ])
    StratumTabItem(
      label: name.of(context),
      icon: StratumArtworkImage.decorative(flag, size: _flagSize),
    ),
  const StratumTabItem(
    label: 'US',
    icon: StratumArtworkImage.decorative(
      StratumCircleFlags.unitedStatesOfAmerica,
      size: _flagSize,
    ),
  ),
];

List<StratumTabItem> _workspace(BuildContext context) => [
  _item(context, _activity, PhosphorIconsRegular.pulse),
  _item(context, _emails, PhosphorIconsRegular.envelopeSimple),
  _item(context, _files, PhosphorIconsRegular.files),
  _item(
    context,
    _tasks,
    PhosphorIconsRegular.checkSquare,
    badge: _counter(3, StratumCounterVariant.subtle),
  ),
];

List<StratumTabItem> _openTasks(BuildContext context) => [
  _item(context, _activity, PhosphorIconsRegular.pulse),
  _item(context, _files, PhosphorIconsRegular.files),
  _item(
    context,
    _tasks,
    PhosphorIconsRegular.checkSquare,
    badge: _counter(3, StratumCounterVariant.subtle),
  ),
];

List<StratumTabItem> _billingPeriods(BuildContext context) => [
  StratumTabItem(
    label: _yearly.of(context),
    badge: const StratumBadge(
      label: '22% off',
      variant: StratumBadgeVariant.filled,
      color: StratumBadgeColor.blue,
      size: WidgetSize.small,
    ),
  ),
  StratumTabItem(label: _monthly.of(context)),
];

List<StratumTabItem> _attachmentSources(BuildContext context) => [
  StratumTabItem(label: _gallery.of(context)),
  StratumTabItem(label: _file.of(context)),
];

List<StratumTabItem> _stays(BuildContext context) => [
  _item(context, _beachfront, PhosphorIconsRegular.treePalm),
  _item(context, _cabins, PhosphorIconsRegular.houseLine),
  _item(context, _boats, PhosphorIconsRegular.boat),
  _item(context, _castles, PhosphorIconsRegular.castleTurret),
  _item(context, _mountains, PhosphorIconsRegular.mountains),
];

List<StratumTabItem> _staysWithMountainsDisabled(BuildContext context) {
  final stays = _stays(context);
  return [...stays.take(stays.length - 1), stays.last.copyWith(disabled: true)];
}

List<StratumTabItem> _paymentMethods(BuildContext context) => [
  _item(context, _creditCard, PhosphorIconsRegular.creditCard),
  _item(context, _bankDebit, PhosphorIconsRegular.bank),
  const StratumTabItem(
    label: 'Apple Pay',
    icon: Icon(PhosphorIconsRegular.appleLogo),
  ),
];

List<StratumTabItem> _chartTypes(BuildContext context) => [
  _item(context, _barChart, PhosphorIconsRegular.chartBarHorizontal),
  _item(context, _pieChart, PhosphorIconsRegular.chartDonut),
  _item(context, _lineChart, PhosphorIconsRegular.chartLine),
];

List<StratumTabItem> _chartTypeIcons(BuildContext context) => [
  for (final item in _chartTypes(context))
    item.copyWith(showLabel: false, semanticsLabel: item.label),
];

List<StratumTabItem> _previewAndCode(BuildContext context) => [
  _item(context, _preview, PhosphorIconsRegular.eye),
  _item(context, _code, PhosphorIconsRegular.code),
];

List<StratumTabItem> _inboxFilters(BuildContext context) => [
  StratumTabItem(label: _all.of(context)),
  StratumTabItem(label: _mentions.of(context)),
  StratumTabItem(label: _requests.of(context)),
];
