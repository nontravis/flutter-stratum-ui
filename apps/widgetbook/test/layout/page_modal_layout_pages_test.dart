import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/card_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
// The scrim the route and the Playground preview draw; not public API.
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart'
    show Scrim;
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/card_layout/card_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_safe_area.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/accessibility_scenarios.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/layout/card_layout.stories.dart' as card;
import 'package:stratum_ui_widgetbook/layout/modal_layout.stories.dart'
    as modal;
import 'package:stratum_ui_widgetbook/layout/page_layout.stories.dart' as page;
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/split_layout.stories.dart'
    as split;
import 'package:stratum_ui_widgetbook/shell/window_size_addon.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/motion_readout.dart';
import '../support/open_catalog_path.dart';
import '../support/open_story.dart';

/// One page of this task: the facts the shared tests check.
class _Page {
  const _Page({
    required this.name,
    required this.type,
    required this.component,
    required this.slots,
    required this.knobChange,
    required this.expectChanged,
    required this.exampleScenes,
  });

  final String name;
  final Type type;
  final Component component;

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
  /// `openLayoutScenario` matches its type exactly, so it names the scene's
  /// centerpiece: the layout, or for a route-shown layout the open button.
  Future<void> openExample(WidgetTester tester, String scenario) =>
      type == PageLayout
      ? openLayoutScenario<PageLayout>(tester, component, scenario)
      : openLayoutScenario<StratumInkWell>(tester, component, scenario);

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

