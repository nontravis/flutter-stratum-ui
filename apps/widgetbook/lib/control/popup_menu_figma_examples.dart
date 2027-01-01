import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Open menu

/// The width of the Figma menus, in px.
const _menuWidth = 280.0;

/// The room around a menu for its shadow, which the example's sideways row
/// would otherwise cut.
const _shadowRoom = EdgeInsets.fromLTRB(16, 8, 16, 24);

/// A menu drawn open in the page, with no overlay and no trigger.
class _OpenMenu extends StatefulWidget {
  const _OpenMenu({required this.name, required this.items});

  /// The name a screen reader reads for the menu.
  final SampleText name;
  final List<StratumMenuItem> items;

  @override
  State<_OpenMenu> createState() => _OpenMenuState();
}

class _OpenMenuState extends State<_OpenMenu> {
  final FocusScopeNode _scope = FocusScopeNode(
    debugLabel: 'Figma menu',
    // Drawn with no overlay, so Tab is the only way out of the menu.
    traversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
  );

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: _shadowRoom,
    child: MenuList(
      items: widget.items,
      size: WidgetSize.large,
      customWidth: _menuWidth,
      scopeNode: _scope,
      semanticLabel: widget.name.of(context),
      onClose: () {},
    ),
  );
}

/// An action row that reports its press under its English [label].
StratumMenuItem _action(
  BuildContext context,
  SampleText label, {
  SampleText? description,
  IconData? icon,
  bool isDestructive = false,
}) => StratumMenuItem.action(
  label: label.of(context),
  description: description?.of(context),
  lead: icon == null ? null : StratumIconContent.icon(icon),
  isDestructive: isDestructive,
  onPressed: reportCallback(context, label.en),
);

// MARK: - A wallet account

const _accountName = SampleText(th: 'บัญชีกระเป๋าเงิน', en: 'Wallet account');
const _address = SampleText(th: '0x71C7656EC7a…976F', en: '0x71C7656EC7a…976F');
const _balance = SampleText(th: '23.0026 ETH', en: '23.0026 ETH');
const _shortAddress = SampleText(th: '0x7…976F', en: '0x7…976F');
const _walletBalance = SampleText(th: 'ยอดในกระเป๋า', en: 'Wallet balance');
const _noBalance = SampleText(th: '0 ETH', en: '0 ETH');
const _marketBalance = SampleText(
  th: 'ยอดในตลาดซื้อขาย',
  en: 'Marketplace balance',
);
const _notifications = SampleText(th: 'การแจ้งเตือน', en: 'Notifications');
const _settings = SampleText(th: 'ตั้งค่า', en: 'Settings');
const _help = SampleText(th: 'ช่วยเหลือ', en: 'Help');
const _disconnect = SampleText(th: 'ยกเลิกการเชื่อมต่อ', en: 'Disconnect');

Widget _walletMenu(BuildContext context) => _OpenMenu(
  name: _accountName,
  items: [
    StratumMenuItem.action(
      label: _address.of(context),
      lead: const StratumIconContent.circleAvatar(
        initials: 'VB',
        color: StratumBadgeColor.amber,
      ),
      onPressed: reportCallback(context, _address.en),
    ),
    const StratumMenuItem.divider(),
    StratumMenuItem.action(
      label: _balance.of(context),
      description: _walletBalance.of(context),
      badge: StratumMenuItemBadge.text(_shortAddress.of(context)),
      onPressed: reportCallback(context, _balance.en),
    ),
    _action(context, _noBalance, description: _marketBalance),
    const StratumMenuItem.divider(),
    _action(context, _notifications, icon: PhosphorIconsRegular.bell),
    _action(context, _settings, icon: PhosphorIconsRegular.gear),
    _action(context, _help, icon: PhosphorIconsRegular.question),
    _action(context, _disconnect, icon: PhosphorIconsRegular.plugs),
  ],
);

// MARK: - Switch to another project

