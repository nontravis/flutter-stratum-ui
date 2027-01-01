import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/search_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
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
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'search_top_navigation_knobs.dart';

part 'search_top_navigation.stories.g.dart';
part 'search_top_navigation.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumSearchTopNavigation(
  searchField: StratumTextInput(
    label: 'Search products',
    placeholder: 'Name or code',
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002867-535570',
  ),
  usage: _$usage,
  dos: [
    'Put it where a search field takes the place of the page title.',
    'Give searchField the outline style and the medium size.',
    'Pass an onBack callback only on a page the user can leave backwards.',
    'Give the end buttons as StratumTopNavigationActions.',
  ],
  donts: [
    'Use it when search is one action beside a title; '
        'StratumTitleTopNavigation takes that.',
    'Give the actions a search button; the bar leaves it out and a debug '
        'build reports it.',
  ],
  accessibility: [
    'The bar is one container and has no heading.',
    'Give the search field a label, since a placeholder names nothing.',
    'The Back control is named by backLabel, else the built-in Back label.',
    'Tab runs from the Back control to the field, then to the actions.',
    'The bar runs no animation, so reduced motion changes nothing in it.',
    'At a large text scale the bar grows taller.',
  ],
);

const meta = Meta(
  StratumSearchTopNavigation.new,
  argsType: SearchTopNavigationKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Search top navigation',
  path: CatalogFolder.topAndBottomNavigation,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _search = SampleText(th: 'ค้นหา', en: 'Search');
const _searchProducts = SampleText(th: 'ค้นหาสินค้า', en: 'Search products');
const _searchMembers = SampleText(th: 'ค้นหาสมาชิก', en: 'Search members');
const _searchPayees = SampleText(th: 'ค้นหาผู้รับเงิน', en: 'Search payees');
const _sortLabel = SampleText(th: 'เรียงลำดับ', en: 'Sort');
const _filterLabel = SampleText(th: 'กรอง', en: 'Filter');
const _moreLabel = SampleText(th: 'เพิ่มเติม', en: 'More');
const _closeLabel = SampleText(th: 'ปิด', en: 'Close');
const _rightGroup = SampleText(th: 'ขวา', en: 'Right');
const _productsContent = SampleText(th: 'สินค้า', en: 'Products');
const _membersContent = SampleText(th: 'สมาชิก', en: 'Members');
const _payeesContent = SampleText(th: 'ผู้รับเงิน', en: 'Payees');

/// The height of the content under the bar in a screen scene.
const _contentHeight = 240.0;

/// The width of the frame a phone scene draws in.
const _phoneWidth = 390.0;

/// The width of a side panel and of every Figma variant.
const _panelWidth = 380.0;

/// The padding of a placeholder, which makes it 40 px high as the bar's own
/// controls are.
const _slotPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);

/// The outline, medium field, with its leading search icon when [hasIcon].
StratumTextInput _field(
  BuildContext context, {
  required SampleText placeholder,
  bool hasIcon = true,
  ValueChanged<String>? onSubmitted,
}) => StratumTextInput(
  placeholder: placeholder.of(context),
  size: WidgetSize.medium,
  leftItem: hasIcon
      ? const StratumTextInputLeftItem.icon(
          icon: PhosphorIconsRegular.magnifyingGlass,
        )
      : null,
  onSubmitted: onSubmitted,
);

/// [_field] that reports its submit on screen.
StratumTextInput _liveField(
  BuildContext context, {
  required SampleText placeholder,
  bool hasIcon = true,
}) {
  final submitted = reportCallback(context, 'onSubmitted');
  return _field(
    context,
    placeholder: placeholder,
    hasIcon: hasIcon,
    onSubmitted: (_) => submitted(),
  );
}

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

/// Sort and filter, as a result list gives them.
StratumTopNavigationActions _resultActions(BuildContext context) =>
    StratumTopNavigationActions(
      sortButton: _sortButton(
        context,
        onPressed: reportCallback(context, 'onSortPressed'),
      ),
      filterButton: _filterButton(
        context,
        onPressed: reportCallback(context, 'onFilterPressed'),
      ),
    );

/// The icon color Figma binds to the search and more buttons, the one the sort
/// and filter buttons draw.
StratumIconButtonCustomStyle _standInStyle(BuildContext context) =>
    StratumIconButtonCustomStyle(
      foreground: StratumTheme.of(context).color.icon.defaults.secondary,
    );

