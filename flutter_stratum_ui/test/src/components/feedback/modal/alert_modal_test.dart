import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/loading_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert_modal/stratum_alert_modal_align.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions_run.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_first_focus.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/layout/show_modal_by_type.dart';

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
  ModalLayoutCustomStyle? customStyle,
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

const _actionsKey = Key('actions');
const _buttonLabels = ['Delete', 'Cancel', 'Help'];

typedef _Buttons = (StratumButton?, StratumButton?, StratumButton?);

_Buttons _buttons({
  VoidCallback? onPrimary,
  VoidCallback? onSecondary,
  VoidCallback? onTertiary,
}) => (
  StratumButton(label: _buttonLabels[0], onPressed: onPrimary ?? () {}),
  StratumButton(label: _buttonLabels[1], onPressed: onSecondary ?? () {}),
  StratumButton(label: _buttonLabels[2], onPressed: onTertiary ?? () {}),
);

StratumButton _destructive() => StratumButton(
  label: _buttonLabels.first,
  style: StratumButtonStyle.destructive,
  onPressed: () {},
);

/// The drawn fill, border, and box height of the button labelled [label].
(Color?, BoxBorder?, double) _lookOf(WidgetTester tester, String label) {
  final button = find.widgetWithText(StratumButton, label);
  final box = find.descendant(
    of: button,
    matching: find.byType(ContainerLayout),
  );
  final style = tester.widget<ContainerLayout>(box.first).style!;
  // The button's own size holds the tap target, so read the drawn box.
  final drawn = find.descendant(
    of: button,
    matching: find.byType(ConstrainedBox),
  );
  return (
    style.backgroundColor,
    style.border,
    tester.getSize(drawn.first).height,
  );
}

StratumAlertModal _actionAlert({
  (StratumButton?, StratumButton?, StratumButton?) buttons = (null, null, null),
  Widget? actions,
  StratumBottomActionsPosition position =
      StratumBottomActionsPosition.horizontal,
}) => StratumAlertModal(
  title: _title,
  description: _description,
  primaryButton: buttons.$1,
  secondaryButton: buttons.$2,
  tertiaryButton: buttons.$3,
  actions: actions,
  actionsPosition: position,
);

