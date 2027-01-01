import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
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
import '../kit/sideways_sample.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'title_top_navigation_knobs.dart';

part 'title_top_navigation.stories.g.dart';
part 'title_top_navigation.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumTitleTopNavigation(
  windowSize: WindowSize.desktop,
  title: 'Settings',
  actions: StratumTopNavigationActions(right: StratumSlot(name: 'Profile')),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002867-533051',
  ),
  usage: _$usage,
  dos: [
    'Name one page, or one surface such as a modal or a drawer.',
    'Pass an onBack callback only on a page the user can leave backwards.',
    'Keep the title to the current page name, short enough for one line.',
    'Give the end buttons as StratumTopNavigationActions.',
  ],
  donts: [
    'Use it for the brand or the main navigation of an app; '
        'StratumTopNavigation takes that.',
    'Give a centered phone title a sort or filter button; the bar leaves it '
        'out and a debug build reports it.',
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

const meta = Meta(
  StratumTitleTopNavigation.new,
  argsType: TitleTopNavigationKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Title top navigation',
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
const _ordersTitle = SampleText(th: 'คำสั่งซื้อ', en: 'Orders');
const _searchLabel = SampleText(th: 'ค้นหา', en: 'Search');
const _sortLabel = SampleText(th: 'เรียงลำดับ', en: 'Sort');
const _filterLabel = SampleText(th: 'กรอง', en: 'Filter');
const _moreLabel = SampleText(th: 'เพิ่มเติม', en: 'More');
const _closeLabel = SampleText(th: 'ปิด', en: 'Close');
const _minimizeLabel = SampleText(th: 'ย่อ', en: 'Minimize');
const _betaLabel = SampleText(th: 'เบต้า', en: 'Beta');
const _homeLabel = SampleText(th: 'หน้าแรก', en: 'Home');
const _projectsLabel = SampleText(th: 'โปรเจกต์', en: 'Projects');
const _editorLabel = SampleText(th: 'ตัวแก้ไข', en: 'Editor');
const _developmentLabel = SampleText(th: 'การพัฒนา', en: 'Development');
const _backEndLabel = SampleText(th: 'แบ็กเอนด์', en: 'Back-End');
const _centerGroup = SampleText(th: 'กลาง', en: 'Center');
const _rightGroup = SampleText(th: 'ขวา', en: 'Right');
const _iconGroup = SampleText(th: 'ไอคอน', en: 'Icon');
const _logoGroup = SampleText(th: 'โลโก้', en: 'Logo');
const _galleryTitle = SampleText(th: 'แกลเลอรี', en: 'Gallery');
const _galleryContent = SampleText(th: 'รูปภาพ', en: 'Photos');

/// The height of the content under the bar in a phone screen scene.
const _contentHeight = 240.0;

/// The width of the frame a phone scene draws in.
const _phoneWidth = 390.0;

/// The padding of a placeholder, which makes it 40 px high as the bar's own
/// controls are.
const _slotPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);

/// The icon color Figma binds to the search and more buttons, the one the sort
/// and filter buttons draw.
StratumIconButtonCustomStyle _standInStyle(BuildContext context) =>
    StratumIconButtonCustomStyle(
      foreground: StratumTheme.of(context).color.icon.defaults.secondary,
    );

StratumIconButton _searchButton(
  BuildContext context, {
  required VoidCallback onPressed,
}) => StratumIconButton(
  icon: PhosphorIconsRegular.magnifyingGlass,
  semanticLabel: _searchLabel.of(context),
  style: StratumButtonStyle.ghost,
  customStyle: _standInStyle(context),
  size: WidgetSize.medium,
  onPressed: onPressed,
);

StratumSortButton _sortButton(
  BuildContext context, {
  required VoidCallback onPressed,
}) => StratumSortButton(
  semanticLabel: _sortLabel.of(context),
  onPressed: onPressed,
);

StratumFilterButton _filterButton(
  BuildContext context, {
  required VoidCallback onPressed,
}) => StratumFilterButton(
  semanticLabel: _filterLabel.of(context),
  onPressed: onPressed,
);

StratumIconButton _moreButton(BuildContext context) => StratumIconButton(
  icon: PhosphorIconsRegular.dotsThree,
  semanticLabel: _moreLabel.of(context),
  style: StratumButtonStyle.ghost,
  customStyle: _standInStyle(context),
  size: WidgetSize.medium,
  onPressed: reportCallback(context, 'onMorePressed'),
);

/// Sort, filter, and more, as a list page gives them.
StratumTopNavigationActions _listActions(BuildContext context) =>
    StratumTopNavigationActions(
      sortButton: _sortButton(
        context,
        onPressed: reportCallback(context, 'onSortPressed'),
      ),
      filterButton: _filterButton(
        context,
        onPressed: reportCallback(context, 'onFilterPressed'),
      ),
      moreButton: _moreButton(context),
    );

StratumTopNavigationActions _everyAction(BuildContext context) =>
    StratumTopNavigationActions(
      searchButton: _searchButton(
        context,
        onPressed: reportCallback(context, 'onSearchPressed'),
      ),
      sortButton: _sortButton(
        context,
        onPressed: reportCallback(context, 'onSortPressed'),
      ),
      filterButton: _filterButton(
        context,
        onPressed: reportCallback(context, 'onFilterPressed'),
      ),
      right: _placeholder(_rightGroup.of(context)),
      moreButton: _moreButton(context),
      closeButton: StratumCloseButton(
        semanticLabel: _closeLabel.of(context),
        onPressed: reportCallback(context, 'onClosePressed'),
      ),
      showSubMenu: true,
    );

final _titles = <Preset<String>>[
  Preset('Settings', (context) => _settings.of(context)),
  Preset('Long title', (context) => _longTitle.of(context)),
  const Preset.none(),
];

final _badges = <Preset<StratumBadge>>[
  const Preset.none(),
  Preset('Badge', (context) => StratumBadge(label: _betaLabel.of(context))),
];

final _breadcrumbs = <Preset<StratumBreadcrumb>>[
  const Preset.none(),
  Preset(
    'Breadcrumb trail',
    (context) => StratumBreadcrumb(
      size: WidgetSize.large,
      items: [
        _link(context, _homeLabel),
        _link(context, _projectsLabel),
        _link(context, _editorLabel),
      ],
    ),
  ),
];

final _actions = <Preset<StratumTopNavigationActions>>[
  const Preset.none(),
  Preset('Sort, filter, more', _listActions),
  Preset('Every action', _everyAction),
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

/// A cleared text knob reads `''`; the widget takes null for the built-in label.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

/// [part] at the size of its content in both axes, since a placeholder fills
/// the room a cell gives it.
Widget _placeholder(String name) => IntrinsicWidth(
  child: IntrinsicHeight(
    child: StratumSlot(name: name, padding: _slotPadding),
  ),
);

/// The widget the slot knob [preset] names; a placeholder hugs its width only,
/// so it fills the height its cell gives it.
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

/// [actions] without the sort and filter buttons.
StratumTopNavigationActions _withoutSortAndFilter(
  StratumTopNavigationActions actions,
) => StratumTopNavigationActions(
  searchButton: actions.searchButton,
  right: actions.right,
  moreButton: actions.moreButton,
  closeButton: actions.closeButton,
  showSubMenu: actions.showSubMenu,
);

/// A fresh set of knobs: one per constructor param, in constructor order.
TitleTopNavigationKnobsArgs _knobs() => TitleTopNavigationKnobsArgs(
  breadcrumbs: presetKnob('breadcrumbs', _breadcrumbs),
  title: presetKnob('title', _titles),
  badge: presetKnob('badge', _badges),
  actions: presetKnob('actions', _actions),
  minimizeButton: presetKnob('minimizeButton', _minimizeButtons),
  windowSize: NullableEnumArg<WindowSize>(null, values: WindowSize.values),
);

/// The bar of the Playground. It passes each knob straight through, except the
/// sort and filter buttons of a centered phone title, which a debug build
/// reports.
StratumTitleTopNavigation _playgroundBar(
  BuildContext context,
  TitleTopNavigationKnobsArgs args,
) {
  final isCenteredPhone =
      args.align == StratumTopNavigationAlign.center &&
      topNavigationLookOf(args.windowSize ?? context.windowSize) ==
          TopNavigationLook.phone;
  final actions = args.actions.build(context);
  return StratumTitleTopNavigation(
    backLabel: _textOrNull(args.backLabel),
    forwardLabel: _textOrNull(args.forwardLabel),
    breadcrumbs: args.breadcrumbs.build(context),
    icon: _slotOf(context, args.icon, name: 'icon'),
    title: args.title.build(context),
    badge: args.badge.build(context),
    infoButton: _slotOf(context, args.infoButton, name: 'info'),
    center: _slotOf(context, args.center, name: 'center'),
    actions: isCenteredPhone && actions != null
        ? _withoutSortAndFilter(actions)
        : actions,
    minimizeButton: args.minimizeButton.build(context),
    position: args.position,
    align: args.align,
    fullWidth: args.fullWidth,
    primary: args.primary,
    windowSize: args.windowSize,
    themeMode: args.themeMode,
    onBack: args.back ? reportCallback(context, 'onBack') : null,
    onForward: args.forward ? reportCallback(context, 'onForward') : null,
  );
}

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: _playgroundBar,
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TitleTopNavigationKnobsArgs _fixedKnobs() => TitleTopNavigationKnobsArgs.fixed(
  breadcrumbs: _breadcrumbs.first,
  title: _titles.first,
  badge: _badges.first,
  actions: _actions.first,
  minimizeButton: _minimizeButtons.first,
);

/// The component of a story that draws its own layout through `setup`, which
/// drops this child.
StratumTitleTopNavigation _frameChild(
  BuildContext context,
  TitleTopNavigationKnobsArgs args,
) => const StratumTitleTopNavigation();

/// [bar] at [width] px, drawn at full size: a stage narrower than [width]
/// scrolls the frame sideways and never shrinks the bar.
Widget _frame(Widget bar, {required double width}) => SidewaysSample(
  crossAxisAlignment: CrossAxisAlignment.start,
  child: SizedBox(width: width, child: bar),
);

/// [bar] in the frame of a phone, which a phone scene draws in.
Widget _phone(Widget bar) => _frame(bar, width: _phoneWidth);

Widget _centeredTitleScene(BuildContext context) => _phone(
  ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      StratumTitleTopNavigation(
        windowSize: WindowSize.mobile,
        fullWidth: true,
        align: StratumTopNavigationAlign.center,
        title: _galleryTitle.of(context),
        onBack: reportCallback(context, 'onBack'),
        actions: StratumTopNavigationActions(
          searchButton: _searchButton(
            context,
            onPressed: reportCallback(context, 'onSearchPressed'),
          ),
        ),
      ),
      StratumSlot(name: _galleryContent.of(context), height: _contentHeight),
    ],
  ),
);

