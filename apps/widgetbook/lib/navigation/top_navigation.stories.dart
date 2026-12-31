import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_parts.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'top_navigation_knobs.dart';
import '../kit/sideways_sample.dart';

part 'top_navigation.stories.g.dart';
part 'top_navigation.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumTopNavigation(
  windowSize: WindowSize.desktop,
  left: StratumSlot(name: 'Brand'),
  right: StratumSlot(name: 'Profile'),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3009-129728',
  ),
  usage: _$usage,
  dos: [
    'Give every page one top bar for its brand or title and its page-level '
        'actions.',
    'Pass an onBack callback only on a page the user can leave backwards.',
    'Keep the title to the current page name, short enough for one line.',
  ],
  donts: [
    'Use it for the main navigation of a persistent side panel; the side '
        'navigation takes that.',
    'Pass a part the look does not draw; the bar drops it and a debug build '
        'reports it.',
  ],
  accessibility: [
    'The bar is one container, and the title reads as a heading.',
    'The Back control is named by backLabel, else the built-in Back label.',
    'Tab runs from the start of the row to its end, and each nested button '
        'owns its focus ring.',
    'The bar runs no animation, so reduced motion changes nothing in it.',
    'At a large text scale the title ends in an ellipsis on one line and the '
        'bar grows taller.',
  ],
);

