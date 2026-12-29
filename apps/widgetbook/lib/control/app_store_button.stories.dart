import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/app_store_button/stratum_app_store_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_app_store.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/app_store_button/app_store_button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'app_store_button_knobs.dart';

part 'app_store_button.stories.g.dart';
part 'app_store_button.stories.usage.g.dart';

/// The callback the shown usage code passes; it opens nothing.
void openGooglePlayListing() {}

@UsageExample.show()
Widget _example(BuildContext context) => StratumAppStoreButton(
  store: StratumAppStore.googlePlay,
  onPressed: openGooglePlayListing,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3339-33652',
  ),
  usage: _$usage,
  dos: [
    'Open the app listing yourself in onPressed; the badge opens nothing.',
    'Show only the stores your app is published in, and keep each badge at '
        'the height the store allows.',
    'Pass the same size to badges that sit side by side so the row reads as '
        'one block.',
  ],
  donts: [
    'Use it for a link that is not a store listing; that takes the Link or '
        'the Button.',
    'Stretch or recolor the artwork; a customHeight scales the badge with '
        'its aspect kept.',
    'Expect a loading or hover look: the badge draws none.',
  ],
  accessibility: [
    'A screen reader reads one link node named by the semantic label, else '
        'the words the badge draws, in every app language.',
    'Tab reaches the badge; Enter and Space run the action; the focus ring '
        'draws outside the badge.',
    'The target grows to the platform minimum around the drawn badge, also '
        'under a small custom height.',
    'The artwork never changes on hover or press, and nothing animates, so '
        'reduced motion changes nothing.',
  ],
);

const meta = Meta(StratumAppStoreButton.new, argsType: AppStoreButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'App store button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma AppStoreButton set draws; the badge has no other step.
const _badgeSizes = [WidgetSize.medium, WidgetSize.large, WidgetSize.huge];

const _footerTitle = SampleText(th: 'ดาวน์โหลดแอป', en: 'Get the app');
const _onboardingTitle = SampleText(
  th: 'ติดตั้งบนโทรศัพท์ของคุณ',
  en: 'Install it on your phone',
);
const _onboardingNote = SampleText(
  th: 'เลือกร้านค้าที่เครื่องคุณใช้',
  en: 'Pick the store your phone uses',
);
const _regionalTitle = SampleText(th: 'ร้านค้าตามตลาด', en: 'Stores by market');
const _regionalNote = SampleText(
  th: 'AppGallery ยังไม่เปิดให้ดาวน์โหลด',
  en: 'AppGallery is not live yet',
);
const _galaxyLabel = SampleText(
  th: 'แอปของเราบน Galaxy Store',
  en: 'Our app on Galaxy Store',
);

/// A fresh set of knobs: one per constructor param, in constructor order.
AppStoreButtonKnobsArgs _knobs() => AppStoreButtonKnobsArgs(
  store: EnumArg<StratumAppStore>(
    StratumAppStore.googlePlay,
    name: 'store',
    values: StratumAppStore.values,
  ),
  style: EnumArg<StratumAppStoreBadgeStyle>(
    StratumAppStoreBadgeStyle.brand,
    name: 'style',
    values: StratumAppStoreBadgeStyle.values,
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _badgeSizes),
  customHeight: presetKnob('customHeight', appStoreButtonCustomHeightPresets),
  metrics: presetKnob('metrics', appStoreButtonMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
AppStoreButtonKnobsArgs _fixedKnobs() => AppStoreButtonKnobsArgs.fixed(
  customHeight: appStoreButtonCustomHeightPresets.first,
  metrics: appStoreButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumAppStoreButton _frameChild(
  BuildContext context,
  AppStoreButtonKnobsArgs args,
) => const StratumAppStoreButton(
  store: StratumAppStore.googlePlay,
  onPressed: null,
);

/// The Google Play badge at its defaults, the Accessibility scenarios'
/// component.
Widget _badge(BuildContext context) =>
    StratumAppStoreButton(store: StratumAppStore.googlePlay, onPressed: () {});

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'แบบสีแบรนด์', en: 'Brand'),
    cue: const SampleText(
      th: 'ไอคอนและข้อความของร้านเป็นรูปทรงบนพื้นหลัง',
      en: 'The store icon and words draw as a shape on the plate',
    ),
    build: (context) => StratumAppStoreButton(
      store: StratumAppStore.appStore,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'แบบเส้นขอบ', en: 'Outline'),
    cue: const SampleText(
      th: 'เส้นขอบที่มองเห็นรอบป้าย',
      en: 'A visible border around the badge',
    ),
    build: (context) => StratumAppStoreButton(
      store: StratumAppStore.googlePlay,
      style: StratumAppStoreBadgeStyle.outline,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => const StratumAppStoreButton(
      store: StratumAppStore.macAppStore,
      onPressed: null,
    ),
  ),
];

/// [badge] on the page surface of [mode], so a badge drawn for the dark mode
/// sits on a dark surface in a light catalog.
Widget _onSurface(BuildContext context, ThemeMode mode, Widget badge) =>
    ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsets.all(context.theme.space.xs),
        borderRadius: BorderRadius.circular(context.theme.radius.md),
        backgroundColor: StratumTheme.of(
          context,
          themeMode: mode,
        ).color.background.defaults.normal,
      ),
      child: badge,
    );

