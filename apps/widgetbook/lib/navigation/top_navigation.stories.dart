import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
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
    'Give every page one top bar for its brand and the app\'s own navigation.',
    'On a phone, put the page\'s buttons in right as top navigation actions.',
    'Center a phone bar only with at most two actions on each side.',
  ],
  donts: [
    'Use it to name a page or hold Back; the title top navigation takes that.',
    'Use it for the main navigation of a persistent side panel; the side '
        'navigation takes that.',
  ],
  accessibility: [
    'The bar is one container and adds no name of its own.',
    'A phone brand bar has no heading, so the page\'s content gives one.',
    'Tab runs from the start of the row to its end, and each nested button '
        'owns its focus ring.',
    'The bar runs no animation, so reduced motion changes nothing in it.',
    'At a large text scale the bar grows taller.',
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

const _searchLabel = SampleText(th: 'ค้นหา', en: 'Search');
const _filterLabel = SampleText(th: 'กรอง', en: 'Filter');
const _minimizeLabel = SampleText(th: 'ย่อ', en: 'Minimize');
const _homeLabel = SampleText(th: 'หน้าแรก', en: 'Home');
const _projectsLabel = SampleText(th: 'โปรเจกต์', en: 'Projects');
const _editorLabel = SampleText(th: 'ตัวแก้ไข', en: 'Editor');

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

/// The width of a search field in the bar's center.
const _searchWidth = 320.0;

/// The width of the frame a desktop scene draws at.
const _desktopWidth = 1200.0;

/// The width of the frame a mobile scene draws in.
const _phoneWidth = 390.0;

/// A search field the way the bar documents it: outline style, medium size.
StratumTextInput _searchField(BuildContext context) =>
    StratumTextInput(placeholder: _searchLabel.of(context));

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

/// A trail section called [label] that reports its tap.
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

/// A fresh set of knobs: one per constructor param, in constructor order, then
/// the `brand` helper.
TopNavigationKnobsArgs _knobs() => TopNavigationKnobsArgs(
  minimizeButton: presetKnob('minimizeButton', _minimizeButtons),
  windowSize: NullableEnumArg<WindowSize>(null, values: WindowSize.values),
);

/// The bar of the Playground: the `brand` knob picks the brand constructor,
/// which takes no left part and no align.
StratumTopNavigation _playgroundBar(
  BuildContext context,
  TopNavigationKnobsArgs args,
) {
  final brand = _slotOf(context, args.brand, name: 'brand');
  final center = _slotOf(context, args.center, name: 'center');
  final right = _slotOf(context, args.right, name: 'right');
  final minimizeButton = args.minimizeButton.build(context);
  if (brand != null) {
    return StratumTopNavigation.brand(
      brand: brand,
      center: center,
      right: right,
      minimizeButton: minimizeButton,
      fullWidth: args.fullWidth,
      primary: args.primary,
      windowSize: args.windowSize,
      themeMode: args.themeMode,
    );
  }
  return StratumTopNavigation(
    left: _slotOf(context, args.left, name: 'left'),
    center: center,
    right: right,
    minimizeButton: minimizeButton,
    align: args.align,
    fullWidth: args.fullWidth,
    primary: args.primary,
    windowSize: args.windowSize,
    themeMode: args.themeMode,
  );
}

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: _playgroundBar,
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TopNavigationKnobsArgs _fixedKnobs() =>
    TopNavigationKnobsArgs.fixed(minimizeButton: _minimizeButtons.first);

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
  StratumTopNavigation.brand(
    windowSize: WindowSize.desktop,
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

/// One Figma variant of the bar: the look it sets and the frame it is drawn in.
final class _Variant {
  const _Variant({
    required this.caption,
    required this.width,
    required this.windowSize,
    required this.fullWidth,
    this.isBrand = false,
    this.align = StratumTopNavigationAlign.start,
  });

  final String caption;
  final double width;
  final WindowSize windowSize;
  final bool fullWidth;
  final bool isBrand;
  final StratumTopNavigationAlign align;
}

const _variants = <_Variant>[
  _Variant(
    caption:
        '🖥️ platform=DESKTOP, 🔖 type=BRAND, '
        '🔘 fullWidth=False, 📍 align=START '
        '· 56801:15640',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    fullWidth: false,
    isBrand: true,
  ),
  _Variant(
    caption:
        '🖥️ platform=DESKTOP, 🔖 type=BRAND, '
        '🔘 fullWidth=True, 📍 align=START '
        '· 3062:112135',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    fullWidth: true,
    isBrand: true,
  ),
  _Variant(
    caption:
        '🖥️ platform=DESKTOP, 🔖 type=BASE, '
        '🔘 fullWidth=False, 📍 align=START '
        '· 3053:111306',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    fullWidth: false,
  ),
  _Variant(
    caption:
        '🖥️ platform=DESKTOP, 🔖 type=BASE, '
        '🔘 fullWidth=True, 📍 align=START '
        '· 3062:112141',
    width: 1440.0,
    windowSize: WindowSize.desktop,
    fullWidth: true,
  ),
  _Variant(
    caption:
        '🖥️ platform=MOBILE, 🔖 type=BRAND, '
        '🔘 fullWidth=True, 📍 align=START '
        '· 56802:21155',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: true,
    isBrand: true,
  ),
  _Variant(
    caption:
        '🖥️ platform=MOBILE, 🔖 type=BRAND, '
        '🔘 fullWidth=False, 📍 align=START '
        '· 40001289:8789',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: false,
    isBrand: true,
  ),
  _Variant(
    caption:
        '🖥️ platform=MOBILE, 🔖 type=BASE, '
        '🔘 fullWidth=True, 📍 align=START '
        '· 3052:109555',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: true,
  ),
  _Variant(
    caption:
        '🖥️ platform=MOBILE, 🔖 type=BASE, '
        '🔘 fullWidth=False, 📍 align=START '
        '· 40001289:8805',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: false,
  ),
  _Variant(
    caption:
        '🖥️ platform=MOBILE, 🔖 type=BASE, '
        '🔘 fullWidth=True, 📍 align=CENTER '
        '· 40002694:589479',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: true,
    align: StratumTopNavigationAlign.center,
  ),
  _Variant(
    caption:
        '🖥️ platform=MOBILE, 🔖 type=BASE, '
        '🔘 fullWidth=False, 📍 align=CENTER '
        '· 40002694:589484',
    width: 380.0,
    windowSize: WindowSize.mobile,
    fullWidth: false,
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

/// The slot sizes Figma draws for a look; `start` is the left or brand part.
final class _SlotSizes {
  const _SlotSizes({
    required this.start,
    required this.center,
    required this.right,
  });

  final Size start;
  final Size center;
  final Size right;
}

/// The center placeholder of a centered base bar, which leaves both sides the
/// width of the wider one.
const _centeredCenter = Size(210, 40);

/// The slot sizes Figma draws for [variant].
_SlotSizes _slotSizesOf(_Variant variant) {
  if (variant.windowSize == WindowSize.mobile) {
    if (variant.isBrand) {
      return const _SlotSizes(
        start: Size(142, 40),
        center: Size(145, 40),
        right: Size(77, 40),
      );
    }
    return _SlotSizes(
      start: const Size(69, 40),
      center: variant.align == StratumTopNavigationAlign.center
          ? _centeredCenter
          : const Size(218, 40),
      right: const Size(77, 40),
    );
  }
  final isFull = variant.fullWidth;
  return variant.isBrand
      ? _SlotSizes(
          start: const Size(184, 48),
          center: Size(isFull ? 868 : 448, 32),
          right: const Size(280, 32),
        )
      : _SlotSizes(
          start: const Size(280, 32),
          center: Size(isFull ? 772 : 352, 32),
          right: const Size(280, 32),
        );
}

/// The bar of [variant] with every part Figma shows by default, each slot at
/// its Figma size. Figma hides the minimize button by default.
StratumTopNavigation _variantBar(BuildContext context, _Variant variant) {
  final sizes = _slotSizesOf(variant);
  Widget part(SampleText name, Size size) =>
      _sized(name, context, size.width, size.height);
  final center = part(_centerGroup, sizes.center);
  final right = part(_rightGroup, sizes.right);
  if (variant.isBrand) {
    return StratumTopNavigation.brand(
      windowSize: variant.windowSize,
      fullWidth: variant.fullWidth,
      brand: part(_brandGroup, sizes.start),
      center: center,
      right: right,
    );
  }
  return StratumTopNavigation(
    windowSize: variant.windowSize,
    fullWidth: variant.fullWidth,
    align: variant.align,
    left: part(_leftGroup, sizes.start),
    center: center,
    right: right,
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
          'desktop',
          (variant) => variant.windowSize == WindowSize.desktop,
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
      ],
    ),
  ),
);

/// The bar the Accessibility scenarios draw: a desktop bar with its minimize
/// button, the one control the bar places itself.
Widget _minimizeBar(BuildContext context) => StratumTopNavigation(
  windowSize: WindowSize.desktop,
  minimizeButton: StratumIconButton(
    icon: PhosphorIconsRegular.sidebarSimple,
    semanticLabel: _minimizeLabel.of(context),
    style: StratumButtonStyle.ghost,
    size: WidgetSize.large,
    onPressed: () {},
  ),
  left: _group(context, _brandGroup),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มย่อ', en: 'Minimize button'),
    cue: const SampleText(
      th: 'ไอคอนแถบข้างและชื่อย่อ',
      en: 'The sidebar icon and the Minimize name',
    ),
    build: _minimizeBar,
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _minimizeBar,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: 'Marketplace - a centred desktop bar',
      scene: _centredScene,
    ),
    ExampleScenario(
      name: 'Streaming - a desktop bar with the brand name',
      scene: _brandNameScene,
    ),
    ExampleScenario(
      name: 'Documentation - a full-width bar with section links',
      scene: _sectionLinksScene,
    ),
    ExampleScenario(
      name: 'Retail - a full-width bar with a catalog button',
      scene: _catalogButtonScene,
    ),
    ExampleScenario(
      name: 'Design tool - an editor bar with a breadcrumb trail',
      scene: _editorScene,
    ),
    ExampleScenario(
      name: 'Food delivery - a mobile bar with a search field',
      scene: _mobileSearchScene,
    ),
    ExampleScenario(
      name: 'Banking - a mobile bar with no center',
      scene: _mobileNoCenterScene,
    ),
    ExampleScenario(
      name: 'Travel - a mobile bar with no left part',
      scene: _mobileNoLeftScene,
    ),
    ExampleScenario(
      name: 'Real estate - a mobile bar with a filter chip in the search field',
      scene: _mobileChipScene,
    ),
    ExampleScenario(
      name: 'Social - a mobile bar with view links',
      scene: _mobileViewLinksScene,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
