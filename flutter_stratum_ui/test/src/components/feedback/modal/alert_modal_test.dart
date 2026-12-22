import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert_modal/stratum_alert_modal_align.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _title = 'Delete this file?';
const _description = 'You cannot undo this.';
const _longTitle =
    'Delete every file in this folder and all the folders inside it, '
    'including the ones other people shared with you?';

const _tablet = Size(834, 1112);

const _iconKey = Key('icon');
const _illustrationKey = Key('illustration');
const _contentKey = Key('content');

const _icon = SizedBox(key: _iconKey, width: 40, height: 40);
const _illustration = ColoredBox(
  key: _illustrationKey,
  color: Color(0xFF888888),
);
const _content = SizedBox(key: _contentKey, height: 48);

/// The kind each [FeedbackState] shows, with its glyph.
const _marks = <FeedbackState?, IconData>{
  null: PhosphorIconsFill.checkFat,
  FeedbackState.positive: PhosphorIconsFill.checkFat,
  FeedbackState.negative: PhosphorIconsFill.warning,
  FeedbackState.warning: PhosphorIconsFill.warningDiamond,
  FeedbackState.info: PhosphorIconsFill.info,
};

StratumAlertModal _alert({
  String title = _title,
  FeedbackState? kind,
  Widget? content,
  Widget? icon,
  Widget? illustration,
  bool showGraphic = true,
  StratumAlertModalAlign align = StratumAlertModalAlign.center,
  ModalLayoutSize layoutSize = ModalLayoutSize.medium,
  ThemeMode? themeMode,
  ModalLayoutStyle? customStyle,
}) => StratumAlertModal(
  title: title,
  description: _description,
  content: content,
  icon: icon,
  illustration: illustration,
  showGraphic: showGraphic,
  align: align,
  layoutSize: layoutSize,
  feedbackState: kind,
  themeMode: themeMode,
  customStyle: customStyle,
);

Finder get _layout => find.byType(ModalLayout);

Finder get _mark => find.byType(StateIcon);

Color _textColor(WidgetTester tester) =>
    tester.widget<Text>(find.text(_title)).style!.color!;

/// The fill and ring of the kind's mark, read from its decorations.
({Color fill, Color ring}) _markColors(WidgetTester tester) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.descendant(
      of: _mark,
      // Inside a modal surface the boxes are a subclass, bent to its corners.
      matching: find.byWidgetPredicate((widget) => widget is DecoratedBox),
    ),
  );
  final fill = boxes.firstWhere(
    (box) => box.position == DecorationPosition.background,
  );
  final ring = boxes.firstWhere(
    (box) => box.position == DecorationPosition.foreground,
  );
  return (
    fill: (fill.decoration as StyleDecoration).color!,
    ring: ((ring.decoration as BoxDecoration).border! as Border).top.color,
  );
}

/// The decoration of the modal layout's surface.
StyleDecoration _surface(WidgetTester tester) =>
    tester
            .widgetList<DecoratedBox>(
              find.descendant(of: _layout, matching: find.byType(DecoratedBox)),
            )
            .first
            .decoration
        as StyleDecoration;

/// An app with a navigator, for a test that opens a route.
Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = _tablet;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: ModalPageHeaderScope(
          builder: buildModalPageHeader,
          child: child!,
        ),
      ),
      home: const SizedBox.expand(),
    ),
  );
}

BuildContext _homeContext(WidgetTester tester) =>
    tester.element(find.byType(SizedBox).first);

/// The painted box of the close button.
Rect _closeRect(WidgetTester tester) => tester.getRect(
  find
      .ancestor(
        of: find.byIcon(PhosphorIconsRegular.x),
        matching: find.byType(ContainerLayout),
      )
      .first,
);

/// [child] on the page background of [theme].
Widget _pageHost(Widget child, {required StratumThemeData theme}) => themedHost(
  ColoredBox(color: theme.color.background.defaults.normal, child: child),
  theme: theme,
);