/// Every action a search bar shows; it shows no search button.
StratumTopNavigationActions _everyAction(BuildContext context) =>
    StratumTopNavigationActions(
      sortButton: _sortButton(
        context,
        onPressed: reportCallback(context, 'onSortPressed'),
      ),
      filterButton: _filterButton(
        context,
        onPressed: reportCallback(context, 'onFilterPressed'),
      ),
      right: IntrinsicWidth(
        child: IntrinsicHeight(
          child: StratumSlot(
            name: _rightGroup.of(context),
            padding: _slotPadding,
          ),
        ),
      ),
      moreButton: StratumIconButton(
        icon: PhosphorIconsRegular.dotsThree,
        semanticLabel: _moreLabel.of(context),
        style: StratumButtonStyle.ghost,
        customStyle: _standInStyle(context),
        size: WidgetSize.medium,
        onPressed: reportCallback(context, 'onMorePressed'),
      ),
      closeButton: StratumCloseButton(
        semanticLabel: _closeLabel.of(context),
        onPressed: reportCallback(context, 'onClosePressed'),
      ),
      showSubMenu: true,
    );

final _searchFields = <RequiredPreset<StratumTextInput>>[
  RequiredPreset(
    'Search icon',
    (context) => _liveField(context, placeholder: _search),
  ),
  RequiredPreset(
    'No icon',
    (context) => _liveField(context, placeholder: _search, hasIcon: false),
  ),
];

final _actions = <Preset<StratumTopNavigationActions>>[
  const Preset.none(),
  Preset('Sort, filter', _resultActions),
  Preset('Every action', _everyAction),
];

/// A cleared text knob reads `''`; the widget takes null for the built-in label.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

/// A fresh set of knobs: one per constructor param, in constructor order.
SearchTopNavigationKnobsArgs _knobs() => SearchTopNavigationKnobsArgs(
  searchField: requiredPresetKnob('searchField', _searchFields),
  actions: presetKnob('actions', _actions),
  windowSize: NullableEnumArg<WindowSize>(null, values: WindowSize.values),
);

/// The bar of the Playground; it passes each knob straight through.
StratumSearchTopNavigation _playgroundBar(
  BuildContext context,
  SearchTopNavigationKnobsArgs args,
) => StratumSearchTopNavigation(
  searchField: args.searchField.valueOf(context),
  backLabel: _textOrNull(args.backLabel),
  actions: args.actions.build(context),
  position: args.position,
  fullWidth: args.fullWidth,
  primary: args.primary,
  windowSize: args.windowSize,
  themeMode: args.themeMode,
  onBack: args.back ? reportCallback(context, 'onBack') : null,
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: _playgroundBar,
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SearchTopNavigationKnobsArgs _fixedKnobs() =>
    SearchTopNavigationKnobsArgs.fixed(
      searchField: _searchFields.first,
      actions: _actions.first,
    );

/// The component of a story that draws its own layout through `setup`, which
/// drops this child.
StratumSearchTopNavigation _frameChild(
  BuildContext context,
  SearchTopNavigationKnobsArgs args,
) => const StratumSearchTopNavigation(searchField: StratumTextInput());

/// [bar] at [width] px, drawn at full size: a stage narrower than [width]
/// scrolls the frame sideways and never shrinks the bar.
Widget _frame(Widget bar, {required double width}) => SidewaysSample(
  crossAxisAlignment: CrossAxisAlignment.start,
  child: SizedBox(width: width, child: bar),
);

/// [bar] over the content called [content], in a frame [width] px wide.
Widget _screen(
  BuildContext context,
  Widget bar, {
  required SampleText content,
  required double width,
}) => _frame(
  ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      bar,
      StratumSlot(name: content.of(context), height: _contentHeight),
    ],
  ),
  width: width,
);

Widget _productsScene(BuildContext context) => _screen(
  context,
  StratumSearchTopNavigation(
    windowSize: WindowSize.mobile,
    fullWidth: true,
    searchField: _liveField(context, placeholder: _searchProducts),
    actions: _resultActions(context),
    onBack: reportCallback(context, 'onBack'),
  ),
  content: _productsContent,
  width: _phoneWidth,
);

