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
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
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
import 'top_navigation_actions_knobs.dart';

part 'top_navigation_actions.stories.g.dart';
part 'top_navigation_actions.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumTopNavigationActions(
  sortButton: StratumSortButton(semanticLabel: 'Sort', onPressed: () {}),
  filterButton: StratumFilterButton(semanticLabel: 'Filter', onPressed: () {}),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002867-532300',
  ),
  usage: _$usage,
  dos: [
    'Put it at the end of a title or search top navigation, or in the right '
        'slot of a phone top navigation.',
    'Show at most three actions on a phone, and put the rest in the more '
        'button.',
    'Give every icon-only action a name of its purpose.',
  ],
  donts: [
    'Use it for actions that finish a flow step; the bottom actions take '
        'those.',
  ],
  accessibility: [
    'Each button reads by its own name, in row order, and the caret has no '
        'screen-reader node.',
    'Tab runs search, sort, filter, the right slot, more, then close.',
    'Under right-to-left text the set mirrors.',
    'Disabled actions take no focus and no tap.',
  ],
);

const meta = Meta(
  StratumTopNavigationActions.new,
  argsType: TopNavigationActionsKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Top navigation actions',
  path: CatalogFolder.topAndBottomNavigation,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _searchLabel = SampleText(th: 'ค้นหา', en: 'Search');
const _sortLabel = SampleText(th: 'เรียงลำดับ', en: 'Sort');
const _filterLabel = SampleText(th: 'กรอง', en: 'Filter');
const _moreLabel = SampleText(th: 'เพิ่มเติม', en: 'More');
const _closeLabel = SampleText(th: 'ปิด', en: 'Close');
const _rightGroup = SampleText(th: 'ขวา', en: 'Right');
const _brandName = SampleText(th: 'แบรนด์', en: 'Brand');
const _productsTitle = SampleText(th: 'สินค้า', en: 'Products');
const _searchHotels = SampleText(th: 'ค้นหาที่พัก', en: 'Search hotels');

/// The width of the frame a phone scene draws in.
const _phoneWidth = 390.0;

/// The width of the frame a desktop scene draws in.
const _desktopWidth = 1440.0;

/// The padding of a placeholder, which makes it 40 px high as the buttons are.
const _slotPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);

/// The icon color Figma binds to the search and more buttons, the one the sort
/// and filter buttons draw.
StratumIconButtonCustomStyle _standInStyle(BuildContext context) =>
    StratumIconButtonCustomStyle(
      foreground: StratumTheme.of(context).color.icon.defaults.secondary,
    );

StratumIconButton _iconButton(
  BuildContext context, {
  required IconData icon,
  required String label,
  required VoidCallback onPressed,
}) => StratumIconButton(
  icon: icon,
  semanticLabel: label,
  style: StratumButtonStyle.ghost,
  customStyle: _standInStyle(context),
  size: WidgetSize.medium,
  onPressed: onPressed,
);

/// The callback [name] as the stage reports it, or one that does nothing on a
/// story with no report, such as Variants.
VoidCallback _reportOr(
  BuildContext context,
  String name, {
  bool quiet = false,
}) => quiet ? () {} : reportCallback(context, name);

StratumIconButton _searchButton(BuildContext context, {bool quiet = false}) =>
    _iconButton(
      context,
      icon: PhosphorIconsRegular.magnifyingGlass,
      label: _searchLabel.of(context),
      onPressed: _reportOr(context, 'onSearchPressed', quiet: quiet),
    );

StratumSortButton _sortButton(BuildContext context, {bool quiet = false}) =>
    StratumSortButton(
      semanticLabel: _sortLabel.of(context),
      onPressed: _reportOr(context, 'onSortPressed', quiet: quiet),
    );

StratumFilterButton _filterButton(BuildContext context, {bool quiet = false}) =>
    StratumFilterButton(
      semanticLabel: _filterLabel.of(context),
      onPressed: _reportOr(context, 'onFilterPressed', quiet: quiet),
    );

StratumIconButton _moreButton(BuildContext context, {bool quiet = false}) =>
    _iconButton(
      context,
      icon: PhosphorIconsRegular.dotsThree,
      label: _moreLabel.of(context),
      onPressed: _reportOr(context, 'onMorePressed', quiet: quiet),
    );

StratumCloseButton _closeButton(BuildContext context) => StratumCloseButton(
  semanticLabel: _closeLabel.of(context),
  onPressed: reportCallback(context, 'onClosePressed'),
);

final _searchButtons = <Preset<StratumIconButton>>[
  Preset('Search button', _searchButton),
  const Preset.none(),
];

final _sortButtons = <Preset<StratumSortButton>>[
  Preset('Sort button', _sortButton),
  const Preset.none(),
];

final _filterButtons = <Preset<StratumFilterButton>>[
  Preset('Filter button', _filterButton),
  const Preset.none(),
];

final _moreButtons = <Preset<StratumIconButton>>[
  const Preset.none(),
  Preset('More button', _moreButton),
];

final _closeButtons = <Preset<StratumCloseButton>>[
  const Preset.none(),
  Preset('Close button', _closeButton),
];

/// [part] at the size of its content in both axes, since a placeholder fills
/// the room it is given.
Widget _hug(Widget part) => IntrinsicWidth(child: IntrinsicHeight(child: part));