const meta = Meta(StratumTopNavigation.new, argsType: TopNavigationKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Top navigation',
  path: CatalogFolder.topAndBottomNavigation,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _settings = SampleText(th: 'การตั้งค่า', en: 'Settings');
const _longTitle = SampleText(
  th: 'การตั้งค่าบัญชีและความเป็นส่วนตัวของผู้ใช้งานทั้งหมดในองค์กร',
  en: 'Account settings and privacy for every member of the organization',
);
const _searchLabel = SampleText(th: 'ค้นหา', en: 'Search');
const _sortLabel = SampleText(th: 'เรียงลำดับ', en: 'Sort');
const _filterLabel = SampleText(th: 'กรอง', en: 'Filter');
const _closeLabel = SampleText(th: 'ปิด', en: 'Close');
const _minimizeLabel = SampleText(th: 'ย่อ', en: 'Minimize');
const _betaLabel = SampleText(th: 'เบต้า', en: 'Beta');
const _homeLabel = SampleText(th: 'หน้าแรก', en: 'Home');
const _projectsLabel = SampleText(th: 'โปรเจกต์', en: 'Projects');
const _editorLabel = SampleText(th: 'ตัวแก้ไข', en: 'Editor');
const _workspaceLabel = SampleText(th: 'พื้นที่ทำงาน', en: 'Workspace');
const _designSystemLabel = SampleText(th: 'ระบบดีไซน์', en: 'Design system');
const _componentsLabel = SampleText(th: 'คอมโพเนนต์', en: 'Components');

/// The names of the placeholders the Example scenes and Variants draw, one for
/// each group of parts an app puts in a cell.
const _brandCatalogGroup = SampleText(
  th: 'แบรนด์, แคตตาล็อก',
  en: 'Brand, Catalog',
);
const _newBellProfileGroup = SampleText(
  th: 'ใหม่, แจ้งเตือน, โปรไฟล์',
  en: 'New, Bell, Profile',
);
const _logoAndNameGroup = SampleText(th: 'โลโก้และชื่อ', en: 'Logo and name');
const _menuItemsGroup = SampleText(th: 'รายการเมนู', en: 'Menu items');
const _brandLinksGroup = SampleText(th: 'แบรนด์, ลิงก์', en: 'Brand, Links');
const _linksProfileGroup = SampleText(
  th: 'ลิงก์, โปรไฟล์',
  en: 'Links, Profile',
);
const _linksSignUpGroup = SampleText(
  th: 'ลิงก์, สมัครสมาชิก',
  en: 'Links, Sign Up',
);
const _viewLinksGroup = SampleText(th: 'ลิงก์มุมมอง', en: 'View links');
const _askAiIconsModeGroup = SampleText(
  th: 'ถาม AI, ไอคอน, โหมด',
  en: 'Ask AI, Icons, Mode',
);
const _logoGroup = SampleText(th: 'โลโก้', en: 'Logo');
const _menuGroup = SampleText(th: 'เมนู', en: 'Menu');
const _bellMenuGroup = SampleText(th: 'แจ้งเตือน, เมนู', en: 'Bell, Menu');
const _signUpGroup = SampleText(th: 'สมัครสมาชิก', en: 'Sign Up');
const _leftGroup = SampleText(th: 'ซ้าย', en: 'Left');
const _centerGroup = SampleText(th: 'กลาง', en: 'Center');
const _rightGroup = SampleText(th: 'ขวา', en: 'Right');
const _brandGroup = SampleText(th: 'แบรนด์', en: 'Brand');

const _galleryTitle = SampleText(th: 'แกลเลอรี', en: 'Gallery');
const _galleryContent = SampleText(th: 'รูปภาพ', en: 'Photos');

/// The height of the content under the bar in a phone screen scene.
const _contentHeight = 240.0;

/// The width of a search field in the bar's center.
const _searchWidth = 320.0;

/// The width of the frame a desktop scene draws at.
const _desktopWidth = 1200.0;

/// The width of the frame a mobile scene draws in.
const _phoneWidth = 390.0;

/// A search field the way the bar documents it: outline style, medium size.
StratumTextInput _searchField(BuildContext context) =>
    StratumTextInput(placeholder: _searchLabel.of(context));

final _titles = <Preset<String>>[
  const Preset.none(),
  Preset('Settings', (context) => _settings.of(context)),
  Preset('Long title', (context) => _longTitle.of(context)),
];

final _searchFields = <Preset<StratumTextInput>>[
  const Preset.none(),
  Preset('Search field', _searchField),
];

final _badges = <Preset<StratumBadge>>[
  const Preset.none(),
  Preset('Badge', (context) => StratumBadge(label: _betaLabel.of(context))),
];

final _breadcrumbs = <Preset<StratumBreadcrumb>>[
  const Preset.none(),
  Preset(
    'Breadcrumb trail',
    (context) =>
        StratumBreadcrumb(items: _trail(context), size: WidgetSize.large),
  ),
  Preset(
    'Long breadcrumb trail',
    (context) =>
        StratumBreadcrumb(items: _longTrail(context), size: WidgetSize.large),
  ),
];

final _sortButtons = <Preset<StratumSortButton>>[
  const Preset.none(),
  Preset(
    'Sort button',
    (context) => StratumSortButton(
      semanticLabel: _sortLabel.of(context),
      onPressed: reportCallback(context, 'onSortPressed'),
    ),
  ),
];

final _filterButtons = <Preset<StratumFilterButton>>[
  const Preset.none(),
  Preset(
    'Filter button',
    (context) => StratumFilterButton(
      semanticLabel: _filterLabel.of(context),
      onPressed: reportCallback(context, 'onFilterPressed'),
    ),
  ),
];

final _closeButtons = <Preset<StratumCloseButton>>[
  const Preset.none(),
  Preset(
    'Close button',
    (context) => StratumCloseButton(
      semanticLabel: _closeLabel.of(context),
      onPressed: reportCallback(context, 'onClosePressed'),
    ),
  ),
];

final _minimizeButtons = <Preset<StratumIconButton>>[
  const Preset.none(),
  Preset(
    'Minimize button',
    (context) => StratumIconButton(
      icon: PhosphorIconsRegular.sidebarSimple,
      semanticLabel: _minimizeLabel.of(context),
      style: StratumButtonStyle.ghost,
      size: WidgetSize.large,
      onPressed: reportCallback(context, 'onMinimizePressed'),
    ),
  ),
];

/// A trail section called [label] that reports its tap; the bar ends the trail
/// at a parent link, so every section, the last included, is one.
StratumBreadcrumbItem _link(BuildContext context, SampleText label) =>
    StratumBreadcrumbItem(
      label: label.of(context),
      onPressed: reportCallback(context, '${label.en} pressed'),
    );

/// The sections of a trail from the home page to the editor.
List<StratumBreadcrumbItem> _trail(BuildContext context) => [
  _link(context, _homeLabel),
  _link(context, _projectsLabel),
  _link(context, _editorLabel),
];

/// A trail six sections deep, long enough to shrink beside a title.
List<StratumBreadcrumbItem> _longTrail(BuildContext context) => [
  _link(context, _homeLabel),
  _link(context, _workspaceLabel),
  _link(context, _projectsLabel),
  _link(context, _designSystemLabel),
  _link(context, _componentsLabel),
  _link(context, _editorLabel),
];

/// A cleared text knob reads `''`; the widget takes null for the built-in label.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

/// A fresh set of knobs: one per constructor param, in constructor order.
TopNavigationKnobsArgs _knobs() => TopNavigationKnobsArgs(
  title: presetKnob('title', _titles),
  searchField: presetKnob('searchField', _searchFields),
  badge: presetKnob('badge', _badges),
  breadcrumbs: presetKnob('breadcrumbs', _breadcrumbs),
  sortButton: presetKnob('sortButton', _sortButtons),
  filterButton: presetKnob('filterButton', _filterButtons),
  closeButton: presetKnob('closeButton', _closeButtons),
  minimizeButton: presetKnob('minimizeButton', _minimizeButtons),
  windowSize: NullableEnumArg<WindowSize>(null, values: WindowSize.values),
);

/// Returns the position a look draws: a mobile bar and a desktop base or brand
/// bar draw the normal position, a desktop search bar the right side, and a
/// desktop title bar the one [requested].
StratumTopNavigationPosition _positionOf(
  TopNavigationPlatform platform,
  StratumTopNavigationType type,
  StratumTopNavigationPosition requested,
) {
  if (platform == TopNavigationPlatform.mobile) {
    return StratumTopNavigationPosition.normal;
  }
  return switch (type) {
    StratumTopNavigationType.base ||
    StratumTopNavigationType.brand => StratumTopNavigationPosition.normal,
    StratumTopNavigationType.search => StratumTopNavigationPosition.rightSide,
    StratumTopNavigationType.title => requested,
  };
}

/// The bar of the Playground, with each knob passed only when the look the
/// knobs pick draws its part, so the bar never reports a dropped part.
StratumTopNavigation _playgroundBar(
  BuildContext context,
  TopNavigationKnobsArgs args,
) {
  final windowSize = args.windowSize ?? context.windowSize;
  final platform = topNavigationPlatformOf(windowSize);
  final position = _positionOf(platform, args.type, args.position);
  final plan = topNavigationPartPlanOf(
    platform: platform,
    type: args.type,
    position: position,
    align: args.align,
  );
  final drawsPair =
      plan.back &&
      args.back &&
      platform == TopNavigationPlatform.desktop &&
      position == StratumTopNavigationPosition.normal;
  final brand = (plan.brandLogo || plan.brandSpot)
      ? _slotOf(context, args.brand, name: 'brand')
      : null;
  final leftDrawn = plan.left && !(plan.brandSpot && brand != null);
  return StratumTopNavigation(
    left: leftDrawn ? _slotOf(context, args.left, name: 'left') : null,
    center: plan.center ? _slotOf(context, args.center, name: 'center') : null,
    right: _slotOf(context, args.right, name: 'right'),
    title: plan.title ? args.title.build(context) : null,
    icon: plan.icon ? _slotOf(context, args.icon, name: 'icon') : null,
    brand: brand,
    searchField: plan.searchField ? args.searchField.build(context) : null,
    badge: plan.titleExtras ? args.badge.build(context) : null,
    breadcrumbs: plan.breadcrumbs ? args.breadcrumbs.build(context) : null,
    sortButton: plan.sortAndFilter ? args.sortButton.build(context) : null,
    filterButton: plan.sortAndFilter ? args.filterButton.build(context) : null,
    closeButton: plan.actions ? args.closeButton.build(context) : null,
    minimizeButton: plan.minimize ? args.minimizeButton.build(context) : null,
    searchButton: plan.searchControl
        ? _slotOf(context, args.searchButton, name: 'search')
        : null,
    infoButton: plan.titleExtras
        ? _slotOf(context, args.infoButton, name: 'info')
        : null,
    moreButton: plan.actions
        ? _slotOf(context, args.moreButton, name: 'more')
        : null,
    showSubMenu: plan.caret && args.showSubMenu,
    primary: args.primary,
    backLabel: _textOrNull(args.backLabel),
    forwardLabel: drawsPair ? _textOrNull(args.forwardLabel) : null,
    position: position,
    align: plan.centered
        ? StratumTopNavigationAlign.center
        : StratumTopNavigationAlign.start,
    fullWidth: args.fullWidth,
    windowSize: args.windowSize,
    type: args.type,
    themeMode: args.themeMode,
    onBack: plan.back && args.back ? reportCallback(context, 'onBack') : null,
    onForward: drawsPair && args.forward
        ? reportCallback(context, 'onForward')
        : null,
  );
}

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: _playgroundBar,
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TopNavigationKnobsArgs _fixedKnobs() => TopNavigationKnobsArgs.fixed(
  title: _titles.first,
  searchField: _searchFields.first,
  badge: _badges.first,
  breadcrumbs: _breadcrumbs.first,
  sortButton: _sortButtons.first,
  filterButton: _filterButtons.first,
  closeButton: _closeButtons.first,
  minimizeButton: _minimizeButtons.first,
);

/// The component of a story that draws its own layout through `setup`, which
/// drops this child.
StratumTopNavigation _frameChild(
  BuildContext context,
  TopNavigationKnobsArgs args,
) => const StratumTopNavigation();

Widget _searchSlot(BuildContext context) => ContainerLayout(
  style: const WidgetStyle(width: _searchWidth),
  child: _searchField(context),
);

/// [bar] at [width] px, drawn at full size: a stage narrower than [width]
/// scrolls the frame sideways and never shrinks the bar, and the stage's height
/// never reaches it.
Widget _frame(Widget bar, {required double width}) => SidewaysSample(
  crossAxisAlignment: CrossAxisAlignment.start,
  child: SizedBox(width: width, child: bar),
);

/// [bar] in the frame of a phone, which a mobile scene draws in.
Widget _phone(Widget bar) => _frame(bar, width: _phoneWidth);

/// [bar] in the frame of a desktop window.
Widget _desktop(Widget bar) => _frame(bar, width: _desktopWidth);

/// The padding of a placeholder, which makes it 40 px high as the bar's own
/// controls are.
const _slotPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);