Widget _membersScene(BuildContext context) => _screen(
  context,
  StratumSearchTopNavigation(
    windowSize: WindowSize.desktop,
    position: StratumTopNavigationPosition.rightSide,
    fullWidth: true,
    searchField: _liveField(context, placeholder: _searchMembers),
    onBack: reportCallback(context, 'onBack'),
  ),
  content: _membersContent,
  width: _panelWidth,
);

Widget _payeesScene(BuildContext context) => _screen(
  context,
  StratumSearchTopNavigation(
    windowSize: WindowSize.mobile,
    fullWidth: true,
    primary: false,
    searchField: _liveField(context, placeholder: _searchPayees),
    onBack: reportCallback(context, 'onBack'),
  ),
  content: _payeesContent,
  width: _phoneWidth,
);

/// One Figma variant of the bar: the look it sets.
final class _Variant {
  const _Variant({
    required this.caption,
    required this.windowSize,
    required this.fullWidth,
    this.position = StratumTopNavigationPosition.normal,
  });

  final String caption;
  final WindowSize windowSize;
  final bool fullWidth;
  final StratumTopNavigationPosition position;
}

const _variants = <_Variant>[
  _Variant(
    caption: '⬒ layout=MOBILE, 🔘 fullWidth=True · 40002867:535266',
    windowSize: WindowSize.mobile,
    fullWidth: true,
  ),
  _Variant(
    caption: '⬒ layout=MOBILE, 🔘 fullWidth=False · 40002867:535340',
    windowSize: WindowSize.mobile,
    fullWidth: false,
  ),
  _Variant(
    caption: '⬒ layout=RIGHT_SIDE, 🔘 fullWidth=True · 40002867:535414',
    windowSize: WindowSize.desktop,
    fullWidth: true,
    position: StratumTopNavigationPosition.rightSide,
  ),
  _Variant(
    caption: '⬒ layout=RIGHT_SIDE, 🔘 fullWidth=False · 40002867:535492',
    windowSize: WindowSize.desktop,
    fullWidth: false,
    position: StratumTopNavigationPosition.rightSide,
  ),
];

/// The bar of [variant] with every part Figma shows by default: the field with
/// its own sample text, sort, filter, and the right slot at its Figma size.
StratumSearchTopNavigation _variantBar(
  BuildContext context,
  _Variant variant,
) => StratumSearchTopNavigation(
  windowSize: variant.windowSize,
  fullWidth: variant.fullWidth,
  position: variant.position,
  searchField: _field(context, placeholder: _search),
  actions: StratumTopNavigationActions(
    sortButton: _sortButton(context, onPressed: () {}),
    filterButton: _filterButton(context, onPressed: () {}),
    right: StratumSlot(
      name: _rightGroup.of(context),
      width: 77,
      height: 40,
      padding: EdgeInsets.zero,
    ),
  ),
  onBack: () {},
);

VariantSection _variantSection(
  BuildContext context,
  String title,
  StratumTopNavigationPosition position,
) => VariantSection(
  title: title,
  cells: [
    for (final variant in _variants)
      if (variant.position == position)
        VariantCell(
          caption: variant.caption,
          child: _frame(_variantBar(context, variant), width: _panelWidth),
        ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => Builder(
    builder: (context) => VariantsGrid(
      sections: [
        _variantSection(context, 'mobile', StratumTopNavigationPosition.normal),
        _variantSection(
          context,
          'desktop, right side',
          StratumTopNavigationPosition.rightSide,
        ),
      ],
    ),
  ),
);

/// The bar the Accessibility scenarios draw: a product search on a phone, with
/// the field named as an app should name it.
Widget _searchBar(BuildContext context) => StratumSearchTopNavigation(
  windowSize: WindowSize.mobile,
  fullWidth: true,
  searchField: StratumTextInput(
    label: _searchProducts.of(context),
    size: WidgetSize.medium,
  ),
  actions: StratumTopNavigationActions(
    sortButton: _sortButton(context, onPressed: () {}),
    filterButton: _filterButton(context, onPressed: () {}),
  ),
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
    build: _searchBar,
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _searchBar, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: 'Retail - search products with sort and filter',
      scene: _productsScene,
    ),
    ExampleScenario(
      name: 'Team chat - search members beside the page',
      scene: _membersScene,
    ),
    ExampleScenario(
      name: 'Banking - search inside a modal',
      scene: _payeesScene,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
