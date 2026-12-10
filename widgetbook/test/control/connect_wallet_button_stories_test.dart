import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_wallet_brand.dart';
import 'package:flutter_stratum_ui/src/components/control/connect_wallet_button/connect_wallet_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/connect_wallet_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumConnectWalletButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Connect wallet button',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

const _brands = [
  StratumWalletBrand.metaMask,
  StratumWalletBrand.coinbaseWallet,
  StratumWalletBrand.ledger,
  StratumWalletBrand.walletConnect,
];

const _exampleScenarios = [
  'Onboarding - connecting a wallet',
  'Checkout - paying with crypto',
  'Settings - linked wallets',
];

void main() {
  test('the Connect wallet button page sits in the Control section', () {
    expect(_page.path, CatalogFolder.buttons);
  });

  test(
    'the Playground has one knob per constructor param but the callback',
    () {
      expect(
        [
          for (final arg in _story(StoryNames.playground).args.safeList)
            arg.name,
        ],
        [
          'wallet',
          'label',
          'semanticLabel',
          'loadingLabel',
          'showLabel',
          'style',
          'size',
          'customHeight',
          'state',
          'disabled',
          'loading',
          'themeMode',
          'customStyle',
          'metrics',
          'spinnerMetrics',
        ],
      );
    },
  );

  test('the style knob lists the three brand button styles', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'style');

    expect(knob, isA<EnumArg<StratumBrandButtonStyle>>());
    expect((knob as EnumArg<StratumBrandButtonStyle>).values, [
      StratumBrandButtonStyle.filled,
      StratumBrandButtonStyle.outline,
      StratumBrandButtonStyle.shaded,
    ]);
  });

  testWidgets('a tap on the Playground button reports onPressed', (
    tester,
  ) async {
    await openStory<StratumConnectWalletButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.byType(StratumConnectWalletButton));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every wallet at every style, size, and '
      'state', (tester) async {
    await openStory<StratumConnectWalletButton>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final buttons = tester.widgetList<StratumConnectWalletButton>(
      find.byType(StratumConnectWalletButton, skipOffstage: false),
    );
    expect(
      {
        for (final button in buttons)
          (
            button.wallet.name,
            button.style,
            button.size,
            button.state.name,
            button.disabled,
            button.loading,
          ),
      },
      {
        for (final brand in _brands)
          for (final style in StratumBrandButtonStyle.values)
            for (final size in [
              WidgetSize.small,
              WidgetSize.medium,
              WidgetSize.large,
              WidgetSize.huge,
            ])
              for (final (state, disabled, loading) in [
                (FullWidgetState.normal, false, false),
                (FullWidgetState.hovered, false, false),
                (FullWidgetState.pressed, false, false),
                (FullWidgetState.normal, false, true),
                (FullWidgetState.normal, true, false),
              ])
                (brand.name, style, size, state.name, disabled, loading),
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the button', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumConnectWalletButton>(
        tester,
        _page,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumConnectWalletButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Outline · A visible border around the button',
      'Disabled · Half opacity and no focus ring',
      'Loading · The spinner shape in place of the mark and label',
      'Mark only · The wallet mark alone, named for a screen reader',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumConnectWalletButton>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Rest the pointer on the button'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Example story holds at least three scenarios from different app '
      'types', () {
    final names = [
      for (final scenario in _story(StoryNames.example).scenarios)
        scenario.name,
    ];
    expect(names, _exampleScenarios);
    expect({for (final name in names) name.split(' - ').first}, hasLength(3));
  });

  for (final name in _exampleScenarios) {
    testWidgets('the Example scenario "$name" draws its own screen with a '
        'button', (tester) async {
      await openScenario<StratumConnectWalletButton>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumConnectWalletButton), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets(
    'the onboarding scenario stacks three or more buttons of one width '
    'in a column',
    (tester) async {
      await openScenario<StratumConnectWalletButton>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        _exampleScenarios.first,
        catalog: _catalog,
      );

      final buttons = find.byType(StratumConnectWalletButton);
      expect(buttons.evaluate().length, greaterThanOrEqualTo(3));
      final widths = {
        for (var i = 0; i < buttons.evaluate().length; i++)
          tester.getSize(buttons.at(i)).width,
      };
      final tops = [
        for (var i = 0; i < buttons.evaluate().length; i++)
          tester.getTopLeft(buttons.at(i)).dy,
      ];
      expect(widths, hasLength(1));
      expect(tops, [...tops]..sort());
      expect(tops.toSet(), hasLength(tops.length));
      await tester.pumpWidget(const SizedBox());
    },
  );
}