/// [part] at the size of its content in both axes, since a placeholder fills
/// the room a cell gives it.
Widget _hug(Widget part) => IntrinsicWidth(child: IntrinsicHeight(child: part));

/// A placeholder called [name], hugging its label.
Widget _placeholder(String name) =>
    _hug(StratumSlot(name: name, padding: _slotPadding));

/// The widget the slot knob [preset] names; a placeholder hugs its width only,
/// so it fills the height its cell gives it and shows the bar keeps its own
/// height in the stage.
Widget? _slotOf(
  BuildContext context,
  SlotPreset preset, {
  required String name,
}) => switch (preset) {
  SlotPreset.slot => IntrinsicWidth(
    child: StratumSlot(name: name, padding: _slotPadding),
  ),
  _ => slotFor(context, preset, name: name),
};

/// A placeholder for the part group [label] lists, one slot in place of the
/// menu items, buttons, and links the app puts in a cell.
Widget _group(BuildContext context, SampleText label) =>
    _placeholder(label.of(context));

Widget _centredScene(BuildContext context) => _desktop(
  StratumTopNavigation(
    windowSize: WindowSize.desktop,
    left: _group(context, _brandCatalogGroup),
    center: _searchSlot(context),
    right: _group(context, _newBellProfileGroup),
  ),
);