/// Every store at every style, size, and mode: one section per style and
/// mode, one cell per store and size.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumAppStoreBadgeStyle.values)
      for (final mode in [ThemeMode.light, ThemeMode.dark])
        VariantSection(
          title: '${style.name} ${mode.name}',
          cells: [
            for (final store in StratumAppStore.values)
              for (final size in _badgeSizes)
                VariantCell(
                  caption: '${store.name}, ${size.name}',
                  child: _onSurface(
                    context,
                    mode,
                    StratumAppStoreButton(
                      store: store,
                      style: style,
                      size: size,
                      themeMode: mode,
                      onPressed: () {},
                    ),
                  ),
                ),
          ],
        ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumAppStoreButton(
    store: args.store,
    semanticLabel: args.semanticLabel,
    style: args.style,
    size: args.size,
    customHeight: args.customHeight.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    metrics: args.metrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _badge, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _footerScenario = 'Marketing: footer download row';
const _onboardingScenario = 'Onboarding: get the app on your phone';
const _regionalScenario = 'Regional: stores by market';

/// One screen padded on every side, its [children] stacked and scrolling when
/// a large text scale makes them taller than the screen.
Widget _column(BuildContext context, List<Widget> children) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: children,
);

Widget _footerScene(BuildContext context) => _column(context, [
  Text(_footerTitle.of(context)),
  WrapLayout(
    gap: context.theme.space.xs,
    runGap: context.theme.space.xs,
    children: [
      StratumAppStoreButton(store: StratumAppStore.appStore, onPressed: () {}),
      StratumAppStoreButton(
        store: StratumAppStore.googlePlay,
        onPressed: () {},
      ),
    ],
  ),
]);

Widget _onboardingScene(BuildContext context) => _column(context, [
  Text(_onboardingTitle.of(context)),
  Text(_onboardingNote.of(context)),
  StratumAppStoreButton(
    store: StratumAppStore.googlePlay,
    size: WidgetSize.large,
    onPressed: () {},
  ),
  StratumAppStoreButton(
    store: StratumAppStore.appStore,
    size: WidgetSize.large,
    onPressed: () {},
  ),
]);

Widget _regionalScene(BuildContext context) => _column(context, [
  Text(_regionalTitle.of(context)),
  Text(_regionalNote.of(context)),
  StratumAppStoreButton(
    store: StratumAppStore.galaxyStore,
    style: StratumAppStoreBadgeStyle.outline,
    semanticLabel: _galaxyLabel.of(context),
    onPressed: () {},
  ),
  const StratumAppStoreButton(
    store: StratumAppStore.appGallery,
    style: StratumAppStoreBadgeStyle.outline,
    onPressed: null,
  ),
]);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _footerScenario, scene: _footerScene),
    ExampleScenario(name: _onboardingScenario, scene: _onboardingScene),
    ExampleScenario(name: _regionalScenario, scene: _regionalScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
