import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/accessibility_scenarios.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/layout/modal_layout.stories.dart'
    as modal;
import 'package:stratum_ui_widgetbook/layout/page_layout.stories.dart' as page;
import 'package:stratum_ui_widgetbook/layout/split_layout.stories.dart'
    as split;
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:stratum_ui_widgetbook/shell/window_size_addon.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';
import '../support/motion_readout.dart';
import '../support/open_story.dart';

/// One page of this task: the facts the shared tests check.
class _Page {
  const _Page({
    required this.name,
    required this.type,
    required this.component,
    required this.knobs,
    required this.expectedKnobs,
    required this.slots,
    required this.knobChange,
    required this.expectChanged,
    required this.exampleScenes,
  });

  final String name;
  final Type type;
  final Component component;

  /// The Playground's knob names.
  final List<String?> knobs;

  /// The knobs the Playground shows, in order.
  final List<String> expectedKnobs;

  /// The slot names the Playground paints.
  final List<String> slots;

  /// One knob and a value that keeps the slot names.
  final MapEntry<String, String> knobChange;

  /// Expects the built layout to carry the [knobChange] value, so a deleted
  /// knob line in the Playground fails here.
  final void Function(WidgetTester tester) expectChanged;

  /// Each Example scenario name and a Thai text only that scene shows.
  final Map<String, String> exampleScenes;

  /// Opens [scenario] of this page's Example story on desktop in Thai;
  /// `openLayoutScenario` matches its type exactly, so it names the layout.
  Future<void> openExample(WidgetTester tester, String scenario) =>
      type == PageLayout
      ? openLayoutScenario<PageLayout>(tester, component, scenario)
      : openLayoutScenario<ModalLayout>(tester, component, scenario);

  /// Opens the Accessibility scenario [scenario] of this page and asserts its
  /// own layout shows inside the scene.
  Future<void> openAccessibility(WidgetTester tester, String scenario) =>
      type == PageLayout
      ? openLayoutAccessibilityScenario<PageLayout>(tester, component, scenario)
      : openLayoutAccessibilityScenario<ModalLayout>(
          tester,
          component,
          scenario,
        );

  String get playground => 'Layout/$name/Playground';

  Future<void> open(
    WidgetTester tester,
    String path, {
    Map<String, String> knobs = const {},
    String viewport = 'desktop',
  }) => openStory<StratumSlot>(
    tester,
    path,
    catalog: [component],
    knobs: knobs,
    toolbar: {
      'viewport': {'name': viewport},
    },
  );
}