Widget _brandNameScene(BuildContext context) => _desktop(
  StratumTopNavigation(
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.brand,
    brand: _group(context, _logoAndNameGroup),
    center: _group(context, _menuItemsGroup),
    right: _group(context, _newBellProfileGroup),
  ),
);

Widget _sectionLinksScene(BuildContext context) => _desktop(
  StratumTopNavigation(
    windowSize: WindowSize.desktop,
    fullWidth: true,
    left: _group(context, _brandLinksGroup),
    center: _searchSlot(context),
    right: _group(context, _linksProfileGroup),
  ),
);

Widget _catalogButtonScene(BuildContext context) => _desktop(
  StratumTopNavigation(
    windowSize: WindowSize.desktop,
    fullWidth: true,
    left: _group(context, _brandCatalogGroup),
    center: _searchSlot(context),
    right: _group(context, _linksSignUpGroup),
  ),
);

Widget _editorScene(BuildContext context) => _desktop(
  StratumTopNavigation(
    windowSize: WindowSize.desktop,
    fullWidth: true,
    left: StratumBreadcrumb(items: _trail(context), size: WidgetSize.large),
    center: _group(context, _viewLinksGroup),
    right: _group(context, _askAiIconsModeGroup),
  ),
);

StratumTopNavigation _mobileBar({
  Widget? left,
  Widget? center,
  Widget? right,
}) => StratumTopNavigation(
  windowSize: WindowSize.mobile,
  fullWidth: true,
  left: left,
  center: center,
  right: right,
);

