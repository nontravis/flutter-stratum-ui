import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_line_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_stack.dart'
    show ToastCardContent, ToastContentOpacity, ToastFade;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';
import '../../common/fakes/toast_surface.dart';
import '../message_look_helpers.dart';

const _message = 'Could not save';
const _title = 'Upload failed';
const _primary = 'Retry';
const _secondary = 'Dismiss';
const _link = 'Learn more';
const _closeLabel = 'Close it';
const _kindLabel = 'Error';

const _float = StratumToastPlacement.float(StratumToastCorner.bottomEnd);

const IconData _heart = PhosphorIconsRegular.heart;
const _bigBox = Key('big icon');
const _iconLabel = 'custom icon label';

void _noop() {}

/// The kinds whose strong accent Figma draws under the text contrast bar in
/// each bundled theme, by the theme's name: kept as drawn.
const Map<String, Set<(FeedbackState?, StratumFeedbackAccent)>>
_toastFigmaContrastGaps = {
  'light': {
    (FeedbackState.info, StratumFeedbackAccent.strong),
    (FeedbackState.negative, StratumFeedbackAccent.strong),
    (FeedbackState.positive, StratumFeedbackAccent.strong),
  },
  'dark': {
    (FeedbackState.warning, StratumFeedbackAccent.strong),
    (FeedbackState.positive, StratumFeedbackAccent.strong),
  },
  'highContrastLight': {
    (FeedbackState.info, StratumFeedbackAccent.strong),
    (FeedbackState.negative, StratumFeedbackAccent.strong),
    (FeedbackState.positive, StratumFeedbackAccent.strong),
  },
  'highContrastDark': {
    (FeedbackState.warning, StratumFeedbackAccent.strong),
    (FeedbackState.positive, StratumFeedbackAccent.strong),
  },
};

/// A notice of [layout], [size], [kind], and [accent], with each part the
/// test passes.
StratumToastNotice _notice({
  FeedbackState? kind = FeedbackState.negative,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  StratumToastLayout layout = StratumToastLayout.card,
  WidgetSize size = WidgetSize.large,
  String message = _message,
  String? title,
  StratumButton? primaryButton,
  StratumButton? secondaryButton,
  StratumLinkText? link,
  Widget? icon,
  bool showIcon = true,
  bool showCloseable = true,
  bool isBusy = false,
  StratumToastPlacement placement = _float,
  WidgetStyle? customStyle,
  VoidCallback? close,
}) => StratumToastNotice(
  message: message,
  title: title,
  kind: kind,
  accent: accent,
  layout: layout,
  size: size,
  placement: placement,
  insets: EdgeInsets.zero,
  pageSnack: null,
  customStyle: customStyle,
  close: close ?? _noop,
  closeLabel: _closeLabel,
  kindLabel: kind == null ? null : _kindLabel,
  primaryButton: primaryButton,
  secondaryButton: secondaryButton,
  link: link,
  icon: icon,
  showIcon: showIcon,
  showCloseable: showCloseable,
  isBusy: isBusy,
);

/// A notice with the title, both buttons, and the link.
StratumToastNotice _fullNotice({
  StratumToastLayout layout = StratumToastLayout.card,
  String message = _message,
  VoidCallback? onPrimary,
  VoidCallback? onSecondary,
  VoidCallback? onLink,
  VoidCallback? close,
}) => _notice(
  layout: layout,
  message: message,
  title: _title,
  primaryButton: StratumButton(label: _primary, onPressed: onPrimary ?? _noop),
  secondaryButton: StratumButton(
    label: _secondary,
    onPressed: onSecondary ?? _noop,
  ),
  link: StratumLinkText(
    text: _link,
    onPressed: onLink ?? _noop,
    isExternal: false,
  ),
  close: close,
);

/// A notice with every part [layout] draws: a pill has room for a message and,
/// while busy, a close button.
StratumToastNotice _everyPart(
  StratumToastLayout layout, {
  String message = _message,
}) => layout == StratumToastLayout.compact
    ? _notice(layout: layout, message: message, isBusy: true)
    : _fullNotice(layout: layout, message: message);

/// The drawn order of the buttons and the link of [_everyPart] in [layout].
List<String> _drawnActions(StratumToastLayout layout) => switch (layout) {
  StratumToastLayout.card => [_primary, _secondary, _link],
  StratumToastLayout.inline => [_link, _secondary, _primary],
  StratumToastLayout.compact => const [],
};

/// The kind and accent pairs whose spinner arc Figma draws under the 3:1
/// non-text bar in each bundled theme, by the theme's name: kept as drawn.
const Map<String, Set<(FeedbackState?, StratumFeedbackAccent)>>
_spinnerFigmaContrastGaps = {
  'light': {(FeedbackState.positive, StratumFeedbackAccent.strong)},
  'highContrastLight': {(FeedbackState.positive, StratumFeedbackAccent.strong)},
};

/// The WCAG contrast ratio of [foreground] over [background], each
/// composited on [page] first.
double _contrastOn(Color page, Color background, Color foreground) {
  final under = Color.alphaBlend(background, page);
  final a = Color.alphaBlend(foreground, under).computeLuminance();
  final b = under.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

CircularProgressIndicator _arc(WidgetTester tester) =>
    tester.widget<CircularProgressIndicator>(
      find.descendant(
        of: find.byType(StratumSpinnerIndeterminate),
        matching: find.byType(CircularProgressIndicator),
      ),
    );

/// Records every `announce` message of [SystemChannels.accessibility].
List<String> _announceRecorder(WidgetTester tester) {
  final announced = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        announced.add((map['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return announced;
}

Widget _app(
  Widget Function(BuildContext context) home, {
  StratumThemeSet? themes,
  ThemeMode themeMode = ThemeMode.light,
  Locale locale = const Locale('en'),
}) => MaterialApp(
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('th')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  builder: (context, child) => StratumThemeApplication(
    themes: themes ?? StratumThemeSet(light: fakeTheme),
    themeMode: themeMode,
    child: child!,
  ),
  home: Scaffold(body: Builder(builder: home)),
);

/// [look] [width] wide at the top of the page, at [scale]x the text size
/// and in [direction].
Widget _framed(
  Widget look, {
  double width = 360,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  bool disableAnimations = false,
  StratumThemeSet? themes,
  ThemeMode themeMode = ThemeMode.light,
  Locale locale = const Locale('en'),
}) => _app(
  (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(scale),
      disableAnimations: disableAnimations,
    ),
    child: Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: width, child: look),
      ),
    ),
  ),
  themes: themes,
  themeMode: themeMode,
  locale: locale,
);

Future<void> _pumpLook(
  WidgetTester tester,
  StratumToastNotice notice, {
  double width = 360,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  BorderRadius? corners,
  StratumThemeSet? themes,
  bool disableAnimations = false,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _framed(
      StratumToastPlainLook(notice: notice, corners: corners),
      width: width,
      scale: scale,
      direction: direction,
      themes: themes,
      disableAnimations: disableAnimations,
      locale: locale,
    ),
  );
  await tester.pump();
}

/// The style the look's surface box draws.
WidgetStyle _surface(WidgetTester tester) => toastSurfaceStyle(tester);

/// The box the look's parts sit in, inside the surface's padding.
Rect _contentRect(WidgetTester tester) =>
    tester.getRect(find.byType(ToastCardContent));

/// What a button draws: its words' color, its fills, and its box height.
typedef _Drawn = ({Color? text, List<Color> fills, double? height});

_Drawn _drawnBy(WidgetTester tester, String label) {
  final button = find.widgetWithText(StratumButton, label);
  final boxes = paintCalls(tester, button, #drawRRect);
  return (
    text: textStyleOf(tester, label).color,
    fills: fillColors(tester, button),
    height: boxes.isEmpty ? null : (boxes.first[0]! as RRect).height,
  );
}

Matcher _sameLookAs(_Drawn reference) => predicate<_Drawn>(
  (drawn) =>
      drawn.height == reference.height &&
      listEquals(drawn.fills, reference.fills) &&
      drawn.text == reference.text,
  'draws the look of the reference button',
);

/// [button] drawn alone on the page, the reference for a slot button.
Future<_Drawn> _aloneDrawn(
  WidgetTester tester,
  StratumButton button, {
  StratumThemeSet? themes,
}) async {
  await tester.pumpWidget(_framed(button, themes: themes));
  await tester.pumpAndSettle();
  return _drawnBy(tester, button.label);
}

/// The theme the look reads.
StratumTheme _themeOf(WidgetTester tester) =>
    tester.element(find.byType(StratumToastPlainLook)).theme;

Color _textColorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color!;

Icon _kindIcon(WidgetTester tester) => tester.widget<Icon>(
  find
      .descendant(
        of: find.byType(StratumToastPlainLook),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              widget.icon != PhosphorIconsRegular.x &&
              find
                  .ancestor(
                    of: find.byWidget(widget),
                    matching: find.byType(StratumModalCloseButton),
                  )
                  .evaluate()
                  .isEmpty,
        ),
      )
      .first,
);