void main() {
  testWidgets('draws the mark of its kind', (tester) async {
    for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
      final c = theme.color;
      final colors = <IconData, ({Color fill, Color ring})>{
        PhosphorIconsFill.checkFat: (
          fill: c.icon.color.positive,
          ring: c.background.subtle.positive,
        ),
        PhosphorIconsFill.warning: (
          fill: c.icon.color.negative,
          ring: c.background.subtle.negative,
        ),
        PhosphorIconsFill.warningDiamond: (
          fill: c.icon.color.warning,
          ring: c.background.subtle.warning,
        ),
        PhosphorIconsFill.info: (
          fill: c.icon.color.blue,
          ring: c.background.subtle.blue,
        ),
      };
      for (final MapEntry(key: kind, value: glyph) in _marks.entries) {
        await tester.pumpWidget(themedHost(_alert(kind: kind), theme: theme));
        await tester.pumpAndSettle();

        expect(find.byIcon(glyph), findsOneWidget, reason: '$kind');
        expect(_markColors(tester), colors[glyph], reason: '$kind');
        final drawn = tester.widget<Icon>(find.byIcon(glyph));
        expect(drawn.color, c.icon.defaults.primaryOnColor, reason: '$kind');
        final raised =
            kind == FeedbackState.warning || kind == FeedbackState.negative;
        expect(
          drawn.shadows,
          raised
              ? const [
                  Shadow(
                    offset: Offset(0, 1.17),
                    blurRadius: 1.17,
                    color: Color.fromRGBO(0, 0, 0, 0.12),
                  ),
                  Shadow(
                    blurRadius: 1.17,
                    color: Color.fromRGBO(0, 0, 0, 0.15),
                  ),
                ]
              : isNull,
          reason: '$kind',
        );
      }
    }
  });

  testWidgets("draws a passed icon or illustration in the mark's place", (
    tester,
  ) async {
    for (final (alert, key) in [
      (_alert(icon: _icon), _iconKey),
      (_alert(illustration: _illustration), _illustrationKey),
    ]) {
      await tester.pumpWidget(themedHost(alert));

      expect(find.byKey(key), findsOneWidget);
      expect(_mark, findsNothing);
      expect(find.byIcon(PhosphorIconsFill.checkFat), findsNothing);
      expect(
        find.ancestor(
          of: find.byKey(key),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
    }
    await tester.pumpWidget(themedHost(_alert(illustration: _illustration)));
    expect(tester.getSize(find.byKey(_illustrationKey)), const Size(256, 194));
  });

  testWidgets('hides the graphic and starts the text at the start edge when '
      'asked', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themedHost(
          _alert(showGraphic: false, align: StratumAlertModalAlign.start),
          textDirection: direction,
        ),
      );

      expect(_mark, findsNothing);
      double start(String text) {
        final rect = tester.getRect(find.text(text));
        return direction == TextDirection.ltr ? rect.left : rect.right;
      }

      expect(start(_title), start(_description));
      for (final text in [_title, _description]) {
        expect(tester.widget<Text>(find.text(text)).textAlign, TextAlign.start);
      }
    }
  });

  testWidgets('swaps its own graphic and text for passed content', (
    tester,
  ) async {
    await tester.pumpWidget(themedHost(_alert(content: _content)));

    expect(find.byKey(_contentKey), findsOneWidget);
    expect(_mark, findsNothing);
    expect(find.text(_title), findsNothing);
    expect(find.text(_description), findsNothing);
  });

  testWidgets('keeps a long title clear of the close button', (tester) async {
    await _pumpApp(tester);
    unawaited(
      showCenterModal<void>(
        _homeContext(tester),
        builder: (_) => _alert(title: _longTitle, showGraphic: false),
      ),
    );
    await tester.pumpAndSettle();

    final close = _closeRect(tester);
    final title = tester.getRect(find.text(_longTitle));
    final lineHeight = StratumTextStyle.header.s18.build(
      tester.element(find.text(_longTitle)),
    );
    expect(close.size, const Size(36, 36));
    expect(
      title.height,
      greaterThanOrEqualTo(3 * lineHeight.fontSize! * lineHeight.height!),
    );
    expect(title.overlaps(close), isFalse, reason: '$title over $close');
  });

  testWidgets('keeps a title beside the illustration clear of the close '
      'button', (tester) async {
    const title = 'Delete every file in this folder?';
    const description =
        'Every file in this folder goes, and so do the folders inside it. '
        'People you shared them with lose access, and you cannot undo it.';
    await _pumpApp(tester);
    unawaited(
      showCenterModal<void>(
        _homeContext(tester),
        builder: (_) => const StratumAlertModal(
          title: title,
          description: description,
          illustration: _illustration,
          layoutSize: ModalLayoutSize.large,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final close = _closeRect(tester);
    final drawn = tester.getRect(find.text(title));
    final art = tester.getRect(find.byKey(_illustrationKey));
    expect(drawn.left, greaterThan(art.right));
    expect(drawn.overlaps(close), isFalse, reason: '$drawn over $close');
  });

  testWidgets('keeps a centered title over the center of the description', (
    tester,
  ) async {
    await _pumpApp(tester);
    unawaited(
      showCenterModal<void>(
        _homeContext(tester),
        builder: (_) => _alert(showGraphic: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.text(_title)).center.dx,
      tester.getRect(find.text(_description)).center.dx,
    );
  });

  testWidgets('gives the title its full width where no close button is over '
      'it', (tester) async {
    void expectFullWidth(String look) {
      expect(
        tester.getSize(find.text(_title)).width,
        tester.getSize(find.text(_description)).width,
        reason: look,
      );
    }

    await tester.pumpWidget(themedHost(_alert(showGraphic: false)));
    expectFullWidth('inline');

    // The illustration sits above the text of a medium card.
    for (final (look, show) in [
      (
        'close button off',
        (BuildContext context) => showCenterModal<void>(
          context,
          builder: (_) => const StratumAlertModal(
            title: _title,
            description: _description,
            showGraphic: false,
            showClose: false,
          ),
        ),
      ),
      (
        'sheet',
        (BuildContext context) => showSheetModal<void>(
          context,
          builder: (_) => _alert(showGraphic: false),
        ),
      ),
      (
        'illustration above the text',
        (BuildContext context) => showCenterModal<void>(
          context,
          builder: (_) => _alert(illustration: _illustration),
        ),
      ),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpApp(tester);
      unawaited(show(_homeContext(tester)));
      await tester.pumpAndSettle();
      expectFullWidth(look);
    }
  });

  testWidgets('spaces the content by the drawn look', (tester) async {
    await tester.pumpWidget(themedHost(_alert()));
    final space = StratumTheme.of(tester.element(_layout)).space;
    Rect rect(Finder finder) => tester.getRect(finder);

    for (final align in StratumAlertModalAlign.values) {
      final centered = align == StratumAlertModalAlign.center;

      await tester.pumpWidget(themedHost(_alert(align: align)));
      var card = rect(_layout);
      expect(rect(_mark).top - card.top, space.xl4);
      expect(rect(find.text(_title)).top - rect(_mark).bottom, space.xl);
      expect(
        rect(find.text(_description)).top - rect(find.text(_title)).bottom,
        8,
      );
      expect(rect(find.text(_title)).left - card.left, space.xl);
      expect(card.right - rect(find.text(_title)).right, space.xl);
      expect(card.bottom - rect(find.text(_description)).bottom, space.xl);
      expect(
        centered ? rect(_mark).center.dx : rect(_mark).left,
        centered ? card.center.dx : card.left + space.xl,
      );

      final context = tester.element(find.text(_title));
      final color = fakeTheme.color.text.defaults.primary;
      final title = tester.widget<Text>(find.text(_title));
      final description = tester.widget<Text>(find.text(_description));
      expect(
        title.style,
        StratumTextStyle.header.s18.color(color).build(context),
      );
      expect(
        description.style,
        StratumTextStyle.paragraph.s16.regular.color(color).build(context),
      );
      expect(title.textAlign, centered ? TextAlign.center : TextAlign.start);

      // A card too narrow for both stacks the text under the illustration.
      await tester.pumpWidget(
        themedHost(_alert(align: align, illustration: _illustration)),
      );
      card = rect(_layout);
      final art = find.byKey(_illustrationKey);
      expect(rect(art).top - card.top, space.xl3);
      expect(rect(find.text(_title)).top - rect(art).bottom, space.lg);
      expect(
        centered ? rect(art).center.dx : rect(art).left,
        centered ? card.center.dx : card.left + space.xl,
      );

      // A wide card puts them side by side.
      await tester.pumpWidget(
        themedHost(
          _alert(
            align: align,
            illustration: _illustration,
            layoutSize: ModalLayoutSize.large,
          ),
        ),
      );
      expect(rect(find.text(_title)).left, greaterThan(rect(art).right));
      expect(rect(find.text(_title)).top, lessThan(rect(art).bottom));
    }

    await tester.pumpWidget(themedHost(_alert(content: _content)));
    final card = rect(_layout);
    final content = rect(find.byKey(_contentKey));
    expect(content.top - card.top, space.xl3);
    expect(content.left - card.left, space.xl);
    expect(card.right - content.right, space.xl);
    expect(card.bottom - content.bottom, space.xl);
  });

  testWidgets('draws one surface as the body of a pushed page', (tester) async {
    await _pumpApp(tester);
    late ModalPages pages;
    unawaited(
      showSheetModal<void>(
        _homeContext(tester),
        builder: (_) => ModalLayout(
          body: Builder(
            builder: (context) {
              pages = ModalPages.of(context);
              return const Text('first body');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    unawaited(pages.push<void>(ModalPage(title: 'Confirm', body: _alert())));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_layout, findsOneWidget);
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('draws its own text in the given theme mode', (tester) async {
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: _alert(themeMode: ThemeMode.dark),
        ),
      ),
    );

    final dark = defaultThemeSet.dark!.color;
    expect(_textColor(tester), dark.text.defaults.primary);
    expect(_surface(tester).color, dark.background.defaults.normal);
  });

  group('StratumAlertModal accessibility gate', () {
    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      for (final alert in [
        _alert(title: _longTitle),
        _alert(title: _longTitle, illustration: _illustration),
      ]) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(800, 600),
              textScaler: TextScaler.linear(2),
            ),
            child: themedHost(alert),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester);
      unawaited(
        showCenterModal<void>(_homeContext(tester), builder: (_) => _alert()),
      );
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(_pageHost(_alert(), theme: theme));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: each kind shows its own glyph under high '
        'contrast', (tester) async {
      for (final kind in FeedbackState.values) {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            highContrast: StratumHighContrastMode.on,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(child: _alert(kind: kind)),
            ),
          ),
        );
        expect(find.byIcon(_marks[kind]!), findsOneWidget);
      }
    });

    testWidgets('theme look: the surface and the title follow the theme', (
      tester,
    ) async {
      final looks = <(Color, Color)>[];
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        await tester.pumpWidget(themedHost(_alert(), theme: theme));
        await tester.pumpAndSettle();
        looks.add((_surface(tester).color!, _textColor(tester)));
      }

      expect(looks.first.$1, isNot(looks.last.$1));
      expect(looks.first.$2, isNot(looks.last.$2));
    });

    testWidgets('custom style: a set surface field shows and the rest keep '
        'the theme', (tester) async {
      const fill = Color(0xFF123456);
      await tester.pumpWidget(
        themedHost(
          _alert(
            customStyle: const ModalLayoutStyle(
              surface: WidgetStyle(backgroundColor: fill),
            ),
          ),
        ),
      );

      expect(_surface(tester).color, fill);
      expect(
        _surface(tester).borderRadius,
        BorderRadius.circular(
          StratumTheme.of(tester.element(_layout)).radius.cardLarge,
        ),
      );
    });
  });
}