Widget _mobileSearchScene(BuildContext context) => _phone(
  _mobileBar(
    left: _group(context, _logoGroup),
    center: _searchField(context),
    right: _group(context, _menuGroup),
  ),
);

Widget _mobileNoCenterScene(BuildContext context) => _phone(
  _mobileBar(
    left: _group(context, _logoGroup),
    right: _group(context, _bellMenuGroup),
  ),
);

Widget _mobileNoLeftScene(BuildContext context) => _phone(
  _mobileBar(center: _searchField(context), right: _group(context, _menuGroup)),
);

Widget _mobileChipScene(BuildContext context) => _phone(
  _mobileBar(
    center: StratumTextInput(
      placeholder: _searchLabel.of(context),
      leftItem: StratumTextInputLeftItem.prefix(_filterLabel.of(context)),
    ),
    right: _group(context, _signUpGroup),
  ),
);

Widget _mobileViewLinksScene(BuildContext context) => _phone(
  _mobileBar(
    center: _group(context, _viewLinksGroup),
    right: _group(context, _menuGroup),
  ),
);

Widget _modalHeaderScene(BuildContext context) => _phone(
  StratumTopNavigation(
    windowSize: WindowSize.mobile,
    fullWidth: true,
    type: StratumTopNavigationType.title,
    primary: false,
    title: _settings.of(context),
    onBack: reportCallback(context, 'onBack'),
  ),
);

Widget _centeredTitleScene(BuildContext context) => _phone(
  ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      StratumTopNavigation(
        windowSize: WindowSize.mobile,
        fullWidth: true,
        type: StratumTopNavigationType.title,
        align: StratumTopNavigationAlign.center,
        title: _galleryTitle.of(context),
        onBack: reportCallback(context, 'onBack'),
        searchButton: StratumIconButton(
          icon: PhosphorIconsRegular.magnifyingGlass,
          semanticLabel: _searchLabel.of(context),
          style: StratumButtonStyle.ghost,
          size: WidgetSize.medium,
          onPressed: reportCallback(context, 'onSearchPressed'),
        ),
      ),
      StratumSlot(name: _galleryContent.of(context), height: _contentHeight),
    ],
  ),
);

/// One Figma variant of the bar: the look it sets and the frame it is drawn in.
final class _Variant {
  const _Variant({
    required this.caption,
    required this.width,
    required this.windowSize,
    required this.type,
    required this.fullWidth,
    required this.position,
    this.align = StratumTopNavigationAlign.start,
  });

  final String caption;
  final double width;
  final WindowSize windowSize;
  final StratumTopNavigationType type;
  final bool fullWidth;
  final StratumTopNavigationPosition position;
  final StratumTopNavigationAlign align;
}

