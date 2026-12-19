import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_wallet_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/connect_wallet_button/connect_wallet_button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
import 'connect_wallet_button_knobs.dart';

part 'connect_wallet_button.stories.g.dart';
part 'connect_wallet_button.stories.usage.g.dart';

/// The callback the shown usage code passes; it connects nothing.
void connectMetaMask() {}

@UsageExample.show()
Widget _example(BuildContext context) => StratumConnectWalletButton(
  wallet: StratumWalletBrand.metaMask,
  onPressed: connectMetaMask,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55499-33514',
  ),
  usage: _$usage,
  dos: [
    'Offer only the wallets your app supports, and put the one most people '
        'use first.',
    'Pass the same size to every button in a stack so the column reads as one '
        'block.',
    'Build your own StratumWalletBrand for a wallet the package lacks: its '
        'name, one mark per style, and its filled colors.',
  ],
  donts: [
    'Use it for an action that is not connecting a wallet; that takes the '
        'Button.',
    'Hide the label on a screen with several wallets unless a screen reader '
        'still hears each name.',
    'Redraw a wallet mark in another color; keep the mark its brand '
        'publishes.',
  ],
  accessibility: [
    'A screen reader reads one button node named by the semantic label, else '
        'the connect phrase naming the wallet, even when the label is hidden; '
        'the mark is not read.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button.',
    'The target grows to the platform minimum around the drawn size, and the '
        'label scales and wraps with the text size.',
    'While loading, the button keeps its size, place, and Tab stop but runs '
        'nothing on a tap, Enter, or Space; a screen reader reads the name, '
        'then the loading label.',
    'The hover and press change jumps when motion is reduced, and the '
        'spinner stops on a still frame.',
  ],
);