const _projectsName = SampleText(th: 'โปรเจกต์', en: 'Projects');
const _favorites = SampleText(th: 'รายการโปรด', en: 'Favorites');
const _recent = SampleText(th: 'ล่าสุด', en: 'Recent');
const _rssReader = SampleText(th: 'โปรแกรมอ่าน RSS', en: 'RSS Reader');
const _streaming = SampleText(
  th: 'แพลตฟอร์มสตรีมมิง',
  en: 'Streaming Platform',
);
const _gameCenter = SampleText(th: 'ศูนย์รวมเกม', en: 'Game Center');
const _messenger = SampleText(th: 'แอปส่งข้อความ', en: 'Messenger');
const _today = SampleText(th: 'อัปเดตวันนี้', en: 'Updated today');
const _yesterday = SampleText(th: 'อัปเดตเมื่อวาน', en: 'Updated yesterday');
const _hourAgo = SampleText(
  th: 'เปิดเมื่อหนึ่งชั่วโมงก่อน',
  en: 'Opened an hour ago',
);
const _monday = SampleText(th: 'เปิดเมื่อวันจันทร์', en: 'Opened on Monday');
const _viewAll = SampleText(th: 'ดูโปรเจกต์ทั้งหมด', en: 'View all projects');
const _createProject = SampleText(th: 'สร้างโปรเจกต์', en: 'Create project');
const _bookDemo = SampleText(th: 'นัดชมการสาธิต', en: 'Book a demo');

Widget _projectMenu(BuildContext context) {
  final bookDemo = reportCallback(context, _bookDemo.en);
  StratumMenuItem heading(SampleText label) => StratumMenuItem.groupHeading(
    label.of(context),
    badge: const StratumMenuItemBadge.text('2'),
  );
  return _OpenMenu(
    name: _projectsName,
    items: [
      heading(_favorites),
      _action(
        context,
        _rssReader,
        description: _today,
        icon: PhosphorIconsRegular.rss,
      ),
      _action(
        context,
        _streaming,
        description: _yesterday,
        icon: PhosphorIconsRegular.television,
      ),
      heading(_recent),
      _action(
        context,
        _gameCenter,
        description: _hourAgo,
        icon: PhosphorIconsRegular.gameController,
      ),
      _action(
        context,
        _messenger,
        description: _monday,
        icon: PhosphorIconsRegular.chatCircle,
      ),
      const StratumMenuItem.divider(),
      _action(context, _viewAll),
      _action(context, _createProject),
      const StratumMenuItem.divider(),
      StratumMenuItem.slot(
        child: SizedBox(
          width: double.infinity,
          child: StratumButton(
            label: _bookDemo.of(context),
            style: StratumButtonStyle.filledBrand,
            size: WidgetSize.medium,
            onPressed: bookDemo,
          ),
        ),
      ),
    ],
  );
}

// MARK: - Filter flights by time

const _flightsName = SampleText(th: 'เวลาเที่ยวบิน', en: 'Flight times');
const _departure = SampleText(th: 'ออกเดินทาง', en: 'Departure');
const _arrival = SampleText(th: 'ถึงปลายทาง', en: 'Arrival');
const _arrivalDate = SampleText(th: 'วันที่ถึง', en: 'Arrival Date');
const _earliest = SampleText(th: 'เร็วสุด', en: 'Earliest');
const _latest = SampleText(th: 'ช้าสุด', en: 'Latest');
const _dates = [
  SampleText(th: '26 สิงหาคม', en: 'August 26'),
  SampleText(th: '27 สิงหาคม', en: 'August 27'),
  SampleText(th: '28 สิงหาคม', en: 'August 28'),
];

/// Where the two handles of a time slider start, as fractions of the track.
const _fromFraction = 0.3;
const _toFraction = 0.7;

const _minutesPerHour = 60;

/// [minutes] since midnight as a 24-hour clock time.
String _clock(double minutes) {
  final total = minutes.round();
  String pad(int part) => '$part'.padLeft(2, '0');
  return '${pad(total ~/ _minutesPerHour)}:${pad(total % _minutesPerHour)}';
}

/// A range of the times of day from [fromHour] to [toHour].
class _TimeRange extends StatefulWidget {
  const _TimeRange({
    required this.label,
    required this.fromHour,
    required this.toHour,
  });

