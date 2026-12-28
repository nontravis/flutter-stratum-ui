import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/card_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_end.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/base_popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';
import '../fakes/media_ground_pictures.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _frame = Duration(milliseconds: 400);

/// Records the look of each build.
class _Probe extends StatelessWidget {
  const new(this.looks);

  final List<MediaGroundLook?> looks;

  @override
  Widget build(BuildContext context) {
    looks.add(MediaGround.maybeOf(context));
    return const SizedBox.square(dimension: 20);
  }
}

Widget _ground(Widget child, {Color color = _white}) => SizedBox(
  width: 500,
  height: 500,
  child: MediaGround(
    media: solidPicture(color),
    child: Center(child: child),
  ),
);

/// A window wide enough that a menu and a combobox list open beside their
/// trigger.
void _window(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _pump(WidgetTester tester, Widget child) =>
    tester.pumpWidget(themedHost(child));

/// A host with a navigator, for the routes an app opens.
Future<void> _pumpApp(WidgetTester tester, Widget home) => tester.pumpWidget(
  WidgetsApp(
    color: _black,
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    builder: (context, child) => StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      child: Directionality(textDirection: TextDirection.ltr, child: child!),
    ),
    home: Center(child: home),
  ),
);

/// Whether a ground is in reach of the element [finder] finds.
bool _reachesGround(WidgetTester tester, Finder finder) =>
    tester
        .element(finder)
        .getInheritedWidgetOfExactType<MediaReach>()
        ?.ground !=
    null;

StratumToastNotice _notice(Widget icon) => StratumToastNotice(
  message: 'Saved',
  kind: null,
  accent: StratumFeedbackAccent.light,
  layout: StratumToastLayout.card,
  size: WidgetSize.medium,
  placement: const StratumToastPlacement.float(StratumToastCorner.topCenter),
  insets: EdgeInsets.zero,
  pageSnack: null,
  customStyle: null,
  icon: icon,
  close: () {},
  closeLabel: 'Close',
  kindLabel: null,
);