const meta = Meta(
  StratumConnectWalletButton.new,
  argsType: ConnectWalletButtonKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Connect wallet button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma ConnectWalletButton set draws; the button has no other
/// step.
const _walletSizes = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

const _builtInWallets = [
  StratumWalletBrand.metaMask,
  StratumWalletBrand.coinbaseWallet,
  StratumWalletBrand.ledger,
  StratumWalletBrand.walletConnect,
];

const _connectTitle = SampleText(
  th: 'เชื่อมต่อกระเป๋า',
  en: 'Connect a wallet',
);
const _connectNote = SampleText(
  th: 'เลือกกระเป๋าที่คุณใช้อยู่แล้ว',
  en: 'Pick a wallet you already use',
);
const _checkoutTitle = SampleText(
  th: 'ชำระเงินด้วยคริปโต',
  en: 'Pay with crypto',
);
const _linkWallet = SampleText(th: 'เชื่อมต่อกระเป๋า', en: 'Link wallet');
const _linkWalletName = SampleText(
  th: 'เชื่อมต่อกระเป๋า WalletConnect',
  en: 'Link wallet WalletConnect',
);
const _or = SampleText(th: 'หรือ', en: 'or');
const _linkedTitle = SampleText(
  th: 'กระเป๋าที่เชื่อมไว้',
  en: 'Linked wallets',
);
const _linkedNote = SampleText(
  th: 'ใช้ยืนยันตัวตนได้ทุกกระเป๋า',
  en: 'Any of these confirms who you are',
);
const _hoverLabel = SampleText(
  th: 'วางตัวชี้บนปุ่ม',
  en: 'Rest the pointer on the button',
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ConnectWalletButtonKnobsArgs _knobs() => ConnectWalletButtonKnobsArgs(
  wallet: requiredPresetKnob('wallet', connectWalletButtonWalletPresets),
  loadingLabel: presetKnob(
    'loadingLabel',
    connectWalletButtonLoadingLabelPresets,
  ),
  style: EnumArg<StratumBrandButtonStyle>(
    StratumBrandButtonStyle.outline,
    name: 'style',
    values: StratumBrandButtonStyle.values,
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _walletSizes),
  customHeight: presetKnob(
    'customHeight',
    connectWalletButtonCustomHeightPresets,
  ),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', connectWalletButtonCustomStylePresets),
  metrics: presetKnob('metrics', connectWalletButtonMetricsPresets),
  spinnerMetrics: presetKnob(
    'spinnerMetrics',
    connectWalletButtonSpinnerMetricsPresets,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ConnectWalletButtonKnobsArgs _fixedKnobs() =>
    ConnectWalletButtonKnobsArgs.fixed(
      wallet: connectWalletButtonWalletPresets.first,
      loadingLabel: connectWalletButtonLoadingLabelPresets.first,
      customHeight: connectWalletButtonCustomHeightPresets.first,
      customStyle: connectWalletButtonCustomStylePresets.first,
      metrics: connectWalletButtonMetricsPresets.first,
      spinnerMetrics: connectWalletButtonSpinnerMetricsPresets.first,
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumConnectWalletButton _frameChild(
  BuildContext context,
  ConnectWalletButtonKnobsArgs args,
) => const StratumConnectWalletButton(
  wallet: StratumWalletBrand.metaMask,
  onPressed: null,
);

/// The MetaMask button at its defaults, the Accessibility scenarios'
/// component.
Widget _button(BuildContext context) => StratumConnectWalletButton(
  wallet: StratumWalletBrand.metaMask,
  onPressed: () {},
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'แบบเส้นขอบ', en: 'Outline'),
    cue: const SampleText(
      th: 'เส้นขอบที่มองเห็นรอบปุ่ม',
      en: 'A visible border around the button',
    ),
    build: (context) => StratumConnectWalletButton(
      wallet: StratumWalletBrand.ledger,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => const StratumConnectWalletButton(
      wallet: StratumWalletBrand.metaMask,
      onPressed: null,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนเครื่องหมายและข้อความ',
      en: 'The spinner shape in place of the mark and label',
    ),
    build: (context) => StratumConnectWalletButton(
      wallet: StratumWalletBrand.metaMask,
      loading: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เฉพาะเครื่องหมาย', en: 'Mark only'),
    cue: const SampleText(
      th: 'เครื่องหมายของกระเป๋าอย่างเดียว ผู้อ่านหน้าจออ่านชื่อให้',
      en: 'The wallet mark alone, named for a screen reader',
    ),
    build: (context) => StratumConnectWalletButton(
      wallet: StratumWalletBrand.metaMask,
      showLabel: false,
      onPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: _hoverLabel,
  build: (context, triggered) => StratumConnectWalletButton(
    wallet: StratumWalletBrand.metaMask,
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// One state a Variants row draws, with the name that titles its section.
class _VariantState {
  const _VariantState(
    this.name, {
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
  });

  final String name;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
}

const _variantStates = <_VariantState>[
  _VariantState('normal'),
  _VariantState('hovered', state: FullWidgetState.hovered),
  _VariantState('pressed', state: FullWidgetState.pressed),
  _VariantState('loading', loading: true),
  _VariantState('disabled', disabled: true),
];

/// Every wallet at every style, state, and size: one section per style and
/// state, one cell per wallet and size.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumBrandButtonStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final wallet in _builtInWallets)
              for (final size in _walletSizes)
                VariantCell(
                  caption: '${wallet.name}, ${size.name}',
                  child: StratumConnectWalletButton(
                    wallet: wallet,
                    style: style,
                    size: size,
                    state: variant.state,
                    disabled: variant.disabled,
                    loading: variant.loading,
                    onPressed: () {},
                  ),
                ),
          ],
        ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumConnectWalletButton(
    wallet: args.wallet.valueOf(context),
    label: args.label,
    semanticLabel: args.semanticLabel,
    loadingLabel: args.loadingLabel.build(context),
    showLabel: args.showLabel,
    style: args.style,
    size: args.size,
    customHeight: args.customHeight.build(context),
    state: args.state,
    disabled: args.disabled,
    loading: args.loading,
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
    spinnerMetrics: args.spinnerMetrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _button,
    motionTrigger: _hoverTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _onboardingScenario = 'Onboarding: connecting a wallet';
const _checkoutScenario = 'Checkout: paying with crypto';
const _settingsScenario = 'Settings: linked wallets';

/// One screen padded on every side, its [children] stacked, stretched, and
/// scrolling when a large text scale makes them taller than the screen.
Widget _column(BuildContext context, List<Widget> children) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: children,
);

Widget _onboardingScene(BuildContext context) => _column(context, [
  Text(_connectTitle.of(context)),
  Text(_connectNote.of(context)),
  for (final wallet in _builtInWallets)
    StratumConnectWalletButton(
      wallet: wallet,
      size: WidgetSize.large,
      onPressed: () {},
    ),
]);

Widget _checkoutScene(BuildContext context) => _column(context, [
  Text(_checkoutTitle.of(context)),
  StratumConnectWalletButton(
    wallet: StratumWalletBrand.walletConnect,
    label: _linkWallet.of(context),
    semanticLabel: _linkWalletName.of(context),
    style: StratumBrandButtonStyle.filled,
    size: WidgetSize.large,
    onPressed: () {},
  ),
  StratumConnectWalletButton(
    wallet: StratumWalletBrand.coinbaseWallet,
    style: StratumBrandButtonStyle.filled,
    size: WidgetSize.large,
    loading: true,
    onPressed: () {},
  ),
  Text(_or.of(context)),
  StratumConnectWalletButton(
    wallet: StratumWalletBrand.ledger,
    style: StratumBrandButtonStyle.shaded,
    size: WidgetSize.large,
    onPressed: () {},
  ),
  StratumConnectWalletButton(
    wallet: appBuiltWallet,
    style: StratumBrandButtonStyle.filled,
    size: WidgetSize.large,
    onPressed: () {},
  ),
]);

Widget _settingsScene(BuildContext context) => _column(context, [
  Text(_linkedTitle.of(context)),
  Text(_linkedNote.of(context)),
  WrapLayout(
    gap: context.theme.space.xs,
    runGap: context.theme.space.xs,
    children: [
      for (final wallet in _builtInWallets)
        StratumConnectWalletButton(
          wallet: wallet,
          showLabel: false,
          onPressed: () {},
        ),
    ],
  ),
]);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _onboardingScenario, scene: _onboardingScene),
    ExampleScenario(name: _checkoutScenario, scene: _checkoutScene),
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