  final SampleText label;
  final int fromHour;
  final int toHour;

  @override
  State<_TimeRange> createState() => _TimeRangeState();
}

class _TimeRangeState extends State<_TimeRange> {
  late final double _minimum = widget.fromHour * _minutesPerHour.toDouble();
  late final double _maximum = widget.toHour * _minutesPerHour.toDouble();
  late RangeValues _values = RangeValues(
    _minimum + (_maximum - _minimum) * _fromFraction,
    _minimum + (_maximum - _minimum) * _toFraction,
  );

  @override
  Widget build(BuildContext context) => StratumHorizontalSlider.range(
    label: widget.label.of(context),
    minLabel: _clock(_minimum),
    maxLabel: _clock(_maximum),
    minMaxPosition: StratumSliderMinMaxPosition.top,
    showTickMark: false,
    size: WidgetSize.small,
    minimum: _minimum,
    maximum: _maximum,
    startValue: _values.start,
    endValue: _values.end,
    valueText: _clock,
    minimumName: _earliest.of(context),
    maximumName: _latest.of(context),
    onChanged: (values) => setState(() => _values = values),
  );
}

class _FlightMenu extends StatefulWidget {
  const _FlightMenu();

  @override
  State<_FlightMenu> createState() => _FlightMenuState();
}

class _FlightMenuState extends State<_FlightMenu> {
  var _date = 0;

  @override
  Widget build(BuildContext context) => _OpenMenu(
    name: _flightsName,
    items: [
      const StratumMenuItem.slot(
        child: _TimeRange(label: _departure, fromHour: 6, toHour: 18),
      ),
      const StratumMenuItem.slot(
        child: _TimeRange(label: _arrival, fromHour: 8, toHour: 22),
      ),
      StratumMenuItem.groupHeading(_arrivalDate.of(context)),
      for (final (index, date) in _dates.indexed)
        StratumMenuItem.radio(
          label: date.of(context),
          value: _date == index,
          onChanged: (_) => setState(() => _date = index),
        ),
    ],
  );
}

// MARK: - Filter by label

const _labelsName = SampleText(th: 'ป้ายกำกับ', en: 'Labels');
const _searchLabels = SampleText(th: 'ค้นหาป้ายกำกับ', en: 'Search labels');
const _core = SampleText(th: 'ส่วนหลัก', en: 'Core');
const _api = SampleText(th: 'API', en: 'API');
const _admin = SampleText(th: 'ผู้ดูแลระบบ', en: 'Admin');
const _search = SampleText(th: 'การค้นหา', en: 'Search');
const _renderer = SampleText(th: 'ตัวเรนเดอร์', en: 'Renderer');
const _redesign = SampleText(th: 'ออกแบบใหม่', en: 'Redesign');
const _deleteFilters = SampleText(th: 'ลบตัวกรอง', en: 'Delete filters');
const _noMatch = SampleText(th: 'ไม่พบป้ายกำกับ', en: 'No matching label');
const _labels = [_core, _api, _admin, _search, _renderer, _redesign];

class _LabelMenu extends StatefulWidget {
  const _LabelMenu();

  @override
  State<_LabelMenu> createState() => _LabelMenuState();
}

class _LabelMenuState extends State<_LabelMenu> {
  final _checked = {_api, _search};
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final reportDelete = reportCallback(context, _deleteFilters.en);
    final query = _query.toLowerCase();
    final matches = [
      for (final label in _labels)
        if (label.of(context).toLowerCase().contains(query)) label,
    ];
    return _OpenMenu(
      name: _labelsName,
      items: [
        StratumMenuItem.textField(
          placeholder: _searchLabels.of(context),
          semanticLabel: _searchLabels.of(context),
          onChanged: (text) => setState(() => _query = text),
        ),
        for (final label in matches)
          StratumMenuItem.checkbox(
            label: label.of(context),
            value: _checked.contains(label),
            onChanged: (next) => setState(
              () => next ? _checked.add(label) : _checked.remove(label),
            ),
          ),
        if (matches.isEmpty)
          StratumMenuItem.slot(
            child: Semantics(
              liveRegion: true,
              child: Text(
                _noMatch.of(context),
                style: StratumTextStyle.paragraph.s16.colorPrimary.build(
                  context,
                ),
              ),
            ),
          ),
        const StratumMenuItem.divider(),
        StratumMenuItem.action(
          label: _deleteFilters.of(context),
          lead: const StratumIconContent.icon(PhosphorIconsRegular.trash),
          isDestructive: true,
          onPressed: () {
            reportDelete();
            setState(_checked.clear);
          },
        ),
      ],
    );
  }
}

