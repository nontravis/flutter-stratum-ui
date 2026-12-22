import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show RenderAnimatedOpacity, RenderParagraph, RendererBinding;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/brand_artwork/generated/stratum_wallet_marks.g.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_hover_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_mark_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_wallet_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/brand_artwork.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/brand_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/connect_wallet_button/connect_wallet_button.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:vector_graphics/vector_graphics.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart' show withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

const List<StratumWalletBrand> _brands = [
  StratumWalletBrand.metaMask,
  StratumWalletBrand.coinbaseWallet,
  StratumWalletBrand.ledger,
  StratumWalletBrand.walletConnect,
];

/// A wallet an app builds: not one of the built-in members.
const _acme = StratumWalletBrand(
  name: 'Acme',
  filledMark: [
    StratumBrandMarkLayer(
      artwork: StratumWalletMarks.metamask,
      followsForeground: false,
    ),
  ],
  outlineMark: [
    StratumBrandMarkLayer(
      artwork: StratumWalletMarks.ledgerPrimary,
      followsForeground: true,
    ),
  ],
  shadedMark: [
    StratumBrandMarkLayer(
      artwork: StratumWalletMarks.ledgerPrimary,
      followsForeground: true,
    ),
  ],
  filledBackground: Color(0xFF123456),
  filledForeground: Color(0xFFFEDCBA),
);

/// A wallet an app builds whose name is long enough to wrap.
const _longNamed = StratumWalletBrand(
  name: 'Acme Identity Network Hardware Wallet',
  filledMark: [],
  outlineMark: [
    StratumBrandMarkLayer(
      artwork: StratumWalletMarks.ledgerPrimary,
      followsForeground: true,
    ),
  ],
  shadedMark: [],
);

void _noop() {}

/// A host that passes no callback and leaves its own disabled flag unset.
class _BareHost extends StratumStatefulWidget {
  const new();

  @override
  State<_BareHost> createState() => _BareHostState();
}

class _BareHostState extends State<_BareHost> {
  @override
  Widget build(BuildContext context) => BrandButtonFrame(
    host: widget,
    label: 'Go',
    semanticLabel: 'Go',
    mark: StratumWalletBrand.metaMask.outlineMark,
    filledBackground: null,
    filledForeground: null,
    filledHoverTone: StratumBrandHoverTone.plain,
    style: StratumBrandButtonStyle.outline,
  );
}

Finder get _subject => find.byType(StratumConnectWalletButton);
Finder get _mark => find.byType(BrandArtwork);
Finder get _spinner => find.byType(StratumSpinnerIndeterminate);
Finder get _text => find.descendant(of: _subject, matching: find.byType(Text));

Widget _widget({
  StratumWalletBrand brand = StratumWalletBrand.metaMask,
  String? label,
  String? semanticLabel,
  String? loadingLabel,
  bool showLabel = true,
  StratumBrandButtonStyle style = StratumBrandButtonStyle.outline,
  WidgetSize? size,
  double? customHeight,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool loading = false,
  ThemeMode? themeMode,
  bool inert = false,
  VoidCallback? onPressed,
  StratumBrandButtonCustomStyle? customStyle,
  StratumBrandButtonMetrics? metrics,
  StratumSpinnerMetrics? spinnerMetrics,
}) => StratumConnectWalletButton(
  wallet: brand,
  label: label,
  semanticLabel: semanticLabel,
  loadingLabel: loadingLabel,
  showLabel: showLabel,
  style: style,
  size: size,
  customHeight: customHeight,
  state: state,
  disabled: disabled,
  loading: loading,
  themeMode: themeMode,
  onPressed: inert ? null : onPressed ?? _noop,
  customStyle: customStyle,
  metrics: metrics,
  spinnerMetrics: spinnerMetrics,
);

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// [child] read in [locale]'s built-in language.
Widget _localeHost(Locale locale, Widget child) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  ),
);

/// [child] in a space [width] wide, tight.
Widget _tight(double width, Widget child) =>
    themedHost(SizedBox(width: width, child: child));

/// Runs [body] with [defaultTargetPlatform] overridden to [platform].
Future<void> _withTargetPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// A widget test run on a desktop platform, whose tap target of 24 px leaves
/// the drawn height as the layout height.
void _desktopTest(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(
  description,
  (tester) => _withTargetPlatform(TargetPlatform.macOS, () => body(tester)),
);

Iterable<DecoratedBox> _boxes(WidgetTester tester) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    );