const _variants = <_Variant>[
  _Variant(
    caption: 'platform=DESKTOP, type=BRAND, fullWidth=False, position=NORMAL · 56801:15640',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.brand,
    fullWidth: false,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=DESKTOP, type=BRAND, fullWidth=True, position=NORMAL · 3062:112135',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.brand,
    fullWidth: true,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=DESKTOP, type=BASE, fullWidth=False, position=NORMAL · 3053:111306',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.base,
    fullWidth: false,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=DESKTOP, type=BASE, fullWidth=True, position=NORMAL · 3062:112141',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.base,
    fullWidth: true,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=BRAND, fullWidth=True, position=NORMAL · 56802:21155',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.brand,
    fullWidth: true,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=BRAND, fullWidth=False, position=NORMAL · 40001289:8789',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.brand,
    fullWidth: false,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=BASE, fullWidth=True, position=NORMAL · 3052:109555',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.base,
    fullWidth: true,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=BASE, fullWidth=False, position=NORMAL · 40001289:8805',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.base,
    fullWidth: false,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=TITLE, fullWidth=True, position=NORMAL · 3009:129788',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.title,
    fullWidth: true,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=TITLE, fullWidth=False, position=NORMAL · 40001289:8810',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.title,
    fullWidth: false,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=SEARCH, fullWidth=True, position=NORMAL · 3408:6882',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.search,
    fullWidth: true,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=SEARCH, fullWidth=False, position=NORMAL · 40001289:8827',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.search,
    fullWidth: false,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=DESKTOP, type=SEARCH, fullWidth=True, position=RIGHT_SIDE · 3408:7285',
    width: 380.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.search,
    fullWidth: true,
    position: StratumTopNavigationPosition.rightSide,
  ),
  _Variant(
    caption: 'platform=DESKTOP, type=SEARCH, fullWidth=False, position=RIGHT_SIDE · 40001289:8840',
    width: 380.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.search,
    fullWidth: false,
    position: StratumTopNavigationPosition.rightSide,
  ),
  _Variant(
    caption: 'platform=DESKTOP, type=TITLE, fullWidth=True, position=RIGHT_SIDE · 3346:17553',
    width: 380.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.title,
    fullWidth: true,
    position: StratumTopNavigationPosition.rightSide,
  ),
  _Variant(
    caption: 'platform=DESKTOP, type=TITLE, fullWidth=False, position=RIGHT_SIDE · 40001289:8852',
    width: 380.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.title,
    fullWidth: false,
    position: StratumTopNavigationPosition.rightSide,
  ),
  _Variant(
    caption: 'platform=DESKTOP, type=TITLE, fullWidth=False, position=NORMAL · 3052:109948',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.title,
    fullWidth: false,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=DESKTOP, type=TITLE, fullWidth=True, position=NORMAL · 3062:112147',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    type: StratumTopNavigationType.title,
    fullWidth: true,
    position: StratumTopNavigationPosition.normal,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=BASE, fullWidth=True, position=NORMAL, align=CENTER · 40002694:589479',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.base,
    fullWidth: true,
    position: StratumTopNavigationPosition.normal,
    align: StratumTopNavigationAlign.center,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=BASE, fullWidth=False, position=NORMAL, align=CENTER · 40002694:589484',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.base,
    fullWidth: false,
    position: StratumTopNavigationPosition.normal,
    align: StratumTopNavigationAlign.center,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=TITLE, fullWidth=True, position=NORMAL, align=CENTER · 40002694:589489',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.title,
    fullWidth: true,
    position: StratumTopNavigationPosition.normal,
    align: StratumTopNavigationAlign.center,
  ),
  _Variant(
    caption: 'platform=MOBILE, type=TITLE, fullWidth=False, position=NORMAL, align=CENTER · 40002694:589506',
    width: 380.0,
    windowSize: WindowSize.mobile,
    type: StratumTopNavigationType.title,
    fullWidth: false,
    position: StratumTopNavigationPosition.normal,
    align: StratumTopNavigationAlign.center,
  ),
];

/// A placeholder called [name] at the exact [width] and [height] of the part
/// Figma draws in its place.
Widget _sized(
  SampleText name,
  BuildContext context,
  double width,
  double height,
) => StratumSlot(
  name: name.of(context),
  width: width,
  height: height,
  padding: EdgeInsets.zero,
);

/// The slot sizes Figma draws for a look: one set for desktop, one for mobile.
final class _SlotSizes {
  const _SlotSizes({
    required this.left,
    required this.center,
    required this.right,
  });

  final Size left;
  final Size center;
  final Size right;
}

/// The slot sizes of a look that is tall or on a phone.
const _touchSlots = _SlotSizes(
  left: Size(69, 40),
  center: Size(218, 40),
  right: Size(77, 40),
);

/// The center placeholder of a centered base bar, which leaves both sides the
/// width of the wider one.
const _centeredSlots = _SlotSizes(
  left: Size(69, 40),
  center: Size(210, 40),
  right: Size(77, 40),
);