// MARK: - Edit a slide

const _slideName = SampleText(th: 'คำสั่งของสไลด์', en: 'Slide actions');
const _newSlide = SampleText(th: 'สไลด์ใหม่', en: 'New slide');
const _skipSlide = SampleText(th: 'ข้ามสไลด์', en: 'Skip slide');
const _cut = SampleText(th: 'ตัด', en: 'Cut');
const _copy = SampleText(th: 'คัดลอก', en: 'Copy');
const _paste = SampleText(th: 'วาง', en: 'Paste');
const _duplicate = SampleText(th: 'ทำสำเนา', en: 'Duplicate');
const _delete = SampleText(th: 'ลบ', en: 'Delete');

/// Whether focus sits in a gallery menu other than the slide commands, such as
/// in the search field of the label filter.
bool _isInAnotherMenu() {
  final menu = FocusManager.instance.primaryFocus?.context
      ?.findAncestorWidgetOfExactType<_OpenMenu>();
  return menu != null && menu.name != _slideName;
}

/// The slide commands, run by their keys or by a press of their row; Paste
/// waits until a Cut or a Copy.
class _SlideMenu extends StatefulWidget {
  const _SlideMenu();

  @override
  State<_SlideMenu> createState() => _SlideMenuState();
}

class _SlideMenuState extends State<_SlideMenu> {
  var _canPaste = false;

  @override
  Widget build(BuildContext context) {
    final reportCut = reportCallback(context, _cut.en);
    final reportCopy = reportCallback(context, _copy.en);
    void holdClip(VoidCallback report) {
      report();
      setState(() => _canPaste = true);
    }

    StratumKeyboardShortcut shortcut(
      SampleText name,
      StratumKey key, {
      StratumKey modifier = const StratumKey.primary(),
      VoidCallback? onInvoked,
      bool disabled = false,
    }) => StratumKeyboardShortcut(
      id: name.en,
      keys: [modifier, key],
      onInvoked: onInvoked ?? reportCallback(context, name.en),
      disabled: disabled,
    );

    final newSlide = shortcut(
      _newSlide,
      const StratumKey.character('M'),
      modifier: const StratumKey.control(),
    );
    final cut = shortcut(
      _cut,
      const StratumKey.character('X'),
      onInvoked: () => holdClip(reportCut),
    );
    final copy = shortcut(
      _copy,
      const StratumKey.character('C'),
      onInvoked: () => holdClip(reportCopy),
    );
    final paste = shortcut(
      _paste,
      const StratumKey.character('V'),
      disabled: !_canPaste,
    );
    final duplicate = shortcut(_duplicate, const StratumKey.character('D'));
    final delete = StratumKeyboardShortcut(
      id: _delete.en,
      keys: const [StratumKey.character('⌫')],
      onInvoked: reportCallback(context, _delete.en),
    );

    StratumMenuItem row(
      SampleText label,
      IconData icon,
      StratumKeyboardShortcut shortcut, {
      bool isDestructive = false,
    }) => StratumMenuItem.action(
      label: label.of(context),
      lead: StratumIconContent.icon(icon),
      shortcut: shortcut,
      disabled: shortcut.disabled,
      isDestructive: isDestructive,
      onPressed: shortcut.onInvoked,
    );

    final items = [
      row(_newSlide, PhosphorIconsRegular.plus, newSlide),
      _action(context, _skipSlide, icon: PhosphorIconsRegular.skipForward),
      const StratumMenuItem.divider(),
      row(_cut, PhosphorIconsRegular.scissors, cut),
      row(_copy, PhosphorIconsRegular.copy, copy),
      row(_paste, PhosphorIconsRegular.clipboard, paste),
      row(_duplicate, PhosphorIconsRegular.copySimple, duplicate),
      const StratumMenuItem.divider(),
      row(_delete, PhosphorIconsRegular.trash, delete, isDestructive: true),
    ];
    return StratumShortcutScope(
      // The scope hears keys wherever focus sits, so keys pressed in another
      // menu of the page are dropped here.
      shortcuts: [
        for (final declared in [newSlide, cut, copy, paste, duplicate, delete])
          declared.copyWith(
            onInvoked: () {
              if (!_isInAnotherMenu()) declared.onInvoked();
            },
          ),
      ],
      child: _OpenMenu(name: _slideName, items: items),
    );
  }
}