/// The fill the button paints behind its content, outermost first.
Color _fill(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final color?)) color,
].first;

/// The color of the border the button paints, or null with no border.
Color? _borderColor(WidgetTester tester) {
  for (final box in _boxes(tester)) {
    if (box.decoration case BoxDecoration(:final border?)) {
      return (border as Border).top.color;
    }
  }
  return null;
}

/// The style the button hands its box.
WidgetStyle _boxStyle(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find.descendant(of: _subject, matching: find.byType(ContainerLayout)),
    )
    .style!;

Color _labelColor(WidgetTester tester) =>
    tester.widget<Text>(_text.first).style!.color!;

String _labelText(WidgetTester tester) =>
    tester.widget<Text>(_text.first).data!;

List<BrandArtworkLayer> _layers(WidgetTester tester) =>
    tester.widget<BrandArtwork>(_mark).layers;

/// The color of the ring the button's tap surface paints, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// Every node of the semantics tree, parents first.
List<SemanticsNode> _semanticsNodes(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

Iterable<SemanticsNode> _buttonNodes(WidgetTester tester) =>
    _semanticsNodes(tester)
        .where((node) => node.getSemanticsData().flagsCollection.isButton);

Iterable<SemanticsNode> _busyNodes(WidgetTester tester) => _semanticsNodes(
  tester,
).where((node) => node.getSemanticsData().role == SemanticsRole.loadingSpinner);

/// The product of every animated opacity of the subtree now.
double _fadeNow(WidgetTester tester) => tester.allRenderObjects
    .whereType<RenderAnimatedOpacity>()
    .toSet()
    .fold(1.0, (product, render) => product * render.opacity.value);

/// The number of lines the paragraph of [text] lays out.
int _lineCount(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  return paragraph
      .getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: paragraph.text.toPlainText().length,
        ),
      )
      .map((box) => box.top.round())
      .toSet()
      .length;
}

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_subject));
  return gesture;
}

/// The fill, border, label, and mark colors the Figma frames give [style] of
/// [brand] in [theme] at rest.
({Color fill, Color border, Color label, Color mark}) _contract(
  StratumBrandButtonStyle style,
  StratumWalletBrand brand,
  StratumThemeData theme,
) {
  final color = theme.color;
  return switch (style) {
    StratumBrandButtonStyle.filled => (
      fill: brand.filledBackground ?? color.button.filled.normal,
      border: color.border.control.solid,
      label: brand.filledForeground ?? color.text.defaults.primaryInverse,
      mark: brand.filledForeground ?? color.icon.defaults.primaryInverse,
    ),
    StratumBrandButtonStyle.outline => (
      fill: color.background.control.input,
      border: color.border.defaults.normal,
      label: color.text.defaults.primary,
      mark: color.icon.defaults.primary,
    ),
    StratumBrandButtonStyle.shaded => (
      fill: color.button.shaded.normal,
      border: color.border.control.shaded,
      label: color.text.defaults.primary,
      mark: color.icon.defaults.primary,
    ),
  };
}

Color _laid(Color tier, Color fill) => Color.alphaBlend(tier, fill);