/// The slot sizes Figma draws for [variant]; a desktop bar in the normal
/// position has its own set for each type and width, and the left of a title
/// bar, which has no left slot, is zero.
_SlotSizes _slotSizesOf(_Variant variant) {
  final isDesktopNormal =
      variant.windowSize == WindowSize.desktop &&
      variant.position == StratumTopNavigationPosition.normal;
  if (variant.align == StratumTopNavigationAlign.center) return _centeredSlots;
  if (!isDesktopNormal) return _touchSlots;
  final isFull = variant.fullWidth;
  return switch (variant.type) {
    StratumTopNavigationType.brand => _SlotSizes(
      left: const Size(184, 48),
      center: Size(isFull ? 868 : 448, 32),
      right: const Size(280, 32),
    ),
    StratumTopNavigationType.base => _SlotSizes(
      left: const Size(280, 32),
      center: Size(isFull ? 772 : 352, 32),
      right: const Size(280, 32),
    ),
    _ => _SlotSizes(
      left: Size.zero,
      center: Size(isFull ? 800 : 380, 32),
      right: const Size(77, 32),
    ),
  };
}

/// The side of the icon box on a desktop look.
const _desktopIconSide = 20.0;

/// The side of the icon box on a touch look.
const _touchIconSide = 24.0;

/// The side of the mobile brand logo.
const _logoSide = 40.0;

const _developmentLabel = SampleText(th: 'การพัฒนา', en: 'Development');
const _backEndLabel = SampleText(th: 'แบ็กเอนด์', en: 'Back-End');
const _iconGroup = SampleText(th: 'ไอคอน', en: 'Icon');

/// A search field with the leading search icon Figma draws.
StratumTextInput _variantSearchField(BuildContext context) => StratumTextInput(
  placeholder: _searchLabel.of(context),
  leftItem: const StratumTextInputLeftItem.icon(
    icon: PhosphorIconsRegular.magnifyingGlass,
  ),
);

/// Figma's trail: a logo-only first section, then Development and Back-End.
StratumBreadcrumb _iconTrail(BuildContext context) => StratumBreadcrumb(
  size: WidgetSize.large,
  items: [
    StratumBreadcrumbItem(
      icon: _sized(_logoGroup, context, _touchIconSide, _touchIconSide),
      semanticLabel: _homeLabel.of(context),
      onPressed: () {},
    ),
    StratumBreadcrumbItem(
      label: _developmentLabel.of(context),
      onPressed: () {},
    ),
    StratumBreadcrumbItem(label: _backEndLabel.of(context), onPressed: () {}),
  ],
);

/// The bar of [variant] with every part Figma shows by default, each slot at
/// its Figma size, and Figma's own sample title. Figma hides the badge, info,
/// more, close, caret, and minimize parts by default, so the bar passes none.
StratumTopNavigation _variantBar(BuildContext context, _Variant variant) {
  final platform = topNavigationPlatformOf(variant.windowSize);
  final plan = topNavigationPartPlanOf(
    platform: platform,
    type: variant.type,
    position: variant.position,
    align: variant.align,
  );
  final isDesktop = platform == TopNavigationPlatform.desktop;
  final isRoomy =
      !isDesktop || variant.position == StratumTopNavigationPosition.rightSide;
  final sizes = _slotSizesOf(variant);
  final iconSide = isRoomy ? _touchIconSide : _desktopIconSide;
  return StratumTopNavigation(
    windowSize: variant.windowSize,
    type: variant.type,
    fullWidth: variant.fullWidth,
    position: variant.position,
    align: variant.align,
    left: plan.left && !plan.brandSpot
        ? _sized(_leftGroup, context, sizes.left.width, sizes.left.height)
        : null,
    center: plan.center
        ? _sized(_centerGroup, context, sizes.center.width, sizes.center.height)
        : null,
    right: _sized(_rightGroup, context, sizes.right.width, sizes.right.height),
    title: plan.title ? SampleTexts.title.of(context) : null,
    icon: plan.icon ? _sized(_iconGroup, context, iconSide, iconSide) : null,
    brand: plan.brandLogo
        ? _sized(_brandGroup, context, _logoSide, _logoSide)
        : plan.brandSpot
        ? _sized(_brandGroup, context, sizes.left.width, sizes.left.height)
        : null,
    searchField: plan.searchField ? _variantSearchField(context) : null,
    breadcrumbs: plan.breadcrumbs ? _iconTrail(context) : null,
    sortButton: plan.sortAndFilter
        ? StratumSortButton(
            semanticLabel: _sortLabel.of(context),
            onPressed: () {},
          )
        : null,
    filterButton: plan.sortAndFilter
        ? StratumFilterButton(
            semanticLabel: _filterLabel.of(context),
            onPressed: () {},
          )
        : null,
    searchButton: plan.searchControl
        ? StratumIconButton(
            icon: PhosphorIconsRegular.magnifyingGlass,
            semanticLabel: _searchLabel.of(context),
            style: StratumButtonStyle.ghost,
            size: WidgetSize.medium,
            onPressed: () {},
          )
        : null,
    onBack: plan.back ? () {} : null,
    onForward: plan.back && isDesktop && !isRoomy ? () {} : null,
  );
}