// MARK: - A team workspace

const _workspaceName = SampleText(th: 'เวิร์กสเปซ', en: 'Workspace');
const _company = SampleText(th: 'Stratum Inc.', en: 'Stratum Inc.');
const _upgrade = SampleText(
  th: 'อัปเกรดเพื่อสร้างเอกสารได้ไม่จำกัด',
  en: 'Upgrade for unlimited docs',
);
const _docsUsed = SampleText(
  th: 'ทีมของคุณใช้เอกสารไป 25 จาก 50 ฉบับ',
  en: 'Your team used 25 of 50 docs.',
);
const _teamSettings = SampleText(th: 'ตั้งค่าทีม', en: 'Team settings');
const _members = SampleText(th: 'สมาชิกและผู้เยี่ยมชม', en: 'Members & guests');
const _invite = SampleText(th: 'เชิญคน', en: 'Invite people');
const _roles = SampleText(th: 'จัดการบทบาท', en: 'Manage roles');
const _download = SampleText(th: 'ดาวน์โหลดแอป Mac', en: 'Download Mac app');
const _darkMode = SampleText(th: 'โหมดมืด', en: 'Dark mode');
const _signOut = SampleText(th: 'ออกจากระบบ', en: 'Sign out');

/// The share of the documents the team used.
const _usedShare = 0.5;

class _WorkspaceMenu extends StatefulWidget {
  const _WorkspaceMenu();

  @override
  State<_WorkspaceMenu> createState() => _WorkspaceMenuState();
}

class _WorkspaceMenuState extends State<_WorkspaceMenu> {
  /// Null until switched, so the toggle follows the theme till then.
  bool? _isDark;

  @override
  Widget build(BuildContext context) => _OpenMenu(
    name: _workspaceName,
    items: [
      _action(context, _company),
      StratumMenuItem.slot(
        child: StratumProgressBar(
          value: _usedShare,
          label: _upgrade.of(context),
          showLabel: true,
          helperText: _docsUsed.of(context),
          colored: true,
          size: WidgetSize.small,
        ),
      ),
      _action(context, _teamSettings, icon: PhosphorIconsRegular.gearSix),
      StratumMenuItem.action(
        label: _members.of(context),
        lead: const StratumIconContent.icon(PhosphorIconsRegular.users),
        submenu: [_action(context, _invite), _action(context, _roles)],
      ),
      _action(context, _download, icon: PhosphorIconsRegular.downloadSimple),
      StratumMenuItem.toggle(
        label: _darkMode.of(context),
        lead: const StratumIconContent.icon(PhosphorIconsRegular.moon),
        value: _isDark ?? Theme.of(context).brightness == Brightness.dark,
        onChanged: (next) => setState(() => _isDark = next),
      ),
      const StratumMenuItem.divider(),
      _action(context, _signOut, icon: PhosphorIconsRegular.signOut),
    ],
  );
}

// MARK: - Split rows

/// One split row of a settings menu: its texts and its first value.
class _Setting {
  const _Setting(this.label, this.detail, {required this.isOn});

  final SampleText label;
  final SampleText detail;
  final bool isOn;
}