void main() {
  group('StratumConnectWalletButton accessibility gate', () {
    _desktopTest('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_widget()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    _desktopTest('keyboard and focus: Tab reaches the button and changes its '
        'look', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      final idle = _ringColor(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ringColor(tester), isNot(isSameColorAs(idle)));
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      _desktopTest(
        'reduced motion: with $source reduced motion one frame after '
        'the hover the fill ${reduced ? 'has jumped' : 'is still fading'}',
        (tester) async {
          if (platform) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          Widget host(FullWidgetState state) => MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: themedHost(_widget(state: state)),
          );
          final target = _laid(
            fakeTheme.color.state.hoverLight,
            fakeTheme.color.background.control.input,
          );
          await tester.pumpWidget(host(FullWidgetState.normal));
          await tester.pumpWidget(host(FullWidgetState.hovered));
          await tester.pump();
          expect(
            _fill(tester),
            reduced ? isSameColorAs(target) : isNot(isSameColorAs(target)),
          );
        },
      );
    }

    _desktopTest('reduced motion: the spinner stands still on a still frame', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(_widget(loading: true)),
        ),
      );
      final indicator = tester.widget<CircularProgressIndicator>(
        find.descendant(
          of: _spinner,
          matching: find.byType(CircularProgressIndicator),
        ),
      );
      expect(indicator.value, isNotNull);
      expect(tester.hasRunningAnimations, isFalse);
    });

    _desktopTest('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget()),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    for (final size in [null, WidgetSize.small]) {
      testWidgets('target size: a ${size?.name ?? 'default'} button meets the '
          'platform size', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget(size: size)));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(_widget(size: size)));
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
        });
        handle.dispose();
      });
    }

    for (final size in [WidgetSize.small, WidgetSize.huge]) {
      _desktopTest('text scale: at twice the text size a ${size.name} button '
          'with a long label wraps, grows taller, and keeps the mark side', (
        tester,
      ) async {
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _tight(
            200,
            _widget(label: 'Connect your MetaMask wallet', size: size),
          ),
        );
        await tester.pumpWidget(host(1));
        final plain = tester.getSize(_subject).height;
        final mark = tester.getSize(_mark);
        await tester.pumpWidget(host(2));
        expect(tester.getSize(_subject).height, greaterThan(plain));
        expect(tester.getSize(_mark), mark);
        expect(tester.takeException(), isNull);
      });
    }

    _desktopTest('screen reader: the node reads as a labeled button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Connect MetaMask')),
        matchesSemantics(
          label: 'Connect MetaMask',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('mouse cursor: a mouse on the button shows the cursor of a '
        'StratumButton, basic while busy, forbidden while disabled', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final cursor = RendererBinding.instance.mouseTracker;
        await tester.pumpWidget(themedHost(withCursorSentinel(_widget())));
        await _hover(tester);
        await tester.pumpAndSettle();
        final enabled = cursor.debugDeviceActiveCursor(1);
        await tester.pumpWidget(
          themedHost(
            withCursorSentinel(
              const StratumButton(label: 'Save', onPressed: _noop),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(cursor.debugDeviceActiveCursor(1), enabled);
        await tester.pumpWidget(
          themedHost(withCursorSentinel(_widget(loading: true))),
        );
        await tester.pump();
        expect(cursor.debugDeviceActiveCursor(1), SystemMouseCursors.basic);
        await tester.pumpWidget(
          themedHost(withCursorSentinel(_widget(inert: true))),
        );
        await tester.pump();
        expect(cursor.debugDeviceActiveCursor(1), SystemMouseCursors.forbidden);
      });
    });

    _desktopTest('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        for (final style in StratumBrandButtonStyle.values) {
          await tester.pumpWidget(
            _pageHost(
              _widget(brand: StratumWalletBrand.ledger, style: style),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
      }
      handle.dispose();
    });

    _desktopTest('contrast in every theme: each painted label meets 4.5:1 on '
        'its fill, but the Figma look of two filled wallets', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      const figmaLook = {'filled/MetaMask', 'filled/WalletConnect'};
      final short = <String>[];
      for (final theme in themes) {
        final page = theme.color.background.defaults.normal;
        for (final brand in _brands) {
          for (final style in StratumBrandButtonStyle.values) {
            await tester.pumpWidget(
              _pageHost(
                _widget(brand: brand, style: style),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();
            final fill = Color.alphaBlend(_fill(tester), page);
            final label = Color.alphaBlend(_labelColor(tester), fill);
            final high = math.max(
              label.computeLuminance(),
              fill.computeLuminance(),
            );
            final low = math.min(
              label.computeLuminance(),
              fill.computeLuminance(),
            );
            final ratio = (high + 0.05) / (low + 0.05);
            final id = '${style.name}/${brand.name}';
            if (ratio < 4.5 && !figmaLook.contains(id)) {
              short.add('$id $ratio');
            }
          }
        }
      }
      expect(short, isEmpty);
    });

    _desktopTest('color-only meaning: the wallet, busy, and disabled states '
        'show a non-color cue under high contrast', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_highContrastHost(_widget()));
      expect(find.text('MetaMask'), findsOneWidget);
      expect(_mark, findsOneWidget);
      await tester.pumpWidget(_highContrastHost(_widget(loading: true)));
      expect(_spinner, findsOneWidget);
      await tester.pumpWidget(_highContrastHost(_widget(inert: true)));
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Connect MetaMask'))
            .getSemanticsData()
            .flagsCollection
            .isEnabled
            .name,
        'isFalse',
      );
      handle.dispose();
    });

    _desktopTest('pointer and drag: a single tap completes the action', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(themedHost(_widget(onPressed: () => presses++)));
      await tester.tap(_subject);
      expect(presses, 1);
    });

    _desktopTest('theme look: the fill and label follow the theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = (_fill(tester), _labelColor(tester));
      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(light.$1)));
      expect(_labelColor(tester), isNot(isSameColorAs(light.$2)));
    });

    const probe = Color(0xFFFF0000);
    for (final (field, style, check)
        in <
          (
            String,
            StratumBrandButtonCustomStyle,
            void Function(WidgetTester tester),
          )
        >[
          (
            'background',
            const StratumBrandButtonCustomStyle(background: probe),
            (tester) => expect(_fill(tester), isSameColorAs(probe)),
          ),
          (
            'borderColor',
            const StratumBrandButtonCustomStyle(borderColor: probe),
            (tester) => expect(_borderColor(tester), isSameColorAs(probe)),
          ),
          (
            'foreground',
            const StratumBrandButtonCustomStyle(foreground: probe),
            (tester) {
              expect(_labelColor(tester), isSameColorAs(probe));
              expect(_layers(tester).single.tint, isSameColorAs(probe));
            },
          ),
          (
            'height',
            const StratumBrandButtonCustomStyle(height: 64),
            (tester) => expect(tester.getSize(_subject).height, 64),
          ),
          (
            'padding',
            const StratumBrandButtonCustomStyle(padding: EdgeInsets.all(2)),
            (tester) =>
                expect(_boxStyle(tester).padding, const EdgeInsets.all(2)),
          ),
          (
            'borderRadius',
            StratumBrandButtonCustomStyle(
              borderRadius: BorderRadius.circular(3),
            ),
            (tester) => expect(
              _boxStyle(tester).borderRadius,
              BorderRadius.circular(3),
            ),
          ),
        ]) {
      _desktopTest('custom style: the $field field shows and the other '
          'fields keep the theme', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(brand: StratumWalletBrand.ledger, customStyle: style),
          ),
        );
        check(tester);
        final theme = _contract(
          StratumBrandButtonStyle.outline,
          StratumWalletBrand.ledger,
          fakeTheme,
        );
        if (field != 'background') {
          expect(_fill(tester), isSameColorAs(theme.fill));
        }
        if (field != 'borderColor') {
          expect(_borderColor(tester), isSameColorAs(theme.border));
        }
        if (field != 'foreground') {
          expect(_labelColor(tester), isSameColorAs(theme.label));
        }
      });
    }
  });

  group('StratumConnectWalletButton looks', () {
    for (final brand in _brands) {
      for (final style in StratumBrandButtonStyle.values) {
        _desktopTest('the idle ${style.name} ${brand.name} button draws its '
            'frame fill, border, label, and mark', (tester) async {
          await tester.pumpWidget(
            themedHost(_widget(brand: brand, style: style)),
          );
          final contract = _contract(style, brand, fakeTheme);
          expect(_fill(tester), isSameColorAs(contract.fill));
          expect(_borderColor(tester), isSameColorAs(contract.border));
          expect(_labelColor(tester), isSameColorAs(contract.label));
          final marks = brand.markOf(style);
          final layers = _layers(tester);
          expect(layers, hasLength(marks.length));
          for (final (index, mark) in marks.indexed) {
            expect(layers[index].artwork, same(mark.artwork));
            expect(
              layers[index].tint,
              mark.followsForeground ? isSameColorAs(contract.mark) : isNull,
            );
          }
        });
      }
    }

    _desktopTest('an app-built record draws as a built-in one does', (
      tester,
    ) async {
      for (final style in StratumBrandButtonStyle.values) {
        await tester.pumpWidget(
          themedHost(_widget(brand: _acme, style: style)),
        );
        await tester.pumpAndSettle();
        final contract = _contract(style, _acme, fakeTheme);
        expect(_fill(tester), isSameColorAs(contract.fill));
        expect(_labelColor(tester), isSameColorAs(contract.label));
        final layers = _layers(tester);
        expect(layers.single.artwork, same(_acme.markOf(style).single.artwork));
        expect(
          layers.single.tint,
          _acme.markOf(style).single.followsForeground
              ? isSameColorAs(contract.mark)
              : isNull,
        );
      }
    });

    _desktopTest('the unset style is outline', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumConnectWalletButton(
            wallet: StratumWalletBrand.metaMask,
            onPressed: _noop,
          ),
        ),
      );
      final outline = _contract(
        StratumBrandButtonStyle.outline,
        StratumWalletBrand.metaMask,
        fakeTheme,
      );
      expect(_fill(tester), isSameColorAs(outline.fill));
      expect(_borderColor(tester), isSameColorAs(outline.border));
    });
  });

  group('StratumConnectWalletButton size', () {
    for (final (size, height, mark) in [
      (WidgetSize.extraTiny, 32.0, 20.0),
      (WidgetSize.small, 32.0, 20.0),
      (WidgetSize.medium, 40.0, 24.0),
      (WidgetSize.large, 48.0, 24.0),
      (WidgetSize.huge, 56.0, 24.0),
      (WidgetSize.extraHuge, 56.0, 24.0),
    ]) {
      _desktopTest('the ${size.name} size draws the $height px step', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        expect(tester.getSize(_subject).height, height);
        expect(tester.getSize(_mark), Size.square(mark));
      });
    }

    _desktopTest('the large step pads its content by the theme space tokens', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(size: WidgetSize.large)));
      expect(
        _boxStyle(tester).padding,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      );
      await tester.pumpWidget(themedHost(_widget(size: WidgetSize.medium)));
      expect(
        _boxStyle(tester).padding,
        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      );
    });

    _desktopTest('an unset size takes the theme default', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      expect(tester.getSize(_subject).height, 40);
      final themed = fakeTheme.copyWith(
        defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.large),
      );
      await tester.pumpWidget(themedHost(_widget(), theme: themed));
      await tester.pumpAndSettle();
      expect(tester.getSize(_subject).height, 48);
    });

    for (final height in [24.0, 44.0, 60.0]) {
      _desktopTest('a custom height of $height draws a box that high', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(customHeight: height)));
        expect(tester.getSize(_subject).height, height);
      });
    }

    _desktopTest('metrics retune the mark side and a custom style wins over '
        'them', (tester) async {
      final metrics = StratumBrandButtonMetrics.of(WidgetSize.large)
          .copyWith(markSide: 20);
      await tester.pumpWidget(themedHost(_widget(metrics: metrics)));
      expect(tester.getSize(_mark), const Size.square(20));
      await tester.pumpWidget(
        themedHost(
          _widget(
            metrics: metrics,
            customStyle: const StratumBrandButtonCustomStyle(markSide: 18),
          ),
        ),
      );
      expect(tester.getSize(_mark), const Size.square(18));
    });
  });

  group('StratumConnectWalletButton disabled', () {
    for (final (input, inert) in [
      ('a null onPressed', true),
      ('disabled true with a callback', false),
    ]) {
      _desktopTest('$input draws at half opacity, runs nothing on a tap, '
          'Enter, or Space, and reads disabled', (tester) async {
        final handle = tester.ensureSemantics();
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(
            _widget(inert: inert, disabled: !inert, onPressed: () => presses++),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _fadeNow(tester),
          closeTo(
            StratumThemeApplication.of(tester.element(_subject))
                .opacity
                .disabled,
            0.001,
          ),
        );
        await tester.tap(_subject, warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(presses, 0);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Connect MetaMask')),
          matchesSemantics(
            label: 'Connect MetaMask',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        handle.dispose();
      });
    }

    _desktopTest('a frame with no onPressed reads as a disabled button '
        'even when its host forgets the disabled flag', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(const _BareHost()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Go')),
        matchesSemantics(
          label: 'Go',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    for (final grayscale in [false, true]) {
      _desktopTest('a disabled button is ${grayscale ? '' : 'not '}gray under '
          'a theme with disabledGrayscale $grayscale', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(inert: true),
            theme: fakeTheme.copyWith(disabledGrayscale: grayscale),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.allRenderObjects.whereType<RenderGrayLook>().first.gray,
          grayscale ? 1 : 0,
        );
      });
    }

    _desktopTest(
      'Enter and Space run onPressed once each on a focused button',
      (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(_widget(onPressed: () => presses++)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(presses, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(presses, 2);
      },
    );
  });

  group('StratumConnectWalletButton layout', () {
    _desktopTest('the mark sits at the leading edge and the label is centered '
        'in the space after it', (tester) async {
      await tester.pumpWidget(_tight(360, _widget(size: WidgetSize.large)));
      final box = tester.getRect(_subject);
      final mark = tester.getRect(_mark);
      final label = tester.getRect(_text.first);
      expect(mark.left, box.left + 16);
      expect(mark.width, 24);
      final afterMark = Rect.fromLTRB(
        mark.right + 6,
        box.top,
        box.right - 16,
        box.bottom,
      );
      expect(label.center.dx, closeTo(afterMark.center.dx, 0.5));
    });

    _desktopTest('under right-to-left text the mark moves to the right edge '
        'and its artwork does not mirror', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(width: 360, child: _widget(size: WidgetSize.large)),
          textDirection: TextDirection.rtl,
        ),
      );
      final box = tester.getRect(_subject);
      final mark = tester.getRect(_mark);
      final label = tester.getRect(_text.first);
      expect(mark.right, box.right - 16);
      final afterMark = Rect.fromLTRB(
        box.left + 16,
        box.top,
        mark.left - 6,
        box.bottom,
      );
      expect(label.center.dx, closeTo(afterMark.center.dx, 0.5));
      for (final graphic in tester.widgetList<VectorGraphic>(
        find.byType(VectorGraphic),
      )) {
        expect(graphic.matchTextDirection, isFalse);
      }
    });

    _desktopTest('inside a Center in a 400 px wide parent the button is 400 '
        'wide', (tester) async {
      await tester.pumpWidget(
        themedHost(SizedBox(width: 400, child: Center(child: _widget()))),
      );
      expect(tester.getSize(_subject).width, 400);
    });

    _desktopTest('in a 360 px tight width the button is 360 wide, and in an '
        'unbounded row it hugs its content', (tester) async {
      await tester.pumpWidget(_tight(360, _widget()));
      expect(tester.getSize(_subject).width, 360);
      await tester.pumpWidget(
        themedHost(Row(mainAxisSize: MainAxisSize.min, children: [_widget()])),
      );
      final width = tester.getSize(_subject).width;
      final label = tester.getSize(_text.first).width;
      expect(width, lessThan(360));
      expect(width, closeTo(10 + 24 + 6 + label + 10, 1));
    });

    _desktopTest('a width narrower than the label wraps it and keeps the mark '
        'whole', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 60,
            child: _widget(label: 'Sign in with a very long provider name'),
          ),
        ),
      );
      final box = tester.getRect(_subject);
      final mark = tester.getRect(_mark);
      expect(box.width, 60);
      expect(mark.width, 24);
      expect(mark.left, box.left + 10);
      expect(tester.takeException(), isNull);
    });

    for (final (size, side, mark) in [
      (WidgetSize.small, 32.0, 20.0),
      (WidgetSize.medium, 40.0, 24.0),
      (WidgetSize.large, 48.0, 24.0),
      (WidgetSize.huge, 56.0, 24.0),
    ]) {
      _desktopTest('showLabel false draws a ${size.name} square of $side px '
          'with a $mark px mark that a screen reader still names', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _widget(
              size: size,
              brand: StratumWalletBrand.ledger,
              showLabel: false,
            ),
          ),
        );
        expect(tester.getSize(_subject), Size.square(side));
        expect(tester.getSize(_mark), Size.square(mark));
        expect(_text, findsNothing);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Connect Ledger')),
          matchesSemantics(
            label: 'Connect Ledger',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        handle.dispose();
      });
    }

    _desktopTest('at twice the text size the label wraps, the button grows '
        'taller, and the mark keeps its side', (tester) async {
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: _tight(200, _widget(label: 'Sign in', size: WidgetSize.large)),
      );
      await tester.pumpWidget(host(1));
      final plain = tester.getSize(_subject).height;
      expect(_lineCount(tester, _text.first), 1);
      await tester.pumpWidget(host(2));
      expect(_lineCount(tester, _text.first), greaterThan(1));
      expect(tester.getSize(_subject).height, greaterThan(plain));
      expect(tester.getSize(_mark), const Size.square(24));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text && widget.overflow == TextOverflow.ellipsis,
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    for (final (height, mark) in [(24.0, 20.0), (60.0, 24.0)]) {
      _desktopTest(
        'text scale: at twice the text size a custom height of $height '
        'wraps the label, grows the button, and keeps the mark side',
        (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: _tight(
                200,
                _widget(label: 'Sign in', customHeight: height),
              ),
            ),
          );
          expect(_lineCount(tester, _text.first), greaterThan(1));
          expect(tester.getSize(_subject).height, greaterThan(height));
          expect(tester.getSize(_mark), Size.square(mark));
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is Text && widget.overflow == TextOverflow.ellipsis,
            ),
            findsNothing,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }

    _desktopTest('an app-built record with a long label in a 200 px column at '
        'twice the text size wraps and grows with the mark at its side', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _tight(
            200,
            _widget(brand: _longNamed, size: WidgetSize.large),
          ),
        ),
      );
      expect(_lineCount(tester, _text.first), greaterThan(1));
      expect(tester.getSize(_subject).height, greaterThan(48));
      expect(tester.getSize(_mark), const Size.square(24));
      final mark = tester.getRect(_mark);
      final box = tester.getRect(_subject);
      expect(mark.left, box.left + 16);
      expect(tester.takeException(), isNull);
    });
  });

  group('StratumConnectWalletButton label', () {
    for (final (locale, wallet, connect, acmeConnect) in [
      (const Locale('en'), 'MetaMask', 'Connect MetaMask', 'Connect Acme'),
      (const Locale('th'), 'MetaMask', 'เชื่อมต่อ MetaMask', 'เชื่อมต่อ Acme'),
      (const Locale('ja'), 'MetaMask', 'Connect MetaMask', 'Connect Acme'),
    ]) {
      _desktopTest('under ${locale.languageCode} the visible label is the '
          'wallet template filled with the record name and the screen reader '
          'reads the connect phrase', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_localeHost(locale, _widget()));
        expect(_labelText(tester), wallet);
        expect(_buttonNodes(tester).single.label, connect);
        await tester.pumpWidget(_localeHost(locale, _widget(brand: _acme)));
        expect(_labelText(tester), 'Acme');
        expect(_buttonNodes(tester).single.label, acmeConnect);
        handle.dispose();
      });
    }

    _desktopTest('a passed label replaces the visible one and leaves the '
        'connect reading', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(label: 'Link wallet')));
      expect(_labelText(tester), 'Link wallet');
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, 'Connect MetaMask');
      handle.dispose();
    });

    _desktopTest('a passed semanticLabel replaces the connect reading and '
        'leaves the visible label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(semanticLabel: 'Link my MetaMask wallet')),
      );
      expect(_labelText(tester), 'MetaMask');
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, 'Link my MetaMask wallet');
      handle.dispose();
    });

    _desktopTest('one button node reads the connect phrase with the label and '
        'mark hidden from the screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, 'Connect MetaMask');
      handle.dispose();
    });

    test('an empty label, semanticLabel, or loadingLabel asserts in debug '
        'builds', () {
      expect(
        () => _widget(label: ''),
        throwsAssertionNaming('StratumConnectWalletButton.label'),
      );
      expect(
        () => _widget(semanticLabel: ''),
        throwsAssertionNaming('StratumConnectWalletButton.semanticLabel'),
      );
      expect(
        () => _widget(loadingLabel: ''),
        throwsAssertionNaming('StratumConnectWalletButton.loadingLabel'),
      );
    });
  });

  group('StratumConnectWalletButton states', () {
    _desktopTest('a hovered button draws the hovered look and a pressed one '
        'the pressed look', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.hovered)),
      );
      final input = fakeTheme.color.background.control.input;
      expect(
        _fill(tester),
        isSameColorAs(_laid(fakeTheme.color.state.hoverLight, input)),
      );
      expect(_boxStyle(tester).dropShadow, fakeTheme.shadow.hoverLight);
      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.pressed)),
      );
      await tester.pumpAndSettle();
      expect(
        _fill(tester),
        isSameColorAs(_laid(fakeTheme.color.state.pressLight, input)),
      );
    });

    final state = fakeTheme.color.state;
    for (final (brand, tiers) in [
      (StratumWalletBrand.ledger, (state.hoverReverse, state.pressReverse)),
      (StratumWalletBrand.coinbaseWallet, (state.hover, state.press)),
    ]) {
      _desktopTest('a hovered or pressed filled ${brand.name} button lays the '
          'brand tier over its own fill', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              brand: brand,
              style: StratumBrandButtonStyle.filled,
              state: FullWidgetState.hovered,
            ),
          ),
        );
        expect(
          _fill(tester),
          isSameColorAs(_laid(tiers.$1, brand.filledBackground!)),
        );
        await tester.pumpWidget(
          themedHost(
            _widget(
              brand: brand,
              style: StratumBrandButtonStyle.filled,
              state: FullWidgetState.pressed,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _fill(tester),
          isSameColorAs(_laid(tiers.$2, brand.filledBackground!)),
        );
      });
    }

    _desktopTest('a filled record whose tone is plain draws the plain hover '
        'tier on a light fill', (tester) async {
      const orange = Color(0xFFFB8C00);
      const record = StratumWalletBrand(
        name: 'Orange',
        filledMark: [],
        outlineMark: [],
        shadedMark: [],
        filledBackground: orange,
        filledForeground: Color(0xFFFFFFFF),
      );
      await tester.pumpWidget(
        themedHost(
          _widget(
            brand: record,
            style: StratumBrandButtonStyle.filled,
            state: FullWidgetState.hovered,
          ),
        ),
      );
      expect(
        _fill(tester),
        isSameColorAs(_laid(fakeTheme.color.state.hover, orange)),
      );
    });

    _desktopTest('a pointer press draws the pressed look and releasing '
        'restores the idle one', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final idle = _fill(tester);
      final gesture = await tester.startGesture(tester.getCenter(_subject));
      await tester.pumpAndSettle();
      expect(
        _fill(tester),
        isSameColorAs(
          _laid(
            fakeTheme.color.state.pressLight,
            fakeTheme.color.background.control.input,
          ),
        ),
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_fill(tester), isSameColorAs(idle));
    });

    _desktopTest('a mouse hover draws the hovered look and leaving restores '
        'the idle one', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final idle = _fill(tester);
      final gesture = await _hover(tester);
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(idle)));
      await gesture.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(_fill(tester), isSameColorAs(idle));
    });

    _desktopTest('the hover change runs on the theme fast level with the sine '
        'curve', (tester) async {
      final theme = motionTheme(standard: const StratumNamedCurve('easeIn'));
      await tester.pumpWidget(themedHost(_widget(), theme: theme));
      final animation = _boxStyle(tester).animationStyle!;
      expect(animation.duration, theme.animation.fast.duration);
      expect(animation.curve, Curves.easeInOutSine);
      expect(animation.reverseCurve, Curves.easeInOutSine);
    });

    _desktopTest('loading keeps the size, hides the mark and label, shows the '
        'spinner on the busy fill, and reads busy', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(style: StratumBrandButtonStyle.filled)),
      );
      final size = tester.getSize(_subject);
      await tester.pumpWidget(
        themedHost(
          _widget(style: StratumBrandButtonStyle.filled, loading: true),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getSize(_subject), size);
      expect(_spinner, findsOneWidget);
      expect(
        tester
            .widget<Opacity>(
              find.ancestor(of: _mark, matching: find.byType(Opacity)).first,
            )
            .opacity,
        0,
      );
      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.background.subtle.gray),
      );
      final loadingLabel = builtInLabelsOf(tester.element(_subject))
          .loadingLabel;
      expect(_buttonNodes(tester).single.label, 'Connect MetaMask');
      expect(_busyNodes(tester).single.label, loadingLabel);
      handle.dispose();
    });

    for (final (style, busyFill) in [
      (StratumBrandButtonStyle.filled, fakeTheme.color.background.subtle.gray),
      (
        StratumBrandButtonStyle.outline,
        fakeTheme.color.background.control.input,
      ),
      (StratumBrandButtonStyle.shaded, fakeTheme.color.button.shaded.normal),
    ]) {
      _desktopTest('loading draws the busy fill of the ${style.name} style', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(style: style)));
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true)),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(_fill(tester), isSameColorAs(busyFill));
      });
    }

    _desktopTest('the button lays out under an intrinsic width without an '
        'error', (tester) async {
      await tester.pumpWidget(themedHost(IntrinsicWidth(child: _widget())));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).width, lessThan(400));
    });

    _desktopTest('loading reads a passed loading label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(loading: true, loadingLabel: 'Signing in')),
      );
      expect(_busyNodes(tester).single.label, 'Signing in');
      handle.dispose();
    });

    _desktopTest('loading ignores a tap, Enter, and Space but keeps the Tab '
        'stop', (tester) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(loading: true, onPressed: () => presses++)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Connect MetaMask')),
        matchesSemantics(
          label: 'Connect MetaMask',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.tap(_subject);
      await tester.pump();
      expect(presses, 0);
      handle.dispose();
    });

    _desktopTest('loading turning off while focused keeps focus and the next '
        'Enter calls onPressed once', (tester) async {
      var presses = 0;
      Widget host({required bool loading}) =>
          _keyboardHost(_widget(loading: loading, onPressed: () => presses++));
      await tester.pumpWidget(host(loading: false));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pumpWidget(host(loading: true));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 0);
      await tester.pumpWidget(host(loading: false));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 1);
    });
  });
}