/// An alert with three buttons for the contrast checks. Its primary one is not
/// brand filled: the Figma colors of that fill miss the ratio in the light
/// themes, which the button's own tests hold.
StratumAlertModal _contrastAlert() => _actionAlert(
  buttons: (
    StratumButton(
      label: _buttonLabels[0],
      style: StratumButtonStyle.filled,
      onPressed: () {},
    ),
    _buttons().$2,
    _buttons().$3,
  ),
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

/// Pumps through the loading layer's fade, since its spinner never settles.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 4; frame++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

/// Opens a centered alert that loads while [loading] holds, and always with
/// no [loading].
Future<void> _openLoading(
  WidgetTester tester, {
  ValueNotifier<bool>? loading,
  String? label,
  bool showLabel = true,
}) async {
  final busy = loading ?? ValueNotifier(true);
  if (loading == null) addTearDown(busy.dispose);
  unawaited(
    showCenterModal<void>(
      _homeContext(tester),
      builder: (_) => ValueListenableBuilder(
        valueListenable: busy,
        builder: (_, value, _) => StratumAlertModal(
          title: _title,
          description: _description,
          primaryButton: StratumButton(
            label: _buttonLabels.first,
            onPressed: () {},
          ),
          loading: value,
          loadingLabel: label,
          showLoadingLabel: showLabel,
        ),
      ),
    ),
  );
  await _pumpFrames(tester);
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
Future<void> _pumpApp(WidgetTester tester, {StratumThemeData? theme}) async {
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
        themes: theme == null ? defaultThemeSet : StratumThemeSet(light: theme),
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

/// Holds a state, so a test can see whether a rebuild remounted it.
class _Stateful extends StatefulWidget {
  const new({super.key});

  @override
  State<_Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<_Stateful> {
  @override
  Widget build(BuildContext context) => const SizedBox(height: 48);
}

/// Focuses the first control Tab reaches and returns its node.
Future<FocusNode> _focusFirst(WidgetTester tester) async {
  final node = FocusManager.instance.rootScope.traversalDescendants.first
    ..requestFocus();
  await tester.pump();
  expect(node.hasPrimaryFocus, isTrue);
  return node;
}

/// The two show calls a first focus is checked through.
const _shows = <(String, ModalLayoutStyle)>[
  ('center call', ModalLayoutStyle.modal),
  ('sheet call', ModalLayoutStyle.bottomSheet),
];

Future<void> _show(
  WidgetTester tester,
  ModalLayoutStyle type,
  WidgetBuilder builder, {
  StratumThemeData? theme,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await _pumpApp(tester, theme: theme);
  unawaited(
    showModalByType<void>(_homeContext(tester), type, builder: builder),
  );
  await tester.pumpAndSettle();
}

/// The nearest [T] around the focused node, or null.
T? _focused<T extends Widget>() => FocusManager.instance.primaryFocus?.context
    ?.findAncestorWidgetOfExactType<T>();

String? _focusedButton() => _focused<StratumButton>()?.label;

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// The alpha of the ring around the button labelled [label], the last
/// `drawDRRect` under it.
double _ringAlpha(WidgetTester tester, String label) {
  var alpha = 0.0;
  expect(
    tester.renderObject(
      find.descendant(
        of: find.widgetWithText(StratumButton, label),
        matching: find.byType(StratumFocusBorder),
      ),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        alpha = arguments.whereType<Paint>().single.color.a;
      }
      return true;
    }),
  );
  return alpha;
}

StratumToggle _toggle() =>
    StratumToggle(value: false, semanticLabel: 'Email me', onChanged: (_) {});

const _newTitle = 'Could not delete the file';
const _newDescription = 'Check your connection, then try again.';

/// The alert as an app rebuilds it around a running action.
StratumAlertModal _retryAlert({
  String title = _title,
  String description = _description,
  bool loading = false,
  Widget? content,
}) => StratumAlertModal(
  title: title,
  description: description,
  content: content,
  primaryButton: StratumButton(label: _buttonLabels.first, onPressed: () {}),
  loading: loading,
);

/// Opens an alert of [type] that draws whatever [alert] holds.
Future<void> _openRebuilt(
  WidgetTester tester,
  ValueNotifier<StratumAlertModal> alert, {
  ModalLayoutStyle type = ModalLayoutStyle.modal,
}) async {
  await _pumpApp(tester);
  unawaited(
    showModalByType<void>(
      _homeContext(tester),
      type,
      builder: (_) => ValueListenableBuilder(
        valueListenable: alert,
        builder: (_, value, _) => value,
      ),
    ),
  );
  await _pumpFrames(tester);
}

/// Hands [alert] each of [steps] in turn, as separate builds.
Future<void> _rebuild(
  WidgetTester tester,
  ValueNotifier<StratumAlertModal> alert,
  List<StratumAlertModal> steps,
) async {
  for (final step in steps) {
    alert.value = step;
    await _pumpFrames(tester);
  }
}

/// Whether a live region labelled [label] is in the semantics tree.
bool _isLiveRegion(String label) => find.semantics
    .byPredicate((node) {
      final data = node.getSemanticsData();
      return data.flagsCollection.isLiveRegion && data.label == label;
    })
    .evaluate()
    .isNotEmpty;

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

  testWidgets('places the buttons by the actions position', (tester) async {
    for (final position in StratumBottomActionsPosition.values) {
      await tester.pumpWidget(
        themedHost(_actionAlert(buttons: _buttons(), position: position)),
      );
      final row = tester.widget<ModalActionRow>(find.byType(ModalActionRow));

      expect(
        (row.position, row.primaryLast),
        (position, position != StratumBottomActionsPosition.start),
        reason: '$position',
      );
    }
  });

  testWidgets('draws the buttons in equal parts of one row by default', (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(
        _actionAlert(
          buttons: (
            StratumButton(label: 'Remove', onPressed: () {}),
            StratumButton(label: 'No', onPressed: () {}),
            null,
          ),
        ),
      ),
    );

    final remove = tester.getRect(find.widgetWithText(StratumButton, 'Remove'));
    final keep = tester.getRect(find.widgetWithText(StratumButton, 'No'));
    final row = tester.getRect(find.byType(ModalActionRow));
    expect(keep.top, remove.top);
    expect(keep.width, remove.width);
    expect(keep.left, row.left);
    expect(remove.right, row.right);
  });

  testWidgets('spaces the button row by the drawn look', (tester) async {
    void expectSpacing({required bool floating}) {
      final space = StratumTheme.of(tester.element(_layout)).space;
      final row = tester.getRect(find.byType(ModalActionRow));
      final column = find.ancestor(
        of: find.byType(ModalActionRow),
        matching: find.byType(ColumnLayout),
      );
      final body = tester.getRect(column.first);

      expect(
        row.top - tester.getRect(find.text(_description)).bottom,
        space.xl,
      );
      expect(row.left - body.left, space.xl);
      expect(body.right - row.right, space.xl);
      expect(body.bottom - row.bottom, floating ? space.xl3 : space.xl);
      final run = tester.widget<BottomActionsRun>(
        find.byType(BottomActionsRun),
      );
      expect((run.spacing, run.stackSpacing), (space.md, space.sm));
    }

    await tester.pumpWidget(themedHost(_actionAlert(buttons: _buttons())));
    expectSpacing(floating: false);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpApp(tester);
    unawaited(
      showFloatModal<void>(
        _homeContext(tester),
        builder: (_) => _actionAlert(buttons: _buttons()),
      ),
    );
    await tester.pumpAndSettle();
    expectSpacing(floating: true);
  });

  testWidgets('gives each button the look of its slot unless the button sets '
      'one', (tester) async {
    Future<(Color?, BoxBorder?, double)> reference(
      StratumButtonStyle style,
      WidgetSize size,
    ) async {
      await tester.pumpWidget(
        themedHost(
          StratumButton(
            label: 'Reference',
            style: style,
            size: size,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      return _lookOf(tester, 'Reference');
    }

    final slots = [
      await reference(StratumButtonStyle.filledBrand, WidgetSize.large),
      await reference(StratumButtonStyle.outline, WidgetSize.large),
      await reference(StratumButtonStyle.ghost, WidgetSize.large),
    ];
    final own = await reference(
      StratumButtonStyle.destructive,
      WidgetSize.medium,
    );

    await tester.pumpWidget(themedHost(_actionAlert(buttons: _buttons())));
    await tester.pumpAndSettle();
    for (final (index, label) in _buttonLabels.indexed) {
      expect(_lookOf(tester, label), slots[index], reason: label);
    }

    await tester.pumpWidget(
      themedHost(
        _actionAlert(
          buttons: (
            StratumButton(
              label: _buttonLabels.first,
              style: StratumButtonStyle.destructive,
              size: WidgetSize.medium,
              onPressed: () {},
            ),
            null,
            null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_lookOf(tester, _buttonLabels.first), own);
  });

  testWidgets('draws no row and no gap for one when no button is passed', (
    tester,
  ) async {
    await tester.pumpWidget(themedHost(_actionAlert()));
    final bare = tester.getSize(_layout).height;
    expect(find.byType(ModalActionRow), findsNothing);
    expect(
      tester.getRect(_layout).bottom -
          tester.getRect(find.text(_description)).bottom,
      StratumTheme.of(tester.element(_layout)).space.xl,
    );

    await tester.pumpWidget(themedHost(_actionAlert(buttons: _buttons())));
    expect(find.byType(ModalActionRow), findsOneWidget);
    expect(tester.getSize(_layout).height, greaterThan(bare));
  });

  testWidgets('draws the actions widget in place of the buttons', (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(
        _actionAlert(
          buttons: _buttons(),
          actions: const SizedBox(key: _actionsKey, height: 48),
        ),
      ),
    );

    expect(find.byKey(_actionsKey), findsOneWidget);
    expect(find.byType(ModalActionRow), findsNothing);
    expect(find.byType(StratumButton), findsNothing);
  });

  testWidgets('pads its content and its actions by the modal-space token', (
    tester,
  ) async {
    const inset = 40.0;
    await tester.pumpWidget(
      themedHost(
        _actionAlert(actions: const SizedBox(key: _actionsKey, height: 48)),
        theme: fakeTheme.copyWith(
          space: {
            ...fakeTheme.space,
            'modal-space': const StratumByWindowSize.all(FixedDimension(inset)),
          },
        ),
      ),
    );

    final card = tester.getRect(_layout);
    final actions = tester.getRect(find.byKey(_actionsKey));
    expect(actions.left - card.left, inset);
    expect(card.right - actions.right, inset);
    expect(card.bottom - actions.bottom, inset);
    expect(tester.getTopLeft(find.text(_title)).dx - card.left, inset);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('actionsSlot'))).dy -
          tester.getBottomLeft(find.text(_description)).dy,
      inset,
    );
  });

  testWidgets('gives the actions widget the full width of the content', (
    tester,
  ) async {
    for (final align in StratumAlertModalAlign.values) {
      await tester.pumpWidget(
        themedHost(
          StratumAlertModal(
            title: _title,
            description: _description,
            align: align,
            actions: const SizedBox(key: _actionsKey, height: 48),
          ),
        ),
      );
      final space = StratumTheme.of(tester.element(_layout)).space;

      expect(
        tester.getSize(find.byKey(_actionsKey)).width,
        tester.getSize(_layout).width - 2 * space.xl,
        reason: '$align',
      );
    }
  });

  testWidgets('keeps the focus of a button while the graphic is toggled', (
    tester,
  ) async {
    Future<void> pump({required bool showGraphic}) => tester.pumpWidget(
      themedHost(
        StratumAlertModal(
          title: _title,
          description: _description,
          showGraphic: showGraphic,
          primaryButton: _buttons().$1,
        ),
      ),
    );
    await pump(showGraphic: true);
    final node = await _focusFirst(tester);

    for (final showGraphic in [false, true]) {
      await pump(showGraphic: showGraphic);
      await tester.pump();

      expect(FocusManager.instance.primaryFocus, same(node));
    }
  });

  testWidgets('keeps the state of the content while the buttons come and go', (
    tester,
  ) async {
    const content = _Stateful(key: _contentKey);
    Future<void> pump({StratumButton? button}) => tester.pumpWidget(
      themedHost(
        StratumAlertModal(
          title: _title,
          description: _description,
          content: content,
          primaryButton: button,
        ),
      ),
    );
    await pump();
    final state = tester.state(find.byKey(_contentKey));

    for (final button in [_buttons().$1, null]) {
      await pump(button: button);

      expect(tester.state(find.byKey(_contentKey)), same(state));
    }
  });

  testWidgets("runs the button's own handler and stays open", (tester) async {
    var presses = 0;
    await _pumpApp(tester);
    unawaited(
      showCenterModal<void>(
        _homeContext(tester),
        builder: (_) =>
            _actionAlert(buttons: _buttons(onPrimary: () => presses++)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(_buttonLabels.first));
    await tester.pumpAndSettle();

    expect(presses, 1);
    expect(_layout, findsOneWidget);
  });

  testWidgets('hides the close button when asked and still closes on Esc', (
    tester,
  ) async {
    await _pumpApp(tester);
    var closed = 0;
    unawaited(
      showCenterModal<void>(
        _homeContext(tester),
        builder: (_) => const StratumAlertModal(
          title: _title,
          description: _description,
          showClose: false,
        ),
      ).then((_) => closed++),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(PhosphorIconsRegular.x), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(_layout, findsNothing);
    expect(closed, 1);
  });

  for (final (name, type) in _shows) {
    group('first focus in the $name', () {
      testWidgets('starts on the secondary button when the primary one is '
          'destructive', (tester) async {
        await _show(
          tester,
          type,
          (_) => _actionAlert(
            buttons: (_destructive(), _buttons().$2, _buttons().$3),
          ),
        );

        expect(_focusedButton(), _buttonLabels[1]);
      });

      testWidgets('starts on a destructive button that stands alone', (
        tester,
      ) async {
        await _show(
          tester,
          type,
          (_) => _actionAlert(buttons: (_destructive(), null, null)),
        );

        expect(_focusedButton(), _buttonLabels[0]);
      });

      testWidgets('starts on another control when the primary button is '
          'disabled', (tester) async {
        final disabled = StratumButton(
          label: _buttonLabels[0],
          disabled: true,
          onPressed: () {},
        );
        await _show(
          tester,
          type,
          (_) => _actionAlert(buttons: (disabled, _buttons().$2, null)),
        );
        expect(_focusedButton(), _buttonLabels[1]);

        await _show(
          tester,
          type,
          (_) => StratumAlertModal(
            title: _title,
            description: _description,
            content: _toggle(),
            primaryButton: disabled,
          ),
        );

        expect(_focused<StratumToggle>(), isNotNull);
      });

      testWidgets('starts on the first control of its content when it has no '
          'button', (tester) async {
        await _show(
          tester,
          type,
          (_) => StratumAlertModal(
            title: _title,
            description: _description,
            content: _toggle(),
            actions: const StratumTextInput(label: 'Link'),
          ),
        );
        expect(_focused<StratumToggle>(), isNotNull);

        await _show(
          tester,
          type,
          (_) => const StratumAlertModal(
            title: _title,
            description: _description,
            actions: StratumTextInput(label: 'Link'),
          ),
        );

        expect(_focused<StratumTextInput>(), isNotNull);
      });

      testWidgets('does not take focus back when it rebuilds', (tester) async {
        final title = ValueNotifier(_title);
        addTearDown(title.dispose);
        await _show(
          tester,
          type,
          (_) => ValueListenableBuilder(
            valueListenable: title,
            builder: (_, value, _) => StratumAlertModal(
              title: value,
              description: _description,
              primaryButton: _buttons().$1,
              secondaryButton: _buttons().$2,
            ),
          ),
        );
        expect(_focusedButton(), _buttonLabels[0]);
        await _press(tester, LogicalKeyboardKey.tab);
        final moved = FocusManager.instance.primaryFocus;

        title.value = 'Delete it?';
        await tester.pumpAndSettle();

        expect(find.text('Delete it?'), findsOneWidget);
        expect(FocusManager.instance.primaryFocus, same(moved));
        expect(_focusedButton(), isNot(_buttonLabels[0]));
      });
    });
  }

  testWidgets('passes over a button that left before the focus was placed', (
    tester,
  ) async {
    final gone = FocusNode();
    final other = FocusNode();
    addTearDown(gone.dispose);
    addTearDown(other.dispose);
    Future<void> pump({required bool holdsGone, required bool isReady}) =>
        tester.pumpWidget(
          themedHost(
            ModalFirstFocus(
              preferred: [gone],
              isReady: isReady,
              child: ColumnLayout(
                children: [
                  if (holdsGone)
                    Focus(focusNode: gone, child: const SizedBox()),
                  Focus(focusNode: other, child: const SizedBox()),
                ],
              ),
            ),
          ),
        );
    await pump(holdsGone: true, isReady: false);
    await pump(holdsGone: false, isReady: false);

    await pump(holdsGone: false, isReady: true);
    await tester.pump();

    expect(other.hasPrimaryFocus, isTrue);
  });

  testWidgets('rests on the alert itself when it holds no control', (
    tester,
  ) async {
    for (final (name, type) in _shows) {
      await _show(tester, type, (_) => _alert());

      expect(
        FocusManager.instance.primaryFocus,
        isA<FocusScopeNode>(),
        reason: name,
      );
      expect(_focused<ModalLayout>(), isNull, reason: name);
      if (type != ModalLayoutStyle.modal) continue;

      await _press(tester, LogicalKeyboardKey.tab);

      expect(
        find.descendant(
          of: find.byElementPredicate(
            (element) => element == FocusManager.instance.primaryFocus!.context,
          ),
          matching: find.byIcon(PhosphorIconsRegular.x),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('starts on the first button by rank that is not destructive', (
    tester,
  ) async {
    final disabled = StratumButton(
      label: _buttonLabels[1],
      disabled: true,
      onPressed: () {},
    );
    for (final (buttons, expected) in [
      ((_destructive(), disabled, _buttons().$3), _buttonLabels[2]),
      ((_destructive(), null, _buttons().$3), _buttonLabels[2]),
      ((_destructive(), disabled, null), _buttonLabels[0]),
    ]) {
      await _show(
        tester,
        ModalLayoutStyle.modal,
        (_) => _actionAlert(buttons: buttons),
      );

      expect(_focusedButton(), expected);
    }
  });

  for (final (name, type) in [
    ..._shows,
    ('float call', ModalLayoutStyle.float),
  ]) {
    group('$name of an alert taller than the window', () {
      const window = Size(320, 568);
      final button = find.widgetWithText(StratumButton, _buttonLabels[0]);

      Future<void> open(
        WidgetTester tester,
        WidgetBuilder builder, {
        Size size = window,
        double textScale = 3,
      }) async {
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _pumpApp(tester);
        tester.view.physicalSize = size;
        unawaited(
          showModalByType<void>(_homeContext(tester), type, builder: builder),
        );
        await tester.pumpAndSettle();
      }

      ScrollPosition scroll(WidgetTester tester) =>
          Scrollable.of(tester.element(find.text(_title))).position;

      testWidgets('opens on its title and Tab goes on to the first button', (
        tester,
      ) async {
        await open(tester, (_) => _actionAlert(buttons: _buttons()));

        expect(scroll(tester).pixels, 0);
        expect(find.text(_title).hitTestable(), findsOneWidget);
        expect(_focusedButton(), isNull);
        expect(_focused<StratumAlertModal>(), isNotNull);

        await _press(tester, LogicalKeyboardKey.tab);

        expect(_focusedButton(), _buttonLabels[0]);
        expect(tester.getRect(button).bottom, lessThanOrEqualTo(568));
      });

      testWidgets('starts on the button when it and the title both fit', (
        tester,
      ) async {
        await open(
          tester,
          (_) => _actionAlert(buttons: (_buttons().$1, null, null)),
          size: Size(400, type == ModalLayoutStyle.modal ? 300 : 200),
          textScale: 1,
        );

        expect(_focusedButton(), _buttonLabels[0]);
        expect(scroll(tester).pixels, greaterThan(0));
        final view = tester.getRect(
          find
              .ancestor(
                of: find.text(_title),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(
          tester.getRect(find.text(_title)).top,
          greaterThanOrEqualTo(view.top),
        );
        expect(tester.getRect(button).bottom, lessThanOrEqualTo(view.bottom));
      });

      testWidgets('opens on the start of content that hides the title', (
        tester,
      ) async {
        await open(
          tester,
          (_) => StratumAlertModal(
            title: _title,
            description: _description,
            content: const SizedBox(
              height: 900,
              child: Align(
                alignment: Alignment.topCenter,
                child: Text('Terms'),
              ),
            ),
            primaryButton: _buttons().$1,
          ),
        );

        expect(find.text('Terms').hitTestable(), findsOneWidget);
        expect(_focusedButton(), isNull);
        expect(_focused<StratumAlertModal>(), isNotNull);

        await _press(tester, LogicalKeyboardKey.tab);

        expect(_focusedButton(), _buttonLabels[0]);
      });

      testWidgets('opens a pushed page on its title', (tester) async {
        await open(tester, (_) => const ModalLayout(body: Text('First page')));
        unawaited(
          ModalPages.of(tester.element(find.text('First page'))).push<void>(
            ModalPage(
              title: 'Confirm',
              body: _actionAlert(buttons: _buttons()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(scroll(tester).pixels, 0);
        expect(_focusedButton(), isNull);
        expect(_focused<StratumAlertModal>(), isNotNull);
      });

      for (final tapsButton in [false, true]) {
        testWidgets('stays where it is scrolled to when loading ends after '
            '${tapsButton ? 'a tap on a button' : 'the app started it'}', (
          tester,
        ) async {
          final loading = ValueNotifier(false);
          addTearDown(loading.dispose);
          await open(
            tester,
            (_) => ValueListenableBuilder(
              valueListenable: loading,
              builder: (_, value, _) => StratumAlertModal(
                title: _title,
                description: _description,
                primaryButton: StratumButton(
                  label: _buttonLabels[0],
                  onPressed: () => loading.value = true,
                ),
                secondaryButton: _buttons().$2,
                loading: value,
              ),
            ),
          );
          if (tapsButton) {
            await tester.ensureVisible(button);
            await tester.pumpAndSettle();
            await tester.tap(button);
          } else {
            loading.value = true;
          }
          final offset = scroll(tester).pixels;
          expect(offset, tapsButton ? greaterThan(0) : 0);
          await _pumpFrames(tester);

          loading.value = false;
          await tester.pumpAndSettle();

          expect(scroll(tester).pixels, offset);
          expect(_focused<StratumAlertModal>(), isNotNull);
        });
      }

      testWidgets('shows the button that held the focus after loading', (
        tester,
      ) async {
        final loading = ValueNotifier(false);
        addTearDown(loading.dispose);
        await open(
          tester,
          (_) => ValueListenableBuilder(
            valueListenable: loading,
            builder: (_, value, _) => StratumAlertModal(
              title: _title,
              description: _description,
              primaryButton: _buttons().$1,
              loading: value,
            ),
          ),
        );
        await _press(tester, LogicalKeyboardKey.tab);
        expect(_focusedButton(), _buttonLabels[0]);
        loading.value = true;
        await _pumpFrames(tester);
        scroll(tester).jumpTo(0);

        loading.value = false;
        await tester.pumpAndSettle();

        expect(_focusedButton(), _buttonLabels[0]);
        expect(tester.getRect(button).bottom, lessThanOrEqualTo(568));
      });

      /// Loads with the focus on the primary button and the title in view, then
      /// ends loading with that button gone and [left] in the secondary slot.
      Future<void> loadUntilOnly(
        WidgetTester tester,
        StratumButton? left,
      ) async {
        final alert = ValueNotifier(_actionAlert(buttons: _buttons()));
        addTearDown(alert.dispose);
        await open(
          tester,
          (_) => ValueListenableBuilder(
            valueListenable: alert,
            builder: (_, value, _) => value,
          ),
        );
        await _press(tester, LogicalKeyboardKey.tab);
        expect(_focusedButton(), _buttonLabels[0]);
        alert.value = _retryAlert(loading: true);
        await _pumpFrames(tester);
        scroll(tester).jumpTo(0);

        alert.value = _actionAlert(buttons: (null, left, null));
        await tester.pumpAndSettle();
      }

      testWidgets('rests on the alert after loading when showing the button '
          'left would hide the title', (tester) async {
        await loadUntilOnly(tester, _buttons().$2);

        expect(scroll(tester).pixels, 0);
        expect(_focusedButton(), isNull);
        expect(_focused<StratumAlertModal>(), isNotNull);
      });

      testWidgets('rests on the alert after loading when no control is left', (
        tester,
      ) async {
        await loadUntilOnly(tester, null);

        expect(scroll(tester).pixels, 0);
        expect(
          FocusManager.instance.primaryFocus,
          same(FocusScope.of(tester.element(_layout))),
        );
      });
    });
  }

  testWidgets('starts on the secondary button of a destructive alert pushed as '
      'a page', (tester) async {
    await _show(
      tester,
      ModalLayoutStyle.modal,
      (_) => const ModalLayout(body: Text('First page')),
    );

    unawaited(
      ModalPages.of(tester.element(find.text('First page'))).push<void>(
        ModalPage(
          title: 'Confirm',
          body: _actionAlert(
            buttons: (_destructive(), _buttons().$2, null),
            position: StratumBottomActionsPosition.start,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_focusedButton(), _buttonLabels[1]);
  });

  testWidgets('searches its content in Tab order, one traversal group after '
      'another', (tester) async {
    final lower = FocusNode();
    final higher = FocusNode();
    addTearDown(lower.dispose);
    addTearDown(higher.dispose);

    await tester.pumpWidget(
      themedHost(
        ModalFirstFocus(
          preferred: const [],
          child: RowLayout(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FocusTraversalGroup(
                child: ColumnLayout(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox.square(dimension: 50),
                    Focus(
                      focusNode: lower,
                      child: const SizedBox.square(dimension: 50),
                    ),
                  ],
                ),
              ),
              FocusTraversalGroup(
                child: Focus(
                  focusNode: higher,
                  child: const SizedBox.square(dimension: 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(lower.hasPrimaryFocus, isTrue);
  });

  testWidgets('passes over a skipped node in the search', (tester) async {
    final skipped = FocusNode();
    final other = FocusNode();
    addTearDown(skipped.dispose);
    addTearDown(other.dispose);

    await tester.pumpWidget(
      themedHost(
        ModalFirstFocus(
          preferred: const [],
          skipped: [skipped],
          child: ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(focusNode: skipped, child: const SizedBox(height: 48)),
              Focus(focusNode: other, child: const SizedBox(height: 48)),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(other.hasPrimaryFocus, isTrue);
  });

  group('StratumAlertModal accessibility gate', () {
    for (final (name, type) in _shows) {
      testWidgets('keyboard and focus: the $name opens on the primary button '
          'with its ring visible after a key press, Tab cycles inside, and '
          'Enter runs the focused button', (tester) async {
        final pressed = <int>[];
        await _show(
          tester,
          type,
          (_) => _actionAlert(
            buttons: _buttons(
              onPrimary: () => pressed.add(0),
              onSecondary: () => pressed.add(1),
              onTertiary: () => pressed.add(2),
            ),
          ),
        );
        expect(_focusedButton(), _buttonLabels[0]);
        await _press(tester, LogicalKeyboardKey.shiftLeft);
        expect(_ringAlpha(tester, _buttonLabels[0]), greaterThan(0));
        expect(_ringAlpha(tester, _buttonLabels[1]), 0);

        final visited = <String?>{};
        for (var stop = 0; stop < 8; stop++) {
          await _press(tester, LogicalKeyboardKey.tab);
          expect(_focused<ModalLayout>(), isNotNull);
          visited.add(_focusedButton());
        }
        expect(visited, containsAll(_buttonLabels));

        for (var stop = 0; stop < 8; stop++) {
          if (_focusedButton() == _buttonLabels[1]) break;
          await _press(tester, LogicalKeyboardKey.tab);
        }
        await _press(tester, LogicalKeyboardKey.enter);

        expect(pressed, [1]);
      });
    }

    testWidgets('target size: every target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _show(
        tester,
        ModalLayoutStyle.modal,
        (_) => _actionAlert(buttons: _buttons()),
      );
      expect(find.byIcon(PhosphorIconsRegular.x), findsOneWidget);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the graphic adds no node, the title is a '
        'header, the buttons follow the description, and the close button '
        'reads last, or first with an illustration', (tester) async {
      final handle = tester.ensureSemantics();
      Future<List<SemanticsNode>> nodesOf(StratumAlertModal alert) async {
        await _pumpApp(tester);
        unawaited(
          showCenterModal<void>(_homeContext(tester), builder: (_) => alert),
        );
        await tester.pumpAndSettle();
        final nodes = tester.semantics
            .simulatedAccessibilityTraversal()
            .toList();
        await tester.pumpWidget(const SizedBox.shrink());
        return nodes;
      }

      final buttons = _buttons();
      StratumAlertModal alert({
        bool showGraphic = true,
        Widget? icon,
        Widget? illustration,
      }) => StratumAlertModal(
        title: _title,
        description: _description,
        showGraphic: showGraphic,
        icon: icon,
        illustration: illustration,
        primaryButton: buttons.$1,
        secondaryButton: buttons.$2,
        tertiaryButton: buttons.$3,
      );
      List<String> labelsOf(List<SemanticsNode> nodes) => [
        for (final node in nodes) node.getSemanticsData().label,
      ];

      final bare = await nodesOf(alert(showGraphic: false));
      final labels = labelsOf(bare)..remove('Close');
      for (final (name, shape, closeIsFirst) in [
        ('no graphic', alert(showGraphic: false), false),
        ('mark', alert(), false),
        (
          'icon',
          alert(
            icon: Semantics(label: 'Trash', child: _icon),
          ),
          false,
        ),
        (
          'illustration',
          alert(
            illustration: Semantics(
              label: 'Empty folder',
              child: _illustration,
            ),
          ),
          true,
        ),
      ]) {
        final read = labelsOf(await nodesOf(shape));
        expect(closeIsFirst ? read.first : read.last, 'Close', reason: name);
        expect(read..remove('Close'), labels, reason: name);
      }
      final title = bare
          .map((node) => node.getSemanticsData())
          .singleWhere((data) => data.label == _title);
      expect(title.flagsCollection.isHeader, isTrue);
      final description = labels.indexOf(_description);
      expect(description, greaterThan(labels.indexOf(_title)));
      for (final label in _buttonLabels) {
        expect(labels.indexOf(label), greaterThan(description));
      }
      handle.dispose();
    });

    testWidgets('runs each button on its tap', (tester) async {
      final pressed = <int>[];
      await tester.pumpWidget(
        themedHost(
          _actionAlert(
            buttons: _buttons(
              onPrimary: () => pressed.add(0),
              onSecondary: () => pressed.add(1),
              onTertiary: () => pressed.add(2),
            ),
          ),
        ),
      );
      for (final label in _buttonLabels) {
        await tester.tap(find.text(label));
      }

      expect(pressed, [0, 1, 2]);
    });

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final buttons = _buttons();
      for (final (_, type) in _shows) {
        for (final illustration in [null, _illustration]) {
          await _show(
            tester,
            type,
            (_) => StratumAlertModal(
              title: _longTitle,
              description: _description,
              illustration: illustration,
              primaryButton: buttons.$1,
              secondaryButton: buttons.$2,
              tertiaryButton: buttons.$3,
            ),
          );
          tester.view.physicalSize = const Size(320, 568);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await _show(tester, ModalLayoutStyle.modal, (_) => _contrastAlert());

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
        await _show(
          tester,
          ModalLayoutStyle.modal,
          (_) => _contrastAlert(),
          theme: theme,
        );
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
            customStyle: const ModalLayoutCustomStyle(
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

  testWidgets('shows the built-in loading label, a passed one, or none', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final (passed, shows) in [
      (null, true),
      ('Deleting', true),
      ('Deleting', false),
    ]) {
      await _pumpApp(tester);
      await _openLoading(tester, label: passed, showLabel: shows);
      final spoken =
          passed ??
          builtInLabelsOf(tester.element(find.byType(ModalLayout)))
              .loadingLabel;

      expect(
        find.descendant(
          of: find.byType(LoadingLayer),
          matching: find.text(spoken),
        ),
        shows ? findsOneWidget : findsNothing,
      );
      final regions = find.semantics.byPredicate(
        (node) => node.getSemanticsData().flagsCollection.isLiveRegion,
      );
      expect(regions, findsOne);
      expect(regions.evaluate().single.getSemanticsData().label, spoken);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    handle.dispose();
  });

  testWidgets('mouse cursor: the loading layer shows the arrow over a button '
      'and the scrim', (tester) async {
    await _pumpApp(tester);
    final loading = ValueNotifier(false);
    addTearDown(loading.dispose);
    await _openLoading(tester, loading: loading);
    final button = tester.getCenter(find.text(_buttonLabels.first));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: button);
    await tester.pump();
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    // Only a browser shows the hand over a button.
    expect(
      cursor(),
      kIsWeb ? SystemMouseCursors.click : SystemMouseCursors.basic,
    );

    loading.value = true;
    await _pumpFrames(tester);

    for (final point in [button, const Offset(5, 5)]) {
      await mouse.moveTo(point);
      await tester.pump();
      expect(cursor(), SystemMouseCursors.basic, reason: '$point');
    }
  });

  testWidgets('draws no loading layer when loading in a page', (tester) async {
    await tester.pumpWidget(
      _pageHost(
        const StratumAlertModal(
          title: _title,
          description: _description,
          loading: true,
        ),
        theme: defaultThemeSet.light,
      ),
    );

    expect(find.text(_title), findsOneWidget);
    expect(find.byType(LoadingLayer), findsNothing);
  });

  group('text that changes while loading', () {
    const changed = '$_newTitle, $_newDescription';
    const announces = TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    });
    ValueNotifier<StratumAlertModal> notifier(StratumAlertModal first) {
      final alert = ValueNotifier(first);
      addTearDown(alert.dispose);
      return alert;
    }

    for (final (name, type) in _shows) {
      testWidgets('speaks changed text a single time when loading ends in the '
          '$name', (tester) async {
        final announced = announceRecorder(tester);
        final busy = _retryAlert(loading: true);
        for (final (first, steps, spoken) in [
          (
            _retryAlert(),
            [busy, _retryAlert(title: _newTitle)],
            '$_newTitle, $_description',
          ),
          (
            _retryAlert(),
            [busy, _retryAlert(description: _newDescription)],
            '$_title, $_newDescription',
          ),
          (
            _retryAlert(),
            [
              busy,
              _retryAlert(
                title: _newTitle,
                description: _newDescription,
                loading: true,
              ),
              _retryAlert(title: _newTitle, description: _newDescription),
            ],
            changed,
          ),
          (busy, [_retryAlert(title: _newTitle)], '$_newTitle, $_description'),
        ]) {
          announced.clear();
          await tester.pumpWidget(const SizedBox.shrink());
          final alert = notifier(first);
          await _openRebuilt(tester, alert, type: type);
          await _rebuild(tester, alert, steps);

          expect(announced, [spoken]);
        }
      }, variant: announces);
    }

    testWidgets('says nothing when loading ends with the same text', (
      tester,
    ) async {
      final announced = announceRecorder(tester);
      final alert = notifier(_retryAlert());
      await _openRebuilt(tester, alert);

      await _rebuild(tester, alert, [
        _retryAlert(loading: true),
        _retryAlert(),
        // A new text with no loading around it.
        _retryAlert(title: _newTitle),
      ]);
      // On and off again before a frame draws.
      alert.value = _retryAlert(loading: true);
      await _rebuild(tester, alert, [_retryAlert()]);

      expect(announced, isEmpty);
    }, variant: announces);

    testWidgets('speaks again after a second failed try', (tester) async {
      final announced = announceRecorder(tester);
      final alert = notifier(_retryAlert());
      await _openRebuilt(tester, alert);
      final failed = _retryAlert(title: _newTitle);

      await _rebuild(tester, alert, [
        _retryAlert(loading: true),
        failed,
        _retryAlert(loading: true),
        _retryAlert(title: _newTitle, description: _newDescription),
      ]);

      expect(announced, ['$_newTitle, $_description', changed]);
    }, variant: announces);

    testWidgets('still speaks when passed content hides the text', (
      tester,
    ) async {
      final announced = announceRecorder(tester);
      final alert = notifier(_retryAlert(content: _content));
      await _openRebuilt(tester, alert);

      await _rebuild(tester, alert, [
        _retryAlert(content: _content, loading: true),
        _retryAlert(
          title: _newTitle,
          description: _newDescription,
          content: _content,
        ),
      ]);

      expect(find.text(_newTitle), findsNothing);
      expect(announced, [changed]);
    }, variant: announces);

    for (final (name, type) in _shows) {
      testWidgets('marks a live region for one frame on Android in the '
          '$name', (tester) async {
        final handle = tester.ensureSemantics();
        final announced = announceRecorder(tester);
        final alert = notifier(_retryAlert());
        await _openRebuilt(tester, alert, type: type);
        await _rebuild(tester, alert, [_retryAlert(loading: true)]);

        alert.value = _retryAlert(
          title: _newTitle,
          description: _newDescription,
        );
        // The route shows its content again one frame after loading ends.
        await tester.pump();
        await tester.pump();
        expect(_isLiveRegion(changed), isTrue);
        await tester.pump();
        expect(_isLiveRegion(changed), isFalse);
        expect(announced, isEmpty);
        handle.dispose();
      }, variant: TargetPlatformVariant.only(TargetPlatform.android));
    }

    testWidgets('speaks once on Android in a page, with no route', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      Widget page(StratumAlertModal alert) =>
          _pageHost(alert, theme: defaultThemeSet.light);
      await tester.pumpWidget(page(_retryAlert(loading: true)));

      await tester.pumpWidget(
        page(_retryAlert(title: _newTitle, description: _newDescription)),
      );
      expect(_isLiveRegion(changed), isFalse);
      await tester.pump();
      expect(_isLiveRegion(changed), isTrue);
      await tester.pump();
      expect(_isLiveRegion(changed), isFalse);
      expect(announced, isEmpty);
      handle.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });
}