VariantSection _variantSection(
  BuildContext context,
  String title,
  bool Function(_Variant variant) isIn,
) => VariantSection(
  title: title,
  cells: [
    for (final variant in _variants.where(isIn))
      VariantCell(
        caption: variant.caption,
        child: _frame(_variantBar(context, variant), width: variant.width),
      ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => Builder(
    builder: (context) => VariantsGrid(
      sections: [
        _variantSection(
          context,
          'desktop, normal position',
          (variant) =>
              variant.windowSize == WindowSize.desktop &&
              variant.position == StratumTopNavigationPosition.normal,
        ),
        _variantSection(
          context,
          'mobile',
          (variant) =>
              variant.windowSize == WindowSize.mobile &&
              variant.align == StratumTopNavigationAlign.start,
        ),
        _variantSection(
          context,
          'mobile, centered',
          (variant) => variant.align == StratumTopNavigationAlign.center,
        ),
        _variantSection(
          context,
          'desktop, right side',
          (variant) =>
              variant.position == StratumTopNavigationPosition.rightSide,
        ),
      ],
    ),
  ),
);

/// The bar the Accessibility scenarios draw: a modal page header with its Back
/// control and title.
Widget _headerBar(BuildContext context) => StratumTopNavigation(
  windowSize: WindowSize.mobile,
  fullWidth: true,
  type: StratumTopNavigationType.title,
  primary: false,
  title: _settings.of(context),
  onBack: () {},
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มย้อนกลับ', en: 'Back control'),
    cue: const SampleText(
      th: 'ไอคอนลูกศรและชื่อย้อนกลับ',
      en: 'The arrow icon and the Back name',
    ),
    build: _headerBar,
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มถัดไปที่ปิดใช้งาน', en: 'Forward disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.title,
      title: _settings.of(context),
      onBack: () {},
    ),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _headerBar, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: 'Marketplace: a centred desktop bar',
      scene: _centredScene,
    ),
    ExampleScenario(
      name: 'Streaming: a desktop bar with the brand name',
      scene: _brandNameScene,
    ),
    ExampleScenario(
      name: 'Documentation: a full-width bar with section links',
      scene: _sectionLinksScene,
    ),
    ExampleScenario(
      name: 'Retail: a full-width bar with a catalog button',
      scene: _catalogButtonScene,
    ),
    ExampleScenario(
      name: 'Design tool: an editor bar with a breadcrumb trail',
      scene: _editorScene,
    ),
    ExampleScenario(
      name: 'Food delivery: a mobile bar with a search field',
      scene: _mobileSearchScene,
    ),
    ExampleScenario(
      name: 'Banking: a mobile bar with no center',
      scene: _mobileNoCenterScene,
    ),
    ExampleScenario(
      name: 'Travel: a mobile bar with no left part',
      scene: _mobileNoLeftScene,
    ),
    ExampleScenario(
      name: 'Real estate: a mobile bar with a filter chip in the search field',
      scene: _mobileChipScene,
    ),
    ExampleScenario(
      name: 'Social: a mobile bar with view links',
      scene: _mobileViewLinksScene,
    ),
    ExampleScenario(
      name: 'Gallery: a phone screen with a centered title',
      scene: _centeredTitleScene,
    ),
    ExampleScenario(
      name: 'Account: a modal page header',
      scene: _modalHeaderScene,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