const _alertsName = SampleText(th: 'ตั้งค่าการแจ้งเตือน', en: 'Alert settings');
const _alerts = [
  _Setting(
    SampleText(th: 'แจ้งโปรโมชัน', en: 'Promotion alerts'),
    SampleText(th: 'เลือกเสียงและเวลา', en: 'Choose sounds and times'),
    isOn: true,
  ),
  _Setting(
    SampleText(th: 'อัปเดตคำสั่งซื้อ', en: 'Order updates'),
    SampleText(th: 'พุชและอีเมล', en: 'Push and email'),
    isOn: true,
  ),
  _Setting(
    SampleText(th: 'แจ้งเตือนความปลอดภัย', en: 'Security alerts'),
    SampleText(th: 'พุช อีเมล และ SMS', en: 'Push, email, and SMS'),
    isOn: false,
  ),
];

const _calendarsName = SampleText(th: 'ปฏิทิน', en: 'Calendars');
const _calendars = [
  _Setting(
    SampleText(th: 'ปฏิทินงาน', en: 'Work calendar'),
    SampleText(th: 'สัปดาห์นี้มี 12 กิจกรรม', en: '12 events this week'),
    isOn: true,
  ),
  _Setting(
    SampleText(th: 'ส่วนตัว', en: 'Personal'),
    SampleText(th: 'สัปดาห์นี้มี 4 กิจกรรม', en: '4 events this week'),
    isOn: true,
  ),
  _Setting(
    SampleText(th: 'วันเกิด', en: 'Birthdays'),
    SampleText(th: 'สัปดาห์นี้มี 2 กิจกรรม', en: '2 events this week'),
    isOn: false,
  ),
];

/// A menu of split rows, each switching [settings] by its control and reporting
/// a press of its text.
class _SplitMenu extends StatefulWidget {
  const _SplitMenu({
    required this.name,
    required this.settings,
    required this.isToggle,
  });

  final SampleText name;
  final List<_Setting> settings;

  /// Whether each row holds a toggle rather than a checkbox.
  final bool isToggle;

  @override
  State<_SplitMenu> createState() => _SplitMenuState();
}

class _SplitMenuState extends State<_SplitMenu> {
  late final _values = [for (final setting in widget.settings) setting.isOn];

  @override
  Widget build(BuildContext context) => _OpenMenu(
    name: widget.name,
    items: [
      for (final (index, setting) in widget.settings.indexed)
        _row(context, index, setting),
    ],
  );

  StratumMenuItem _row(BuildContext context, int index, _Setting setting) {
    void onChanged(bool next) => setState(() => _values[index] = next);
    final label = setting.label.of(context);
    final detail = setting.detail.of(context);
    final onContentPressed = reportCallback(context, setting.label.en);
    return widget.isToggle
        ? StratumMenuItem.toggle(
            label: label,
            description: detail,
            value: _values[index],
            onChanged: onChanged,
            onContentPressed: onContentPressed,
          )
        : StratumMenuItem.checkbox(
            label: label,
            description: detail,
            value: _values[index],
            onChanged: onChanged,
            onContentPressed: onContentPressed,
          );
  }
}

// MARK: - Gallery

/// The Figma examples of the popup menu, in Figma order.
final List<GalleryExample> popupMenuExamples = [
  (caption: 'A wallet account', build: _walletMenu),
  (caption: 'Switch to another project', build: _projectMenu),
  (caption: 'Filter flights by time', build: (_) => const _FlightMenu()),
  (caption: 'Filter by label', build: (_) => const _LabelMenu()),
  (caption: 'Edit a slide', build: (_) => const _SlideMenu()),
  (caption: 'A team workspace', build: (_) => const _WorkspaceMenu()),
  (
    caption: 'Choose which alerts to get',
    build: (_) =>
        const _SplitMenu(name: _alertsName, settings: _alerts, isToggle: true),
  ),
  (
    caption: 'Show or hide a calendar',
    build: (_) => const _SplitMenu(
      name: _calendarsName,
      settings: _calendars,
      isToggle: false,
    ),
  ),
];