final _pages = <_Page>[
  _Page(
    name: 'PageLayout',
    type: PageLayout,
    component: page.PageLayoutComponent,
    knobs: [for (final arg in page.$Playground.args.list) arg?.name],
    expectedKnobs: const [
      'header',
      'left',
      'mainTop',
      'top',
      'tab',
      'body',
      'bottom',
      'right',
      'footer',
      'snack',
      'safeArea',
      'resizeToAvoidKeyboard',
      'loadingBuilder',
      'loadingLabel',
      'showLoadingLabel',
      'loadingInverse',
      'controller',
      'leftSide',
      'rightSide',
      'inlinePanes',
      'rightAsOverlay',
      'minCenterWidth',
      'leftDividerBuilder',
      'rightDividerBuilder',
      'edgeSwipe',
      'systemStyle',
      'setting',
      'loading',
      'customStyle',
      'spinnerMetrics',
    ],
    slots: [
      'header',
      'left',
      'mainTop',
      'top',
      'tab',
      'body',
      'bottom',
      'right',
      'footer',
      'snack',
    ],
    knobChange: const MapEntry('resizeToAvoidKeyboard', 'false'),
    expectChanged: (tester) => expect(
      _layoutsAbove<PageLayout>(tester)
          .map((layout) => layout.resizeToAvoidKeyboard),
      contains(false),
    ),
    exampleScenes: const {
      'Food delivery - checkout with the pay bar': 'รวมทั้งหมด ฿140',
      'Chat - conversation with the message composer': 'ออเดอร์พร้อมรับแล้วค่ะ',
      'Banking - home with bottom navigation': 'ยอดเงินคงเหลือ ฿48,250',
    },
  ),
  _Page(
    name: 'ModalLayout',
    type: ModalLayout,
    component: modal.ModalLayoutComponent,
    knobs: [for (final arg in modal.$Playground.args.list) arg?.name],
    expectedKnobs: const [
      'top',
      'tab',
      'body',
      'showClose',
      'borderRadius',
      'safeArea',
      'fullHeight',
      'scrollBody',
      'type',
      'size',
      'customStyle',
      'closable',
      'inverseBackground',
      'dismissOnDrag',
      'dismissOnTapOutside',
    ],
    slots: ['top', 'tab', 'body'],
    knobChange: const MapEntry('showClose', 'false'),
    expectChanged: (tester) => expect(
      _layoutsAbove<ModalLayout>(tester).map((layout) => layout.showClose),
      contains(false),
    ),
    exampleScenes: const {
      'E-commerce - confirm removing an item from the cart':
          'เสื้อยืดผ้าฝ้ายสีครีม',
      'Ride hailing - choose a ride type': 'พรีเมียม',
      'Banking - enter the one-time code': 'ส่งรหัสไปที่ 08x-xxx-4521',
    },
  ),
];

/// Every [T] above the first slot painted on screen, among them the layout
/// the Playground's knobs build.
Iterable<T> _layoutsAbove<T extends Widget>(WidgetTester tester) =>
    tester.widgetList<T>(
      find.ancestor(
        of: find.textContaining('❖', skipOffstage: false).first,
        matching: find.byType(T),
      ),
    );

/// The slot placeholder named [name], hidden ones included.
Finder _slot(String name) => find.text('❖ $name', skipOffstage: false);

/// Every slot placeholder painted on screen.
Finder get _anySlot => find.textContaining('❖', skipOffstage: false);