/// The widget the slot knob [preset] names; a placeholder hugs its content, as
/// the actions take their own size.
Widget? _rightOf(BuildContext context, SlotPreset preset) => switch (preset) {
  SlotPreset.slot => _hug(
    StratumSlot(name: _rightGroup.of(context), padding: _slotPadding),
  ),
  _ => slotFor(context, preset, name: _rightGroup.of(context)),
};

/// A fresh set of knobs: one per constructor param, in constructor order.
TopNavigationActionsKnobsArgs _knobs() => TopNavigationActionsKnobsArgs(
  searchButton: presetKnob('searchButton', _searchButtons),
  sortButton: presetKnob('sortButton', _sortButtons),
  filterButton: presetKnob('filterButton', _filterButtons),
  moreButton: presetKnob('moreButton', _moreButtons),
  closeButton: presetKnob('closeButton', _closeButtons),
);

/// The actions of the Playground; it passes each knob straight through.
StratumTopNavigationActions _playgroundActions(
  BuildContext context,
  TopNavigationActionsKnobsArgs args,
) => StratumTopNavigationActions(
  searchButton: args.searchButton.build(context),
  sortButton: args.sortButton.build(context),
  filterButton: args.filterButton.build(context),
  right: _rightOf(context, args.right),
  moreButton: args.moreButton.build(context),
  closeButton: args.closeButton.build(context),
  showSubMenu: args.showSubMenu,
  disabled: args.disabled,
  themeMode: args.themeMode,
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: _playgroundActions,
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TopNavigationActionsKnobsArgs _fixedKnobs() =>
    TopNavigationActionsKnobsArgs.fixed(
      searchButton: _searchButtons.first,
      sortButton: _sortButtons.first,
      filterButton: _filterButtons.first,
      moreButton: _moreButtons.first,
      closeButton: _closeButtons.first,
    );

/// The component of a story that draws its own layout through `setup`, which
/// drops this child.
StratumTopNavigationActions _frameChild(
  BuildContext context,
  TopNavigationActionsKnobsArgs args,
) => const StratumTopNavigationActions();

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => Builder(
    builder: (context) => VariantsGrid(
      sections: [
        VariantSection(
          title: 'default',
          cells: [
            VariantCell(
              caption: 'TopNavigationActions · 40002867:532300',
              child: StratumTopNavigationActions(
                searchButton: _searchButton(context, quiet: true),
                sortButton: _sortButton(context, quiet: true),
                filterButton: _filterButton(context, quiet: true),
                right: StratumSlot(
                  name: _rightGroup.of(context),
                  width: 77,
                  height: 40,
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);

/// The actions the Accessibility scenarios draw: a list page's.
Widget _listActions(BuildContext context) => StratumTopNavigationActions(
  sortButton: _sortButton(context, quiet: true),
  filterButton: _filterButton(context, quiet: true),
  moreButton: _moreButton(context, quiet: true),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumTopNavigationActions(
      sortButton: _sortButton(context, quiet: true),
      filterButton: _filterButton(context, quiet: true),
      moreButton: _moreButton(context, quiet: true),
      disabled: true,
    ),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _listActions,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

/// [bar] at [width] px, drawn at full size: a stage narrower than [width]
/// scrolls the frame sideways and never shrinks the bar.
Widget _frame(Widget bar, {required double width}) => SidewaysSample(
  crossAxisAlignment: CrossAxisAlignment.start,
  child: SizedBox(width: width, child: bar),
);

Widget _streamingScene(BuildContext context) => _frame(
  StratumTopNavigation.brand(
    windowSize: WindowSize.mobile,
    fullWidth: true,
    brand: _hug(
      StratumSlot(name: _brandName.of(context), padding: _slotPadding),
    ),
    right: StratumTopNavigationActions(
      searchButton: _searchButton(context),
      moreButton: _moreButton(context),
    ),
  ),
  width: _phoneWidth,
);

Widget _shopScene(BuildContext context) => _frame(
  StratumTitleTopNavigation(
    windowSize: WindowSize.desktop,
    fullWidth: true,
    title: _productsTitle.of(context),
    onBack: reportCallback(context, 'onBack'),
    actions: StratumTopNavigationActions(
      sortButton: _sortButton(context),
      filterButton: _filterButton(context),
      moreButton: _moreButton(context),
    ),
  ),
  width: _desktopWidth,
);

Widget _travelScene(BuildContext context) {
  final submitted = reportCallback(context, 'onSubmitted');
  return _frame(
    StratumSearchTopNavigation(
      windowSize: WindowSize.mobile,
      fullWidth: true,
      searchField: StratumTextInput(
        placeholder: _searchHotels.of(context),
        size: WidgetSize.medium,
        leftItem: const StratumTextInputLeftItem.icon(
          icon: PhosphorIconsRegular.magnifyingGlass,
        ),
        onSubmitted: (_) => submitted(),
      ),
      actions: StratumTopNavigationActions(
        filterButton: _filterButton(context),
        moreButton: _moreButton(context),
      ),
      onBack: reportCallback(context, 'onBack'),
    ),
    width: _phoneWidth,
  );
}

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: 'Streaming - a phone brand bar',
      scene: _streamingScene,
    ),
    ExampleScenario(
      name: 'Shop - a title bar on a desktop window',
      scene: _shopScene,
    ),
    ExampleScenario(
      name: 'Travel - a search bar on a phone',
      scene: _travelScene,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