  String get playground => '${component.path}/$name/Playground';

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
      'Shopping - order list with a floating checkout bar': 'คำสั่งซื้อของฉัน',
    },
  ),
  _Page(
    name: 'ModalLayout',
    type: ModalLayout,
    component: modal.ModalLayoutComponent,
    slots: ['top', 'tab', 'body'],
    knobChange: const MapEntry('showClose', 'false'),
    expectChanged: (tester) => expect(
      _layoutsAbove<ModalLayout>(tester).map((layout) => layout.showClose),
      contains(false),
    ),
    exampleScenes: const {
      'E-commerce - confirm removing an item from the cart':
          'เสื้อยืดผ้าฝ้ายสีครีม',
      'Ride hailing - choose a ride type': 'ไปศูนย์การค้ากลางเมือง',
      'Banking - enter the one-time code': 'ยืนยันตัวตนก่อนโอนเงิน',
      'Travel - a photo at the top of the sheet': 'ทริปสุดสัปดาห์ริมทะเล',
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

/// The slot box named [name].
Finder _slotBox(String name) =>
    find.ancestor(of: _slot(name), matching: find.byType(StratumSlot));

/// Every slot placeholder painted on screen.
Finder get _anySlot => find.textContaining('❖', skipOffstage: false);

void main() {
  for (final p in _pages) {
    group(p.name, () {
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

    testWidgets('the floating checkout Example scene shows a notice from '
        'its button', (tester) async {
      await pageLayout.openExample(
        tester,
        'Shopping - order list with a floating checkout bar',
      );

      await tester.tap(find.text('แจ้งเตือนสถานะการจัดส่ง'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('พัสดุของคุณออกจากคลังแล้ว'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('the floating checkout Example scene scrolls its last order '
        'row clear of the checkout bar', (tester) async {
      await pageLayout.openExample(
        tester,
        'Shopping - order list with a floating checkout bar',
      );
      final lastRow = find.text('รายการสั่งซื้อ 12');
      final body = find.ancestor(
        of: lastRow,
        matching: find.byType(Scrollable),
      );
      final position = tester.state<ScrollableState>(body.first).position;

      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();

      expect(
        tester.getRect(lastRow).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byType(StratumBottomActions)).top,
        ),
      );
    });

    testWidgets('the PageLayout Variants story draws one captioned cell per '
        'Figma variant', (tester) async {
      await pageLayout.open(
        tester,
        'Layout/PageLayout/Variants',
        viewport: WindowSize.mobile.name,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('platform'), findsOneWidget);
      expect(find.text('layout'), findsOneWidget);
      const captions = {
        'DESKTOP (platform=DESKTOP, layout=PAGE, node 3008:112349)': 1600.0,
        'TABLET (platform=TABLET, layout=PAGE, node 3972:1091)': 1200.0,
        'IOS (platform=IOS, layout=PAGE, node 3008:112364)': 380.0,
        'IOS_NO_FRAME (platform=IOS_NO_FRAME, layout=PAGE, node 3558:5883)':
            380.0,
        'ANDROID (platform=ANDROID, layout=PAGE, node 3202:701)': 380.0,
        'MODAL (platform=IOS, layout=MODAL, node 3237:429793)': 380.0,
        'PAGE (platform=IOS, layout=PAGE, node 3008:112364)': 380.0,
        'RIGHT_DRAWER (platform=DESKTOP, layout=RIGHT_DRAWER, node 3105:3020)':
            1600.0,
      };
      expect(find.byType(PageLayout, skipOffstage: false), findsNWidgets(8));
      for (final MapEntry(key: caption, value: frameWidth)
          in captions.entries) {
        final captionFinder = find.text(caption, skipOffstage: false);
        expect(captionFinder, findsOneWidget, reason: caption);
        final cell = find
            .ancestor(
              of: captionFinder,
              matching: find.byType(ColumnLayout, skipOffstage: false),
            )
            .first;
        expect(
          find.descendant(
            of: cell,
            matching: find.byType(PageLayout, skipOffstage: false),
          ),
          findsOneWidget,
          reason: caption,
        );
        expect(
          find.descendant(of: cell, matching: _anySlot),
          findsWidgets,
          reason: caption,
        );
        expect(
          tester
              .getSize(
                find.descendant(
                  of: cell,
                  matching: find.byType(PageLayout, skipOffstage: false),
                ),
              )
              .width,
          frameWidth,
          reason: caption,
        );
        expect(
          find.descendant(
            of: cell,
            matching: find.byType(FittedBox, skipOffstage: false),
          ),
          findsNothing,
          reason: caption,
        );
      }
    });

    testWidgets('PageLayout Playground floats bottom over the body', (
      tester,
    ) async {
      await pageLayout.open(tester, pageLayout.playground);

      final body = tester.getRect(_slotBox('body'));
      final bottom = tester.getRect(_slotBox('bottom'));
      expect(
        tester.widget<StratumSlot>(_slotBox('bottom')).height,
        120,
        reason: 'the default block is 120 px tall',
      );
      expect(bottom.top, lessThan(body.bottom), reason: 'it overlaps the body');
      expect(body.bottom, greaterThanOrEqualTo(bottom.bottom));

      await pickKnob(tester, 'bottom', 'None');
      expect(_slot('bottom'), findsNothing);
      expect(_slot('body'), findsOneWidget);

      await pickKnob(tester, 'bottom', 'Pill');
      expect(_slot('bottom'), findsNothing);
      expect(find.text('Back to top'), findsOneWidget);

      await pickKnob(tester, 'bottom', 'Bottom actions');
      expect(find.byType(StratumBottomActions), findsOneWidget);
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

    testWidgets('the Variants story draws a modal, a bottom sheet, and a '
        'floating sheet side by side', (tester) async {
      for (final viewport in [
        WindowSize.desktop.name,
        WindowSize.mobile.name,
      ]) {
        await modalLayout.open(
          tester,
          'Layout/ModalLayout/Variants',
          viewport: viewport,
        );

        expect(tester.takeException(), isNull, reason: viewport);
        expect(
          [
            for (final layout in tester.widgetList<ModalLayout>(
              find.byType(ModalLayout),
            ))
              layout.style,
          ],
          unorderedEquals(ModalLayoutStyle.values),
          reason: viewport,
        );
        for (final caption in ['modal', 'bottomSheet', 'float']) {
          expect(find.text(caption), findsOneWidget, reason: caption);
        }
        expect(_slot('top'), findsNWidgets(3), reason: viewport);
      }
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
      expect(find.byIcon(PhosphorIconsRegular.x), findsNothing);
    });

    testWidgets('the close button reports onClose '
        'called', (tester) async {
      await modalLayout.open(tester, modalLayout.playground);

      await tester.tap(find.byIcon(PhosphorIconsRegular.x));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('onClose called'), findsOneWidget);
    });

    // Each scenario: its open button, the layout type it opens, and the line
    // its screen shows after a dismissal.
    const scenarios = [
      (
        'E-commerce - confirm removing an item from the cart',
        'เอาสินค้าออก',
        ModalLayoutStyle.modal,
      ),
      (
        'Ride hailing - choose a ride type',
        'เรียกรถ',
        ModalLayoutStyle.bottomSheet,
      ),
      (
        'Banking - enter the one-time code',
        'ขอรหัสยืนยัน',
        ModalLayoutStyle.float,
      ),
    ];

    Finder scene() => find.byKey(exampleSceneKey);
    Finder layouts() =>
        find.descendant(of: scene(), matching: find.byType(ModalLayout));

    testWidgets('each Example scene opens its layout from its button inside '
        'the stage', (tester) async {
      for (final (name, button, type) in scenarios) {
        await modalLayout.openExample(tester, name);
        expect(layouts(), findsNothing, reason: name);

        await tester.tap(find.text(button));
        await tester.pumpAndSettle();

        expect(layouts(), findsOneWidget, reason: name);
        expect(
          tester.widget<ModalLayoutScope>(find.byType(ModalLayoutScope)).style,
          type,
          reason: name,
        );
        expect(
          find.descendant(
            of: find.descendant(of: scene(), matching: find.byType(Navigator)),
            matching: find.byType(ModalLayoutScope),
          ),
          findsOneWidget,
          reason: '$name: the route sits on the stage\'s own navigator',
        );
        final stage = tester.getRect(scene());
        final layout = tester.getRect(layouts());
        expect(stage.contains(layout.topLeft), isTrue, reason: name);
        expect(stage.contains(layout.bottomRight), isTrue, reason: name);
        expect(tester.takeException(), isNull, reason: name);
      }
    });

    testWidgets('the showIndicatorSpace knob off reaches the layout', (
      tester,
    ) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'showIndicatorSpace': 'false'},
      );

      expect(
        _layoutsAbove<ModalLayout>(tester)
            .map((layout) => layout.showIndicatorSpace),
        contains(false),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the photo Example scene starts its photo at the top edge of '
        'the sheet', (tester) async {
      await modalLayout.openExample(
        tester,
        'Travel - a photo at the top of the sheet',
      );

      await tester.tap(find.text('ดูทริป'));
      // A photo that has not decoded keeps a loading look moving.
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      final photo = find.descendant(
        of: layouts(),
        matching: find.byType(StratumImage),
      );
      expect(
        tester.getRect(photo).top,
        closeTo(tester.getRect(layouts()).top, 0.5),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the corners Example scenario draws filled rows across a '
        'sheet on a round-cornered phone at every window size', (tester) async {
      const name = 'Wallet - statement rows reach every sheet corner';
      for (final viewport in [
        WindowSize.mobile.name,
        WindowSize.tablet.name,
        WindowSize.desktop.name,
      ]) {
        await openScenario<ModalLayout>(
          tester,
          'Layout/ModalLayout/Example',
          name,
          catalog: [modalLayout.component],
          toolbar: {
            'viewport': {'name': viewport},
            'locale': {'name': 'th'},
          },
        );

        expect(tester.takeException(), isNull, reason: viewport);
        final layout = tester.widget<ModalLayout>(
          find.descendant(of: scene(), matching: find.byType(ModalLayout)),
        );
        expect(layout.style, isNull, reason: '$viewport: the window picks');
        final sheet = tester.getRect(layouts());
        final rows = find.descendant(
          of: layouts(),
          matching: find.byType(StratumInkWell),
        );
        expect(rows, findsWidgets, reason: viewport);
        final row = tester.getRect(rows.first);
        // A floating sheet keeps only its own 8 px margin around the row.
        expect(
          row.left - sheet.left,
          closeTo(sheet.right - row.right, 0.01),
          reason: '$viewport: the top row spans the sheet',
        );
        expect(row.left - sheet.left, lessThanOrEqualTo(8), reason: viewport);
      }
    });

    testWidgets('the Screen corner control cycles to 0 and the sheet gives up '
        'its margin', (tester) async {
      await openScenario<ModalLayout>(
        tester,
        'Layout/ModalLayout/Example',
        'Wallet - statement rows reach every sheet corner',
        catalog: [modalLayout.component],
        toolbar: {
          'viewport': {'name': WindowSize.mobile.name},
          'locale': {'name': 'th'},
        },
      );
      double inset() {
        final sheet = tester.getRect(layouts());
        final row = tester.getRect(
          find
              .descendant(of: layouts(), matching: find.byType(StratumInkWell))
              .first,
        );
        return row.left - sheet.left;
      }

      expect(inset(), greaterThan(0), reason: 'floating at 46');

      for (final next in ['55', '62', '0']) {
        await tester.tap(find.textContaining('มุมหน้าจอ'));
        await tester.pumpAndSettle();
        expect(find.text('มุมหน้าจอ: $next'), findsOneWidget);
      }

      expect(tester.takeException(), isNull);
      expect(inset(), 0, reason: 'a bottom sheet at 0');
    });

    // Each choice inside a layout: scenario, open button, the choice, and the
    // result line its screen then shows.
    const choices = [
      (
        'E-commerce - confirm removing an item from the cart',
        'เอาสินค้าออก',
        'เอาออก',
        'เอาออกแล้ว',
      ),
      (
        'E-commerce - confirm removing an item from the cart',
        'เอาสินค้าออก',
        'เก็บไว้',
        'เก็บไว้ในตะกร้า',
      ),
      (
        'Banking - enter the one-time code',
        'ขอรหัสยืนยัน',
        'ยืนยันรหัส',
        'ยืนยันรหัสแล้ว 482913',
      ),
    ];
    for (final (name, button, choice, line) in choices) {
      testWidgets('the $choice choice closes the layout and shows '
          '"$line"', (tester) async {
        await modalLayout.openExample(tester, name);
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();

        await tester.tap(find.text(choice));
        await tester.pumpAndSettle();

        expect(layouts(), findsNothing);
        expect(find.text(line), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the result line is a live region so a screen reader hears '
        'the result', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await modalLayout.openExample(
          tester,
          'Ride hailing - choose a ride type',
        );
        await tester.tap(find.text('เรียกรถ'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        final node = tester.getSemantics(find.text('ยังไม่ได้เลือก'));

        expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      } finally {
        handle.dispose();
      }
    });
    testWidgets('a choice closes the layout and the scene shows the '
        'result', (tester) async {
      await modalLayout.openExample(
        tester,
        'Ride hailing - choose a ride type',
      );
      await tester.tap(find.text('เรียกรถ'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('พรีเมียม'));
      await tester.pumpAndSettle();

      expect(layouts(), findsNothing);
      expect(find.text('คุณเลือก พรีเมียม'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a dismissal shows that nothing was chosen', (tester) async {
      for (final (name, button, _) in scenarios) {
        await modalLayout.openExample(tester, name);
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        expect(layouts(), findsNothing, reason: name);
        expect(find.text('ยังไม่ได้เลือก'), findsOneWidget, reason: name);
      }
      expect(tester.takeException(), isNull);
    });
    testWidgets('a second press while the layout is open adds no '
        'route', (tester) async {
      await modalLayout.openExample(
        tester,
        'E-commerce - confirm removing an item from the cart',
      );

      // The scrim covers the button once the route is up, so call its
      // handler twice, as two presses in one frame would.
      final press = tester
          .widget<StratumInkWell>(
            find.ancestor(
              of: find.text('เอาสินค้าออก'),
              matching: find.byType(StratumInkWell),
            ),
          )
          .onTap!;
      press();
      press();
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayoutScope), findsOneWidget);
      expect(tester.takeException(), isNull);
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
      (WindowSize.mobile, 'modal', ModalLayoutStyle.modal),
      (WindowSize.mobile, 'bottomSheet', ModalLayoutStyle.bottomSheet),
      (WindowSize.mobile, 'float', ModalLayoutStyle.float),
      (WindowSize.mobile, null, ModalLayoutStyle.bottomSheet),
      (WindowSize.tablet, 'modal', ModalLayoutStyle.modal),
      (WindowSize.tablet, 'bottomSheet', ModalLayoutStyle.bottomSheet),
      (WindowSize.tablet, 'float', ModalLayoutStyle.float),
      (WindowSize.tablet, null, ModalLayoutStyle.modal),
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
      try {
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
      } finally {
        handle.dispose();
      }
    });

    testWidgets('the dismissOnDrag knob false leaves the Playground sheet '
        'handle with no tap node', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        final dismiss = find.descendant(
          of: find.byType(ModalLayout),
          matching: find.bySemanticsLabel(RegExp(r'^(Dismiss|ปิด)$')),
        );
        await modalLayout.open(
          tester,
          modalLayout.playground,
          knobs: {'style': 'bottomSheet'},
        );
        expect(dismiss, findsOneWidget, reason: 'the default handle taps');

        await modalLayout.open(
          tester,
          modalLayout.playground,
          knobs: {'style': 'bottomSheet', 'dismissOnDrag': 'false'},
        );

        expect(tester.takeException(), isNull);
        expect(dismiss, findsNothing);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('the dismissOnDrag knob false with closable false shows no '
        'close button on the modal type', (tester) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {
          'style': 'modal',
          'closable': 'false',
          'dismissOnDrag': 'false',
        },
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.x), findsNothing);
    });

    Finder showModal() => find.ancestor(
      of: find.text('Show modal'),
      matching: find.byType(StratumInkWell),
    );
    // The scope of the route: the inline preview's own scope never drags.
    Finder routeScope() => find.byWidgetPredicate(
      (widget) => widget is ModalLayoutScope && widget.dragsSheet,
    );
    Finder inlineModal() => find.byType(ModalLayout);
    Rect stageRect(WidgetTester tester) => tester.getRect(
      find.ancestor(of: showModal(), matching: find.byType(Navigator)).first,
    );

    testWidgets('the Show modal button opens the route inside the stage '
        'with the knob values', (tester) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {
          'style': 'bottomSheet',
          'dismissOnDrag': 'false',
          'dismissOnTapOutside': 'false',
          'inverseBackground': 'true',
        },
      );
      expect(routeScope(), findsNothing);
      final stage = stageRect(tester);

      await tester.tap(showModal());
      await tester.pumpAndSettle();

      expect(routeScope(), findsOneWidget);
      final scope = tester.widget<ModalLayoutScope>(routeScope());
      expect(scope.style, ModalLayoutStyle.bottomSheet);
      expect(scope.dismissOnDrag, isFalse);
      final route = tester.getRect(
        find.descendant(of: routeScope(), matching: find.byType(ModalLayout)),
      );
      expect(stage.inflate(0.5).contains(route.topLeft), isTrue);
      expect(stage.inflate(0.5).contains(route.bottomRight), isTrue);

      await tester.tapAt(stage.topRight + const Offset(-20, 20));
      await tester.pumpAndSettle();
      expect(routeScope(), findsOneWidget, reason: 'a scrim tap stays open');

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(routeScope(), findsNothing, reason: 'Esc closes it');
      expect(tester.takeException(), isNull);
    });

    for (final viewport in [WindowSize.mobile, WindowSize.desktop]) {
      for (final type in ['bottomSheet', 'modal']) {
        for (final reachesTop in [null, 'true']) {
          testWidgets('the Show modal button never covers the inline '
              'preview of a $type with reachesTop ${reachesTop ?? 'unset'} '
              'on ${viewport.name}', (tester) async {
            await modalLayout.open(
              tester,
              modalLayout.playground,
              knobs: {'style': type, 'reachesTop': ?reachesTop},
              viewport: viewport.name,
            );

            final button = tester.getRect(showModal());
            final preview = tester.getRect(inlineModal());
            expect(button.overlaps(preview), isFalse);
            expect(
              button.overlaps(tester.getRect(find.byType(Scrim))),
              isFalse,
              reason: 'the button sits outside the preview area',
            );
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
    for (final type in ['bottomSheet', 'modal']) {
      testWidgets('a second press while the route is open adds no route on '
          'the $type type', (tester) async {
        await modalLayout.open(
          tester,
          modalLayout.playground,
          knobs: {'style': type},
        );
        final before = find.byType(ModalLayoutScope).evaluate().length;

        // The scrim covers the button once the route is up, so call its
        // handler twice, as two presses in one frame would.
        final press = tester.widget<StratumInkWell>(showModal()).onTap!;
        press();
        press();
        await tester.pumpAndSettle();

        if (type == 'bottomSheet') {
          expect(routeScope(), findsOneWidget);
        } else {
          expect(find.byType(ModalLayoutScope), findsNWidgets(before + 1));
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the Show modal route on the modal type with closable off '
        'shows no close button', (tester) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'style': 'modal', 'closable': 'false'},
      );
      await tester.tap(showModal());
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(ModalLayoutScope),
          matching: find.byIcon(PhosphorIconsRegular.x),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Show modal route on the modal type with closable on '
        'closes from its close button', (tester) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'style': 'modal', 'closable': 'true'},
      );
      await tester.tap(showModal());
      await tester.pumpAndSettle();
      final close = find.descendant(
        of: find.byType(ModalLayoutScope),
        matching: find.byIcon(PhosphorIconsRegular.x),
      );
      expect(close, findsOneWidget);

      await tester.tap(close);
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayoutScope), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Show modal route scrim follows the inverseBackground '
        'knob and closes the route on a tap with dismissOnTapOutside on', (
      tester,
    ) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'style': 'bottomSheet', 'inverseBackground': 'true'},
      );
      final stage = stageRect(tester);
      await tester.tap(showModal());
      await tester.pumpAndSettle();

      final scrims = tester.widgetList<Scrim>(find.byType(Scrim));
      expect(scrims.length, 2, reason: 'the preview and the route');
      expect(scrims.map((scrim) => scrim.inverse), everyElement(isTrue));

      await tester.tapAt(stage.topRight + const Offset(-20, 20));
      await tester.pumpAndSettle();
      expect(routeScope(), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a knob change updates the inline preview and the next '
        'opened route', (tester) async {
      await modalLayout.open(
        tester,
        modalLayout.playground,
        knobs: {'style': 'bottomSheet'},
      );
      await tester.tap(showModal());
      await tester.pumpAndSettle();

      await pickKnob(tester, 'style', 'modal');
      expect(routeScope(), findsOneWidget, reason: 'the open route stays');
      expect(
        tester.widget<ModalLayoutScope>(routeScope()).style,
        ModalLayoutStyle.bottomSheet,
        reason: 'the open route keeps the type it opened with',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(
        tester.widget<ModalLayout>(inlineModal()).style,
        ModalLayoutStyle.modal,
        reason: 'the inline preview takes the new type',
      );
      final before = find.byType(ModalLayoutScope).evaluate().length;
      await tester.tap(showModal());
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayoutScope), findsNWidgets(before + 1));
      expect(
        tester
            .widgetList<ModalLayoutScope>(find.byType(ModalLayoutScope))
            .map((scope) => scope.style),
        everyElement(ModalLayoutStyle.modal),
        reason: 'the next route takes the new type',
      );
      expect(tester.takeException(), isNull);
    });

    for (final (window, knob, drawn) in cases) {
      testWidgets('the ${knob ?? 'unset'} type draws as a ${drawn.name} on '
          '${window.name}', (tester) async {
        await modalLayout.open(
          tester,
          modalLayout.playground,
          knobs: {'style': ?knob},
          viewport: window.name,
        );

        expect(tester.takeException(), isNull);
        final stage = tester.getRect(find.byType(Scrim));
        final modal = tester.getRect(find.byType(ModalLayout));
        expect(modal.height, lessThan(stage.height), reason: 'content height');
        expect(modal.center.dx, closeTo(stage.center.dx, 0.5));
        if (drawn == ModalLayoutStyle.modal) {
          expect(modal.center.dy, closeTo(stage.center.dy, 0.5));
        } else {
          expect(modal.bottom, closeTo(stage.bottom, 0.5));
        }
        if (window == WindowSize.tablet && drawn == ModalLayoutStyle.modal) {
          expect(modal.width, lessThan(stage.width));
        }
      });

      testWidgets('the ${knob ?? 'unset'} type opens a ${drawn.name} route on '
          '${window.name}', (tester) async {
        await modalLayout.open(
          tester,
          modalLayout.playground,
          knobs: {'style': ?knob},
          viewport: window.name,
        );
        await tester.tap(showModal());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        if (drawn == ModalLayoutStyle.modal) {
          // A centered modal route keeps no scope; it sits mid-stage.
          expect(routeScope(), findsNothing);
          expect(find.byType(ModalLayout), findsNWidgets(2));
          expect(
            tester.getCenter(find.byType(ModalLayout).last).dy,
            closeTo(stageRect(tester).center.dy, 0.5),
          );
        } else {
          expect(tester.widget<ModalLayoutScope>(routeScope()).style, drawn);
        }
      });
    }
  });

  group('SplitLayout', () {
    testWidgets('the Start pane 30% preset holds at three '
        'panes', (tester) async {
      await openStory<StratumSlot>(
        tester,
        '${CatalogFolder.layoutPrimitives}/SplitLayout/Playground',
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
    final usage = modal.ModalLayoutComponent.docsBuilder!([])
        .whereType<UsageDocBlock>()
        .single
        .docs
        .usage
        .whereType<RunUsage>()
        .single;
    final component = Component(
      name: 'Stub',
      path: 'Foundation',
      docsBuilder: (_) => [WidgetDocBlock(UsageBox(usage))],
      stories: <Story<Widget, StoryArgs<Widget>>>[],
    );
    await openCatalogPath(tester, component.docsPath, catalog: [component]);

    await tester.tap(find.text('Run'));
    await settleCatalog(tester);

    final preview = tester.getRect(find.byType(UsagePreview));
    final layout = tester.getRect(find.byType(ModalLayout));
    expect(find.byType(ModalLayout), findsOneWidget);
    expect(preview.contains(layout.topLeft), isTrue);
    expect(preview.contains(layout.bottomRight), isTrue);
  });

  group('CardLayout', () {
    testWidgets('the CardLayout Variants story draws one captioned cell per '
        'Figma variant', (tester) async {
      await openStory<CardLayout>(
        tester,
        'Layout/CardLayout/Variants',
        catalog: [card.CardLayoutComponent],
        toolbar: const {
          'viewport': {'name': 'mobile'},
        },
      );

      expect(tester.takeException(), isNull);
      expect(find.text('style'), findsOneWidget);
      expect(find.text('state'), findsOneWidget);
      expect(find.byType(CardLayout, skipOffstage: false), findsNWidgets(4));
      CardLayout cardOf(String caption) => tester.widget<CardLayout>(
        find.descendant(
          of: find
              .ancestor(
                of: find.text(caption, skipOffstage: false),
                matching: find.byType(ColumnLayout, skipOffstage: false),
              )
              .first,
          matching: find.byType(CardLayout, skipOffstage: false),
        ),
      );
      const round = 'ROUND (style=ROUND, state=NORMAL, node 3274:37714)';
      const rectangle =
          'RECTANGLE (style=RECTANGLE, state=NORMAL, node 3279:5252)';
      const normal = 'NORMAL (style=ROUND, state=NORMAL, node 3274:37714)';
      const empty = 'EMPTY (style=ROUND, state=EMPTY, node 40000539:6590)';
      expect(cardOf(round).style, CardLayoutStyle.round);
      expect(cardOf(rectangle).style, CardLayoutStyle.rectangle);
      double heightOf(String caption) => tester
          .getSize(
            find.descendant(
              of: find
                  .ancestor(
                    of: find.text(caption, skipOffstage: false),
                    matching: find.byType(ColumnLayout, skipOffstage: false),
                  )
                  .first,
              matching: find.byType(CardLayout, skipOffstage: false),
            ),
          )
          .height;
      expect(heightOf(empty), greaterThan(heightOf(normal)));
      expect(
        tester
            .getSize(
              find.descendant(
                of: find
                    .ancestor(
                      of: find.text(round, skipOffstage: false),
                      matching: find.byType(ColumnLayout, skipOffstage: false),
                    )
                    .first,
                matching: find.byType(CardLayout, skipOffstage: false),
              ),
            )
            .width,
        276,
      );
      for (final caption in [round, rectangle, normal, empty]) {
        final captionFinder = find.text(caption, skipOffstage: false);
        expect(captionFinder, findsOneWidget, reason: caption);
        final cell = find
            .ancestor(
              of: captionFinder,
              matching: find.byType(ColumnLayout, skipOffstage: false),
            )
            .first;
        expect(
          find.descendant(
            of: cell,
            matching: find.byType(CardLayout, skipOffstage: false),
          ),
          findsOneWidget,
          reason: caption,
        );
        expect(
          find.descendant(of: cell, matching: _anySlot),
          findsWidgets,
          reason: caption,
        );
      }
    });
  });
}