Widget _modalHeaderScene(BuildContext context) => _phone(
  StratumTitleTopNavigation(
    windowSize: WindowSize.mobile,
    fullWidth: true,
    primary: false,
    title: _settings.of(context),
    onBack: reportCallback(context, 'onBack'),
  ),
);

Widget _ordersScene(BuildContext context) => _phone(
  StratumTitleTopNavigation(
    windowSize: WindowSize.mobile,
    fullWidth: true,
    title: _ordersTitle.of(context),
    onBack: reportCallback(context, 'onBack'),
    actions: _listActions(context),
  ),
);

/// One Figma variant of the bar: the look it sets and the frame it is drawn in.
final class _Variant {
  const _Variant({
    required this.caption,
    required this.width,
    required this.windowSize,
    required this.fullWidth,
    this.position = StratumTopNavigationPosition.normal,
    this.align = StratumTopNavigationAlign.start,
  });

  final String caption;
  final double width;
  final WindowSize windowSize;
  final bool fullWidth;
  final StratumTopNavigationPosition position;
  final StratumTopNavigationAlign align;

  bool get isDesktop =>
      windowSize == WindowSize.desktop &&
      position == StratumTopNavigationPosition.normal;
}

const _variants = <_Variant>[
  _Variant(
    caption:
        '⬒ layout=DESKTOP, 🔘 fullWidth=True, 📍 align=START '
        '· 40002867:532338',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    fullWidth: true,
  ),
  _Variant(
    caption:
        '⬒ layout=DESKTOP, 🔘 fullWidth=False, 📍 align=START '
        '· 40002867:532445',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    fullWidth: false,
  ),
  _Variant(
    caption:
        '⬒ layout=MOBILE, 🔘 fullWidth=True, 📍 align=START '
        '· 40002867:532551',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: true,
  ),
  _Variant(
    caption:
        '⬒ layout=MOBILE, 🔘 fullWidth=False, 📍 align=START '
        '· 40002867:532639',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: false,
  ),
  _Variant(
    caption:
        '⬒ layout=MOBILE, 🔘 fullWidth=True, 📍 align=CENTER '
        '· 40002867:532727',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: true,
    align: StratumTopNavigationAlign.center,
  ),
  _Variant(
    caption:
        '⬒ layout=MOBILE, 🔘 fullWidth=False, 📍 align=CENTER '
        '· 40002867:532801',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: false,
    align: StratumTopNavigationAlign.center,
  ),
  _Variant(
    caption:
        '⬒ layout=RIGHT_SIDE, 🔘 fullWidth=True, 📍 align=START '
        '· 40002867:532875',
    width: 380.0,
    windowSize: WindowSize.desktop,
    fullWidth: true,
    position: StratumTopNavigationPosition.rightSide,
  ),
  _Variant(
    caption:
        '⬒ layout=RIGHT_SIDE, 🔘 fullWidth=False, 📍 align=START '
        '· 40002867:532963',
    width: 380.0,
    windowSize: WindowSize.desktop,
    fullWidth: false,
    position: StratumTopNavigationPosition.rightSide,
  ),
];