void main() {
  for (final p in _pages) {
    group(p.name, () {
      test('one knob per constructor param', () {
        expect(p.knobs, p.expectedKnobs);
      });

      test('the docs open in the standard block order with no Figma node', () {
        final blocks = p.component.docsBuilder!([]);

        expect(blocks.map((b) => b.runtimeType), [
          ComponentNameDocBlock,
          FigmaLinkDocBlock,
          DescriptionDocBlock,
          UsageDocBlock,
          DoDontDocBlock,
          AccessibilityNotesDocBlock,
          PropsDocBlock,
        ]);
        expect((blocks[1] as FigmaLinkDocBlock).figma, isNull);
      });

      test('the page sits under Layout with the layout '
          'story set', () {
        expect(p.component.path, 'Layout');
        expect(
          [for (final story in p.component.stories) story.name],
          [
            StoryNames.playground,
            ...StoryNames.recipes,
            StoryNames.accessibility,
            StoryNames.example,
          ],
        );
        expect(storySetProblems(p.component), isEmpty);
      });

      testWidgets('the Playground children '
          'are named slots', (tester) async {
        await p.open(tester, p.playground);

        expect(find.byType(p.type), findsWidgets);
        for (final name in p.slots) {
          expect(_slot(name), findsOneWidget, reason: name);
        }
        expect(_anySlot, findsNWidgets(p.slots.length));
      });

      testWidgets('a knob change keeps the slot names', (tester) async {
        await p.open(
          tester,
          p.playground,
          knobs: {p.knobChange.key: p.knobChange.value},
        );

        expect(tester.takeException(), isNull);
        p.expectChanged(tester);
        for (final name in p.slots) {
          expect(_slot(name), findsOneWidget, reason: name);
        }
        expect(_anySlot, findsNWidgets(p.slots.length));
      });

      testWidgets('a recipe renders again at a new '
          'window size', (tester) async {
        for (final size in [WindowSize.mobile, WindowSize.desktop]) {
          await p.open(
            tester,
            'Layout/${p.name}/Recipe: card',
            viewport: size.name,
          );

          expect(tester.takeException(), isNull, reason: size.name);
          expect(
            WindowSizeScope.of(tester.element(find.byType(StratumSlot).first)),
            size,
            reason: 'the window size reaches the recipe',
          );
        }
      });

      testWidgets('every ${p.name} story opens without an '
          'error', (tester) async {
        for (final story in p.component.stories) {
          await p.open(tester, 'Layout/${p.name}/${story.name}');
          expect(tester.takeException(), isNull, reason: story.name);
        }
      });

      testWidgets('each ${p.name} Example scenario draws its own scene in '
          'Thai', (tester) async {
        for (final MapEntry(key: name, value: thai)
            in p.exampleScenes.entries) {
          await p.openExample(tester, name);

          expect(find.byType(p.type), findsWidgets, reason: name);
          expect(find.text(thai), findsOneWidget, reason: name);
          expect(tester.takeException(), isNull, reason: name);
        }
      });

      test('Accessibility holds the nine scenarios', () {
        final story = p.component.stories.singleWhere(
          (story) => story.name == StoryNames.accessibility,
        );

        expect([
          for (final scenario in story.scenarios) scenario.name,
        ], StoryNames.accessibilityScenarios);
      });

      testWidgets('each Accessibility scenario opens without an '
          'error', (tester) async {
        for (final name in StoryNames.accessibilityScenarios) {
          await p.openAccessibility(tester, name);
          expect(tester.takeException(), isNull, reason: name);
        }
      });
    });
  }

  group('PageLayout', () {
    final pageLayout = _pages.first;

    testWidgets('the Reduced motion trigger opens the start drawer', (
      tester,
    ) async {
      await openAccessibilityScenario<PageLayout>(
        tester,
        pageLayout.component,
        StoryNames.reducedMotion,
        toolbar: const {
          'locale': {'name': 'th'},
          'viewport': {'name': 'mobile'},
        },
      );
      expect(find.text('❖ left').hitTestable(), findsNothing);

      await tester.tap(find.text('เปิดลิ้นชัก'));
      await tester.pumpAndSettle();

      expect(find.text('กดตัวกระตุ้นเพื่ออ่านเฟรมแรก'), findsNothing);
      expect(find.text('❖ left').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Page layout Example shows its loading look in one '
        'scene', (tester) async {
      final loadingPages = <String, bool>{};
      for (final name in pageLayout.exampleScenes.keys) {
        await pageLayout.openExample(tester, name);
        final page = tester.widget<PageLayout>(
          find
              .descendant(
                of: find.byKey(exampleSceneKey),
                matching: find.byType(PageLayout),
              )
              .first,
        );
        loadingPages[name] = page.loading;
        expect(
          page.loadingLabel,
          page.loading ? 'กำลังชำระเงิน' : isNull,
          reason: name,
        );
        expect(
          find.text('กำลังชำระเงิน'),
          page.loading ? findsOneWidget : findsNothing,
          reason: name,
        );
        expect(
          find.descendant(
            of: find.byKey(exampleSceneKey),
            matching: find.byType(CircularProgressIndicator),
          ),
          page.loading ? findsOneWidget : findsNothing,
          reason: name,
        );
      }

      expect(loadingPages.values.where((loading) => loading), hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the loadingLabel preset "Saving" draws its text under the '
        'spinner of the loading layer', (tester) async {
      await pageLayout.open(
        tester,
        pageLayout.playground,
        knobs: {'loading': 'true', 'loadingLabel': 'Saving'},
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Saving your changes'), findsOneWidget);
    });

    testWidgets('the showLoadingLabel knob off hides the loading label text', (
      tester,
    ) async {
      await pageLayout.open(
        tester,
        pageLayout.playground,
        knobs: {
          'loading': 'true',
          'loadingLabel': 'Saving',
          'showLoadingLabel': 'false',
        },
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Saving your changes'), findsNothing);
    });

    testWidgets('the loadingInverse knob washes the loading layer in the '
        'light look', (tester) async {
      await pageLayout.open(
        tester,
        pageLayout.playground,
        knobs: {'loading': 'true', 'loadingInverse': 'true'},
      );

      expect(tester.takeException(), isNull);
      expect(
        _layoutsAbove<PageLayout>(tester)
            .map((layout) => layout.loadingInverse),
        contains(true),
      );
    });

    testWidgets('the spinnerMetrics knob reaches the loading '
        'spinner', (tester) async {
      await pageLayout.open(
        tester,
        pageLayout.playground,
        knobs: {'loading': 'true', 'spinnerMetrics': 'Wide ring'},
      );

      expect(tester.takeException(), isNull);
      expect(
        _layoutsAbove<PageLayout>(tester)
            .map((layout) => layout.spinnerMetrics),
        contains(isNotNull),
      );
    });

    testWidgets('the page layout follows the '
        'toolbar window size', (tester) async {
      await pageLayout.open(
        tester,
        pageLayout.playground,
        viewport: WindowSize.mobile.name,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('❖ left').hitTestable(), findsNothing);

      await pageLayout.open(tester, pageLayout.playground);
      expect(tester.takeException(), isNull);
      expect(find.text('❖ left').hitTestable(), findsOneWidget);
    });

    for (final knob in const [
      MapEntry('controller', 'Story controller'),
      MapEntry('setting', 'Catalog id'),
    ]) {
      testWidgets('the ${knob.key} preset '
          '"${knob.value}" opens with its slots painted', (tester) async {
        await pageLayout.open(
          tester,
          pageLayout.playground,
          knobs: {knob.key: knob.value},
        );

        expect(tester.takeException(), isNull);
        for (final name in ['header', 'body', 'footer']) {
          expect(find.text('❖ $name'), findsOneWidget, reason: name);
        }
      });
    }
  });

  testWidgets('the safeArea preset "None" turns every '
      'safe-area edge off', (tester) async {
    final pageLayout = _pages.first;
    await pageLayout.open(
      tester,
      pageLayout.playground,
      knobs: {'safeArea': 'None'},
    );

    final safeArea = tester
        .widget<PageLayout>(find.byType(PageLayout))
        .safeArea;
    expect(tester.takeException(), isNull);
    expect(
      safeArea,
      const PageSafeArea(top: false, bottom: false, left: false, right: false),
    );
  });

  group('ModalLayout', () {
    final modalLayout = _pages.last;

    testWidgets('the Reduced motion trigger opens one sheet', (tester) async {
      const thai = {
        'locale': {'name': 'th'},
      };
      await openAccessibilityScenario<ModalLayout>(
        tester,
        modalLayout.component,
        StoryNames.reducedMotion,
        toolbar: thai,
      );
      final scene = find.byKey(accessibilitySceneKey);
      final modals = find.descendant(
        of: scene,
        matching: find.byType(ModalLayout),
      );
      final before = modals.evaluate().length;

      await tester.tap(find.text('เปิดแผ่นล่าง'));
      await tester.pumpAndSettle();

      expect(modals, findsNWidgets(before + 1), reason: 'one sheet opens');
      expect(firstFrameMove(tester), greaterThan(0));

      await tester.tap(find.text('เปิดแผ่นล่าง'));
      await tester.pumpAndSettle();
      expect(
        modals,
        findsNWidgets(before + 1),
        reason: 'a second press adds no sheet',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Playground without closable draws no close '
        'button', (tester) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'closable': 'false'},
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(find.byIcon(StratumIcons.x), findsNothing);
    });

    testWidgets('the close button reports onClose '
        'called', (tester) async {
      await modalLayout.open(tester, modalLayout.playground);

      await tester.tap(find.byIcon(StratumIcons.x));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('onClose called'), findsOneWidget);
    });

    testWidgets('a ride row in the Ride hailing scenario reports onTap '
        'called', (tester) async {
      await modalLayout.openExample(
        tester,
        'Ride hailing - choose a ride type',
      );
      expect(find.text('onTap called'), findsNothing);

      await tester.tap(find.text('พรีเมียม'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('onTap called'), findsOneWidget);
    });

    testWidgets('the modal layout rearranges from mobile '
        'to tablet', (tester) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        viewport: WindowSize.mobile.name,
      );
      expect(tester.takeException(), isNull);
      final mobile = tester.getSize(find.byType(ModalLayout)).width;
      expect(
        mobile,
        catalogWindowSizes[WindowSize.mobile]!.width,
        reason: 'a bottom sheet spans the window',
      );

      await modalLayout.open(
        tester,
        modalLayout.playground,
        viewport: WindowSize.tablet.name,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(ModalLayout)).width,
        lessThan(catalogWindowSizes[WindowSize.tablet]!.width),
        reason: 'a modal is narrower than the window',
      );
    });
  });

  group('ModalLayout Playground placement', () {
    final modalLayout = _pages.last;

    // The knob value (null: left unset) and the type each window draws.
    const cases = [
      (WindowSize.mobile, 'modal', ModalLayoutType.modal),
      (WindowSize.mobile, 'bottomSheet', ModalLayoutType.bottomSheet),
      (WindowSize.mobile, 'floating', ModalLayoutType.floating),
      (WindowSize.mobile, null, ModalLayoutType.bottomSheet),
      (WindowSize.tablet, 'modal', ModalLayoutType.modal),
      (WindowSize.tablet, 'bottomSheet', ModalLayoutType.bottomSheet),
      (WindowSize.tablet, 'floating', ModalLayoutType.floating),
      (WindowSize.tablet, null, ModalLayoutType.modal),
    ];

    for (final inverse in [false, true]) {
      testWidgets('the inverseBackground knob $inverse draws the scrim '
          '${inverse ? 'light' : 'dark'} behind the modal', (tester) async {
        await modalLayout.open(
          tester,
          modalLayout.playground,
          knobs: {'inverseBackground': '$inverse'},
        );

        expect(tester.takeException(), isNull);
        final colors = StratumTheme.of(tester.element(find.byType(ModalLayout)))
            .color
            .background
            .defaults;
        final scrim = find.descendant(
          of: find
              .ancestor(
                of: find.byType(ModalBarrier),
                matching: find.byType(StackLayout),
              )
              .first,
          matching: find.byType(ContainerLayout),
        );
        final fill = tester
            .widget<ContainerLayout>(scrim)
            .style!
            .backgroundColor!;
        final wash = inverse ? colors.normal : colors.normalInverse;
        expect(fill.withValues(alpha: 1), wash.withValues(alpha: 1));
      });
    }

    testWidgets('the dismissOnTapOutside knob false leaves the Playground '
        'scrim with no dismiss label', (tester) async {
      final handle = tester.ensureSemantics();
      final dismiss = find.bySemanticsLabel(RegExp(r'^(Dismiss|ปิด)$'));
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'closable': 'false'},
      );
      expect(dismiss, findsOneWidget, reason: 'the default scrim dismisses');

      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'closable': 'false', 'dismissOnTapOutside': 'false'},
      );

      expect(tester.takeException(), isNull);
      expect(dismiss, findsNothing);
      handle.dispose();
    });

    testWidgets('the dismissOnDrag knob false leaves the Playground sheet '
        'handle with no tap node', (tester) async {
      final handle = tester.ensureSemantics();
      final dismiss = find.descendant(
        of: find.byType(ModalLayout),
        matching: find.bySemanticsLabel(RegExp(r'^(Dismiss|ปิด)$')),
      );
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'type': 'bottomSheet'},
      );
      expect(dismiss, findsOneWidget, reason: 'the default handle taps');

      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'type': 'bottomSheet', 'dismissOnDrag': 'false'},
      );

      expect(tester.takeException(), isNull);
      expect(dismiss, findsNothing);
      handle.dispose();
    });

    testWidgets('the dismissOnDrag knob false with closable false shows no '
        'close button on the modal type', (tester) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'type': 'modal', 'closable': 'false', 'dismissOnDrag': 'false'},
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(find.byIcon(StratumIcons.x), findsNothing);
    });

    for (final (window, knob, drawn) in cases) {
      testWidgets('the ${knob ?? 'unset'} type draws as a ${drawn.name} on '
          '${window.name}', (tester) async {
        await modalLayout.open(
          tester,
          modalLayout.playground,
          knobs: {'type': ?knob},
          viewport: window.name,
        );

        expect(tester.takeException(), isNull);
        final stage = tester.getRect(
          find
              .ancestor(
                of: find.byType(ModalLayout),
                matching: find.byType(Navigator),
              )
              .first,
        );
        final modal = tester.getRect(find.byType(ModalLayout));
        expect(modal.height, lessThan(stage.height), reason: 'content height');
        expect(modal.center.dx, closeTo(stage.center.dx, 0.5));
        if (drawn == ModalLayoutType.modal) {
          expect(modal.center.dy, closeTo(stage.center.dy, 0.5));
        } else {
          expect(modal.bottom, closeTo(stage.bottom, 0.5));
        }
        if (window == WindowSize.tablet && drawn == ModalLayoutType.modal) {
          expect(modal.width, lessThan(stage.width));
        }
      });
    }
  });

  group('SplitLayout', () {
    testWidgets('the Start pane 30% preset holds at three '
        'panes', (tester) async {
      await openStory<StratumSlot>(
        tester,
        'Layout/SplitLayout/Playground',
        catalog: [split.SplitLayoutComponent],
        knobs: {'panes': '3', 'controller': 'Start pane 30%'},
        toolbar: {
          'viewport': {'name': WindowSize.desktop.name},
        },
      );

      expect(tester.takeException(), isNull);
      final widths = [
        for (var i = 1; i <= 3; i++)
          tester
              .getSize(
                find.ancestor(
                  of: find.text('❖ child $i'),
                  matching: find.byType(StratumSlot),
                ),
              )
              .width,
      ];
      final total = widths.reduce((a, b) => a + b);
      expect(widths.first / total, closeTo(0.3, 0.01));
    });
  });

  testWidgets('Run on the modal layout docs opens the modal inside the '
      'preview', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final usage = modal.ModalLayoutComponent.docsBuilder!([])
        .whereType<UsageDocBlock>()
        .single
        .docs
        .usage
        .whereType<RunUsage>()
        .single;
    final set = await loadDefaultThemeSet();
    final component = Component(
      name: 'Stub',
      path: 'Foundation',
      docsBuilder: (_) => [WidgetDocBlock(UsageBox(usage))],
      stories: <Story<Widget, StoryArgs<Widget>>>[],
    );
    final route = Uri(
      path: '/',
      queryParameters: {'path': component.docsPath},
    ).toString();
    await tester.pumpWidget(
      WidgetbookApp(
        key: UniqueKey(),
        config: Config(
          components: catalogConfig(
            components: [component],
            themes: {'default': set},
          ).components,
          addons: catalogAddons({'default': set}),
          initialRoute: route,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();

    final preview = tester.getRect(find.byType(UsagePreview));
    final layout = tester.getRect(find.byType(ModalLayout));
    expect(find.byType(ModalLayout), findsOneWidget);
    expect(preview.contains(layout.topLeft), isTrue);
    expect(preview.contains(layout.bottomRight), isTrue);
  });
}