void main() {
  late List<MediaGroundLook?> looks;
  late _Probe probe;

  setUp(() {
    looks = [];
    probe = _Probe(looks);
  });

  void expectNoLook() {
    expect(looks, isNotEmpty);
    expect(looks, everyElement(isNull));
  }

  group('an opened surface', () {
    testWidgets('a menu opened from the picture keeps its own look', (
      tester,
    ) async {
      _window(tester);
      await _pump(
        tester,
        _ground(
          StratumPopupMenu(
            triggerLabel: 'More',
            items: [StratumMenuItem.slot(child: probe)],
            child: const SizedBox.square(dimension: 40),
          ),
        ),
      );
      await settleMediaGround(tester);

      await tester.tap(find.bySemanticsLabel('More'));
      await tester.pumpAndSettle();

      expectNoLook();
    });

    testWidgets('a popover opened from the picture keeps its own look', (
      tester,
    ) async {
      _window(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await _pump(
        tester,
        _ground(
          StratumPopoverContainer(
            triggerLabel: 'Info',
            controller: controller,
            popover: StratumPopover(content: probe),
            child: const SizedBox.square(dimension: 40),
          ),
        ),
      );
      await settleMediaGround(tester);

      controller.open();
      await tester.pumpAndSettle();

      expectNoLook();
    });

    testWidgets('an overlay that paints no fill keeps its own look', (
      tester,
    ) async {
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await _pump(
        tester,
        _ground(
          AnchoredOverlay(
            controller: controller,
            side: StratumOverlaySide.bottom,
            overlayBuilder: (_, _, _) => probe,
            child: const SizedBox.square(dimension: 40),
          ),
        ),
      );
      await settleMediaGround(tester);

      controller.open();
      await tester.pumpAndSettle();

      expectNoLook();
    });

    testWidgets('a combobox list opened from the picture keeps its own look', (
      tester,
    ) async {
      _window(tester);
      await _pump(
        tester,
        _ground(
          SizedBox(
            width: 300,
            child: StratumCombobox<String>(
              optionsBuilder: (query) => const ['Berlin', 'Bern'],
              label: 'City',
            ),
          ),
        ),
      );
      await settleMediaGround(tester);

      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'Ber');
      await tester.pump();
      await tester.pump(_frame);

      // Above the menu surface, which would end the ground on its own.
      expect(_reachesGround(tester, find.byType(OverlayFade)), isFalse);
    });

    for (final (name, show) in [
      ('a dialog', showCenterModal<void>),
      ('a sheet', showSheetModal<void>),
    ]) {
      testWidgets('$name opened from the picture keeps its own look', (
        tester,
      ) async {
        const trigger = Key('trigger');
        await _pumpApp(
          tester,
          _ground(const SizedBox.square(key: trigger, dimension: 40)),
        );
        await settleMediaGround(tester);

        show(
          tester.element(find.byKey(trigger)),
          builder: (_) => ModalLayout(body: probe),
          semanticsLabel: 'Test',
        ).ignore();
        await tester.pumpAndSettle();

        expectNoLook();
      });
    }
  });

  group('an opaque surface on the picture', () {
    for (final (name, color) in [('white', _white), ('black', _black)]) {
      for (final (surface, build) in <(String, Widget Function(Widget))>[
        ('a card', (child) => CardLayout(body: child)),
        (
          'an alert',
          (child) => StratumAlert(description: 'Saved', icon: child),
        ),
        ('a toast', (child) => StratumToastPlainLook(notice: _notice(child))),
      ]) {
        testWidgets('a button on $surface keeps its own look on a $name '
            'picture', (tester) async {
          await _pump(
            tester,
            _ground(SizedBox(width: 400, child: build(probe)), color: color),
          );
          await settleMediaGround(tester);

          expectNoLook();
        });
      }
    }

    testWidgets('a button on a popover shell keeps its own look', (
      tester,
    ) async {
      await _pump(tester, _ground(StratumBasePopover(child: probe)));
      await settleMediaGround(tester);

      expectNoLook();
    });

    testWidgets('a button on a rich tooltip shell keeps its own look', (
      tester,
    ) async {
      await _pump(tester, _ground(const StratumRichTooltip(title: 'Bold')));
      await settleMediaGround(tester);

      expect(_reachesGround(tester, find.text('Bold')), isFalse);
    });

    testWidgets('a button on a select tooltip shell keeps its own look', (
      tester,
    ) async {
      await _pump(tester, _ground(StratumSelectTooltip(onCopyPressed: () {})));
      await settleMediaGround(tester);

      expect(_reachesGround(tester, find.text('Copy')), isFalse);
    });

    testWidgets('content in the public end keeps its own look', (tester) async {
      await _pump(
        tester,
        _ground(
          MediaGroundEnd(
            child: ColoredBox(color: _white, child: probe),
          ),
        ),
      );
      await settleMediaGround(tester);

      expectNoLook();
    });

    testWidgets('screen reader: the public end leaves the node of its child '
        'as it is', (tester) async {
      final handle = tester.ensureSemantics();
      final child = Semantics(
        container: true,
        button: true,
        label: 'Save',
        child: const SizedBox.square(dimension: 40),
      );
      Future<(SemanticsData, int)> read(Widget widget) async {
        await _pump(tester, _ground(widget));
        final node = tester.getSemantics(find.bySemanticsLabel('Save'));
        return (node.getSemanticsData(), node.depth);
      }

      final bare = await read(child);

      expect(await read(MediaGroundEnd(child: child)), bare);
      handle.dispose();
    });

    testWidgets('text scale: the public end lays out its child at twice the '
        'text size', (tester) async {
      await _pump(
        tester,
        _ground(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: MediaGroundEnd(
              child: Text('Aa', style: TextStyle(fontSize: 20)),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(MediaGroundEnd)),
        tester.getSize(find.text('Aa')),
      );
      expect(tester.getSize(find.text('Aa')).height, 40);
    });

    testWidgets('an opaque gradient over a clear color ends the ground', (
      tester,
    ) async {
      await _pump(
        tester,
        _ground(
          ContainerLayout(
            style: const WidgetStyle(
              backgroundColor: Color(0x00FFFFFF),
              backgroundGradient: LinearGradient(colors: [_white, _black]),
            ),
            child: probe,
          ),
        ),
      );
      await settleMediaGround(tester);

      expectNoLook();
    });
  });

  group('a surface that is not opaque', () {
    for (final (surface, style) in [
      (
        'a fill at alpha 0.99',
        const WidgetStyle(backgroundColor: Color(0xFCFFFFFF)),
      ),
      (
        'an opaque color under a clear gradient',
        const WidgetStyle(
          backgroundColor: _white,
          backgroundGradient: LinearGradient(
            colors: [Color(0x00FFFFFF), Color(0x00FFFFFF)],
          ),
        ),
      ),
      (
        'a box at opacity 0.5',
        const WidgetStyle(backgroundColor: _white, opacity: 0.5),
      ),
      (
        'a gradient with a clear color',
        const WidgetStyle(
          backgroundGradient: LinearGradient(
            colors: [_white, Color(0x00FFFFFF)],
          ),
        ),
      ),
    ]) {
      testWidgets('$surface does not end the ground', (tester) async {
        await _pump(
          tester,
          _ground(ContainerLayout(style: style, child: probe)),
        );
        await settleMediaGround(tester);

        expect(looks.last, isNotNull);
      });
    }

    testWidgets(
      'a card in a custom translucent color does not end the ground',
      (tester) async {
        await _pump(
          tester,
          _ground(
            SizedBox(
              width: 400,
              child: CardLayout(
                customStyle: const WidgetStyle(
                  backgroundColor: Color(0x80FFFFFF),
                ),
                body: probe,
              ),
            ),
          ),
        );
        await settleMediaGround(tester);

        expect(looks.last, isNotNull);
      },
    );
  });

  group('a ground inside a surface', () {
    testWidgets('a ground inside a card on a picture works', (tester) async {
      await _pump(
        tester,
        _ground(CardLayout(body: _ground(probe, color: _white))),
      );
      await settleMediaGround(tester);

      expect(looks.last, isNotNull);
    });

    testWidgets('a scope inside a card on a picture works', (tester) async {
      final link = MediaGroundPictureLink();
      await _pump(
        tester,
        _ground(
          CardLayout(
            body: SizedBox.square(
              dimension: 100,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: MediaGroundPicture(
                      link: link,
                      child: solidPicture(_white),
                    ),
                  ),
                  MediaGroundScope(picture: link, child: probe),
                ],
              ),
            ),
          ),
        ),
      );
      await settleMediaGround(tester);

      expect(looks.last, isNotNull);
    });
  });
}