/// The side of the icon box on a desktop look.
const _desktopIconSide = 20.0;

/// The side of the icon box on a touch look.
const _touchIconSide = 24.0;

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

/// The actions Figma's instance shows in [variant]: the desktop look draws only
/// the app's own items, and a centered title no sort or filter button.
StratumTopNavigationActions _variantActions(
  BuildContext context,
  _Variant variant,
) {
  final right = _sized(_rightGroup, context, 77, 40);
  if (variant.isDesktop) return StratumTopNavigationActions(right: right);
  final isStart = variant.align == StratumTopNavigationAlign.start;
  return StratumTopNavigationActions(
    searchButton: _searchButton(context, onPressed: () {}),
    sortButton: isStart ? _sortButton(context, onPressed: () {}) : null,
    filterButton: isStart ? _filterButton(context, onPressed: () {}) : null,
    right: right,
  );
}

/// The bar of [variant] with every part Figma shows by default, each slot at
/// its Figma size, and Figma's own sample title. Figma hides the badge, info,
/// more, close, caret, and minimize parts by default, so the bar passes none.
StratumTitleTopNavigation _variantBar(BuildContext context, _Variant variant) {
  final isDesktop = variant.isDesktop;
  final iconSide = isDesktop ? _desktopIconSide : _touchIconSide;
  return StratumTitleTopNavigation(
    windowSize: variant.windowSize,
    fullWidth: variant.fullWidth,
    position: variant.position,
    align: variant.align,
    title: SampleTexts.title.of(context),
    icon: _sized(_iconGroup, context, iconSide, iconSide),
    breadcrumbs: isDesktop ? _iconTrail(context) : null,
    center: isDesktop
        ? _sized(_centerGroup, context, variant.fullWidth ? 800 : 380, 32)
        : null,
    actions: _variantActions(context, variant),
    onBack: () {},
    onForward: isDesktop ? () {} : null,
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
        _variantSection(context, 'desktop', (variant) => variant.isDesktop),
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
Widget _headerBar(BuildContext context) => StratumTitleTopNavigation(
  windowSize: WindowSize.mobile,
  fullWidth: true,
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
    build: (context) => StratumTitleTopNavigation(
      windowSize: WindowSize.desktop,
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
      name: 'Gallery - a phone screen with a centered title',
      scene: _centeredTitleScene,
    ),
    ExampleScenario(
      name: 'Account - a modal page header',
      scene: _modalHeaderScene,
    ),
    ExampleScenario(
      name: 'Food delivery - orders with sort, filter, and more',
      scene: _ordersScene,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