/// Every semantics label in the order a screen reader walks the tree.
List<String> _readingOrderLabels(WidgetTester tester) {
  final labels = <String>[];
  void walk(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(walk);
  }

  walk(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}

/// The Figma colors of [kind] on [accent]: fill, text, and icon.
({Color fill, Color text, Color icon}) _figmaColors(
  StratumTheme theme,
  FeedbackState? kind,
  StratumFeedbackAccent accent,
) {
  final c = theme.color;
  final soft = switch (kind) {
    null => c.icon.defaults.primary,
    FeedbackState.info => c.icon.color.brand,
    FeedbackState.negative => c.icon.color.negative,
    FeedbackState.warning => c.icon.color.warning,
    FeedbackState.positive => c.icon.color.positive,
  };
  if (accent != StratumFeedbackAccent.strong) {
    return (
      fill: c.background.control.popover,
      text: c.text.defaults.primary,
      icon: soft,
    );
  }
  return switch (kind) {
    null => (
      fill: c.background.defaults.normalInverse,
      text: c.text.defaults.primaryInverse,
      icon: c.icon.defaults.primaryInverse,
    ),
    FeedbackState.warning => (
      fill: c.background.color.warning,
      text: c.text.defaults.primary,
      icon: c.icon.defaults.primary,
    ),
    FeedbackState.info => (
      fill: c.background.color.blue,
      text: c.text.defaults.primaryOnColor,
      icon: c.icon.defaults.primaryOnColor,
    ),
    FeedbackState.negative => (
      fill: c.background.color.negative,
      text: c.text.defaults.primaryOnColor,
      icon: c.icon.defaults.primaryOnColor,
    ),
    FeedbackState.positive => (
      fill: c.background.color.positive,
      text: c.text.defaults.primaryOnColor,
      icon: c.icon.defaults.primaryOnColor,
    ),
  };
}

/// The Figma border of a large card of [kind] on [accent]: the light
/// accent's thin ring, the medium accent's bar on top in the kind's icon
/// color, and on the strong accent a thin ring on the no-kind notice alone.
Border? _figmaCardBorder(
  StratumTheme theme,
  FeedbackState? kind,
  StratumFeedbackAccent accent,
) => switch (accent) {
  StratumFeedbackAccent.light => Border.all(
    color: theme.color.border.defaults.normal,
    width: 0.5,
  ),
  StratumFeedbackAccent.medium => Border(
    top: BorderSide(color: _figmaColors(theme, kind, accent).icon, width: 4),
  ),
  StratumFeedbackAccent.strong => _strongRing(theme),
};

/// The ring inside the edge of a strong accent notice.
Border _strongRing(StratumTheme theme) =>
    Border.all(color: theme.color.border.control.solidOnColor, width: 1);

/// The color and the bounds of the ring the [control] paints, the last
/// `drawDRRect` under its focus border.
Color _ringColor(WidgetTester tester, Finder control) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(of: control, matching: find.byType(StratumFocusBorder))
          .first,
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

Color _pixelAt(RenderedPixels pixels, int x, int y) {
  final i = (y * pixels.width + x) * 4;
  final rgba = pixels.rgba;
  return Color.fromARGB(rgba[i + 3], rgba[i], rgba[i + 1], rgba[i + 2]);
}

Finder _controlOf(String part) => switch (part) {
  'close' => find.byType(StratumModalCloseButton),
  _link => find.byType(StratumLinkText),
  _ => find.widgetWithText(StratumButton, part),
};

void main() {
  for (final layout in StratumToastLayout.values) {
    testWidgets(
      'contrast and labels: drawn alone in the ${layout.name} layout, the '
      'text passes contrast and every tap target has a label',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpLook(tester, _everyPart(layout));

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: the ${layout.name} layout exposes the kind name and the '
      'close label',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpLook(tester, _everyPart(layout));

        final iconLabel = layout == .compact
            ? '$_kindLabel, Loading'
            : _kindLabel;
        expect(find.bySemanticsLabel(iconLabel), findsOneWidget);
        expect(find.bySemanticsLabel(_closeLabel), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets('target size: in the ${layout.name} layout each button, the '
        'link, and the close button it draws meet the platform sizes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpLook(tester, _everyPart(layout));

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: in the ${layout.name} layout Tab shows '
        'the focus ring on each button, the link, and the close button it '
        'draws', (tester) async {
      await tester.pumpWidget(
        keyboardHost(
          SizedBox(
            width: 600,
            child: StratumToastPlainLook(notice: _everyPart(layout)),
          ),
        ),
      );
      for (final part in [..._drawnActions(layout), 'close']) {
        final idle = _ringColor(tester, _controlOf(part));
        await tabUntil(tester, part);
        // A pill's spinner never settles.
        await tester.pump(const Duration(seconds: 1));
        expect(
          _ringColor(tester, _controlOf(part)),
          isNot(isSameColorAs(idle)),
          reason: part,
        );
      }
    });

    for (final width in [600.0, if (layout == .card) 300.0]) {
      testWidgets('screen reader: reading order is icon, title, message, '
          'buttons and link, then the close button: ${layout.name} at $width', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          keyboardHost(
            SizedBox(
              width: width,
              child: StratumToastPlainLook(notice: _everyPart(layout)),
            ),
          ),
        );
        if (layout == .card) {
          final isAbove =
              tester.getRect(find.byIcon(PhosphorIconsFill.warning)).bottom <=
              tester.getRect(find.text(_title)).top;
          expect(isAbove, width == 300, reason: 'the icon above the text');
        }

        final labels = _readingOrderLabels(tester);
        final positions = [
          for (final part in [
            _kindLabel,
            if (layout != .compact) _title,
            _message,
            ..._drawnActions(layout),
            _closeLabel,
          ])
            labels.indexWhere((label) => label.contains(part)),
        ];
        expect(
          positions,
          everyElement(greaterThanOrEqualTo(0)),
          reason: '$labels',
        );
        expect(
          positions,
          orderedEquals([...positions]..sort()),
          reason: '$labels',
        );
        final stops = [..._drawnActions(layout), 'close'];
        expect(await tabStops(tester, stops.length), stops);
        handle.dispose();
      });
    }

    testWidgets(
      'text scale: text at twice its size wraps with nothing cut off: '
      '${layout.name}',
      (tester) async {
        await _pumpLook(
          tester,
          _everyPart(layout, message: 'Could not save ${'more ' * 12}'),
          scale: 2,
        );

        expect(tester.takeException(), isNull);
        for (final text in [if (layout != .compact) _title, 'Could not save']) {
          final widget = tester.widget<Text>(find.textContaining(text));
          expect(widget.maxLines, isNull, reason: text);
          expect(widget.overflow, isNot(TextOverflow.ellipsis), reason: text);
        }
        final message = tester.getRect(find.textContaining('Could not save'));
        final look = tester.getRect(find.byType(StratumToastPlainLook));
        expect(look.contains(message.bottomRight - const Offset(1, 1)), isTrue);
      },
    );

    for (final size in const [WidgetSize.large, WidgetSize.medium]) {
      testWidgets('a developer icon replaces the kind icon at the icon size: '
          '${layout.name} ${size.name}', (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpLook(tester, _notice(layout: layout, size: size));
        final glyphSize = tester.getSize(
          find.byIcon(PhosphorIconsFill.warning),
        );

        await _pumpLook(
          tester,
          _notice(
            layout: layout,
            size: size,
            icon: const SizedBox(key: _bigBox, width: 200, height: 200),
          ),
        );
        expect(tester.getSize(find.byKey(_bigBox)), glyphSize);
        expect(find.byIcon(PhosphorIconsFill.warning), findsNothing);

        await _pumpLook(
          tester,
          _notice(
            layout: layout,
            size: size,
            icon: Semantics(label: _iconLabel, child: const Icon(_heart)),
          ),
        );
        expect(tester.getSize(find.byIcon(_heart)), glyphSize);
        expect(find.bySemanticsLabel(_iconLabel), findsNothing);
        expect(find.bySemanticsLabel(RegExp('^$_kindLabel')), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('show icon off draws no icon and the kind name stays in the '
        'label: ${layout.name}', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpLook(
        tester,
        _notice(layout: layout, showIcon: false, icon: const Icon(_heart)),
      );

      expect(find.byIcon(_heart), findsNothing);
      expect(find.byIcon(PhosphorIconsFill.warning), findsNothing);
      expect(_readingOrderLabels(tester).first, startsWith(_kindLabel));
      // A pill keeps the Figma space beside its text.
      final side = layout == StratumToastLayout.compact
          ? _themeOf(tester).space.xs2
          : 0;
      expect(
        tester.getRect(find.text(_message)).left,
        _contentRect(tester).left + side,
      );
      handle.dispose();
    });

    testWidgets('show icon off with a title reads the kind word first: '
        '${layout.name}', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpLook(
        tester,
        _notice(layout: layout, showIcon: false, title: _title),
      );

      final labels = _readingOrderLabels(tester);
      expect(labels.first, startsWith(_kindLabel));
      expect(labels.first, contains(_title));
      expect(labels.indexWhere((label) => label.contains(_message)), 1);
      handle.dispose();
    });

    testWidgets('show closeable off draws no close button: ${layout.name}', (
      tester,
    ) async {
      await _pumpLook(tester, _notice(layout: layout, showCloseable: false));

      expect(find.byType(StratumModalCloseButton), findsNothing);
      expect(
        tester
            .getRect(
              find
                  .ancestor(
                    of: find.text(_message),
                    matching: find.byWidgetPredicate(
                      (widget) => widget is RowLayout || widget is ToastLineRow,
                    ),
                  )
                  .first,
            )
            .right,
        _contentRect(tester).right,
      );
    });

    testWidgets('a slot link left unmarked shows the outside mark: '
        '${layout.name}', (tester) async {
      await _pumpLook(
        tester,
        _notice(
          layout: layout,
          link: const StratumLinkText(text: _link, onPressed: _noop),
        ),
      );
      expect(find.byIcon(PhosphorIconsRegular.arrowSquareOut), findsOneWidget);

      await _pumpLook(
        tester,
        _notice(
          layout: layout,
          link: const StratumLinkText(
            text: _link,
            onPressed: _noop,
            isExternal: false,
          ),
        ),
      );
      expect(find.byIcon(PhosphorIconsRegular.arrowSquareOut), findsNothing);
    });

    testWidgets('a notice with no kind draws the info icon in the neutral icon '
        'color and the neutral border: ${layout.name}', (tester) async {
      await _pumpLook(tester, _notice(kind: null, layout: layout));

      final theme = _themeOf(tester);
      final icon = _kindIcon(tester);
      expect(icon.icon, PhosphorIconsFill.info);
      expect(icon.color, isSameColorAs(theme.color.icon.defaults.primary));
      final border = _surface(tester).border!;
      expect(
        border.top.color,
        isSameColorAs(theme.color.border.defaults.normal),
      );
      expect(border.isUniform, isTrue);
    });
  }

  testWidgets('contrast in every theme: text contrast passes in every '
      'bundled theme', (tester) async {
    await expectContrastInBundledThemes(
      tester,
      variants: [
        for (final kind in [null, ...FeedbackState.values])
          for (final accent in StratumFeedbackAccent.values) (kind, accent),
      ],
      build: (variant) => SizedBox(
        width: 360,
        child: StratumToastPlainLook(
          notice: _notice(kind: variant.$1, accent: variant.$2, title: _title),
        ),
      ),
      figmaGaps: _toastFigmaContrastGaps,
      texts: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            (widget.data == _title || widget.data == _message),
      ),
    );
  });

  for (final (layout, size, radius) in [
    (StratumToastLayout.card, WidgetSize.large, 'radius.card-small'),
    (StratumToastLayout.card, WidgetSize.medium, 'radius.md'),
    (StratumToastLayout.inline, WidgetSize.large, 'radius.md'),
    (StratumToastLayout.inline, WidgetSize.medium, 'radius.md'),
  ]) {
    testWidgets('a null corners takes the Figma radius of the ${layout.name} '
        'layout at the ${size.name} size', (tester) async {
      await _pumpLook(tester, _notice(layout: layout, size: size));

      final tokens = _themeOf(tester).radius;
      final expected = switch (radius) {
        'radius.card-small' => tokens.cardSmall,
        _ => tokens.md,
      };
      expect(_surface(tester).borderRadius, BorderRadius.circular(expected));
    });
  }

  testWidgets('a stacked card scope fades the content out and keeps the '
      'surface, at the card height it gets', (tester) async {
    double contentOpacity() => find
        .ancestor(of: find.text(_message), matching: find.byType(ToastFade))
        .evaluate()
        .map((element) => (element.widget as ToastFade).opacity.value)
        .fold(1.0, (product, opacity) => product * opacity);
    final surface = toastSurface();

    await _pumpLook(tester, _fullNotice());
    expect(contentOpacity(), 1, reason: 'no scope draws it whole');
    final whole = tester.getRect(surface);

    await tester.pumpWidget(
      _framed(
        ToastContentOpacity(
          opacity: const AlwaysStoppedAnimation(0),
          child: SizedBox(
            height: whole.height / 2,
            child: StratumToastPlainLook(notice: _fullNotice()),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(contentOpacity(), 0);
    expect(
      find.ancestor(of: surface, matching: find.byType(ToastFade)),
      findsNothing,
      reason: 'the surface stays',
    );
    expect(tester.getRect(surface).height, closeTo(whole.height / 2, 0.01));
  });

  testWidgets('corners passed in win over the Figma radius', (tester) async {
    const corners = BorderRadius.only(topLeft: Radius.circular(3));
    await _pumpLook(tester, _notice(), corners: corners);

    expect(_surface(tester).borderRadius, corners);
  });

  testWidgets(
    'corners passed in win over the square corners of a solid notice',
    (tester) async {
      const corners = BorderRadius.only(topLeft: Radius.circular(3));
      await _pumpLook(
        tester,
        _notice(
          placement: const StratumToastPlacement.solid(StratumToastEdge.top),
        ),
        corners: corners,
      );

      expect(_surface(tester).borderRadius, corners);
    },
  );

  testWidgets('card layout draws the title above the message', (tester) async {
    await _pumpLook(tester, _fullNotice());

    final title = tester.getRect(find.text(_title));
    final message = tester.getRect(find.text(_message));
    expect(title.bottom, lessThanOrEqualTo(message.top));
    expect(title.left, message.left);
    final buttons = tester.getRect(find.text(_primary));
    expect(buttons.top, greaterThanOrEqualTo(message.bottom));
  });

  final closeButton = find.byType(StratumModalCloseButton);
  Finder kindIcon(WidgetTester tester) => find.byWidget(_kindIcon(tester));

  for (final size in [WidgetSize.medium, WidgetSize.large]) {
    for (final accent in StratumFeedbackAccent.values) {
      for (final direction in TextDirection.values) {
        testWidgets('a ${size.name} ${accent.name} card of one line centers '
            'the icon, the line, and the close button on its own middle: '
            '${direction.name}', (tester) async {
          await _pumpLook(
            tester,
            _notice(size: size, accent: accent),
            direction: direction,
          );

          final card = tester.getRect(find.byType(StratumToastPlainLook));
          final parts = [kindIcon(tester), find.text(_message), closeButton];
          for (final part in parts) {
            expect(tester.getCenter(part).dy, closeTo(card.center.dy, 0.01));
          }
          final starts = [for (final part in parts) tester.getRect(part).left];
          expect(starts, switch (direction) {
            TextDirection.ltr => [...starts]..sort(),
            TextDirection.rtl => [...starts]..sort((a, b) => b.compareTo(a)),
          });

          final padding = _surface(tester).padding!.resolve(direction);
          final space = _themeOf(tester).space;
          expect(padding.top, size == WidgetSize.medium ? space.sm : space.lg);
          expect(
            card.height,
            tester.getSize(closeButton).height +
                (size == WidgetSize.medium
                    ? space.sm + space.md
                    : space.lg * 2),
          );
        });
      }
    }

    for (final (cause, width, scale) in [
      ('a narrow card', 360.0, 1.0),
      ('a large text scale', 360.0, 3.0),
    ]) {
      testWidgets('a ${size.name} card whose one message wraps in $cause keeps '
          'its parts at the top', (tester) async {
        await _pumpLook(
          tester,
          _notice(size: size, message: 'Could not save the last file'),
          width: width,
          scale: scale,
        );

        final card = tester.getRect(find.byType(StratumToastPlainLook));
        final space = _themeOf(tester).space;
        final (top, bottom) = size == WidgetSize.medium
            ? (space.sm, space.md)
            : (space.lg, space.lg);
        final text = tester.getRect(find.text('Could not save the last file'));
        expect(text.top, card.top + top);
        expect(card.bottom - text.bottom, bottom);
        final icon = tester.getRect(kindIcon(tester));
        if (size == WidgetSize.medium) {
          // The medium icon centers on the first line.
          final line = tester
              .renderObject<RenderParagraph>(
                find.text('Could not save the last file'),
              )
              .getFullHeightForCaret(const TextPosition(offset: 0));
          expect(icon.center.dy, closeTo(text.top + line / 2, 0.5));
        } else {
          expect(icon.top, card.top + top);
        }
        expect(tester.getRect(closeButton).top, card.top + top);
      });
    }
  }

  for (final direction in TextDirection.values) {
    for (final (accent, start) in [
      (StratumFeedbackAccent.light, 12.0),
      (StratumFeedbackAccent.medium, 16.0),
      (StratumFeedbackAccent.strong, 12.0),
    ]) {
      testWidgets('a medium inline notice with no button is at least 40 high '
          'and its icon starts ${start.round()} from the edge: '
          '${accent.name}, ${direction.name}', (tester) async {
        await _pumpLook(
          tester,
          _notice(
            layout: StratumToastLayout.inline,
            size: WidgetSize.medium,
            accent: accent,
          ),
          direction: direction,
        );

        final look = tester.getRect(find.byType(StratumToastPlainLook));
        final icon = tester.getRect(find.byIcon(PhosphorIconsFill.warning));
        expect(look.height, greaterThanOrEqualTo(40));
        expect(
          direction == TextDirection.ltr
              ? icon.left - look.left
              : look.right - icon.right,
          closeTo(start, 1),
        );
      });
    }
  }

  testWidgets('a card too narrow for its icon beside a message of one line '
      'keeps the icon above the line and the close button at the top', (
    tester,
  ) async {
    await _pumpLook(
      tester,
      _notice(size: WidgetSize.medium, message: 'Hi'),
      width: 200,
    );

    final top = _contentRect(tester).top;
    final icon = tester.getRect(kindIcon(tester));
    expect(icon.top, top);
    expect(tester.getRect(find.text('Hi')).top, greaterThan(icon.bottom));
    expect(tester.getRect(closeButton).top, top);
  });

  for (final (part, notice) in [
    ('a title', _notice(title: _title)),
    (
      'a button',
      _notice(
        primaryButton: const StratumButton(label: _primary, onPressed: _noop),
      ),
    ),
  ]) {
    testWidgets('a card of one line with $part keeps its top alignment', (
      tester,
    ) async {
      await _pumpLook(tester, notice);

      final top = _contentRect(tester).top;
      expect(tester.getRect(kindIcon(tester)).top, top);
      expect(tester.getRect(closeButton).top, top);
    });
  }

  testWidgets('a card of one line keeps a padding its custom style sets', (
    tester,
  ) async {
    const padding = EdgeInsets.fromLTRB(8, 40, 8, 8);
    await _pumpLook(
      tester,
      _notice(
        size: WidgetSize.medium,
        customStyle: const WidgetStyle(padding: padding),
      ),
    );

    final card = tester.getRect(find.byType(StratumToastPlainLook));
    expect(tester.getRect(closeButton).top, card.top + padding.top);
    expect(tester.getRect(closeButton).bottom, card.bottom - padding.bottom);
  });

  testWidgets('a medium card of one line is as high as the least height its '
      'custom style sets, with the line on its middle', (tester) async {
    await _pumpLook(
      tester,
      _notice(
        size: WidgetSize.medium,
        customStyle: const WidgetStyle(minHeight: 80),
      ),
    );

    final card = tester.getRect(find.byType(StratumToastPlainLook));
    expect(card.height, 80);
    expect(tester.getCenter(closeButton).dy, card.center.dy);
    final look = tester.renderObject<RenderBox>(
      find.byType(StratumToastPlainLook),
    );
    expect(look.getDryLayout(look.constraints), look.size);
  });

  for (final message in [_message, 'Could not save ${'more ' * 10}']) {
    testWidgets('dry layout: a medium card of the message "$message" alone '
        'sizes the same in dry, intrinsic, and real layout', (tester) async {
      await _pumpLook(
        tester,
        _notice(size: WidgetSize.medium, message: message),
      );

      final look = tester.renderObject<RenderBox>(
        find.byType(StratumToastPlainLook),
      );
      expect(look.getDryLayout(look.constraints), look.size);
      expect(look.getMinIntrinsicHeight(look.size.width), look.size.height);
      expect(look.getMaxIntrinsicHeight(look.size.width), look.size.height);
    });
  }

  testWidgets('a medium inline notice stays 40 high with its padding taken '
      'away', (tester) async {
    await _pumpLook(
      tester,
      _notice(
        layout: StratumToastLayout.inline,
        size: WidgetSize.medium,
        showCloseable: false,
        customStyle: const WidgetStyle(padding: EdgeInsets.zero),
      ),
    );

    expect(tester.getSize(find.byType(StratumToastPlainLook)).height, 40);
  });

  testWidgets('inline layout draws the title before the message on one row', (
    tester,
  ) async {
    await _pumpLook(
      tester,
      _notice(layout: StratumToastLayout.inline, title: _title),
      width: 600,
    );

    final title = tester.getRect(find.text(_title));
    final message = tester.getRect(find.text(_message));
    expect(title.right, lessThanOrEqualTo(message.left));
    expect(title.top, message.top);
  });

  testWidgets('inline row keeps the buttons beside a message shorter than 120 '
      'whose one line fits', (tester) async {
    final notice = _notice(
      layout: StratumToastLayout.inline,
      message: 'All set',
      primaryButton: const StratumButton(label: _primary, onPressed: _noop),
      secondaryButton: const StratumButton(label: _secondary, onPressed: _noop),
    );
    await _pumpLook(tester, notice, width: 1600);
    final oneLine = oneLineRowWidthOf(
      tester,
      find.byType(StratumToastPlainLook),
    );

    await _pumpLook(tester, notice, width: oneLine + 1);

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text(_primary)).dy,
      lessThan(tester.getBottomLeft(find.text('All set')).dy),
    );
  });

  for (final direction in TextDirection.values) {
    testWidgets('inline row that does not fit wraps the message and moves the '
        'buttons under the text: ${direction.name}', (tester) async {
      await _pumpLook(
        tester,
        _fullNotice(
          layout: StratumToastLayout.inline,
          message: 'Could not save ${'more ' * 10}',
        ),
        width: 320,
        direction: direction,
      );

      expect(tester.takeException(), isNull);
      final message = tester.getRect(find.textContaining('Could not save'));
      final primary = tester.getRect(find.text(_primary));
      final close = tester.getRect(find.byType(StratumModalCloseButton));
      expect(message.height, greaterThan(primary.height));
      expect(primary.top, greaterThanOrEqualTo(message.bottom));
      expect(primary.overlaps(close), isFalse);
      final isLtr = direction == TextDirection.ltr;
      expect(
        isLtr ? close.left > message.right : close.right < message.left,
        isTrue,
      );
    });
  }

  for (final size in [WidgetSize.large, WidgetSize.medium]) {
    for (final (rows, width, withLink) in [
      (1, 320.0, false),
      (2, 220.0, true),
    ]) {
      testWidgets(
        'inline row keeps the side padding under $rows action row(s) moved '
        'under the text: ${size.name}',
        (tester) async {
          await _pumpLook(
            tester,
            _notice(
              layout: StratumToastLayout.inline,
              size: size,
              message: 'Could not save ${'more ' * 10}',
              primaryButton: const StratumButton(
                label: _primary,
                onPressed: _noop,
              ),
              secondaryButton: const StratumButton(
                label: _secondary,
                onPressed: _noop,
              ),
              link: withLink
                  ? const StratumLinkText(
                      text: _link,
                      onPressed: _noop,
                      isExternal: false,
                    )
                  : null,
            ),
            width: width,
          );

          final surface = tester.getRect(find.byType(StratumToastPlainLook));
          final message = tester.getRect(find.textContaining('Could not save'));
          final slots = [
            for (final label in [_primary, _secondary])
              tester.getRect(find.widgetWithText(StratumButton, label)),
            if (withLink) tester.getRect(find.byType(StratumLinkText)),
          ];
          final first = slots.map((slot) => slot.top).reduce(math.min);
          final last = slots.map((slot) => slot.bottom).reduce(math.max);
          expect(first, greaterThanOrEqualTo(message.bottom));
          expect(
            last - first,
            rows == 1 ? slots.first.height : greaterThan(slots.first.height),
          );
          expect(surface.bottom - last, 12);
        },
        // A desktop target keeps the buttons at their drawn height.
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }

  /// The accent band painter of the plain look, if it draws one.
  Finder band() => find.descendant(
    of: find.byType(StratumToastPlainLook),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint &&
          widget.foregroundPainter.runtimeType.toString() == '_AccentBand',
    ),
  );

  for (final layout in StratumToastLayout.values) {
    for (final kind in [null, ...FeedbackState.values]) {
      for (final accent in StratumFeedbackAccent.values) {
        testWidgets('each kind and accent draws the fill, border, text, and '
            'icon tokens of Figma: ${layout.name} ${kind?.name ?? 'no kind'} '
            '${accent.name}', (tester) async {
          await _pumpLook(
            tester,
            _notice(kind: kind, accent: accent, layout: layout, title: _title),
          );

          final theme = _themeOf(tester);
          final colors = _figmaColors(theme, kind, accent);
          final surface = _surface(tester);
          expect(surface.backgroundColor, isSameColorAs(colors.fill));
          expect(_textColorOf(tester, _message), isSameColorAs(colors.text));
          expect(_textColorOf(tester, _title), isSameColorAs(colors.text));
          expect(_kindIcon(tester).color, isSameColorAs(colors.icon));
          expect(surface.dropShadow, theme.shadow.level4);
          final cardBorder = _figmaCardBorder(theme, kind, accent);
          final border = surface.border;
          switch ((layout, accent)) {
            case (_, StratumFeedbackAccent.medium):
              // The bar is a band clipped by the corners, not a border.
              expect(border, isNull);
              final bar = cardBorder!.top;
              final box = tester.getSize(find.byType(StratumToastPlainLook));
              final card = Offset.zero & box;
              final corners = surface.borderRadius!.resolve(TextDirection.ltr);
              final inset = layout == StratumToastLayout.card
                  ? EdgeInsets.only(top: bar.width)
                  : EdgeInsets.only(left: bar.width);
              // The foreground paints last, over every ring under it.
              final drawn = paintCalls(tester, band(), #drawDRRect).last;
              expect(drawn[0], corners.toRRect(card));
              expect(drawn[1], corners.toRRect(inset.deflateRect(card)));
              expect((drawn[2]! as Paint).color, isSameColorAs(bar.color));
            case _:
              expect(border, cardBorder);
          }
        });
      }
    }
  }

  // The inline row takes the small step at both notice sizes; its style and
  // mode follow the same table as the card, so one kind and accent per size
  // pins them.
  for (final (layout, size, kind, accent) in [
    for (final size in const [WidgetSize.large, WidgetSize.medium])
      for (final kind in [null, ...FeedbackState.values])
        for (final accent in StratumFeedbackAccent.values)
          (StratumToastLayout.card, size, kind, accent),
    (
      StratumToastLayout.inline,
      WidgetSize.large,
      FeedbackState.negative,
      StratumFeedbackAccent.strong,
    ),
    (
      StratumToastLayout.inline,
      WidgetSize.medium,
      FeedbackState.warning,
      StratumFeedbackAccent.strong,
    ),
  ]) {
    final primary = switch ((accent, kind)) {
      (StratumFeedbackAccent.strong, null) => StratumButtonStyle.filledBrand,
      (StratumFeedbackAccent.strong, _) => StratumButtonStyle.filled,
      _ => StratumButtonStyle.shaded,
    };
    // The button modes Figma pins on the strong accent: dark on a kind's
    // fill, except the no-kind primary and the warning secondary, which
    // follow the surface (the warning's light content).
    final (primaryMode, secondaryMode) = switch ((accent, kind)) {
      (StratumFeedbackAccent.strong, null) => (null, ThemeMode.dark),
      (StratumFeedbackAccent.strong, FeedbackState.warning) => (
        ThemeMode.dark,
        ThemeMode.light,
      ),
      (StratumFeedbackAccent.strong, _) => (ThemeMode.dark, ThemeMode.dark),
      _ => (null, null),
    };
    final buttonSize = switch (layout) {
      StratumToastLayout.card =>
        size == WidgetSize.large ? WidgetSize.medium : WidgetSize.small,
      StratumToastLayout.inline ||
      StratumToastLayout.compact => WidgetSize.small,
    };
    testWidgets('slot defaults: an unset primary and secondary button take the '
        '${layout.name} style, size, and mode of each kind and accent: '
        '${size.name} ${kind?.name ?? 'no kind'} ${accent.name} draws a '
        '${primary.name} primary and a ghost secondary at ${buttonSize.name}', (
      tester,
    ) async {
      await _pumpLook(
        tester,
        _notice(
          kind: kind,
          accent: accent,
          layout: layout,
          size: size,
          primaryButton: const StratumButton(label: _primary, onPressed: _noop),
          secondaryButton: const StratumButton(
            label: _secondary,
            onPressed: _noop,
          ),
        ),
        width: 600,
        themes: defaultThemeSet,
      );
      final drawn = {
        for (final label in [_primary, _secondary])
          label: _drawnBy(tester, label),
      };

      for (final (label, style, mode) in [
        (_primary, primary, primaryMode),
        (_secondary, StratumButtonStyle.ghost, secondaryMode),
      ]) {
        final reference = await _aloneDrawn(
          tester,
          StratumButton(
            label: label,
            style: style,
            size: buttonSize,
            themeMode: mode,
            onPressed: _noop,
          ),
          themes: defaultThemeSet,
        );
        expect(drawn[label], _sameLookAs(reference), reason: label);
      }
    });
  }

  for (final layout in StratumToastLayout.values) {
    testWidgets('slot defaults: a style, size, or mode the call sets wins: '
        '${layout.name}', (tester) async {
      Future<_Drawn> inNotice({
        StratumButtonStyle? style,
        WidgetSize? size,
        ThemeMode? mode,
      }) async {
        await _pumpLook(
          tester,
          _notice(
            kind: FeedbackState.info,
            layout: layout,
            primaryButton: StratumButton(
              label: _primary,
              style: style,
              size: size,
              themeMode: mode,
              onPressed: _noop,
            ),
          ),
          width: 600,
          themes: defaultThemeSet,
        );
        return _drawnBy(tester, _primary);
      }

      Future<_Drawn> alone(
        StratumButtonStyle style,
        WidgetSize size,
        ThemeMode? mode,
      ) => _aloneDrawn(
        tester,
        StratumButton(
          label: _primary,
          style: style,
          size: size,
          themeMode: mode,
          onPressed: _noop,
        ),
        themes: defaultThemeSet,
      );

      final defaultSize = layout == StratumToastLayout.card
          ? WidgetSize.medium
          : WidgetSize.small;
      const defaultStyle = StratumButtonStyle.shaded;

      final style = await inNotice(style: StratumButtonStyle.outline);
      final ownStyle = await alone(
        StratumButtonStyle.outline,
        defaultSize,
        null,
      );
      final defaultLook = await alone(defaultStyle, defaultSize, null);
      expect(style, _sameLookAs(ownStyle));
      expect(style, isNot(_sameLookAs(defaultLook)));

      final size = await inNotice(size: WidgetSize.large);
      final ownSize = await alone(defaultStyle, WidgetSize.large, null);
      expect(size, _sameLookAs(ownSize));
      expect(size, isNot(_sameLookAs(defaultLook)));

      final mode = await inNotice(mode: ThemeMode.dark);
      final ownMode = await alone(defaultStyle, defaultSize, ThemeMode.dark);
      expect(mode, _sameLookAs(ownMode));
      expect(mode, isNot(_sameLookAs(defaultLook)));
    });
  }

  for (final layout in StratumToastLayout.values) {
    for (final (name, inert) in const [
      ('no press handler', StratumButton(label: _primary)),
      (
        'set disabled',
        StratumButton(label: _primary, onPressed: _noop, disabled: true),
      ),
    ]) {
      testWidgets('keyboard and focus: Tab passes a button with $name and a '
          'disabled link: ${layout.name}', (tester) async {
        await tester.pumpWidget(
          keyboardHost(
            SizedBox(
              width: 600,
              child: StratumToastPlainLook(
                notice: _notice(
                  layout: layout,
                  primaryButton: inert,
                  secondaryButton: const StratumButton(
                    label: _secondary,
                    onPressed: _noop,
                  ),
                  link: const StratumLinkText(
                    text: _link,
                    onPressed: _noop,
                    disabled: true,
                  ),
                ),
              ),
            ),
          ),
        );

        expect(await tabStops(tester, 2), [_secondary, 'close']);
      });
    }
  }

  for (final (layout, size, button) in [
    (StratumToastLayout.card, WidgetSize.large, WidgetSize.medium),
    (StratumToastLayout.card, WidgetSize.medium, WidgetSize.small),
    (StratumToastLayout.inline, WidgetSize.large, WidgetSize.small),
    (StratumToastLayout.inline, WidgetSize.medium, WidgetSize.small),
  ]) {
    testWidgets('a ${size.name} ${layout.name} notice draws ${button.name} '
        'buttons', (tester) async {
      await _pumpLook(
        tester,
        _notice(
          layout: layout,
          size: size,
          primaryButton: const StratumButton(label: _primary, onPressed: _noop),
          secondaryButton: const StratumButton(
            label: _secondary,
            onPressed: _noop,
          ),
        ),
        width: 600,
      );

      for (final label in [_primary, _secondary]) {
        expect(
          FeedbackSlotScope.maybeOf(tester.element(_controlOf(label)))!
              .buttonSize,
          button,
          reason: label,
        );
      }
    });
  }

  // A pill draws no bar.
  for (final layout in const [
    StratumToastLayout.card,
    StratumToastLayout.inline,
  ]) {
    testWidgets('a medium ${layout.name} accent bar is clipped by the card '
        'corners: its inner edge curves with them, and it keeps to its own '
        'edge', (tester) async {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        _framed(
          RepaintBoundary(
            key: boundary,
            child: StratumToastPlainLook(
              notice: _notice(
                kind: FeedbackState.positive,
                accent: StratumFeedbackAccent.medium,
                layout: layout,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final pixels = await pixelsOf(tester, find.byKey(boundary));
      const bar = 4;
      final isInline = layout == StratumToastLayout.inline;
      // Maps an (along, across) point from the start-top corner: along the
      // bar's edge, and across into the card past the bar.
      Color at(int along, int across) => isInline
          ? _pixelAt(pixels, across, along)
          : _pixelAt(pixels, along, across);
      final accent = at((isInline ? pixels.height : pixels.width) ~/ 2, 1);
      bool isAccent(Color color) =>
          (color.r - accent.r).abs() < 0.2 &&
          (color.g - accent.g).abs() < 0.2 &&
          (color.b - accent.b).abs() < 0.2 &&
          color.a > 0.5;
      // Near the corner the inner edge bends past the bar's width.
      expect(
        isInline ? isAccent(at(3, bar)) : isAccent(at(6, bar + 1)),
        isTrue,
        reason: 'the inner edge curves',
      );
      // Past the corner it runs the bar's width from the edge.
      final middle = (isInline ? pixels.height : pixels.width) ~/ 2;
      expect(isAccent(at(middle, bar - 1)), isTrue);
      expect(isAccent(at(middle, bar + 1)), isFalse);
    });
  }

  testWidgets('a custom style border replaces the medium accent bar', (
    tester,
  ) async {
    final border = Border.all(color: const Color(0xFF123456), width: 2);
    await _pumpLook(
      tester,
      _notice(
        accent: StratumFeedbackAccent.medium,
        layout: StratumToastLayout.inline,
        customStyle: WidgetStyle(border: border),
      ),
    );
    expect(_surface(tester).border, border);
    expect(band(), findsNothing);
  });

  testWidgets('a medium inline accent bar sits at the start in RTL', (
    tester,
  ) async {
    await _pumpLook(
      tester,
      _notice(
        accent: StratumFeedbackAccent.medium,
        layout: StratumToastLayout.inline,
      ),
      direction: TextDirection.rtl,
    );
    final size = tester.getSize(find.byType(StratumToastPlainLook));
    const width = 4.0;
    final card = Offset.zero & size;
    final inner = paintCalls(tester, band(), #drawDRRect).last[1]! as RRect;
    expect(
      inner.outerRect,
      const EdgeInsets.only(right: width).deflateRect(card),
    );
  });

  testWidgets(
    'paints the pressed ghost button of a medium inline notice flat, with no '
    'page color pulled in past its edge',
    (tester) async {
      tester.view.physicalSize = const Size(800, 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: _framed(
            StratumToastPlainLook(
              notice: _notice(
                kind: FeedbackState.info,
                accent: StratumFeedbackAccent.strong,
                layout: StratumToastLayout.inline,
                size: WidgetSize.medium,
                primaryButton: const StratumButton(
                  label: _primary,
                  onPressed: _noop,
                ),
                secondaryButton: const StratumButton(
                  label: _secondary,
                  onPressed: _noop,
                ),
              ),
            ),
            width: 600,
          ),
        ),
      );
      await tester.pump();
      final ghost = tester.getRect(_controlOf(_secondary));
      // Inside the button's side padding: clear of its corners and label.
      final x = tester.getRect(find.text(_secondary)).left.round() - 2;
      final centerY = ghost.center.dy.round();
      final rest = await pixelsOf(tester, find.byKey(boundary));

      await tester.startGesture(ghost.center);
      await tester.pumpAndSettle();
      final pixels = await pixelsOf(tester, find.byKey(boundary));

      final center = _pixelAt(pixels, x, centerY);
      expect(
        center,
        isNot(isSameColorAs(_pixelAt(rest, x, centerY))),
        reason: 'the press fill shows',
      );
      for (var y = ghost.top.round(); y < ghost.bottom.round(); y++) {
        expect(
          _pixelAt(pixels, x, y),
          isSameColorAs(center, threshold: 2 / 255),
          reason: 'y $y',
        );
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('a strong warning keeps the light content colors in the dark '
      'theme', (tester) async {
    await tester.pumpWidget(
      _framed(
        StratumToastPlainLook(
          notice: _notice(
            kind: FeedbackState.warning,
            accent: StratumFeedbackAccent.strong,
          ),
        ),
        themes: defaultThemeSet,
        themeMode: ThemeMode.dark,
      ),
    );

    final light = defaultThemeSet.light.color;
    expect(
      _textColorOf(tester, _message),
      isSameColorAs(light.text.defaults.primary),
    );
    expect(_kindIcon(tester).color, isSameColorAs(light.icon.defaults.primary));
    expect(
      _surface(tester).backgroundColor,
      isSameColorAs(darkTheme.color.background.color.warning),
    );
  });

  for (final layout in StratumToastLayout.values) {
    testWidgets('a medium notice takes the medium metrics: ${layout.name}', (
      tester,
    ) async {
      await _pumpLook(
        tester,
        _notice(layout: layout, size: WidgetSize.medium, title: _title),
      );

      final theme = _themeOf(tester);
      final space = theme.space;
      final (padding, radius) = switch (layout) {
        StratumToastLayout.card => (
          EdgeInsets.fromLTRB(space.sm, space.sm, space.sm, space.md),
          theme.radius.md,
        ),
        StratumToastLayout.inline || StratumToastLayout.compact => (
          EdgeInsets.fromLTRB(space.sm, space.xs4, space.xs2, space.xs4),
          theme.radius.md,
        ),
      };
      final surface = _surface(tester);
      expect(surface.padding?.resolve(TextDirection.ltr), padding);
      expect(surface.borderRadius, BorderRadius.circular(radius));
      expect(surface.minWidth, 220);
      expect(_kindIcon(tester).size, 20);
      final message = tester.element(find.text(_message));
      final body = switch (layout) {
        StratumToastLayout.card => StratumTextStyle.paragraph.s14.regular,
        StratumToastLayout.inline ||
        StratumToastLayout.compact => StratumTextStyle.body.s14.regular,
      }.build(message);
      final drawn = tester.widget<Text>(find.text(_message)).style!;
      expect(drawn.fontSize, body.fontSize);
      expect(drawn.height, body.height);
      expect(
        tester.widget<Text>(find.text(_title)).style!.fontSize,
        StratumTextStyle.body.s14.semiBold.build(message).fontSize,
      );
    });
  }

  testWidgets('the look drawn alone never closes by itself and is never '
      'announced', (tester) async {
    final announced = _announceRecorder(tester);
    var closed = 0;
    await _pumpLook(tester, _notice(close: () => closed++));

    await tester.pump(const Duration(seconds: 30));
    expect(find.text(_message), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(closed, 0);

    await tester.tap(find.bySemanticsLabel(_closeLabel));
    await tester.pump();
    expect(closed, 1);
    expect(announced, isEmpty);
  });

  testWidgets('reduced motion: the look adds no animation of its own, so its '
      'size and place are settled after one frame', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _framed(
        StratumToastPlainLook(notice: _fullNotice()),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    final first = tester.getRect(find.byType(StratumToastPlainLook));

    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(StratumToastPlainLook)), first);
  });

  for (final (kind, glyph) in const [
    (FeedbackState.positive, PhosphorIconsFill.checkCircle),
    (FeedbackState.info, PhosphorIconsFill.info),
    (FeedbackState.warning, PhosphorIconsFill.warningDiamond),
    (FeedbackState.negative, PhosphorIconsFill.warning),
  ]) {
    testWidgets('color-only meaning: a ${kind.name} notice draws its own '
        'glyph under high contrast', (tester) async {
      await tester.pumpWidget(
        highContrastHost(
          SizedBox(
            width: 360,
            child: StratumToastPlainLook(notice: _notice(kind: kind)),
          ),
        ),
      );

      expect(find.byIcon(glyph), findsOneWidget);
    });
  }

  for (final (kind, glyph) in const [
    (FeedbackState.positive, PhosphorIconsFill.checkCircle),
    (FeedbackState.info, PhosphorIconsFill.info),
    (FeedbackState.warning, PhosphorIconsFill.warningDiamond),
    (FeedbackState.negative, PhosphorIconsFill.warning),
    (null, PhosphorIconsFill.info),
  ]) {
    testWidgets('a ${kind?.name ?? 'no-kind'} notice draws its kind icon at '
        'the fill weight, the close button stays regular', (tester) async {
      await _pumpLook(tester, _notice(kind: kind));

      expect(_kindIcon(tester).icon, glyph);
      expect(
        tester
            .widget<Icon>(
              find.descendant(
                of: find.byType(StratumModalCloseButton),
                matching: find.byType(Icon),
              ),
            )
            .icon,
        PhosphorIconsRegular.x,
      );
    });
  }

  for (final layout in StratumToastLayout.values) {
    for (final part in [_primary, _secondary, _link]) {
      testWidgets(
        "a look drawn alone runs a slot's callback, then the close it "
        'was handed: $part in the ${layout.name}',
        (tester) async {
          final pressed = <String>[];
          await _pumpLook(
            tester,
            _fullNotice(
              layout: layout,
              onPrimary: () => pressed.add(_primary),
              onSecondary: () => pressed.add(_secondary),
              onLink: () => pressed.add(_link),
              close: () => pressed.add('close'),
            ),
            width: 600,
          );

          await tester.tap(find.text(part));
          await tester.pump();

          expect(pressed, [part, 'close']);
        },
      );
    }
  }

  for (final layout in StratumToastLayout.values) {
    testWidgets('slot close: the close button runs no slot callback and '
        'closes the notice once: ${layout.name}', (tester) async {
      final pressed = <String>[];
      await _pumpLook(
        tester,
        _fullNotice(
          layout: layout,
          onPrimary: () => pressed.add(_primary),
          onSecondary: () => pressed.add(_secondary),
          onLink: () => pressed.add(_link),
          close: () => pressed.add('close'),
        ),
        width: 600,
      );

      await tester.tap(find.byType(StratumModalCloseButton));
      await tester.pump();

      expect(pressed, ['close']);
    });
  }

  testWidgets('a notice an app draws in its own look shows that look glyph and '
      'none of the package look glyphs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: StratumToastHost(
            builder: (context, notice) => const Icon(PhosphorIconsRegular.bell),
            child: child!,
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => context.showToast(message: 'Own look'),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.byIcon(PhosphorIconsRegular.bell), findsOneWidget);
    expect(find.byType(StratumModalCloseButton), findsNothing);
    expect(find.byIcon(PhosphorIconsFill.info), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  for (final (size, windowSize, fill) in const [
    (Size(1300, 800), 'desktop', Color(0xFF000000)),
    (Size(400, 800), 'mobile', Color(0xFFFFFFFF)),
  ]) {
    testWidgets('a solid notice whose customStyle sets a fill in an '
        '.at(desktop:) override paints and declares the $windowSize fill', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          (_) => StratumToastPlainLook(
            notice: _notice(
              placement: const StratumToastPlacement.solid(
                StratumToastEdge.bottom,
              ),
              customStyle: const WidgetStyle(backgroundColor: Color(0xFFFFFFFF))
                  .at(
                    desktop: const WidgetStyle(
                      backgroundColor: Color(0xFF000000),
                    ),
                  ),
            ),
          ),
        ),
      );

      final surface = _surface(tester);
      expect(surface.backgroundColor, fill);
      expect(surface.hasWindowOverrides, isFalse);
      expect(
        tester
            .widget<SystemBarFill>(
              find.descendant(
                of: find.byType(StratumToastPlainLook),
                matching: find.byType(SystemBarFill),
              ),
            )
            .color,
        fill,
      );
    });
  }

  for (final layout in StratumToastLayout.values) {
    testWidgets('intrinsic height: the ${layout.name} look inside an '
        'IntrinsicHeight row lays out at its own height', (tester) async {
      const barWidth = 8.0;
      final look = StratumToastPlainLook(
        notice: _fullNotice(
          layout: layout,
          message: 'Could not save ${'more ' * 10}',
        ),
      );
      await _pumpLook(tester, look.notice, width: 382);
      final alone = tester.getSize(find.byType(StratumToastPlainLook)).height;

      await tester.pumpWidget(
        _app(
          (_) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 390,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(width: barWidth),
                    Expanded(child: look),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StratumToastPlainLook)).height, alone);
    });

    for (final width in [40.0, 200.0, 390.0]) {
      testWidgets('dry layout: the ${layout.name} look at ${width}dp sizes the '
          'same in dry and real layout', (tester) async {
        await _pumpLook(
          tester,
          _fullNotice(
            layout: layout,
            message: 'Could not save ${'more ' * 10}',
          ),
          width: width,
        );

        expect(tester.takeException(), isNull);
        final look = tester.renderObject<RenderBox>(
          find.byType(StratumToastPlainLook),
        );
        expect(look.getDryLayout(look.constraints), look.size);
      });
    }
  }

  Finder kindGlyph() => find.byIcon(PhosphorIconsFill.warning);

  for (final (size, stacks) in [
    (WidgetSize.large, true),
    (WidgetSize.medium, false),
  ]) {
    testWidgets('a ${size.name} card 320 wide puts its icon '
        '${stacks ? 'above' : 'beside'} the text', (tester) async {
      await _pumpLook(tester, _notice(size: size, title: _title), width: 320);

      final icon = tester.getRect(kindGlyph());
      final title = tester.getRect(find.text(_title));
      if (stacks) {
        expect(title.top, icon.bottom + 16);
        expect(title.left, icon.left);
      } else {
        expect(title.left, icon.right + 8);
        expect(title.top, lessThan(icon.bottom));
      }
    });
  }

  for (final (size, least, gap) in const [
    (WidgetSize.large, 200.0, 16.0),
    (WidgetSize.medium, 180.0, 8.0),
  ]) {
    testWidgets('a ${size.name} card keeps its icon beside a text column of '
        '${least.toInt()} and no narrower', (tester) async {
      final notice = _notice(size: size, title: _title, showCloseable: false);
      await _pumpLook(tester, notice);
      final space = _themeOf(tester).space;
      final padding = size == WidgetSize.large ? space.lg : space.sm;
      final iconSize = tester.getSize(kindGlyph()).width;
      final width = 2 * padding + iconSize + gap + least;

      await _pumpLook(tester, notice, width: width);
      expect(
        tester.getTopLeft(find.text(_title)).dx,
        tester.getRect(kindGlyph()).right + gap,
      );

      await _pumpLook(tester, notice, width: width - 1);
      expect(
        tester.getTopLeft(find.text(_title)).dy,
        tester.getRect(kindGlyph()).bottom + gap,
      );
    });
  }

  testWidgets('a narrow card with no icon starts its text at the top start of '
      'the content', (tester) async {
    await _pumpLook(
      tester,
      _notice(title: _title, showIcon: false),
      width: 320,
    );

    expect(tester.getTopLeft(find.text(_title)), _contentRect(tester).topLeft);
  });

  testWidgets('a narrow card puts its icon at the start above the text in '
      'RTL', (tester) async {
    await _pumpLook(
      tester,
      _notice(title: _title),
      width: 320,
      direction: TextDirection.rtl,
    );

    final icon = tester.getRect(kindGlyph());
    expect(icon.right, _contentRect(tester).right);
    expect(tester.getRect(find.text(_title)).top, icon.bottom + 16);
  });

  testWidgets('keyboard and focus: a focused button keeps its focus and state '
      'while the icon moves above the text and back', (tester) async {
    await _pumpLook(tester, _fullNotice(), width: 400);
    Focus.of(tester.element(find.text(_primary))).requestFocus();
    await tester.pump();
    final focused = tester.binding.focusManager.primaryFocus;
    final button = tester.element(find.widgetWithText(StratumButton, _primary));

    for (final width in [320.0, 400.0]) {
      await _pumpLook(tester, _fullNotice(), width: width);

      expect(tester.binding.focusManager.primaryFocus, same(focused));
      expect(
        tester.element(find.widgetWithText(StratumButton, _primary)),
        same(button),
      );
    }
  });

  for (final (layout, size, kind) in [
    (StratumToastLayout.card, WidgetSize.medium, null),
    (StratumToastLayout.card, WidgetSize.medium, FeedbackState.info),
    (StratumToastLayout.card, WidgetSize.large, null),
    (StratumToastLayout.inline, WidgetSize.medium, null),
  ]) {
    testWidgets('a strong ${size.name} ${layout.name} notice of '
        '${kind?.name ?? 'no kind'} draws the ring', (tester) async {
      await _pumpLook(
        tester,
        _notice(
          kind: kind,
          accent: StratumFeedbackAccent.strong,
          layout: layout,
          size: size,
        ),
      );

      expect(_surface(tester).border, _strongRing(_themeOf(tester)));
    });
  }

  testWidgets('contrast: the buttons, link, and close button of a strong '
      'notice with no kind read on its light surface in the dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      _framed(
        StratumToastPlainLook(
          notice: _notice(
            kind: null,
            accent: StratumFeedbackAccent.strong,
            primaryButton: const StratumButton(
              label: _primary,
              onPressed: _noop,
            ),
            secondaryButton: const StratumButton(
              label: _secondary,
              onPressed: _noop,
            ),
            link: const StratumLinkText(
              text: _link,
              onPressed: _noop,
              isExternal: false,
            ),
          ),
        ),
        themes: defaultThemeSet,
        themeMode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();

    final page = darkTheme.color.background.defaults.normal;
    final surface = _surface(tester).backgroundColor!;
    final primary = _drawnBy(tester, _primary);
    for (final label in [_secondary, _link]) {
      expect(
        _contrastOn(page, surface, _textColorOf(tester, label)),
        greaterThanOrEqualTo(4.5),
        reason: label,
      );
    }
    final close = tester.widget<StratumModalCloseButton>(
      find.byType(StratumModalCloseButton),
    );
    expect(
      _contrastOn(page, surface, close.customStyle!.foreground!),
      greaterThanOrEqualTo(3),
    );
    // Its hover, press, and focus layers must be the light surface's too.
    expect(close.themeMode, ThemeMode.light);
    final reference = await _aloneDrawn(
      tester,
      const StratumButton(
        label: _primary,
        style: StratumButtonStyle.filledBrand,
        size: WidgetSize.medium,
        themeMode: ThemeMode.light,
        onPressed: _noop,
      ),
      themes: defaultThemeSet,
    );
    expect(primary, _sameLookAs(reference));
  });

  testWidgets('drawn alone in an unbounded width, it reports a layout error, '
      'as its doc says', (tester) async {
    // One bad constraint cascades into later layout errors; the first one
    // names the cause.
    final reported = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) =>
        reported.add(details.exceptionAsString());
    addTearDown(() => FlutterError.onError = previous);

    await tester.pumpWidget(
      _app((_) => Row(children: [StratumToastPlainLook(notice: _notice())])),
    );

    expect(reported, isNotEmpty);
    expect(reported.first, contains('BoxConstraints forces an infinite'));
  });

  for (final layout in StratumToastLayout.values) {
    for (final size in const [WidgetSize.large, WidgetSize.medium]) {
      testWidgets('a busy notice draws a spinner at the icon size in the icon '
          'color: ${layout.name} ${size.name}', (tester) async {
        for (final kind in [null, ...FeedbackState.values]) {
          for (final accent in StratumFeedbackAccent.values) {
            final reason = '${kind?.name ?? 'no kind'} ${accent.name}';
            await _pumpLook(
              tester,
              _notice(kind: kind, accent: accent, layout: layout, size: size),
            );
            final glyph = _kindIcon(tester);
            final glyphSize = tester.getSize(find.byIcon(glyph.icon!));

            await _pumpLook(
              tester,
              _notice(
                kind: kind,
                accent: accent,
                layout: layout,
                size: size,
                isBusy: true,
              ),
            );

            final spinner = find.byType(StratumSpinnerIndeterminate);
            expect(spinner, findsOneWidget, reason: reason);
            expect(tester.getSize(spinner), glyphSize, reason: reason);
            expect(
              _arc(tester).valueColor!.value,
              isSameColorAs(glyph.color!),
              reason: reason,
            );
            expect(find.byIcon(glyph.icon!), findsNothing, reason: reason);
          }
        }
      });
    }

    testWidgets('a busy notice draws the spinner in place of the developer '
        'icon: ${layout.name}', (tester) async {
      await _pumpLook(
        tester,
        _notice(layout: layout, icon: const Icon(_heart), isBusy: true),
      );

      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
      expect(find.byIcon(_heart), findsNothing);
    });

    testWidgets('a busy notice with show icon off draws no spinner: '
        '${layout.name}', (tester) async {
      await _pumpLook(
        tester,
        _notice(layout: layout, showIcon: false, isBusy: true),
      );

      expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
    });

    testWidgets('screen reader: a busy notice reads the loading label after '
        'the kind name: ${layout.name}', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (kind, locale, label) in const [
        (FeedbackState.negative, Locale('en'), '$_kindLabel, Loading'),
        (null, Locale('en'), 'Loading'),
        (FeedbackState.negative, Locale('th'), '$_kindLabel, กำลังโหลด'),
        (null, Locale('th'), 'กำลังโหลด'),
      ]) {
        await _pumpLook(
          tester,
          _notice(kind: kind, layout: layout, isBusy: true),
          locale: locale,
        );

        expect(
          tester.getSemantics(find.byType(StratumSpinnerIndeterminate)).label,
          label,
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: a busy notice with show icon off still reads '
        'the loading label: ${layout.name}', (tester) async {
      final handle = tester.ensureSemantics();
      for (final kind in [FeedbackState.negative, null]) {
        for (final title in [_title, null]) {
          await _pumpLook(
            tester,
            _notice(
              kind: kind,
              layout: layout,
              title: title,
              showIcon: false,
              isBusy: true,
            ),
          );

          final labels = _readingOrderLabels(tester);
          final spoken = kind == null ? 'Loading' : '$_kindLabel, Loading';
          expect(labels.first, startsWith(spoken));
          expect(labels.first, contains(title ?? _message));
          expect('Loading'.allMatches(labels.join(' ')), hasLength(1));
        }
      }
      handle.dispose();
    });

    testWidgets('a busy notice draws its close button with show closeable '
        'off: ${layout.name}', (tester) async {
      await _pumpLook(
        tester,
        _notice(layout: layout, showCloseable: false, isBusy: true),
      );
      expect(find.byType(StratumModalCloseButton), findsOneWidget);

      await _pumpLook(tester, _notice(layout: layout, showCloseable: false));
      expect(find.byType(StratumModalCloseButton), findsNothing);
    });
  }

  for (final layout in StratumToastLayout.values) {
    testWidgets('contrast in every theme: the spinner holds 3:1 on the notice '
        'fill: ${layout.name}', (tester) async {
      var checkedGaps = 0;
      for (final (name, mode, highContrast) in const [
        ('light', ThemeMode.light, StratumHighContrastMode.system),
        ('dark', ThemeMode.dark, StratumHighContrastMode.system),
        ('highContrastLight', ThemeMode.light, StratumHighContrastMode.on),
        ('highContrastDark', ThemeMode.dark, StratumHighContrastMode.on),
      ]) {
        for (final kind in [null, ...FeedbackState.values]) {
          for (final accent in StratumFeedbackAccent.values) {
            // The whole theme set, so a look that reads the light theme's
            // colors under a dark one gets them.
            await tester.pumpWidget(
              StratumThemeApplication(
                themes: defaultThemeSet,
                themeMode: mode,
                highContrast: highContrast,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Align(
                    child: SizedBox(
                      width: 360,
                      child: StratumToastPlainLook(
                        notice: _notice(
                          layout: layout,
                          kind: kind,
                          accent: accent,
                          isBusy: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump(const Duration(seconds: 1));
            final ratio = _contrastOn(
              _themeOf(tester).color.background.defaults.normal,
              _surface(tester).backgroundColor!,
              _arc(tester).valueColor!.value!,
            );

            final isGap =
                _spinnerFigmaContrastGaps[name]?.contains((kind, accent)) ??
                false;
            if (isGap) checkedGaps++;
            expect(
              ratio,
              isGap ? lessThan(3) : greaterThanOrEqualTo(3),
              reason: '$name: ${kind?.name ?? 'no kind'} ${accent.name}',
            );
          }
        }
      }
      expect(
        checkedGaps,
        _spinnerFigmaContrastGaps.values.expand((pairs) => pairs).length,
        reason: 'every listed gap names a bundled theme and a pair',
      );
    });
  }

  for (final layout in StratumToastLayout.values) {
    for (final byPlatform in const [false, true]) {
      final source = byPlatform ? 'platform' : 'app';

      testWidgets('reduced motion: a busy notice holds a still arc and its '
          'message under the $source setting: ${layout.name}', (tester) async {
        if (byPlatform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await _pumpLook(
          tester,
          _notice(layout: layout, isBusy: true),
          disableAnimations: !byPlatform,
        );

        expect(_arc(tester).value, isNotNull);
        expect(find.text(_message), findsOneWidget);
        expect(tester.binding.hasScheduledFrame, isFalse);
      });
    }

    testWidgets('color-only meaning: a busy notice draws an arc, not its kind '
        'glyph, under high contrast: ${layout.name}', (tester) async {
      for (final (kind, glyph) in const [
        (FeedbackState.positive, PhosphorIconsFill.checkCircle),
        (null, PhosphorIconsFill.info),
      ]) {
        await tester.pumpWidget(
          highContrastHost(
            SizedBox(
              width: 360,
              child: StratumToastPlainLook(
                notice: _notice(kind: kind, layout: layout, isBusy: true),
              ),
            ),
          ),
        );

        expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
        expect(find.byIcon(glyph), findsNothing);
      }
    });
  }

  Finder look() => find.byType(StratumToastPlainLook);

  /// [notice] under a loose width of at most [width].
  Future<void> pumpHugged(
    WidgetTester tester,
    StratumToastNotice notice, {
    double width = 400,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    StratumThemeSet? themes,
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _framed(
        Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: StratumToastPlainLook(notice: notice),
        ),
        width: width,
        scale: scale,
        direction: direction,
        themes: themes,
      ),
    );
    await tester.pump();
  }

  StratumToastNotice pill({
    FeedbackState? kind = FeedbackState.positive,
    StratumFeedbackAccent accent = StratumFeedbackAccent.light,
    WidgetSize size = WidgetSize.medium,
    String message = 'Copied',
    bool showIcon = true,
    bool showCloseable = true,
    bool isBusy = false,
    StratumToastPlacement placement = _float,
  }) => _notice(
    layout: StratumToastLayout.compact,
    kind: kind,
    accent: accent,
    size: size,
    message: message,
    showIcon: showIcon,
    showCloseable: showCloseable,
    isBusy: isBusy,
    placement: placement,
  );

  double cornerOf(WidgetTester tester) =>
      _surface(tester).borderRadius!.resolve(TextDirection.ltr).topLeft.x;

  for (final (size, iconSize, height) in const [
    (WidgetSize.medium, 20.0, 40.0),
    (WidgetSize.large, 24.0, 48.0),
  ]) {
    testWidgets('a compact notice is as wide as its icon and message: '
        '${size.name}', (tester) async {
      await pumpHugged(tester, pill(size: size));

      final space = _themeOf(tester).space;
      final side = size == WidgetSize.medium ? space.xs4 : space.xs2;
      final message = tester.getSize(find.text('Copied')).width;
      expect(
        tester.getSize(look()).width,
        closeTo(
          space.sm + iconSize + space.xs4 + side + message + side + space.sm,
          1,
        ),
      );
      expect(tester.getSize(look()).height, height);
      expect(find.byType(StratumModalCloseButton), findsNothing);
    });
  }

  for (final kind in [null, ...FeedbackState.values]) {
    for (final accent in const [
      StratumFeedbackAccent.light,
      StratumFeedbackAccent.strong,
    ]) {
      testWidgets('a compact notice draws the fill, border, text, and icon '
          'tokens of Figma: ${kind?.name ?? 'no kind'} ${accent.name}', (
        tester,
      ) async {
        await pumpHugged(tester, pill(kind: kind, accent: accent));

        final theme = _themeOf(tester);
        final colors = _figmaColors(theme, kind, accent);
        final surface = _surface(tester);
        expect(surface.backgroundColor, isSameColorAs(colors.fill));
        expect(_textColorOf(tester, 'Copied'), isSameColorAs(colors.text));
        expect(_kindIcon(tester).color, isSameColorAs(colors.icon));
        expect(surface.dropShadow, theme.shadow.level4);
        expect(
          surface.border,
          accent == StratumFeedbackAccent.strong
              ? _strongRing(theme)
              : _figmaCardBorder(theme, kind, accent),
        );
        final hasShadow =
            accent == StratumFeedbackAccent.strong &&
            kind != null &&
            kind != FeedbackState.warning;
        final shadows = hasShadow ? theme.shadow.text : <Shadow>[];
        expect(
          tester.widget<Text>(find.text('Copied')).style!.shadows ?? [],
          shadows,
        );
        expect(
          IconTheme.of(tester.element(find.byIcon(_kindIcon(tester).icon!)))
                  .shadows ??
              [],
          shadows,
        );
      });
    }
  }

  for (final (height, drawn) in const [(80.0, 80.0), (20.0, 40.0)]) {
    testWidgets('the ends of a compact notice with its own height of $height '
        'are half circles', (tester) async {
      await pumpHugged(
        tester,
        _notice(
          layout: StratumToastLayout.compact,
          size: WidgetSize.medium,
          customStyle: WidgetStyle(height: height),
        ),
      );

      expect(tester.getSize(look()).height, drawn);
      expect(cornerOf(tester), drawn / 2);
    });
  }

  testWidgets('the ends of a compact notice drawn alone follow the padding of '
      'its style, and an explicit radius wins', (tester) async {
    const padding = EdgeInsets.all(16);
    await pumpHugged(
      tester,
      _notice(
        layout: StratumToastLayout.compact,
        customStyle: const WidgetStyle(padding: padding),
      ),
    );
    expect(cornerOf(tester), closeTo(tester.getSize(look()).height / 2, 0.5));

    await pumpHugged(
      tester,
      _notice(
        layout: StratumToastLayout.compact,
        customStyle: WidgetStyle(
          padding: padding,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
    expect(cornerOf(tester), 3);
  });

  testWidgets('a compact notice with show icon off keeps its text centered', (
    tester,
  ) async {
    await pumpHugged(tester, pill(showIcon: false));

    final box = tester.getRect(look());
    final text = tester.getRect(find.text('Copied'));
    expect(text.left - box.left, closeTo(box.right - text.right, 0.5));
  });

  testWidgets('a compact notice draws the medium accent as the light one', (
    tester,
  ) async {
    await pumpHugged(tester, pill());
    final light = _surface(tester);
    await pumpHugged(tester, pill(accent: StratumFeedbackAccent.medium));

    expect(_surface(tester).border, light.border);
    expect(_surface(tester).backgroundColor, light.backgroundColor);
    expect(_surface(tester).padding, light.padding);
    expect(band(), findsNothing);
  });

  for (final size in const [WidgetSize.medium, WidgetSize.large]) {
    for (final isBusy in [false, true]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets(
          'the ends of a one-line compact notice are half circles: '
          '${size.name} ${isBusy ? 'busy' : 'idle'} at text scale $scale',
          (tester) async {
            await pumpHugged(
              tester,
              pill(size: size, isBusy: isBusy),
              scale: scale,
            );

            expect(
              cornerOf(tester),
              closeTo(tester.getSize(look()).height / 2, 0.5),
            );
          },
          variant: const TargetPlatformVariant({
            TargetPlatform.macOS,
            TargetPlatform.iOS,
            TargetPlatform.android,
          }),
        );
      }
    }
  }

  for (final scale in const [1.0, 2.0]) {
    testWidgets('text scale: a compact message that does not fit wraps and '
        'keeps its corners: $scale', (tester) async {
      await pumpHugged(tester, pill(), width: 320, scale: scale);
      final oneLine = cornerOf(tester);
      final line = tester.getSize(find.text('Copied')).height;

      final long = 'ก' * 200;
      await pumpHugged(tester, pill(message: long), width: 320, scale: scale);

      expect(tester.takeException(), isNull);
      final box = tester.getRect(look());
      final text = tester.getRect(find.text(long));
      expect(box.width, 320);
      expect(box.expandToInclude(text), box);
      expect(text.height, greaterThan(line * 1.5));
      expect(cornerOf(tester), oneLine);
    });
  }

  for (final (part, title, primary, secondary, link) in const [
    ('title', _title, null, null, null),
    (
      'primary button',
      null,
      StratumButton(label: _primary, onPressed: _noop),
      null,
      null,
    ),
    (
      'secondary button',
      null,
      null,
      StratumButton(label: _secondary, onPressed: _noop),
      null,
    ),
    ('link', null, null, null, StratumLinkText(text: _link, onPressed: _noop)),
    (
      'button with no handler',
      null,
      StratumButton(label: _primary),
      null,
      null,
    ),
  ]) {
    for (final accent in const [
      StratumFeedbackAccent.light,
      StratumFeedbackAccent.medium,
    ]) {
      testWidgets('a compact notice with a $part draws the inline row: '
          '${accent.name}', (tester) async {
        Future<(Size, WidgetStyle, List<Rect>, int)> drawn(
          StratumToastLayout layout,
        ) async {
          await pumpHugged(
            tester,
            _notice(
              layout: layout,
              accent: accent,
              title: title,
              primaryButton: primary,
              secondaryButton: secondary,
              link: link,
            ),
          );
          return (
            tester.getSize(look()),
            _surface(tester),
            [
              for (final element
                  in find
                      .descendant(of: look(), matching: find.byType(Text))
                      .evaluate())
                tester.getRect(find.byWidget(element.widget)),
              tester.getRect(find.byType(StratumModalCloseButton)),
            ],
            band().evaluate().length,
          );
        }

        final row = await drawn(StratumToastLayout.inline);
        final compact = await drawn(StratumToastLayout.compact);

        expect(compact.$1, row.$1);
        expect(compact.$2.backgroundColor, row.$2.backgroundColor);
        expect(compact.$2.borderRadius, row.$2.borderRadius);
        expect(compact.$2.padding, row.$2.padding);
        expect(compact.$3, row.$3);
        expect(compact.$4, row.$4);
      });
    }
  }

  for (final edge in StratumToastEdge.values) {
    testWidgets('a compact notice at a screen edge draws the inline row: '
        '${edge.name}', (tester) async {
      await pumpHugged(
        tester,
        pill(placement: StratumToastPlacement.solid(edge)),
      );

      expect(tester.getSize(look()).width, 400);
      expect(_surface(tester).borderRadius, BorderRadius.zero);
      expect(find.byType(StratumModalCloseButton), findsOneWidget);
    });
  }

  testWidgets('a busy compact notice draws the spinner and a close button', (
    tester,
  ) async {
    await pumpHugged(tester, pill(showCloseable: false, isBusy: true));

    final spinner = find.byType(StratumSpinnerIndeterminate);
    expect(tester.getSize(spinner), const Size.square(20));
    expect(
      _arc(tester).valueColor!.value,
      isSameColorAs(_themeOf(tester).color.icon.color.positive),
    );
    expect(find.byType(StratumModalCloseButton), findsOneWidget);
  });

  testWidgets('right to left: a compact notice mirrors its icon and close '
      'button', (tester) async {
    await pumpHugged(tester, pill(isBusy: true), direction: TextDirection.rtl);

    final text = tester.getRect(find.text('Copied'));
    expect(
      tester.getRect(find.byType(StratumSpinnerIndeterminate)).left,
      greaterThan(text.right),
    );
    expect(
      tester.getRect(find.byType(StratumModalCloseButton)).right,
      lessThan(text.left),
    );
  });

  testWidgets('contrast in every theme: the text of a compact notice passes '
      'in every bundled theme', (tester) async {
    await expectContrastInBundledThemes(
      tester,
      variants: [
        for (final kind in [null, ...FeedbackState.values])
          for (final accent in StratumFeedbackAccent.values) (kind, accent),
      ],
      build: (variant) => SizedBox(
        width: 360,
        child: Align(
          child: StratumToastPlainLook(
            notice: pill(kind: variant.$1, accent: variant.$2),
          ),
        ),
      ),
      figmaGaps: _toastFigmaContrastGaps,
      texts: find.text('Copied'),
    );
  });
}
