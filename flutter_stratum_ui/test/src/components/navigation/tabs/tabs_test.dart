import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_close_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_part.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_trailing_flow.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_indicator.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';
import '../../common/fakes/semantics_probes.dart';

const List<WidgetSize> _steps = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
];

/// The style and step pairs of a horizontal tab whose height or padding
/// differ: shaded draws what outline does, and an outline tab at medium draws
/// the padding of small.
const List<(StratumTabsStyle, WidgetSize)> _drawnLooks = [
  (StratumTabsStyle.filled, WidgetSize.small),
  (StratumTabsStyle.filled, WidgetSize.medium),
  (StratumTabsStyle.filled, WidgetSize.large),
  (StratumTabsStyle.underline, WidgetSize.small),
  (StratumTabsStyle.underline, WidgetSize.medium),
  (StratumTabsStyle.underline, WidgetSize.large),
  (StratumTabsStyle.outline, WidgetSize.small),
  (StratumTabsStyle.outline, WidgetSize.large),
];

Widget _tabs(
  int count, {
  int selectedIndex = 0,
  StratumTabsStyle style = StratumTabsStyle.filled,
  WidgetSize? size,
  StratumTabsDirection direction = StratumTabsDirection.horizontal,
  double? customHeight,
  StratumTabsMetrics? metrics,
  bool closable = false,
  Widget? badge,
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  StratumTabs(
    items: [
      for (var i = 0; i < count; i++)
        StratumTabItem(label: 'Tab $i', closable: closable, badge: badge),
    ],
    selectedIndex: selectedIndex,
    style: style,
    size: size,
    direction: direction,
    customHeight: customHeight,
    metrics: metrics,
  ),
  theme: theme,
  textDirection: textDirection,
);

Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

StratumTheme _tokens(WidgetTester tester) =>
    StratumTheme.of(tester.element(find.byType(StratumTabs)));

WidgetStyle _styleOf(WidgetTester tester, Finder part) => tester
    .widget<ContainerLayout>(
      find.descendant(of: part, matching: find.byType(ContainerLayout)).first,
    )
    .style!;

/// The style of the face a tab paints, the second box under the part: the
/// first is the tap surface's.
WidgetStyle _faceStyleOf(WidgetTester tester, Finder part) => tester
    .widget<ContainerLayout>(
      find.descendant(of: part, matching: find.byType(ContainerLayout)).at(1),
    )
    .style!;

Finder get _parts => find.byType(TabPart);

/// The border the box of [part] paints this frame, or null while it paints
/// none.
BoxBorder? _paintedBorder(WidgetTester tester, Finder part) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _faceOf(part), matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<BoxDecoration>()
    .firstOrNull
    ?.border;

/// The box a tab paints, which the tap size's padding leaves alone.
Finder _faceOf(Finder part) =>
    find.descendant(of: part, matching: find.byType(TabPainted));

/// The size of the box a tab paints.
Size _paintedSize(WidgetTester tester, Finder part) =>
    tester.getSize(_faceOf(part));

/// The rect of the box a tab paints.
Rect _paintedRect(WidgetTester tester, Finder part) =>
    tester.getRect(_faceOf(part));

/// What the bar paints under its tabs, or null for none.
BoxDecoration? _trackDecoration(WidgetTester tester) =>
    tester.widget<TabsTrack>(find.byType(TabsTrack)).decoration;

/// The box the bar paints its fill or hairline in, in global coordinates.
Rect _trackRect(WidgetTester tester) {
  final box = tester.renderObject<RenderTabsTrack>(find.byType(TabsTrack));
  return MatrixUtils.transformRect(box.getTransformTo(null), box.trackRect);
}

/// The height of one tab at each step of each style.
double _height(StratumTabsStyle style, WidgetSize step) => switch (style) {
  StratumTabsStyle.filled => switch (step) {
    WidgetSize.small => 24,
    WidgetSize.medium => 32,
    _ => 40,
  },
  _ => switch (step) {
    WidgetSize.small => 32,
    WidgetSize.medium => 40,
    _ => 48,
  },
};

/// The tab padding of each step of each style.
EdgeInsetsDirectional _padding(
  StratumTheme theme,
  StratumTabsStyle style,
  WidgetSize step,
) {
  final (vertical, horizontal) = switch ((style, step)) {
    (StratumTabsStyle.underline, WidgetSize.large) => (
      theme.space.sm,
      theme.space.xs3,
    ),
    (StratumTabsStyle.underline, _) => (theme.space.xs2, theme.space.xs3),
    (StratumTabsStyle.filled, WidgetSize.large) => (
      theme.space.xs2,
      theme.space.md,
    ),
    (StratumTabsStyle.filled, _) => (theme.space.xs4, theme.space.xs2),
    (_, WidgetSize.large) => (theme.space.sm, theme.space.md),
    (_, _) => (theme.space.xs2, theme.space.xs),
  };
  return EdgeInsetsDirectional.symmetric(
    vertical: vertical,
    horizontal: horizontal,
  );
}

double _fontSize(WidgetTester tester, WidgetSize step) => switch (step) {
  WidgetSize.small => StratumTextStyle.body.s12,
  WidgetSize.medium => StratumTextStyle.body.s14,
  _ => StratumTextStyle.body.s16,
}.build(tester.element(find.byType(StratumTabs))).fontSize!;

/// The corner radius of one tab at [step] in an OUTLINE bar.
double _outlineRadius(StratumTheme theme, WidgetSize step) =>
    step == WidgetSize.small ? theme.radius.sm : theme.radius.md;

/// A bar that drops a closed item and takes the selected index it is given,
/// as a Developer's list does, logging every callback in [events].
class _ClosableBar extends StatefulWidget {
  const new({
    required this.events,
    this.count = 3,
    this.selected = 0,
    this.closeButtonLabel,
    this.size,
    this.style = StratumTabsStyle.filled,
  });

  final WidgetSize? size;
  final StratumTabsStyle style;
  final List<String> events;
  final int count;
  final int selected;
  final String? closeButtonLabel;

  @override
  State<_ClosableBar> createState() => _ClosableBarState();
}

class _ClosableBarState extends State<_ClosableBar> {
  late List<String> labels = [for (var i = 0; i < widget.count; i++) 'Tab $i'];
  late int selected = widget.selected;

  @override
  Widget build(BuildContext context) => StratumTabs(
    items: [
      for (final label in labels) StratumTabItem(label: label, closable: true),
    ],
    selectedIndex: selected,
    size: widget.size,
    style: widget.style,
    closeButtonLabel: widget.closeButtonLabel,
    onSelected: (index) => setState(() {
      widget.events.add('selected $index');
      selected = index;
    }),
    onClose: (index) {
      widget.events.add('close $index');
      setState(() => labels = [...labels]..removeAt(index));
    },
  );
}

Finder _closeButton(int tab) =>
    find.descendant(of: _parts.at(tab), matching: find.byType(TabCloseButton));

/// The glyph inside a close button, whose nearest semantics node is the
/// button's own.
Finder _closeGlyph(int tab) => find.descendant(
  of: _closeButton(tab),
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is CloseGlyphPainter,
  ),
);

/// Whether the bar holds primary focus.
bool _barHasFocus() {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused != null &&
      focused.findAncestorWidgetOfExactType<StratumTabs>() != null;
}

/// The index of the tab drawn selected.
int _selectedTabIndex(WidgetTester tester) => tester
    .widgetList<TabPart>(_parts)
    .toList()
    .indexWhere((part) => part.selected);

/// The weight of the label [text] in the tab bar.
FontWeight? _labelWeight(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.fontWeight;

void main() {
  labelMergesIntoParentTest(
    subject: 'a tab',
    label: 'Tab',
    part: TabPart(
      label: 'Tab',
      step: WidgetSize.medium,
      tabsStyle: StratumTabsStyle.underline,
      metrics: StratumTabsMetrics.of(
        WidgetSize.medium,
        StratumTabsStyle.underline,
        StratumTabIconPosition.start,
      ),
      index: 0,
      count: 3,
      positionLabel: 'tab 1 of 3',
    ),
  );

  fillMotionTests(
    subject: 'an unselected tab',
    build: (theme) => themedHost(
      const StratumTabs(
        items: [
          StratumTabItem(label: 'Tab 0'),
          StratumTabItem(label: 'Tab 1'),
          StratumTabItem(label: 'Tab 2'),
        ],
        selectedIndex: 0,
        style: StratumTabsStyle.underline,
      ),
      theme: theme,
    ),
    part: _parts.at(1),
    hoverFill: (tester) =>
        StratumTheme.of(tester.element(_parts.first)).color.state.hoverLight,
  );

  fillMotionTests(
    subject: 'the selected tab',
    build: (theme) => themedHost(
      const StratumTabs(
        items: [
          StratumTabItem(label: 'Tab 0'),
          StratumTabItem(label: 'Tab 1'),
          StratumTabItem(label: 'Tab 2'),
        ],
        selectedIndex: 0,
        style: StratumTabsStyle.underline,
      ),
      theme: theme,
    ),
    part: _parts.at(0),
    hoverFill: (tester) =>
        StratumTheme.of(tester.element(_parts.first)).color.state.hoverLight,
  );

  _tabCountAndSelection();
  _stylesAtEachSize();
  _trackAndGap();
  _selectedTab();
  _tabStates();
  _closeAndBadge();
  _outlineCorners();
  _sizing();
  _itemIcons();
  _accessibilityGate();
  _iconTopTabs();
  _iconTopTabParts();
  _tapTargets();
  _barWidth();
  _customWidth();
  _trackAlongTheBar();
  _selectionAndClose();
  _overflowAndSlide();
  _pressFill();
  _keyboard();
  _focusReveal();
  _announcements();
  _iconOnlyTabs();
  _verticalBarLook();
  _verticalIconBarLook();
  _outlineCornersEitherAxis();
  _finalFixes();

  for (final direction in StratumTabsDirection.values) {
    testWidgets('a ${direction.name} tab bar that scrolls draws no scrollbar '
        'on desktop', (tester) async {
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: defaultTargetPlatform),
          child: _tabs(30, direction: direction),
        ),
      );
      await tester.pumpAndSettle();

      final view = tester.state<ScrollableState>(find.byType(Scrollable).first);
      expect(view.position.maxScrollExtent, greaterThan(0));
      expect(find.byType(StratumScrollbar), findsNothing);
      expect(find.byType(Scrollbar), findsNothing);
    }, variant: TargetPlatformVariant.desktop());
  }
}

void _tabCountAndSelection() {
  testWidgets('a selectedIndex past the last tab selects the last tab', (
    tester,
  ) async {
    await tester.pumpWidget(_tabs(3, selectedIndex: 7));

    expect(tester.takeException(), isNull);
    expect(_selectedTabIndex(tester), 2);
  });

  test('a negative selectedIndex asserts and names the prop', () {
    expect(
      () => StratumTabs(
        items: const [StratumTabItem(label: 'Tab 0')],
        selectedIndex: -1,
      ),
      throwsAssertionNaming('StratumTabs.selectedIndex'),
    );
  });
}

void _stylesAtEachSize() {
  testWidgets('an empty item list takes no space and adds no semantics '
      'node', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      final baseline = await semanticsNodeCountBeside(
        tester,
        const SizedBox.shrink(),
      );

      final withEmpty = await semanticsNodeCountBeside(
        tester,
        const StratumTabs(items: [], selectedIndex: 0),
      );

      expect(tester.getSize(find.byType(StratumTabs)), Size.zero);
      expect(withEmpty, baseline);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('an empty bar mounts, grows to tabs, shrinks to none, and '
      'disposes clean', (tester) async {
    await tester.pumpWidget(_tabs(0));
    expect(tester.getSize(find.byType(StratumTabs)), Size.zero);

    await tester.pumpWidget(_tabs(3, selectedIndex: 2));
    expect(find.text('Tab 2'), findsOneWidget);

    await tester.pumpWidget(_tabs(0));
    expect(tester.getSize(find.byType(StratumTabs)), Size.zero);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  group('a tab at each style and size', () {
    for (final (style, step) in _drawnLooks) {
      testWidgets('a ${style.name} ${step.name} tab keeps its height, '
          'padding, and text style', (tester) async {
        await tester.pumpWidget(_tabs(3, style: style, size: step));

        final theme = _tokens(tester);
        for (var index = 0; index < 3; index++) {
          final part = _parts.at(index);
          final text = tester.widget<Text>(
            find.descendant(of: part, matching: find.text('Tab $index')),
          );
          expect(_paintedSize(tester, part).height, _height(style, step));
          expect(
            _faceStyleOf(tester, part).padding,
            _padding(theme, style, step),
          );
          expect(text.style!.fontSize, _fontSize(tester, step));
          expect(text.style!.color, theme.color.text.defaults.primary);
        }
      });
    }

    testWidgets('the selected tab takes the medium weight and the others the '
        'regular one', (tester) async {
      await tester.pumpWidget(_tabs(3, selectedIndex: 1));

      final context = tester.element(find.byType(StratumTabs));
      final medium = StratumTextStyle.body.s14.medium.build(context);
      final regular = StratumTextStyle.body.s14.build(context);
      FontWeight? weight(String label) =>
          tester.widget<Text>(find.text(label)).style!.fontWeight;
      expect(medium.fontWeight, isNot(regular.fontWeight));
      expect(weight('Tab 1'), medium.fontWeight);
      expect(weight('Tab 0'), regular.fontWeight);
      expect(weight('Tab 2'), regular.fontWeight);
    });

    for (final (step, width) in [
      (WidgetSize.small, 60.0),
      (WidgetSize.medium, 80.0),
      (WidgetSize.large, 80.0),
    ]) {
      testWidgets('an underline ${step.name} tab is at least $width px wide', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            StratumTabs(
              items: const [StratumTabItem(label: 'A')],
              selectedIndex: 0,
              style: StratumTabsStyle.underline,
              size: step,
            ),
          ),
        );

        expect(tester.getSize(_parts.first).width, width);
      });
    }

    testWidgets('a tab left-pads by the start inset and mirrors in '
        'right-to-left text', (tester) async {
      Widget host(TextDirection direction) => themedHost(
        const StratumTabs(
          items: [StratumTabItem(label: 'Tab')],
          selectedIndex: 0,
          style: StratumTabsStyle.shaded,
          size: WidgetSize.large,
        ),
        textDirection: direction,
      );
      await tester.pumpWidget(host(TextDirection.ltr));
      final inset = _padding(
        _tokens(tester),
        StratumTabsStyle.shaded,
        WidgetSize.large,
      ).start;
      final cluster = _tokens(tester).space.xs4;
      expect(
        tester.getRect(find.text('Tab')).left - tester.getRect(_parts).left,
        inset + cluster,
      );

      await tester.pumpWidget(host(TextDirection.rtl));
      expect(
        tester.getRect(_parts).right - tester.getRect(find.text('Tab')).right,
        inset + cluster,
      );
    });
  });
}

void _trackAndGap() {
  group('the track and the gap between tabs', () {
    testWidgets('a filled track at a modal corner bends with the corner at '
        'the box it paints, as the tabs inside it do', (tester) async {
      const modalRadius = BorderRadius.all(Radius.circular(40));
      await tester.pumpWidget(
        themedHost(
          const ModalLayout(
            style: ModalLayoutStyle.modal,
            showClose: false,
            scrollBody: false,
            borderRadius: modalRadius,
            customStyle: ModalLayoutCustomStyle(
              surface: WidgetStyle(padding: EdgeInsets.all(4)),
            ),
            body: Align(
              alignment: AlignmentDirectional.topStart,
              child: StratumTabs(
                items: [
                  StratumTabItem(label: 'Tab 0'),
                  StratumTabItem(label: 'Tab 1'),
                ],
                selectedIndex: 0,
                size: WidgetSize.small,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final track = tester.renderObject<RenderTabsTrack>(
        find.byType(TabsTrack),
      );
      final box = tester.getRect(find.byType(TabsTrack));
      final painted = _trackRect(tester);
      expect(painted.top, greaterThan(box.top));
      final surface = tester.getRect(
        find
            .descendant(
              of: find.byType(ModalLayout),
              matching: find.byWidgetPredicate(
                (widget) => widget is DecoratedBox,
              ),
            )
            .first,
      );
      final own = _trackDecoration(tester)!.borderRadius!
          .resolve(TextDirection.ltr);
      final expected = bendCorners(
        own: own,
        part: painted.shift(-surface.topLeft),
        shape: ModalShape(corners: modalRadius, size: surface.size),
      );
      expect(expected.topLeft, isNot(own.topLeft));
      final drawn = <RRect>[];

      expect(
        track,
        paints..everything((method, arguments) {
          if (method == #drawRRect) drawn.add(arguments[0] as RRect);
          return true;
        }),
      );

      expect(drawn.first.tlRadius, expected.topLeft);
      expect(drawn.first.trRadius, own.topRight);
    });

    for (final (step, radius) in [
      (WidgetSize.small, (StratumTheme t) => t.radius.lg),
      (WidgetSize.medium, (StratumTheme t) => t.radius.xl),
    ]) {
      testWidgets('the filled ${step.name} track paints its fill, padding, '
          'and radius', (tester) async {
        await tester.pumpWidget(_tabs(2, size: step));

        final theme = _tokens(tester);
        final style = _trackDecoration(tester)!;
        expect(style.color, theme.color.background.control.inputShaded);
        expect(style.borderRadius, BorderRadius.circular(radius(theme)));
        final painted = _height(StratumTabsStyle.filled, step);
        expect(_trackRect(tester).size.height, painted + 2 * theme.space.xs4);
        expect(
          tester.getSize(find.byType(StratumTabs)).height,
          math.max(painted, TapTargetSize.currentMinimum.height) +
              2 * theme.space.xs4,
        );
      });
    }

    for (final (step, radius) in [
      (WidgetSize.extraTiny, (StratumTheme t) => t.radius.lg),
      (WidgetSize.tiny, (StratumTheme t) => t.radius.lg),
      (WidgetSize.huge, (StratumTheme t) => t.radius.xl),
      (WidgetSize.extraHuge, (StratumTheme t) => t.radius.xl),
    ]) {
      testWidgets('the filled ${step.name} track takes the radius of the '
          'nearest drawn step', (tester) async {
        await tester.pumpWidget(_tabs(2, size: step));

        expect(
          _trackDecoration(tester)!.borderRadius,
          BorderRadius.circular(radius(_tokens(tester))),
        );
      });
    }

    for (final style in [
      StratumTabsStyle.underline,
      StratumTabsStyle.outline,
      StratumTabsStyle.shaded,
    ]) {
      testWidgets('the ${style.name} track paints no fill and no padding', (
        tester,
      ) async {
        await tester.pumpWidget(_tabs(2, style: style));

        expect(_trackDecoration(tester)?.color, isNull);
      });
    }

    testWidgets('the underline track draws a line along its bottom edge', (
      tester,
    ) async {
      await tester.pumpWidget(_tabs(2, style: StratumTabsStyle.underline));

      final theme = _tokens(tester);
      final decoration = _trackDecoration(tester)!;
      expect(decoration.color, isNull);
      expect(
        decoration.border,
        Border(bottom: BorderSide(color: theme.color.border.defaults.normal)),
      );
    });

    for (final (style, step, gap)
        in <(StratumTabsStyle, WidgetSize, num Function(StratumTheme))>[
          (StratumTabsStyle.filled, WidgetSize.large, (t) => t.space.xs2),
          (StratumTabsStyle.filled, WidgetSize.medium, (t) => t.space.xs3),
          (StratumTabsStyle.filled, WidgetSize.small, (t) => t.space.xs4),
          (StratumTabsStyle.underline, WidgetSize.large, (_) => 24),
          (StratumTabsStyle.underline, WidgetSize.medium, (_) => 20),
          (StratumTabsStyle.underline, WidgetSize.small, (_) => 16),
          (StratumTabsStyle.outline, WidgetSize.medium, (_) => 1),
        ]) {
      testWidgets('${style.name} ${step.name} tabs sit a set gap apart', (
        tester,
      ) async {
        await tester.pumpWidget(_tabs(3, style: style, size: step));

        final theme = _tokens(tester);
        for (var index = 0; index < 2; index++) {
          expect(
            tester.getRect(_parts.at(index + 1)).left -
                tester.getRect(_parts.at(index)).right,
            gap(theme),
          );
        }
      });
    }
  });
}

void _selectedTab() {
  group('the selected tab', () {
    WidgetStyle indicator(WidgetTester tester) =>
        _styleOf(tester, find.byType(TabsIndicator));

    RenderObject painter(WidgetTester tester, Finder of) => tester.renderObject(
      find.descendant(of: of, matching: find.byType(DecoratedBox)).first,
    );

    for (final style in StratumTabsStyle.values) {
      testWidgets('the ${style.name} indicator sits under the selected tab '
          'and moves to the new one on a selection change', (tester) async {
        await tester.pumpWidget(_tabs(3, style: style, selectedIndex: 1));

        expect(find.byType(TabsIndicator), findsOneWidget);
        expect(
          tester.getRect(find.byType(TabsIndicator)),
          _paintedRect(tester, _parts.at(1)),
        );
        final widgets = tester.allWidgets.toList();
        expect(
          widgets.indexWhere((widget) => widget is TabsIndicator),
          lessThan(widgets.indexWhere((widget) => widget is TabPart)),
        );

        await tester.pumpWidget(_tabs(3, style: style, selectedIndex: 2));
        await tester.pumpAndSettle();

        expect(
          tester.getRect(find.byType(TabsIndicator)),
          _paintedRect(tester, _parts.at(2)),
        );
      });
    }

    testWidgets('a selection change keeps every tab part mounted', (
      tester,
    ) async {
      await tester.pumpWidget(_tabs(3, selectedIndex: 0));
      final before = [for (var i = 0; i < 3; i++) tester.element(_parts.at(i))];

      await tester.pumpWidget(_tabs(3, selectedIndex: 2));

      for (var i = 0; i < 3; i++) {
        expect(tester.element(_parts.at(i)), same(before[i]));
      }
    });

    testWidgets('a selected filled tab paints the tab fill and a border', (
      tester,
    ) async {
      await tester.pumpWidget(_tabs(3));

      final theme = _tokens(tester);
      expect(
        painter(tester, find.byType(TabsIndicator)),
        paints
          ..rrect(color: theme.color.background.control.tab)
          ..drrect(color: theme.color.border.defaults.normal),
      );
      expect(
        indicator(tester).border,
        Border.all(color: theme.color.border.defaults.normal),
      );
    });

    testWidgets('a selected shaded tab paints the press fill and the shaded '
        'border', (tester) async {
      await tester.pumpWidget(_tabs(3, style: StratumTabsStyle.shaded));

      final theme = _tokens(tester);
      expect(
        painter(tester, find.byType(TabsIndicator)),
        paints
          ..rrect(color: theme.color.state.pressLight)
          ..drrect(color: theme.color.border.control.shaded),
      );
      expect(
        indicator(tester).border,
        Border.all(color: theme.color.border.control.shaded),
      );
    });

    testWidgets('a selected outline tab paints the tab fill under the press '
        'fill and the hover border outside its box', (tester) async {
      await tester.pumpWidget(_tabs(3, style: StratumTabsStyle.outline));

      final theme = _tokens(tester);
      expect(
        painter(tester, find.byType(TabsIndicator)),
        paints
          ..rrect(
            color: Color.alphaBlend(
              theme.color.state.pressLight,
              theme.color.background.control.tab,
            ),
          )
          ..drrect(color: theme.color.border.defaults.hover),
      );
      expect(
        indicator(tester).border,
        Border.all(
          color: theme.color.border.defaults.hover,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      );
    });

    for (final step in _steps) {
      testWidgets('a selected underline ${step.name} tab paints a line along '
          'its bottom edge in the text color', (tester) async {
        await tester.pumpWidget(
          _tabs(3, style: StratumTabsStyle.underline, size: step),
        );

        final theme = _tokens(tester);
        final thickness = StratumTabsMetrics.of(
          step,
          StratumTabsStyle.underline,
          StratumTabIconPosition.start,
        ).underlineThickness;
        expect(
          painter(tester, find.byType(TabsIndicator)),
          paints..path(color: theme.color.text.defaults.primary),
        );
        expect(indicator(tester).backgroundColor, isNull);
        expect(
          indicator(tester).border,
          Border(
            bottom: BorderSide(
              color: theme.color.text.defaults.primary,
              width: thickness,
            ),
          ),
        );
      });
    }
  });
}

void _tabStates() {
  group('a tab in each state', () {
    TabPart part({
      required StratumTabsStyle style,
      bool selected = false,
      FullWidgetState state = FullWidgetState.normal,
    }) => TabPart(
      label: 'Tab',
      step: WidgetSize.medium,
      tabsStyle: style,
      metrics: StratumTabsMetrics.of(
        WidgetSize.medium,
        style,
        StratumTabIconPosition.start,
      ),
      index: 0,
      count: 3,
      positionLabel: 'tab 1 of 3',
      selected: selected,
      state: state,
    );

    Color? fillOf(
      WidgetTester tester, {
      required StratumTabsStyle style,
      bool selected = false,
      required FullWidgetState state,
    }) => TabPart.styleOf(
      _tokens(tester),
      tabsStyle: style,
      step: WidgetSize.medium,
      metrics: StratumTabsMetrics.of(
        WidgetSize.medium,
        style,
        StratumTabIconPosition.start,
      ),
      index: 0,
      count: 3,
      selected: selected,
      state: state,
    ).backgroundColor;

    for (final style in [
      StratumTabsStyle.filled,
      StratumTabsStyle.underline,
      StratumTabsStyle.shaded,
    ]) {
      testWidgets('a ${style.name} tab fills with the hover color when '
          'hovered and the press color when pressed', (tester) async {
        await tester.pumpWidget(_tabs(2));
        final theme = _tokens(tester);

        for (final selected in [false, true]) {
          Color? fill(FullWidgetState state) =>
              fillOf(tester, style: style, selected: selected, state: state);
          expect(fill(FullWidgetState.normal), isNull);
          expect(fill(FullWidgetState.disabled), isNull);
          expect(fill(FullWidgetState.hovered), theme.color.state.hoverLight);
          expect(fill(FullWidgetState.pressed), theme.color.state.pressLight);
        }
      });
    }

    testWidgets('an unselected outline tab keeps the tab fill under the '
        'hover and press fills and drops it when disabled', (tester) async {
      await tester.pumpWidget(_tabs(2));
      final theme = _tokens(tester);
      final base = theme.color.background.control.tab;
      Color? fill(FullWidgetState state) =>
          fillOf(tester, style: StratumTabsStyle.outline, state: state);

      expect(fill(FullWidgetState.normal), base);
      expect(
        fill(FullWidgetState.hovered),
        Color.alphaBlend(theme.color.state.hoverLight, base),
      );
      expect(
        fill(FullWidgetState.pressed),
        Color.alphaBlend(theme.color.state.pressLight, base),
      );
      expect(fill(FullWidgetState.disabled), isNull);
    });

    testWidgets('a selected outline tab adds only the state fill over its '
        'indicator', (tester) async {
      await tester.pumpWidget(_tabs(2));
      final theme = _tokens(tester);
      Color? fill(FullWidgetState state) => fillOf(
        tester,
        style: StratumTabsStyle.outline,
        selected: true,
        state: state,
      );

      expect(fill(FullWidgetState.normal), isNull);
      expect(fill(FullWidgetState.hovered), theme.color.state.hoverLight);
      expect(fill(FullWidgetState.pressed), theme.color.state.pressLight);
    });

    testWidgets('an unselected outline tab keeps the normal border and the '
        'other styles draw none', (tester) async {
      await tester.pumpWidget(_tabs(2));
      final theme = _tokens(tester);
      WidgetStyle styleOf(StratumTabsStyle style) => TabPart.styleOf(
        theme,
        tabsStyle: style,
        step: WidgetSize.medium,
        metrics: StratumTabsMetrics.of(
          WidgetSize.medium,
          style,
          StratumTabIconPosition.start,
        ),
        index: 0,
        count: 3,
        selected: false,
        state: FullWidgetState.normal,
      );

      expect(
        styleOf(StratumTabsStyle.outline).border,
        Border.all(
          color: theme.color.border.defaults.normal,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      );
      for (final style in [
        StratumTabsStyle.filled,
        StratumTabsStyle.underline,
        StratumTabsStyle.shaded,
      ]) {
        expect(styleOf(style).border, isNull);
      }
    });

    testWidgets('a disabled tab dims its label to half', (tester) async {
      await tester.pumpWidget(
        themedHost(
          part(
            style: StratumTabsStyle.underline,
            state: FullWidgetState.disabled,
          ),
        ),
      );

      final dimmed = find
          .ancestor(
            of: find.text('Tab'),
            matching: find.byType(ContainerLayout),
          )
          .evaluate()
          .map((element) => (element.widget as ContainerLayout).style?.opacity)
          .whereType<double>();
      expect(dimmed, contains(0.5));
    });
  });
}

void _closeAndBadge() {
  group('the close glyph and the badge slot', () {
    for (final (state, opacity) in [
      (FullWidgetState.normal, 0.6),
      (FullWidgetState.hovered, 0.8),
      (FullWidgetState.pressed, 1.0),
      (FullWidgetState.disabled, 0.5),
    ]) {
      test('a ${state.name} close button draws at $opacity opacity', () {
        expect(TabCloseButton.opacityOf(state), opacity);
      });
    }

    for (final step in const [WidgetSize.small, WidgetSize.medium]) {
      testWidgets('a closable ${step.name} tab draws a 7 px close cross '
          'centered in its close box', (tester) async {
        await tester.pumpWidget(_tabs(2, size: step, closable: true));

        final theme = _tokens(tester);
        final box = step == WidgetSize.small ? 16.0 : 24.0;
        final close = find.byType(TabCloseButton);
        expect(close, findsNWidgets(2));
        expect(tester.getSize(close.first), Size.square(box));
        final glyph = find.descendant(
          of: close.first,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint && widget.painter is CloseGlyphPainter,
          ),
        );
        expect(tester.getSize(glyph), const Size.square(7));
        expect(tester.getCenter(glyph), tester.getCenter(close.first));
        expect(
          (tester.widget<CustomPaint>(glyph).painter! as CloseGlyphPainter)
              .color,
          theme.color.icon.defaults.primary,
        );
      });
    }

    for (final state in [FullWidgetState.hovered, FullWidgetState.pressed]) {
      testWidgets('a ${state.name} tab keeps its close glyph at the resting '
          'opacity', (tester) async {
        await tester.pumpWidget(
          themedHost(
            TabPart(
              label: 'Tab',
              step: WidgetSize.medium,
              tabsStyle: StratumTabsStyle.shaded,
              metrics: StratumTabsMetrics.of(
                WidgetSize.medium,
                StratumTabsStyle.shaded,
                StratumTabIconPosition.start,
              ),
              index: 0,
              count: 1,
              positionLabel: 'tab 1 of 1',
              closable: true,
              state: state,
            ),
          ),
        );

        expect(
          _styleOf(tester, find.byType(TabCloseButton)).opacity,
          TabCloseButton.opacityOf(FullWidgetState.normal),
        );
      });
    }

    testWidgets('a tab that is not closable draws no close glyph', (
      tester,
    ) async {
      await tester.pumpWidget(_tabs(2));

      expect(find.byType(TabCloseButton), findsNothing);
    });

    for (final (style, step) in const [
      (StratumTabsStyle.underline, WidgetSize.small),
      (StratumTabsStyle.underline, WidgetSize.medium),
      (StratumTabsStyle.filled, WidgetSize.small),
      (StratumTabsStyle.filled, WidgetSize.medium),
    ]) {
      testWidgets('a ${style.name} ${step.name} tab puts its close glyph the '
          'close gap after the label', (tester) async {
        await tester.pumpWidget(
          _tabs(1, style: style, size: step, closable: true),
        );

        final theme = _tokens(tester);
        final small = step == WidgetSize.small;
        final underline = style == StratumTabsStyle.underline;
        final gap = small
            ? 2.0
            : underline
            ? theme.space.xs4
            : 0.0;
        final labelInset = underline ? 0.0 : theme.space.xs4;
        expect(
          tester.getRect(find.byType(TabCloseButton)).left -
              tester.getRect(find.text('Tab 0')).right,
          gap + labelInset,
        );
      });
    }

    for (final style in StratumTabsStyle.values) {
      testWidgets('a ${style.name} tab draws its badge a gap after the label', (
        tester,
      ) async {
        await tester.pumpWidget(
          _tabs(
            1,
            style: style,
            badge: const SizedBox(key: Key('badge'), width: 16, height: 16),
          ),
        );

        final theme = _tokens(tester);
        expect(
          tester.getRect(find.byKey(const Key('badge'))).left -
              tester.getRect(find.text('Tab 0')).right,
          theme.space.xs2,
        );
      });
    }

    for (final (direction, after) in [
      (TextDirection.ltr, true),
      (TextDirection.rtl, false),
    ]) {
      testWidgets('a counter badge sits ${after ? 'right' : 'left'} of the '
          'label under ${direction.name} text', (tester) async {
        await tester.pumpWidget(
          _tabs(
            1,
            badge: const StratumCounter(key: Key('badge'), count: 5),
            textDirection: direction,
          ),
        );

        final badge = tester.getRect(find.byKey(const Key('badge')));
        final label = tester.getRect(find.text('Tab 0'));
        expect(
          after ? badge.left >= label.right : badge.right <= label.left,
          isTrue,
        );
      });
    }
  });
}

void _outlineCorners() {
  group('the corners of an outline tab follow its place', () {
    for (final step in const [WidgetSize.small, WidgetSize.medium]) {
      testWidgets('the first, a middle, and the last ${step.name} tab of four '
          'paint only their outer corners rounded', (tester) async {
        await tester.pumpWidget(
          _tabs(
            4,
            style: StratumTabsStyle.outline,
            size: step,
            selectedIndex: 1,
          ),
        );

        final radius = Radius.circular(_outlineRadius(_tokens(tester), step));
        void expectCorners(
          int index, {
          Radius left = Radius.zero,
          Radius right = Radius.zero,
        }) {
          final box = find
              .descendant(
                of: _parts.at(index),
                matching: find.byType(DecoratedBox),
              )
              .first;
          expect(
            tester.renderObject(box),
            paints..rrect(
              rrect: RRect.fromRectAndCorners(
                Offset.zero & tester.getSize(box),
                topLeft: left,
                bottomLeft: left,
                topRight: right,
                bottomRight: right,
              ),
            ),
          );
        }

        expectCorners(0, left: radius);
        expectCorners(2);
        expectCorners(3, right: radius);
      });
    }

    testWidgets('a lone outline tab rounds every corner', (tester) async {
      await tester.pumpWidget(_tabs(1, style: StratumTabsStyle.outline));

      final radius = _outlineRadius(_tokens(tester), WidgetSize.medium);
      expect(
        _faceStyleOf(tester, _parts).borderRadius,
        BorderRadiusDirectional.all(Radius.circular(radius)),
      );
    });

    testWidgets('the selected tab indicator takes the corners of its tab', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tabs(4, style: StratumTabsStyle.outline, selectedIndex: 3),
      );

      expect(
        _styleOf(tester, find.byType(TabsIndicator)).borderRadius,
        _faceStyleOf(tester, _parts.at(3)).borderRadius,
      );
    });
  });
}

void _sizing() {
  group('sizing', () {
    for (final style in StratumTabsStyle.values) {
      testWidgets('metrics replace the height of the ${style.name} step for '
          'this bar', (tester) async {
        await tester.pumpWidget(
          _tabs(
            3,
            style: style,
            size: WidgetSize.medium,
            metrics: StratumTabsMetrics.of(
              WidgetSize.medium,
              style,
              StratumTabIconPosition.start,
            ).copyWith(height: 50),
          ),
        );

        for (var index = 0; index < 3; index++) {
          expect(_paintedSize(tester, _parts.at(index)).height, 50);
        }
      });

      testWidgets('a custom height between two steps draws each ${style.name} '
          'tab at that height with the text and padding of the step below', (
        tester,
      ) async {
        final height =
            (_height(style, WidgetSize.medium) +
                _height(style, WidgetSize.large)) /
            2;
        await tester.pumpWidget(_tabs(3, style: style, customHeight: height));

        final theme = _tokens(tester);
        for (var index = 0; index < 3; index++) {
          final part = _parts.at(index);
          final text = tester.widget<Text>(
            find.descendant(of: part, matching: find.byType(Text)),
          );
          expect(_paintedSize(tester, part).height, moreOrLessEquals(height));
          expect(
            _faceStyleOf(tester, part).padding,
            _padding(theme, style, WidgetSize.medium),
          );
          expect(text.style!.fontSize, _fontSize(tester, WidgetSize.medium));
        }
      });
    }

    test('every step of every style holds its gaps as numbers', () {
      for (final style in StratumTabsStyle.values) {
        for (final step in _steps) {
          final metrics = StratumTabsMetrics.of(
            step,
            style,
            StratumTabIconPosition.start,
          );
          expect(metrics.tabGap, isA<double>());
          expect(metrics.closeGap, isA<double>());
        }
      }
    });

    for (final (style, gap) in [
      (StratumTabsStyle.underline, 30.0),
      (StratumTabsStyle.outline, 5.0),
    ]) {
      testWidgets('metrics replace the gap between ${style.name} tabs', (
        tester,
      ) async {
        await tester.pumpWidget(
          _tabs(
            3,
            style: style,
            metrics: StratumTabsMetrics.of(
              WidgetSize.medium,
              style,
              StratumTabIconPosition.start,
            ).copyWith(tabGap: gap),
          ),
        );

        expect(
          tester.getRect(_parts.at(1)).left -
              tester.getRect(_parts.at(0)).right,
          gap,
        );
      });
    }

    testWidgets('metrics replace the gap before the close glyph of a small '
        'underline tab', (tester) async {
      await tester.pumpWidget(
        _tabs(
          1,
          style: StratumTabsStyle.underline,
          size: WidgetSize.small,
          closable: true,
          metrics: StratumTabsMetrics.of(
            WidgetSize.small,
            StratumTabsStyle.underline,
            StratumTabIconPosition.start,
          ).copyWith(closeGap: 7),
        ),
      );

      expect(
        tester.getRect(find.byType(TabCloseButton)).left -
            tester.getRect(find.text('Tab 0')).right,
        7,
      );
    });

    testWidgets('metrics replace the least width of an underline tab', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          StratumTabs(
            items: const [StratumTabItem(label: 'A')],
            selectedIndex: 0,
            style: StratumTabsStyle.underline,
            metrics: StratumTabsMetrics.of(
              WidgetSize.medium,
              StratumTabsStyle.underline,
              StratumTabIconPosition.start,
            ).copyWith(minWidth: 120),
          ),
        ),
      );

      expect(tester.getSize(_parts.first).width, 120);
    });

    testWidgets('metrics sit below a custom height', (tester) async {
      await tester.pumpWidget(
        _tabs(
          3,
          customHeight: 36,
          metrics: StratumTabsMetrics.of(
            WidgetSize.small,
            StratumTabsStyle.filled,
            StratumTabIconPosition.start,
          ).copyWith(height: 50),
        ),
      );

      expect(_paintedSize(tester, _parts.first).height, moreOrLessEquals(36));
    });
  });
}

void _accessibilityGate() {
  group('StratumTabs accessibility gate', () {
    Widget everything(StratumTabsStyle style) => StratumTabs(
      items: [
        for (var i = 0; i < 3; i++)
          StratumTabItem(label: 'Tab $i', closable: i == 2),
      ],
      selectedIndex: 1,
      style: style,
    );

    for (final step in _steps) {
      testWidgets('text scale: at twice the text size the ${step.name} tab '
          'grows past its step height, the icon box keeps its size, and '
          'nothing overflows', (tester) async {
        Widget tabs(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themedHost(
            StratumTabs(
              items: const [
                StratumTabItem(
                  label: 'Tab 0',
                  icon: Icon(PhosphorIconsRegular.x, key: Key('icon')),
                ),
                StratumTabItem(label: 'Tab 1'),
              ],
              selectedIndex: 0,
              size: step,
            ),
          ),
        );
        double face() => tester
            .getSize(
              find
                  .descendant(
                    of: _parts.first,
                    matching: find.byType(ContainerLayout),
                  )
                  .at(1),
            )
            .height;

        await tester.pumpWidget(tabs(1));
        final plain = face();
        await tester.pumpWidget(tabs(2));

        expect(tester.takeException(), isNull);
        expect(face(), greaterThan(plain));
        expect(
          tester.getSize(find.byKey(const Key('icon'))),
          Size.square(
            StratumTabsMetrics.of(
              step,
              StratumTabsStyle.filled,
              StratumTabIconPosition.start,
            ).icon,
          ),
        );
      });
    }

    for (final style in StratumTabsStyle.values) {
      testWidgets('text scale: at twice the text size the ${style.name} bar '
          'and its indicator grow with the tab', (tester) async {
        Widget tabs(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _tabs(3, style: style, selectedIndex: 1),
        );

        await tester.pumpWidget(tabs(1));
        final bar = _paintedSize(tester, _parts.at(1)).height;
        await tester.pumpWidget(tabs(2));

        expect(tester.takeException(), isNull);
        expect(_paintedSize(tester, _parts.at(1)).height, greaterThan(bar));
        expect(
          tester.getRect(find.byType(TabsIndicator)),
          _paintedRect(tester, _parts.at(1)),
        );
        expect(
          tester.getSize(find.byType(TabsIndicator)).height,
          _paintedSize(tester, _parts.at(1)).height,
        );
      });
    }

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      for (final style in StratumTabsStyle.values) {
        await tester.pumpWidget(_pageHost(everything(style)));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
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
        await tester.pumpWidget(
          _pageHost(everything(StratumTabsStyle.filled), theme: theme),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('theme look: the label color and the selected fill follow '
        'the theme', (tester) async {
      Color labelColor() =>
          tester.widget<Text>(find.text('Tab 0')).style!.color!;
      Color? fill() =>
          _styleOf(tester, find.byType(TabsIndicator)).backgroundColor;

      await tester.pumpWidget(
        _pageHost(
          everything(StratumTabsStyle.filled),
          theme: defaultThemeSet.light,
        ),
      );
      final lightLabel = labelColor();
      final lightFill = fill();
      await tester.pumpWidget(
        _pageHost(
          everything(StratumTabsStyle.filled),
          theme: defaultThemeSet.dark,
        ),
      );
      await tester.pumpAndSettle();

      expect(labelColor(), isNot(isSameColorAs(lightLabel)));
      expect(fill(), isNot(isSameColorAs(lightFill!)));
    });
  });
}

void _itemIcons() {
  group('item icons and the disabled flag', () {
    const icon = Icon(PhosphorIconsRegular.x, key: Key('icon'));
    final iconFinder = find.byKey(const Key('icon'));

    Widget tabsOf(
      List<StratumTabItem> items, {
      StratumTabsStyle style = StratumTabsStyle.filled,
      WidgetSize? size,
      int selectedIndex = 0,
    }) => themedHost(
      StratumTabs(
        items: items,
        style: style,
        size: size,
        selectedIndex: selectedIndex,
      ),
    );

    Color? iconColor(WidgetTester tester) => glyphColor(tester, iconFinder);

    for (final step in _steps) {
      testWidgets('a tab icon draws at the ${step.name} box', (tester) async {
        await tester.pumpWidget(
          tabsOf(const [StratumTabItem(label: 'Tab', icon: icon)], size: step),
        );

        expect(
          tester.getSize(iconFinder),
          Size.square(
            StratumTabsMetrics.of(
              step,
              StratumTabsStyle.filled,
              StratumTabIconPosition.start,
            ).icon,
          ),
        );
      });
    }

    testWidgets('a tab icon sits one 2xs space before its label', (
      tester,
    ) async {
      await tester.pumpWidget(
        tabsOf(const [StratumTabItem(label: 'Tab', icon: icon)]),
      );

      expect(
        tester.getRect(find.text('Tab')).left -
            tester.getRect(iconFinder).right,
        _tokens(tester).space.xs2,
      );
    });

    testWidgets('a selected underline tab icon takes the primary icon color '
        'while an unselected one takes the secondary', (tester) async {
      const items = [
        StratumTabItem(label: 'One', icon: icon),
        StratumTabItem(label: 'Two'),
      ];
      await tester.pumpWidget(tabsOf(items, style: StratumTabsStyle.underline));
      final theme = _tokens(tester);
      expect(iconColor(tester), theme.color.icon.defaults.primary);

      await tester.pumpWidget(
        tabsOf(items, style: StratumTabsStyle.underline, selectedIndex: 1),
      );
      expect(iconColor(tester), theme.color.icon.defaults.secondary);
    });

    testWidgets('an enabled filled tab icon takes the idle icon color at '
        'full opacity', (tester) async {
      await tester.pumpWidget(
        tabsOf(const [StratumTabItem(label: 'Tab', icon: icon)]),
      );

      expect(iconColor(tester), _tokens(tester).color.icon.defaults.primary);
      expect(paintedOpacity(tester, iconFinder), 1);
    });

    testWidgets('a disabled tab icon keeps the primary icon '
        'color at half opacity', (tester) async {
      await tester.pumpWidget(
        tabsOf(const [
          StratumTabItem(label: 'One'),
          StratumTabItem(label: 'Two', icon: icon, disabled: true),
        ], style: StratumTabsStyle.underline),
      );

      expect(iconColor(tester), _tokens(tester).color.icon.defaults.primary);
      expect(paintedOpacity(tester, iconFinder), 0.5);
    });
  });

  group('direction and icon position', () {
    const icon = Icon(PhosphorIconsRegular.x, key: Key('icon'));

    Widget barOf({
      StratumTabsDirection direction = StratumTabsDirection.horizontal,
      StratumTabIconPosition iconPosition = StratumTabIconPosition.start,
      StratumTabsStyle style = StratumTabsStyle.filled,
      int selectedIndex = 0,
      bool withIcon = false,
    }) => themedHost(
      Align(
        alignment: Alignment.topLeft,
        child: StratumTabs(
          items: [
            for (var i = 0; i < 3; i++)
              StratumTabItem(label: 'Tab $i', icon: withIcon ? icon : null),
          ],
          selectedIndex: selectedIndex,
          direction: direction,
          iconPosition: iconPosition,
          style: style,
        ),
      ),
    );

    testWidgets('a vertical bar puts each tab below the one before and '
        "at the bar's left edge", (tester) async {
      await tester.pumpWidget(barOf(direction: StratumTabsDirection.vertical));

      final rects = [for (var i = 0; i < 3; i++) tester.getRect(_parts.at(i))];
      expect(rects[1].top, greaterThanOrEqualTo(rects[0].bottom));
      expect(rects[2].top, greaterThanOrEqualTo(rects[1].bottom));
      expect(rects[1].left, rects[0].left);
      expect(rects[2].left, rects[0].left);
    });

    testWidgets('a vertical bar gives every tab the width of the widest', (
      tester,
    ) async {
      await tester.pumpWidget(barOf(direction: StratumTabsDirection.vertical));

      final widths = {
        for (var i = 0; i < 3; i++) tester.getSize(_parts.at(i)).width,
      };
      expect(widths, hasLength(1));
    });

    testWidgets('a vertical bar draws the indicator over the selected tab', (
      tester,
    ) async {
      await tester.pumpWidget(
        barOf(direction: StratumTabsDirection.vertical, selectedIndex: 2),
      );

      expect(
        tester.getRect(find.byType(TabsIndicator)),
        _paintedRect(tester, _parts.at(2)),
      );
    });

    testWidgets('a vertical strip that hugs its tabs reports the width it '
        'lays out at as its minimum intrinsic width', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Align(
            alignment: Alignment.topLeft,
            child: TabsStrip(
              axis: Axis.vertical,
              gap: 0,
              position: const AlwaysStoppedAnimation(0),
              indicator: const SizedBox.shrink(),
              tabs: const [Text('A rather long tab label'), Text('Short')],
            ),
          ),
        ),
      );

      final strip = tester.renderObject<RenderBox>(find.byType(TabsStrip));
      expect(strip.getMinIntrinsicWidth(double.infinity), strip.size.width);
    });

    for (final direction in StratumTabsDirection.values) {
      testWidgets('a ${direction.name} bar dry-lays out at the size it lays '
          'out at', (tester) async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: StratumTabs(
                items: const [
                  StratumTabItem(label: 'A rather long tab label'),
                  StratumTabItem(label: 'Short'),
                  StratumTabItem(label: 'Mid tab'),
                ],
                selectedIndex: 0,
                direction: direction,
              ),
            ),
          ),
        );

        final strip = tester.renderObject<RenderBox>(find.byType(TabsStrip));
        expect(strip.getDryLayout(strip.constraints), strip.size);
      });
    }

    testWidgets('a vertical bar keeps its tab order and left edges under '
        'right-to-left text', (tester) async {
      Widget bar(TextDirection textDirection) => themedHost(
        const Align(
          alignment: Alignment.topLeft,
          child: StratumTabs(
            items: [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(label: 'Tab 1'),
              StratumTabItem(label: 'Tab 2'),
            ],
            selectedIndex: 0,
            direction: StratumTabsDirection.vertical,
          ),
        ),
        textDirection: textDirection,
      );
      List<Rect> rects() => [
        for (var i = 0; i < 3; i++) tester.getRect(_parts.at(i)),
      ];

      await tester.pumpWidget(bar(TextDirection.ltr));
      final ltr = rects();
      await tester.pumpWidget(bar(TextDirection.rtl));
      final rtl = rects();

      for (var i = 0; i < 3; i++) {
        expect(rtl[i].top, ltr[i].top);
        expect(rtl[i].width, ltr[i].width);
        expect(rtl[i].left, rtl[0].left);
      }
      expect(rtl[1].top, greaterThan(rtl[0].top));
      expect(rtl[2].top, greaterThan(rtl[1].top));
    });

    for (final textDirection in TextDirection.values) {
      testWidgets('a vertical tab wider than its content starts the content '
          'at its start edge under $textDirection', (tester) async {
        await tester.pumpWidget(
          themedHost(
            const Align(
              alignment: Alignment.topLeft,
              child: StratumTabs(
                items: [
                  StratumTabItem(label: 'A much longer tab label'),
                  StratumTabItem(label: 'Hi'),
                ],
                selectedIndex: 0,
                direction: StratumTabsDirection.vertical,
              ),
            ),
            textDirection: textDirection,
          ),
        );

        double inset(int index, String label) {
          final tab = tester.getRect(_parts.at(index));
          final text = tester.getRect(find.text(label));
          return textDirection == TextDirection.ltr
              ? text.left - tab.left
              : tab.right - text.right;
        }

        expect(inset(1, 'Hi'), inset(0, 'A much longer tab label'));
      });
    }

    testWidgets('iconPosition top puts the icon above the label', (
      tester,
    ) async {
      await tester.pumpWidget(
        barOf(iconPosition: StratumTabIconPosition.top, withIcon: true),
      );

      final icon = find.byKey(const Key('icon')).first;
      final label = find.text('Tab 0');
      expect(
        tester.getRect(icon).bottom,
        lessThanOrEqualTo(tester.getRect(label).top),
      );
      expect(tester.getCenter(icon).dx, tester.getCenter(label).dx);
    });

    testWidgets('iconPosition start keeps the icon before the label', (
      tester,
    ) async {
      await tester.pumpWidget(barOf(withIcon: true));

      final icon = find.byKey(const Key('icon')).first;
      expect(
        tester.getRect(icon).right,
        lessThanOrEqualTo(tester.getRect(find.text('Tab 0')).left),
      );
    });

    test('a vertical bar with the underline style trips an assert', () {
      expect(
        () => StratumTabs(
          items: const [StratumTabItem(label: 'Tab')],
          selectedIndex: 0,
          direction: StratumTabsDirection.vertical,
          style: StratumTabsStyle.underline,
        ),
        throwsAssertionError,
      );
    });

    test('a vertical bar takes the filled style in place of underline', () {
      expect(
        TabPart.styleFor(
          StratumTabsDirection.vertical,
          StratumTabsStyle.underline,
        ),
        StratumTabsStyle.filled,
      );
    });

    test('every other direction and style pair keeps its style', () {
      for (final style in StratumTabsStyle.values) {
        expect(TabPart.styleFor(StratumTabsDirection.horizontal, style), style);
        if (style == StratumTabsStyle.underline) continue;
        expect(TabPart.styleFor(StratumTabsDirection.vertical, style), style);
      }
    });
  });
}

void _iconTopTabParts() {
  group('an icon-above-label tab takes no badge and no close button', () {
    Widget bar(List<StratumTabItem> items) => themedHost(
      StratumTabs(
        items: items,
        selectedIndex: 0,
        iconPosition: StratumTabIconPosition.top,
        onSelected: (_) {},
        onClose: (_) {},
      ),
    );

    testWidgets('a tab with a badge asserts and names its index', (
      tester,
    ) async {
      await tester.pumpWidget(
        bar(const [
          StratumTabItem(label: 'Tab 0', icon: Icon(PhosphorIconsRegular.gear)),
          StratumTabItem(
            label: 'Tab 1',
            icon: Icon(PhosphorIconsRegular.gear),
            badge: StratumCounter(count: 5),
          ),
        ]),
      );

      expect(tester.takeException(), isAssertionNaming('items[1]'));
    });

    testWidgets('a closable tab asserts and names its index', (tester) async {
      await tester.pumpWidget(
        bar(const [
          StratumTabItem(
            label: 'Tab 0',
            icon: Icon(PhosphorIconsRegular.gear),
            closable: true,
          ),
        ]),
      );

      expect(tester.takeException(), isAssertionNaming('items[0]'));
    });

    group('the tab the Delete key closes', () {
      const items = [
        StratumTabItem(label: 'Tab 0'),
        StratumTabItem(label: 'Tab 1', closable: true),
        StratumTabItem(label: 'Tab 2', closable: true, disabled: true),
      ];

      int? target({
        int selected = 1,
        StratumTabIconPosition position = StratumTabIconPosition.start,
        bool hasOnClose = true,
      }) => TabPart.closeTargetOf(
        items,
        selected,
        position,
        hasOnClose: hasOnClose,
      );

      test('Delete does nothing on a closable tab whose icon is on top', () {
        expect(target(position: StratumTabIconPosition.top), isNull);
      });
    });

    testWidgets('a release build draws neither the badge nor the close '
        'button, and the tab reads no badge text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          TabPart(
            label: 'Tab 0',
            step: WidgetSize.medium,
            tabsStyle: StratumTabsStyle.filled,
            metrics: StratumTabsMetrics.of(
              WidgetSize.medium,
              StratumTabsStyle.filled,
              StratumTabIconPosition.top,
            ),
            iconPosition: StratumTabIconPosition.top,
            index: 0,
            count: 1,
            positionLabel: 'tab 1 of 1',
            closable: true,
            badge: const StratumCounter(key: Key('badge'), count: 5),
            icon: const Icon(PhosphorIconsRegular.gear),
          ),
        ),
      );

      expect(find.byKey(const Key('badge')), findsNothing);
      expect(find.byType(TabCloseButton), findsNothing);
      expect(find.text('Tab 0'), findsOneWidget);
      expect(find.bySemanticsLabel('Tab 0, tab 1 of 1'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('5')), findsNothing);
      handle.dispose();
    });
  });
}

void _iconTopTabs() {
  group('an icon-above-label tab at each style and size', () {
    const iconKey = Key('icon');
    final iconFinder = find.byKey(iconKey);

    Widget bar(
      int count, {
      StratumTabsStyle style = StratumTabsStyle.filled,
      WidgetSize? size,
      int selectedIndex = 0,
      Widget icon = const Icon(PhosphorIconsRegular.gear, key: iconKey),
    }) => themedHost(
      StratumTabs(
        items: [
          for (var i = 0; i < count; i++)
            StratumTabItem(label: 'Tab $i', icon: icon),
        ],
        selectedIndex: selectedIndex,
        style: style,
        size: size,
        iconPosition: StratumTabIconPosition.top,
      ),
    );

    double height(StratumTabsStyle style, WidgetSize step) =>
        style == StratumTabsStyle.underline
        ? switch (step) {
            WidgetSize.small => 48,
            WidgetSize.medium => 56,
            _ => 64,
          }
        : switch (step) {
            WidgetSize.small => 50,
            WidgetSize.medium => 60,
            _ => 68,
          };

    EdgeInsetsDirectional padding(
      StratumTheme theme,
      StratumTabsStyle style,
      WidgetSize step,
    ) {
      final space = theme.space;
      if (style == StratumTabsStyle.underline) {
        return EdgeInsetsDirectional.only(
          start: space.xs4,
          end: space.xs4,
          top: space.xs3,
          bottom: step == WidgetSize.large ? space.xs2 : space.xs3,
        );
      }
      return switch (step) {
        WidgetSize.large => EdgeInsetsDirectional.symmetric(
          vertical: space.xs,
          horizontal: space.md,
        ),
        WidgetSize.medium => EdgeInsetsDirectional.symmetric(
          vertical: space.xs2,
          horizontal: space.sm,
        ),
        _ => EdgeInsetsDirectional.all(space.xs2),
      };
    }

    double gap(StratumTheme theme, StratumTabsStyle style, WidgetSize step) {
      final space = theme.space;
      if (style == StratumTabsStyle.underline) {
        return switch (step) {
          WidgetSize.large => space.xs5,
          WidgetSize.medium => space.zero,
          _ => space.xs4,
        };
      }
      return step == WidgetSize.small ? space.xs5 : space.zero;
    }

    double iconBox(WidgetSize step) => switch (step) {
      WidgetSize.small => 16,
      WidgetSize.medium => 20,
      _ => 24,
    };

    for (final style in const [
      StratumTabsStyle.underline,
      StratumTabsStyle.filled,
    ]) {
      for (final step in _steps) {
        testWidgets('a ${style.name} ${step.name} icon tab keeps its height, '
            'padding, icon box, icon-to-label gap, and text style', (
          tester,
        ) async {
          await tester.pumpWidget(
            bar(3, style: style, size: step, selectedIndex: 1),
          );

          final theme = _tokens(tester);
          for (var index = 0; index < 3; index++) {
            final part = _parts.at(index);
            final icon = find.descendant(of: part, matching: iconFinder);
            final label = find.descendant(
              of: part,
              matching: find.text('Tab $index'),
            );
            final face = tester.getRect(
              find
                  .descendant(of: part, matching: find.byType(ContainerLayout))
                  .at(1),
            );
            final iconRect = tester.getRect(icon);
            final labelRect = tester.getRect(label);
            final inset = padding(theme, style, step);
            final left = math.min(iconRect.left, labelRect.left) - face.left;
            expect(face.height, height(style, step));
            expect(iconRect.top - face.top, greaterThanOrEqualTo(inset.top));
            expect(
              face.bottom - labelRect.bottom,
              greaterThanOrEqualTo(inset.bottom),
            );
            expect(left, inset.start);
            expect(tester.getSize(icon), Size.square(iconBox(step)));
            expect(
              tester.getRect(label).top - tester.getRect(icon).bottom,
              gap(theme, style, step),
            );
            expect(tester.getCenter(icon).dx, tester.getCenter(label).dx);
            final text = tester.widget<Text>(label);
            expect(text.style!.fontSize, _fontSize(tester, step));
            expect(text.style!.color, theme.color.text.defaults.primary);
            final context = tester.element(find.byType(StratumTabs));
            final scale = switch (step) {
              WidgetSize.small => StratumTextStyle.body.s12,
              WidgetSize.medium => StratumTextStyle.body.s14,
              _ => StratumTextStyle.body.s16,
            };
            expect(
              text.style!.fontWeight,
              (index == 1 ? scale.medium : scale).build(context).fontWeight,
            );
          }
        });
      }
    }

    for (final style in StratumTabsStyle.values) {
      for (final step in _steps) {
        testWidgets('a ${style.name} ${step.name} icon tab is as wide as its '
            'label and padding', (tester) async {
          await tester.pumpWidget(bar(3, style: style, size: step));

          final sides = padding(_tokens(tester), style, step).horizontal;
          for (var index = 0; index < 3; index++) {
            final label = tester.getSize(find.text('Tab $index'));
            expect(
              _paintedSize(tester, _parts.at(index)).width,
              label.width + sides,
            );
          }
        });
      }
    }

    for (final step in _steps) {
      testWidgets('an underline ${step.name} icon tab with a one-letter label '
          'is as wide as its icon and padding', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumTabs(
              items: const [
                StratumTabItem(
                  label: 'A',
                  icon: Icon(PhosphorIconsRegular.gear, key: iconKey),
                ),
              ],
              selectedIndex: 0,
              style: StratumTabsStyle.underline,
              size: step,
              iconPosition: StratumTabIconPosition.top,
            ),
          ),
        );

        final sides = padding(
          _tokens(tester),
          StratumTabsStyle.underline,
          step,
        ).horizontal;
        expect(_paintedSize(tester, _parts).width, iconBox(step) + sides);
      });
    }

    testWidgets('a start icon adds no semantics node and its own label is not '
        'read', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          themedHost(
            StratumTabs(
              items: [
                StratumTabItem(
                  label: 'Tab 0',
                  icon: Semantics(
                    label: 'Gear picture',
                    child: const Icon(PhosphorIconsRegular.gear),
                  ),
                ),
              ],
              selectedIndex: 0,
            ),
          ),
        );

        expect(find.bySemanticsLabel('Gear picture'), findsNothing);
        expect(find.bySemanticsLabel('Tab 0, tab 1 of 1'), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });
  });
}

/// The platforms whose tap size differs.
const _tapSizePlatforms = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
  TargetPlatform.macOS,
});

/// The hit area of the close button of tab [tab], in global coordinates.
Rect _closeHitRect(WidgetTester tester, int tab) {
  final target = tester.renderObject<RenderCloseTarget>(
    find.descendant(of: _parts.at(tab), matching: find.byType(CloseTargetBox)),
  );
  return MatrixUtils.transformRect(target.getTransformTo(null), target.hitRect);
}

/// The hit area of the only close target on screen, in global coordinates.
Rect _closeHitRectOf(WidgetTester tester) {
  final target = tester.renderObject<RenderCloseTarget>(
    find.byType(CloseTargetBox),
  );
  return MatrixUtils.transformRect(target.getTransformTo(null), target.hitRect);
}

void _trackAlongTheBar() {
  for (final direction in TextDirection.values) {
    testWidgets('a bar wider than its tabs keeps its track the whole length '
        'of the bar in ${direction.name} text', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumTabs(
            items: [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(label: 'Tab 1'),
            ],
            selectedIndex: 0,
            customWidth: 400,
          ),
          textDirection: direction,
        ),
      );

      final bar = tester.getRect(find.byType(TabsTrack));
      expect(bar.width, 400);
      expect(_trackRect(tester).left, bar.left);
      expect(_trackRect(tester).right, bar.right);
    });
  }

  testWidgets('a vertical bar measures a tab whose icon holds a '
      'LayoutBuilder', (tester) async {
    await tester.pumpWidget(
      themedHost(
        StratumTabs(
          items: [
            StratumTabItem(
              label: 'Tab 0',
              icon: LayoutBuilder(
                builder: (context, constraints) =>
                    const SizedBox.square(dimension: 16),
              ),
            ),
            const StratumTabItem(label: 'Tab 1'),
          ],
          selectedIndex: 0,
          direction: StratumTabsDirection.vertical,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(_trackRect(tester).height, greaterThan(0));
  });
}

void _barWidth() {
  group('the width of a bar along its axis', () {
    for (final style in StratumTabsStyle.values) {
      testWidgets('a horizontal ${style.name} bar in a wide parent is as wide '
          'as its tabs and the track around them', (tester) async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: StratumTabs(
                items: const [
                  StratumTabItem(label: 'Tab 0'),
                  StratumTabItem(label: 'Tab 1'),
                ],
                selectedIndex: 0,
                style: style,
              ),
            ),
          ),
        );

        final bar = tester.getRect(find.byType(StratumTabs));
        final tabs = _paintedRect(
          tester,
          _parts.at(0),
        ).expandToInclude(_paintedRect(tester, _parts.at(1)));
        expect(bar.width, lessThan(700));
        expect(bar.width, moreOrLessEquals(tabs.width + 2 * tabs.left));
      });
    }
  });
}

void _customWidth() {
  // A horizontal bar of a custom width is wider than its tabs, and a vertical
  // one of a custom width ignores the column width.
  for (final (direction, width) in [
    (StratumTabsDirection.horizontal, 500.0),
    (StratumTabsDirection.vertical, 300.0),
  ]) {
    testWidgets('a custom width sets the width of a ${direction.name} bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Align(
            alignment: Alignment.topLeft,
            child: StratumTabs(
              items: const [
                StratumTabItem(label: 'Tab 0'),
                StratumTabItem(label: 'Tab 1'),
              ],
              selectedIndex: 0,
              direction: direction,
              customWidth: width,
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(StratumTabs)).width, width);
    });
  }

  testWidgets('a bar keeps its scroll offset and focus when the custom width '
      'is set and cleared', (tester) async {
    Widget host(double? width) => themedHost(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 240,
          child: StratumTabs(
            items: [
              for (var i = 0; i < 10; i++) StratumTabItem(label: 'Tab $i'),
            ],
            selectedIndex: 0,
            customWidth: width,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpWidget(host(null));
    Focus.of(tester.element(find.byType(TabsTrack))).requestFocus();
    await tester.pump();
    _scrollPosition(tester).jumpTo(120);
    await tester.pump();

    await tester.pumpWidget(host(240));
    await tester.pump();

    expect(_scrollPosition(tester).pixels, 120);
    expect(_barHasFocus(), isTrue);

    await tester.pumpWidget(host(null));
    await tester.pump();

    expect(_scrollPosition(tester).pixels, 120);
    expect(_barHasFocus(), isTrue);
  });
}

void _tapTargets() {
  group('the tap size of a tab and its close button', () {
    testWidgets('target size: every tab and close button meets the platform '
        'tap sizes', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(const _ClosableBar(events: [])));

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

    testWidgets(
      'target size: a tab and its close button take the tap size of the '
      'platform and paint at their own size',
      (tester) async {
        final handle = tester.ensureSemantics();
        final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
        for (final step in _steps) {
          await tester.pumpWidget(
            themedHost(_ClosableBar(events: const [], selected: 1, size: step)),
          );
          await tester.pumpAndSettle();
          final painted = _height(StratumTabsStyle.filled, step);

          await expectLater(
            tester,
            meetsGuideline(MinimumTapTargetGuideline(size: minimum, link: '')),
          );
          for (var index = 0; index < 3; index++) {
            final part = _parts.at(index);
            final node = tester.getSemantics(part).rect.size;
            expect(node.height, greaterThanOrEqualTo(minimum.height));
            expect(
              tester.getSize(part).height,
              math.max(painted, minimum.height),
            );
            expect(_paintedSize(tester, part).height, painted);
            expect(tester.getCenter(_faceOf(part)), tester.getCenter(part));
            final hit = _closeHitRect(tester, index);
            expect(hit.width, greaterThanOrEqualTo(minimum.width));
            expect(hit.height, greaterThanOrEqualTo(minimum.height));
            final close = tester.getSemantics(_closeButton(index)).rect.size;
            expect(close.width, greaterThanOrEqualTo(minimum.width));
            expect(close.height, greaterThanOrEqualTo(minimum.height));
            expect(
              tester.getSize(_closeButton(index)),
              Size.square(step == WidgetSize.small ? 16 : 24),
            );
            expect(tester.getSize(_closeGlyph(index)), const Size.square(7));
          }
          expect(
            _trackRect(tester).size.height,
            painted + 2 * _tokens(tester).space.xs4,
          );
        }
        handle.dispose();
      },
      variant: _tapSizePlatforms,
    );

    testWidgets(
      'the filled track paints at the height of the tabs plus its padding, '
      'inside the footprint the tap size gives the bar',
      (tester) async {
        await tester.pumpWidget(_tabs(3, selectedIndex: 1));
        final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
        final pad = _tokens(tester).space.xs4;
        final painted = _height(StratumTabsStyle.filled, WidgetSize.medium);

        expect(_trackRect(tester).size.height, painted + 2 * pad);
        expect(
          tester.getSize(find.byType(StratumTabs)).height,
          math.max(painted, minimum.height) + 2 * pad,
        );
        expect(
          _trackRect(tester).center.dy,
          tester.getCenter(find.byType(StratumTabs)).dy,
        );
        expect(
          tester.getRect(find.byType(TabsIndicator)),
          _paintedRect(tester, _parts.at(1)),
        );
      },
      variant: _tapSizePlatforms,
    );

    testWidgets(
      'the underline of the selected tab sits on the hairline of the bar',
      (tester) async {
        await tester.pumpWidget(
          _tabs(3, style: StratumTabsStyle.underline, selectedIndex: 1),
        );

        final tab = _paintedRect(tester, _parts.at(1));
        final hairline = _trackRect(tester);
        expect(tester.getRect(find.byType(TabsIndicator)), tab);
        expect(hairline.top, tab.top);
        expect(hairline.bottom, tab.bottom + 1);
        expect(hairline.left, tester.getRect(find.byType(StratumTabs)).left);
        expect(hairline.right, tester.getRect(find.byType(StratumTabs)).right);
      },
      variant: _tapSizePlatforms,
    );

    testWidgets(
      'a tap in the hit area of a close button, outside its glyph, closes '
      'the tab and does not select it',
      (tester) async {
        final events = <String>[];
        await tester.pumpWidget(
          themedHost(_ClosableBar(events: events, selected: 0)),
        );
        final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
        final glyph = tester.getRect(_closeButton(2));

        await tester.tapAt(glyph.center + Offset(0, minimum.height / 2 - 2));

        expect(events, ['close 2']);
      },
      variant: _tapSizePlatforms,
    );

    for (final (style, size) in [
      (StratumTabsStyle.filled, WidgetSize.small),
      (StratumTabsStyle.outline, WidgetSize.small),
    ]) {
      testWidgets(
        'a tap just inside the next ${style.name} ${size.name} tab selects '
        'it, not the close button whose hit area reaches it',
        (tester) async {
          final events = <String>[];
          await tester.pumpWidget(
            themedHost(
              _ClosableBar(
                events: events,
                selected: 2,
                size: size,
                style: style,
              ),
            ),
          );
          final next = tester.getRect(_parts.at(1));
          expect(_closeHitRect(tester, 0).right, greaterThan(next.left + 1));

          await tester.tapAt(Offset(next.left + 1, next.center.dy));

          expect(events, ['selected 1']);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.android),
      );
    }

    testWidgets(
      'a tap inside a tab belongs to that tab before the hit area a later '
      'tab spills back into it',
      (tester) async {
        final taps = <String>[];
        Widget tab(String name, double width, {bool spills = false}) =>
            CloseHitRedirect(
              child: SizedBox(
                width: width,
                height: 48,
                child: Stack(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => taps.add(name),
                    ),
                    if (spills)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: CloseTargetBox(
                          footprint: const Size.square(16),
                          target: const Size.square(48),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => taps.add('close'),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: TabsStrip(
                gap: 0,
                position: const AlwaysStoppedAnimation<double>(0),
                indicator: const SizedBox.shrink(),
                tabs: [tab('first', 100), tab('second', 40, spills: true)],
              ),
            ),
          ),
        );
        final first = tester.getRect(find.byType(CloseHitRedirect).first);
        expect(_closeHitRectOf(tester).left, lessThan(first.right - 1));

        await tester.tapAt(Offset(first.right - 1, first.center.dy));

        expect(taps, ['first']);
      },
    );

    testWidgets('a frame of the indicator slide lays out no tab strip, and '
        'the indicator still sits between two tabs halfway', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      await tester.pumpWidget(_tabs(3, selectedIndex: 0, theme: theme));
      await tester.pumpWidget(_tabs(3, selectedIndex: 2, theme: theme));
      await tester.pump();
      final strip = tester.renderObject<RenderTabsStrip>(
        find.byType(TabsStrip),
      );
      final before = strip.layoutCount;

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      final middle = tester.getRect(find.byType(TabsIndicator));

      expect(strip.layoutCount, before);
      expect(middle.left, greaterThan(_paintedRect(tester, _parts.at(0)).left));
      expect(middle.left, lessThan(_paintedRect(tester, _parts.at(2)).left));

      await tester.pump(const Duration(milliseconds: 300));

      expect(strip.layoutCount, before);
      expect(
        tester.getRect(find.byType(TabsIndicator)),
        _paintedRect(tester, _parts.at(2)),
      );
    });

    testWidgets('the indicator follows a resize of the tabs', (tester) async {
      Widget bar(WidgetSize size) => themedHost(
        StratumTabs(
          items: const [
            StratumTabItem(label: 'Tab 0'),
            StratumTabItem(label: 'Tab 1'),
          ],
          selectedIndex: 1,
          size: size,
        ),
      );
      await tester.pumpWidget(bar(WidgetSize.small));
      await tester.pumpAndSettle();

      await tester.pumpWidget(bar(WidgetSize.large));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byType(TabsIndicator)),
        _paintedRect(tester, _parts.at(1)),
      );
    });

    testWidgets(
      'a vertical filled track ends with the first and last tab it holds, '
      'not with the padding the tap size gives them',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            const StratumTabs(
              items: [
                StratumTabItem(label: 'Tab 0'),
                StratumTabItem(label: 'Tab 1'),
                StratumTabItem(label: 'Tab 2'),
              ],
              selectedIndex: 0,
              direction: StratumTabsDirection.vertical,
              size: WidgetSize.small,
            ),
          ),
        );
        final pad = _tokens(tester).space.xs4;

        final track = _trackRect(tester);
        expect(track.top, _paintedRect(tester, _parts.first).top - pad);
        expect(track.bottom, _paintedRect(tester, _parts.last).bottom + pad);
      },
      variant: _tapSizePlatforms,
    );

    testWidgets('the track follows the tabs when the bar sits in a box of a '
        'fixed size', (tester) async {
      Widget bar({WidgetSize? size, double scale = 1}) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(
          SizedBox(
            width: 400,
            height: 120,
            child: StratumTabs(
              items: const [
                StratumTabItem(label: 'Tab 0'),
                StratumTabItem(label: 'Tab 1'),
              ],
              selectedIndex: 0,
              size: size,
            ),
          ),
        ),
      );
      final pad = _tokens(await _pumped(tester, bar())).space.xs4;
      expect(_trackRect(tester).size.height, 32 + 2 * pad);

      await tester.pumpWidget(bar(size: WidgetSize.large));
      await tester.pumpAndSettle();
      expect(_trackRect(tester).size.height, 40 + 2 * pad);

      await tester.pumpWidget(bar(size: WidgetSize.large, scale: 2));
      await tester.pumpAndSettle();
      expect(
        _trackRect(tester).size.height,
        _paintedSize(tester, _parts.first).height + 2 * pad,
      );
      expect(_trackRect(tester).size.height, greaterThan(40 + 2 * pad));
    });
  });
}

Future<WidgetTester> _pumped(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  return tester;
}

void _selectionAndClose() {
  group('selecting and closing a tab', () {
    testWidgets('a tap on a tab calls onSelected with its index', (
      tester,
    ) async {
      final picked = <int>[];
      await tester.pumpWidget(
        themedHost(
          StratumTabs(
            items: const [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(label: 'Tab 1'),
              StratumTabItem(label: 'Tab 2'),
            ],
            selectedIndex: 0,
            onSelected: picked.add,
          ),
        ),
      );

      await tester.tap(find.text('Tab 2'));

      expect(picked, [2]);
    });

    testWidgets('a tap on a disabled tab calls no callback, by pointer or by '
        'a screen reader tap, while an enabled tab still taps', (tester) async {
      final handle = tester.ensureSemantics();
      final picked = <int>[];
      await tester.pumpWidget(
        themedHost(
          StratumTabs(
            items: const [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(label: 'Tab 1', disabled: true),
            ],
            selectedIndex: 0,
            onSelected: picked.add,
          ),
        ),
      );

      await tester.tap(find.text('Tab 1'), warnIfMissed: false);
      await tester.pump();

      expect(picked, isEmpty);
      expect(
        _tabNode(tester, 1).getSemanticsData().hasAction(SemanticsAction.tap),
        isFalse,
      );
      await tester.tap(find.text('Tab 0'));
      expect(picked, [0]);
      handle.dispose();
    });

    testWidgets('closing the selected middle tab selects and focuses the tab '
        'that moves into its slot', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(_ClosableBar(events: events, selected: 1)),
      );

      await tester.tap(_closeButton(1));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(events, ['close 1', 'selected 1']);
      expect(_parts, findsNWidgets(2));
      expect(find.text('Tab 1'), findsNothing);
      expect(_selectedTabIndex(tester), 1);
      expect(find.text('Tab 2'), findsOneWidget);
      expect(_barHasFocus(), isTrue);
    });

    testWidgets('closing the selected last tab selects and focuses the '
        'previous one', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(_ClosableBar(events: events, selected: 2)),
      );

      await tester.tap(_closeButton(2));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(events, ['close 2', 'selected 1']);
      expect(_parts, findsNWidgets(2));
      expect(_selectedTabIndex(tester), 1);
      expect(_barHasFocus(), isTrue);
    });

    testWidgets('closing the only tab calls onClose and no onSelected', (
      tester,
    ) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(_ClosableBar(events: events, count: 1)),
      );

      await tester.tap(_closeButton(0));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(events, ['close 0']);
      expect(_parts, findsNothing);
    });

    testWidgets('closing a tab before the selected one keeps the same tab '
        'selected at its shifted slot', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(_ClosableBar(events: events, selected: 2)),
      );
      final selectedWeight = _labelWeight(tester, 'Tab 2');
      expect(_labelWeight(tester, 'Tab 1'), isNot(selectedWeight));

      await tester.tap(_closeButton(0));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(events, ['close 0', 'selected 1']);
      expect(_parts, findsNWidgets(2));
      expect(_selectedTabIndex(tester), 1);
      expect(find.text('Tab 2'), findsOneWidget);
      expect(_labelWeight(tester, 'Tab 2'), selectedWeight);
      expect(_labelWeight(tester, 'Tab 1'), isNot(selectedWeight));
    });

    testWidgets('closing a tab before the selected one leaves focus on the '
        'selected tab', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(_ClosableBar(events: events, selected: 2)),
      );
      Focus.of(tester.element(find.byType(TabsTrack))).requestFocus();
      await tester.pump();
      expect(_barHasFocus(), isTrue);

      await tester.tap(_closeButton(0));
      await tester.pump();
      await tester.pump();

      expect(_barHasFocus(), isTrue);
      expect(_selectedTabIndex(tester), 1);
      expect(find.text('Tab 2'), findsOneWidget);
    });

    testWidgets('closing a tab before the selected one moves no focus when '
        'focus sat elsewhere', (tester) async {
      final events = <String>[];
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        themedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(focusNode: other, child: const SizedBox(height: 10)),
              _ClosableBar(events: events, selected: 2),
            ],
          ),
        ),
      );
      other.requestFocus();
      await tester.pump();

      await tester.tap(_closeButton(0));
      await tester.pump();
      await tester.pump();

      expect(other.hasFocus, isTrue);
      expect(_barHasFocus(), isFalse);
    });

    testWidgets('closing a tab after the selected one calls onClose only', (
      tester,
    ) async {
      final events = <String>[];
      await tester.pumpWidget(themedHost(_ClosableBar(events: events)));

      await tester.tap(_closeButton(2));
      await tester.pump();
      await tester.pump();

      expect(events, ['close 2']);
      expect(_parts, findsNWidgets(2));
      expect(_selectedTabIndex(tester), 0);
    });

    testWidgets('a close button with no onClose draws the glyph and adds no '
        'semantics node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_tabs(2, closable: true));

      expect(find.bySemanticsLabel('Close'), findsNothing);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('a tap on the glyph of a close button with no onClose selects '
        'that tab and closes nothing', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          StratumTabs(
            items: const [
              StratumTabItem(label: 'Tab 0', closable: true),
              StratumTabItem(label: 'Tab 1'),
              StratumTabItem(label: 'Tab 2'),
            ],
            selectedIndex: 2,
            onSelected: (index) => events.add('selected $index'),
          ),
        ),
      );

      await tester.tap(_closeGlyph(0));

      expect(events, ['selected 0']);
    });

    for (final (locale, label) in const [
      (Locale('en'), 'Close'),
      (Locale('th'), 'ปิด'),
    ]) {
      testWidgets('screen reader: the close button reads the built-in label '
          'in ${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            Localizations(
              locale: locale,
              delegates: const [DefaultWidgetsLocalizations.delegate],
              child: const _ClosableBar(events: []),
            ),
          ),
        );

        expect(tester.getSemantics(_closeGlyph(0)).label, label);
        handle.dispose();
      });
    }

    testWidgets('screen reader: the close button is a button with a tap '
        'action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(const _ClosableBar(events: [])));

      final data = tester.getSemantics(_closeGlyph(0)).getSemanticsData();

      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('screen reader: a set closeButtonLabel replaces the built-in '
        'label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(const _ClosableBar(events: [], closeButtonLabel: 'Dismiss')),
      );

      expect(tester.getSemantics(_closeGlyph(0)).label, 'Dismiss');
      handle.dispose();
    });

    test('an empty closeButtonLabel asserts and names the prop', () {
      expect(
        () => StratumTabs(
          items: const [StratumTabItem(label: 'Tab')],
          selectedIndex: 0,
          closeButtonLabel: '',
        ),
        throwsAssertionNaming('StratumTabs.closeButtonLabel'),
      );
    });

    testWidgets('keyboard and focus: the bar is one Tab stop however many tabs '
        'and close buttons it has', (tester) async {
      await tester.pumpWidget(themedHost(const _ClosableBar(events: [])));

      final scope = FocusScope.of(tester.element(find.byType(StratumTabs)));
      final stops = scope.traversalDescendants.where(
        (node) => node.canRequestFocus,
      );

      expect(stops, hasLength(1));
    });

    testWidgets('keyboard and focus: an overflowing bar is one Tab stop', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(const _NarrowBar()));

      final scope = FocusScope.of(tester.element(find.byType(StratumTabs)));
      final stops = scope.traversalDescendants.where(
        (node) => node.canRequestFocus,
      );

      expect(stops, hasLength(1));
    });
  });
}

/// A bar of ten tabs in a parent of [width] px, a Developer's list whose
/// selected index follows every tap.
class _NarrowBar extends StatefulWidget {
  const new({
    this.width = 240,
    this.selected = 0,
    this.direction = StratumTabsDirection.horizontal,
    this.style,
  });

  final double width;
  final int selected;
  final StratumTabsDirection direction;

  /// Null draws underline, or filled when vertical.
  final StratumTabsStyle? style;

  @override
  State<_NarrowBar> createState() => _NarrowBarState();
}

class _NarrowBarState extends State<_NarrowBar> {
  late int selected = widget.selected;

  @override
  void didUpdateWidget(_NarrowBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) selected = widget.selected;
  }

  @override
  Widget build(BuildContext context) {
    final vertical = widget.direction == StratumTabsDirection.vertical;
    return SizedBox(
      width: vertical ? null : widget.width,
      height: vertical ? widget.width : null,
      child: StratumTabs(
        items: [for (var i = 0; i < 10; i++) StratumTabItem(label: 'Tab $i')],
        selectedIndex: selected,
        direction: widget.direction,
        style:
            widget.style ??
            (vertical ? StratumTabsStyle.filled : StratumTabsStyle.underline),
        onSelected: (index) => setState(() => selected = index),
      ),
    );
  }
}

/// The box the bar scrolls inside.
Finder get _viewport => find.byType(SingleChildScrollView);

ScrollPosition _scrollPosition(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable)).position;

int _selectedIndex(WidgetTester tester) =>
    tester.widget<StratumTabs>(find.byType(StratumTabs)).selectedIndex;

/// Ten tabs [width] px wide that log each callback in [events].
Widget _clickedBar(
  List<String> events,
  double width, {
  bool closable = false,
}) => SizedBox(
  width: width,
  child: _KeyedBar(
    events: events,
    count: 10,
    closable: closable,
    withClose: closable,
  ),
);

/// How far the middle of the tab at [index] is from the middle of the bar.
Offset _fromMiddle(WidgetTester tester, int index) =>
    tester.getRect(_parts.at(index)).center - tester.getRect(_viewport).center;

/// Clicks each of [indexes] in turn with a mouse, on the part of it that shows.
Future<void> _clickAlong(WidgetTester tester, List<int> indexes) async {
  for (final index in indexes) {
    final shown = tester
        .getRect(_parts.at(index))
        .intersect(tester.getRect(_viewport));
    expect(shown.width, greaterThan(1), reason: 'Tab $index does not show');
    await tester.tapAt(shown.center, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
  }
}

void _overflowAndSlide() {
  group('an overflowing bar and the sliding indicator', () {
    testWidgets('ten tabs in a narrow parent scroll along the bar and the '
        'last one is hidden until it is selected', (tester) async {
      await tester.pumpWidget(themedHost(const _NarrowBar()));

      final viewport = tester.getRect(_viewport);

      expect(tester.takeException(), isNull);
      expect(_scrollPosition(tester).maxScrollExtent, greaterThan(0));
      expect(tester.getRect(_parts.at(9)).left, greaterThan(viewport.right));
    });

    testWidgets('an overflowing bar paints its tabs and indicator inside its '
        'own edge', (tester) async {
      await tester.pumpWidget(themedHost(const _NarrowBar()));

      expect(
        tester.renderObject(_viewport),
        paints..clipRect(rect: Offset.zero & tester.getSize(_viewport)),
      );
    });

    testWidgets('selecting the last tab of an overflowing bar scrolls it '
        'into view', (tester) async {
      await tester.pumpWidget(themedHost(const _NarrowBar()));
      await tester.pumpWidget(themedHost(const _NarrowBar(selected: 9)));
      await tester.pumpAndSettle();

      final viewport = tester.getRect(_viewport);
      final last = tester.getRect(_parts.at(9));

      expect(last.right, lessThanOrEqualTo(viewport.right + 0.01));
      expect(last.left, greaterThanOrEqualTo(viewport.left));
    });

    // An outline mark jumps, and its bar still scrolls with the motion.
    for (final style in [
      StratumTabsStyle.underline,
      StratumTabsStyle.outline,
    ]) {
      testWidgets('the scroll of a ${style.name} bar to the selected tab runs '
          'on the theme fast duration', (tester) async {
        final theme = motionTheme(
          fast: const Duration(milliseconds: 1000),
          normal: const Duration(milliseconds: 100),
        );
        await tester.pumpWidget(
          themedHost(_NarrowBar(style: style), theme: theme),
        );
        await tester.pumpWidget(
          themedHost(_NarrowBar(selected: 9, style: style), theme: theme),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        final halfway = _scrollPosition(tester).pixels;

        await tester.pumpAndSettle();

        expect(halfway, greaterThan(0));
        expect(halfway, lessThan(_scrollPosition(tester).pixels));
      });
    }

    testWidgets('a bar built with an off-screen selection starts with it in '
        'view', (tester) async {
      await tester.pumpWidget(themedHost(const _NarrowBar(selected: 8)));
      await tester.pumpAndSettle();

      final viewport = tester.getRect(_viewport);
      final tab = tester.getRect(_parts.at(8));

      expect(tab.right, lessThanOrEqualTo(viewport.right + 0.01));
    });

    testWidgets('a parent that shrinks scrolls the selected tab back into '
        'view', (tester) async {
      await tester.pumpWidget(themedHost(const _NarrowBar(selected: 9)));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        themedHost(const _NarrowBar(width: 150, selected: 9)),
      );
      await tester.pumpAndSettle();

      final viewport = tester.getRect(_viewport);
      final last = tester.getRect(_parts.at(9));

      expect(viewport.width, 150);
      expect(last.right, lessThanOrEqualTo(viewport.right + 0.01));
    });

    for (final (name, endsAtEdge) in const [
      ('cuts a tab at its edge', false),
      ('ends a tab exactly at its edge', true),
    ]) {
      testWidgets(
        'pointer and drag: mouse clicks on the tabs that show reach the last '
        'tab and then the first in a bar that $name',
        (tester) async {
          var width = 200.0;
          await tester.pumpWidget(themedHost(_NarrowBar(width: width)));
          if (endsAtEdge) {
            width =
                tester.getRect(_parts.at(2)).right -
                tester.getRect(_viewport).left;
            await tester.pumpWidget(themedHost(_NarrowBar(width: width)));
            await tester.pumpAndSettle();
          }

          await _clickAlong(tester, [for (var i = 1; i < 10; i++) i]);
          expect(_selectedIndex(tester), 9);
          await _clickAlong(tester, [for (var i = 8; i >= 0; i--) i]);

          expect(_selectedIndex(tester), 0);
          expect(_scrollPosition(tester).pixels, 0);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }

    testWidgets('a vertical bar taller than its parent scrolls down to the '
        'selected tab', (tester) async {
      const bar = _NarrowBar(
        width: 120,
        direction: StratumTabsDirection.vertical,
      );
      await tester.pumpWidget(themedHost(bar));
      await tester.pumpWidget(
        themedHost(
          const _NarrowBar(
            width: 120,
            selected: 9,
            direction: StratumTabsDirection.vertical,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewport = tester.getRect(_viewport);

      expect(_scrollPosition(tester).maxScrollExtent, greaterThan(0));
      expect(
        tester.getRect(_parts.at(9)).bottom,
        lessThanOrEqualTo(viewport.bottom + 0.01),
      );
    });

    for (final (name, direction, textDirection) in const [
      (
        'a right-to-left horizontal bar',
        StratumTabsDirection.horizontal,
        TextDirection.rtl,
      ),
      ('a vertical bar', StratumTabsDirection.vertical, TextDirection.ltr),
      (
        'a vertical bar in right-to-left text',
        StratumTabsDirection.vertical,
        TextDirection.rtl,
      ),
    ]) {
      testWidgets('selection reveals a hidden tab on $name, at the far end '
          'and back at the first', (tester) async {
        Widget bar(int selected) => themedHost(
          _NarrowBar(width: 120, selected: selected, direction: direction),
          textDirection: textDirection,
        );
        bool inView(int index) {
          final viewport = tester.getRect(_viewport);
          final tab = tester.getRect(_parts.at(index));
          return direction == StratumTabsDirection.vertical
              ? tab.top >= viewport.top - 0.01 &&
                    tab.bottom <= viewport.bottom + 0.01
              : tab.left >= viewport.left - 0.01 &&
                    tab.right <= viewport.right + 0.01;
        }

        await tester.pumpWidget(bar(0));
        await tester.pumpWidget(bar(9));
        await tester.pumpAndSettle();
        final atEnd = inView(9);
        await tester.pumpWidget(bar(0));
        await tester.pumpAndSettle();

        expect(atEnd, isTrue);
        expect(inView(0), isTrue);
        expect(_scrollPosition(tester).pixels, 0);
      });
    }

    for (final (name, direction, textDirection) in const [
      ('a horizontal bar', StratumTabsDirection.horizontal, TextDirection.ltr),
      (
        'a right-to-left horizontal bar',
        StratumTabsDirection.horizontal,
        TextDirection.rtl,
      ),
      ('a vertical bar', StratumTabsDirection.vertical, TextDirection.ltr),
    ]) {
      testWidgets('selection brings a middle tab to the middle from either '
          'side on $name', (tester) async {
        Widget bar(int selected) => themedHost(
          _NarrowBar(width: 120, selected: selected, direction: direction),
          textDirection: textDirection,
        );

        await tester.pumpWidget(bar(0));
        await tester.pumpWidget(bar(5));
        await tester.pumpAndSettle();
        final forward = _fromMiddle(tester, 5);
        await tester.pumpWidget(bar(9));
        await tester.pumpAndSettle();
        await tester.pumpWidget(bar(5));
        await tester.pumpAndSettle();
        final backward = _fromMiddle(tester, 5);

        expect(forward.distance, closeTo(0, 0.5));
        expect(backward.distance, closeTo(0, 0.5));
      });
    }

    testWidgets('selecting a tab already in view brings it to the middle', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(const _NarrowBar(width: 300)));
      final viewport = tester.getRect(_viewport);
      expect(tester.getRect(_parts.at(2)).right, lessThan(viewport.right));

      await tester.pumpWidget(
        themedHost(const _NarrowBar(width: 300, selected: 2)),
      );
      await tester.pumpAndSettle();

      expect(_fromMiddle(tester, 2).distance, closeTo(0, 0.5));
    });

    testWidgets('a bar built with a middle selection starts with it in the '
        'middle, and keeps it there when its parent shrinks', (tester) async {
      await tester.pumpWidget(themedHost(const _NarrowBar(selected: 5)));
      await tester.pump();
      final first = _fromMiddle(tester, 5);

      await tester.pumpWidget(
        themedHost(const _NarrowBar(width: 150, selected: 5)),
      );
      await tester.pumpAndSettle();

      expect(first.distance, closeTo(0, 0.5));
      expect(tester.getRect(_viewport).width, 150);
      expect(_fromMiddle(tester, 5).distance, closeTo(0, 0.5));
    });

    testWidgets('a bar that fits its row starts no scroll on a selection', (
      tester,
    ) async {
      var scrolls = 0;
      Widget bar(int selected) => themedHost(
        NotificationListener<ScrollStartNotification>(
          onNotification: (_) {
            scrolls++;
            return false;
          },
          child: StratumTabs(
            items: const [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(label: 'Tab 1'),
              StratumTabItem(label: 'Tab 2'),
            ],
            selectedIndex: selected,
          ),
        ),
      );
      await tester.pumpWidget(bar(0));

      await tester.pumpWidget(bar(2));
      await tester.pumpAndSettle();

      expect(_scrollPosition(tester).maxScrollExtent, 0);
      expect(scrolls, 0);
    });

    testWidgets('pointer and drag: a click while the bar still scrolls selects '
        'the tab under the pointer', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      await tester.pumpWidget(
        themedHost(const _NarrowBar(width: 300), theme: theme),
      );
      await tester.tapAt(
        tester.getRect(_parts.at(2)).center,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_scrollPosition(tester).isScrollingNotifier.value, isTrue);

      final shown = tester
          .getRect(_parts.at(3))
          .intersect(tester.getRect(_viewport));
      expect(shown.width, greaterThan(1));
      await tester.tapAt(shown.center, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      expect(_selectedIndex(tester), 3);
      expect(_fromMiddle(tester, 3).distance, closeTo(0, 0.5));
    });

    for (final (name, closable, width, index, into) in const [
      ('plain', false, 400.0, 3, 50.0),
      ('closable', true, 300.0, 1, 60.0),
    ]) {
      for (final gap in const [60, 200]) {
        testWidgets('pointer and drag: a second click at the same spot $gap ms '
            'after one that selected a $name tab does nothing', (tester) async {
          final events = <String>[];
          await tester.pumpWidget(
            themedHost(_clickedBar(events, width, closable: closable)),
          );
          final tab = tester.getRect(_parts.at(index));
          final spot = Offset(tab.left + into, tab.center.dy);

          await tester.tapAt(spot, kind: PointerDeviceKind.mouse);
          // A scroll starts in one frame and moves from the next.
          await tester.pump();
          await tester.pump();
          await tester.pump(Duration(milliseconds: gap));
          await tester.tapAt(spot, kind: PointerDeviceKind.mouse);
          await tester.pumpAndSettle();

          expect(events, ['selected $index']);
        });
      }
    }

    testWidgets('pointer and drag: a second click 3 px from the one that '
        'selected a tab does nothing', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(_clickedBar(events, 300, closable: true)),
      );
      final tab = tester.getRect(_parts.at(1));
      final spot = Offset(tab.left + 60, tab.center.dy);

      await tester.tapAt(spot, kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tapAt(
        spot + const Offset(3, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      expect(events, ['selected 1']);
    });

    testWidgets('pointer and drag: a third click 160 ms after a dropped one '
        'does nothing', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(_clickedBar(events, 300, closable: true)),
      );
      final tab = tester.getRect(_parts.at(1));
      final spot = Offset(tab.left + 60, tab.center.dy);

      for (var click = 0; click < 3; click++) {
        await tester.tapAt(spot, kind: PointerDeviceKind.mouse);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 160));
      }
      await tester.pumpAndSettle();

      expect(events, ['selected 1']);
    });

    for (final (name, change) in const [
      (
        'a far label grows',
        (width: 300.0, last: 'A much longer tab', count: 10),
      ),
      ('a tab is added', (width: 300.0, last: 'Tab 9', count: 11)),
      ('the bar narrows', (width: 290.0, last: 'Tab 9', count: 10)),
    ]) {
      testWidgets('a bar scrolled away from its selected tab stays there when '
          '$name', (tester) async {
        Widget bar({
          required double width,
          required String last,
          required int count,
        }) => themedHost(
          SizedBox(
            width: width,
            child: StratumTabs(
              items: [
                for (var i = 0; i < count; i++)
                  StratumTabItem(label: i == 9 ? last : 'Tab $i'),
              ],
              selectedIndex: 0,
              style: StratumTabsStyle.underline,
              onSelected: (_) {},
            ),
          ),
        );
        await tester.pumpWidget(bar(width: 300, last: 'Tab 9', count: 10));
        _scrollPosition(tester).jumpTo(230);
        await tester.pump();

        await tester.pumpWidget(
          bar(width: change.width, last: change.last, count: change.count),
        );
        await tester.pumpAndSettle();

        expect(_scrollPosition(tester).pixels, 230);
      });
    }

    for (final (name, before, selected, after, next) in const [
      (
        'a second tab with its label is added and selected',
        ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'New tab'],
        9,
        ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'New tab', 'New tab'],
        10,
      ),
      (
        'it closes and hands over to one with its label',
        ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'New tab', 'New tab'],
        8,
        ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'New tab'],
        8,
      ),
    ]) {
      testWidgets('a bar scrolled away from its selected tab brings the newly '
          'selected one into view when $name', (tester) async {
        Widget bar(List<String> labels, int selected) => themedHost(
          SizedBox(
            width: 300,
            child: StratumTabs(
              items: [for (final label in labels) StratumTabItem(label: label)],
              selectedIndex: selected,
              style: StratumTabsStyle.underline,
              onSelected: (_) {},
            ),
          ),
        );
        await tester.pumpWidget(bar(before, selected));
        _scrollPosition(tester).jumpTo(0);
        await tester.pump();

        await tester.pumpWidget(bar(after, next));
        await tester.pumpAndSettle();

        final viewport = tester.getRect(_viewport);
        final tab = tester.getRect(_parts.at(next));
        expect(viewport.expandToInclude(tab), viewport);
      });
    }

    testWidgets('pointer and drag: a bar that fits takes a second press on the '
        'next tab close to the first', (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        themedHost(
          StatefulBuilder(
            builder: (context, setState) => StratumTabs(
              items: [
                for (var i = 0; i < 4; i++) StratumTabItem(label: 'Tab $i'),
              ],
              selectedIndex: selected,
              direction: StratumTabsDirection.vertical,
              size: WidgetSize.small,
              onSelected: (index) => setState(() => selected = index),
            ),
          ),
        ),
      );
      final spot =
          tester.getRect(_parts.at(1)).bottomCenter - const Offset(0, 4);

      await tester.tapAt(spot, kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tapAt(
        spot + const Offset(0, 10),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      expect(selected, 2);
    });

    for (final (name, gap, moved) in const [
      ('at another spot 60 ms', 60, true),
      ('at the same spot 350 ms', 350, false),
    ]) {
      testWidgets('pointer and drag: a click $name after one that selected a '
          'tab acts', (tester) async {
        final events = <String>[];
        await tester.pumpWidget(themedHost(_clickedBar(events, 400)));
        final spot =
            tester.getRect(_parts.at(2)).centerLeft + const Offset(20, 0);

        await tester.tapAt(spot, kind: PointerDeviceKind.mouse);
        await tester.pump();
        await tester.pump();
        await tester.pump(Duration(milliseconds: gap));
        await tester.tapAt(
          moved ? tester.getRect(_parts.at(1)).center : spot,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();

        expect(events, hasLength(2));
      });
    }

    for (final (name, width, selected) in const [
      ('a hidden', 200.0, 5),
      ('a shown', 300.0, 2),
    ]) {
      testWidgets('the first frame of a bar with $name middle selection holds '
          'it in the middle', (tester) async {
        // Registered before the bar's own callbacks, so it reads the offset
        // this frame painted with.
        var painted = Offset.infinite;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => painted = _fromMiddle(tester, selected),
        );

        await tester.pumpWidget(
          themedHost(_NarrowBar(width: width, selected: selected)),
        );

        expect(painted.distance, closeTo(0, 0.5));
      });
    }

    testWidgets('pointer and drag: a bar resized during a drag follows the '
        'finger, and stays where the finger leaves it', (tester) async {
      await tester.pumpWidget(
        themedHost(const _NarrowBar(width: 300, selected: 5)),
      );
      await tester.pumpAndSettle();
      final finger = await tester.startGesture(tester.getCenter(_viewport));
      await finger.moveBy(const Offset(-40, 0));
      await finger.moveBy(const Offset(-40, 0));
      await tester.pumpWidget(
        themedHost(const _NarrowBar(width: 290, selected: 5)),
      );
      await tester.pumpAndSettle();
      final held = _scrollPosition(tester).pixels;

      await finger.moveBy(const Offset(-30, 0));
      await tester.pump();

      expect(_scrollPosition(tester).pixels, closeTo(held + 30, 0.5));
      final left = _scrollPosition(tester).pixels;
      await finger.up();
      await tester.pumpAndSettle();
      expect(_scrollPosition(tester).pixels, closeTo(left, 0.5));
    });

    testWidgets('pointer and drag: a touch that stops the scroll and selects '
        'nothing leaves the selected tab in the middle', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      await tester.pumpWidget(
        themedHost(const _NarrowBar(width: 300), theme: theme),
      );
      final spot = tester.getRect(_parts.at(2)).center;

      await tester.tapAt(spot);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(spot);
      await tester.pumpAndSettle();

      expect(_selectedIndex(tester), 2);
      expect(_fromMiddle(tester, 2).distance, closeTo(0, 0.5));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('text scale: a vertical bar whose tabs grow keeps the selected '
        'tab in the middle', (tester) async {
      Widget bar(double scale) => themedHost(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: const _NarrowBar(
            width: 192,
            selected: 5,
            direction: StratumTabsDirection.vertical,
          ),
        ),
      );
      await tester.pumpWidget(bar(1));
      await tester.pumpAndSettle();

      await tester.pumpWidget(bar(2));
      await tester.pumpAndSettle();

      expect(_fromMiddle(tester, 5).distance, closeTo(0, 0.5));
    });

    testWidgets('reduced motion: the selected tab is in the middle one frame '
        'after the selection', (tester) async {
      Widget bar(int selected) => themedHost(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _NarrowBar(selected: selected),
        ),
      );
      await tester.pumpWidget(bar(0));

      await tester.pumpWidget(bar(5));
      await tester.pump();

      expect(_fromMiddle(tester, 5).distance, closeTo(0, 0.5));
    });

    testWidgets('pointer and drag: a tap on a partly hidden tab scrolls it '
        'into view with no drag', (tester) async {
      await tester.pumpWidget(themedHost(const _NarrowBar()));
      final viewport = tester.getRect(_viewport);
      final partly = [for (var i = 0; i < 10; i++) tester.getRect(_parts.at(i))]
          .indexWhere(
            (rect) => rect.left < viewport.right && rect.right > viewport.right,
          );
      expect(partly, greaterThan(0));

      final hidden = tester.getRect(_parts.at(partly));
      await tester.tapAt(Offset(viewport.right - 2, hidden.center.dy));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(_parts.at(partly)).right,
        lessThanOrEqualTo(viewport.right + 0.01),
      );
      expect(_scrollPosition(tester).pixels, greaterThan(0));
    });

    testWidgets('the indicator is between two tabs halfway through the '
        'theme fast duration and under the new one at the end', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      await tester.pumpWidget(_tabs(3, selectedIndex: 0, theme: theme));

      await tester.pumpWidget(_tabs(3, selectedIndex: 2, theme: theme));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final middle = tester.getRect(find.byType(TabsIndicator));

      expect(middle.left, greaterThan(tester.getRect(_parts.at(0)).left));
      expect(middle.left, lessThan(tester.getRect(_parts.at(2)).left));

      await tester.pump(const Duration(milliseconds: 200));

      expect(
        tester.getRect(find.byType(TabsIndicator)),
        _paintedRect(tester, _parts.at(2)),
      );
    });

    testWidgets('reduced motion: the indicator is under the new tab after '
        'one pump', (tester) async {
      Widget host(int selected) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _tabs(
          3,
          selectedIndex: selected,
          theme: motionTheme(fast: const Duration(milliseconds: 400)),
        ),
      );
      await tester.pumpWidget(host(0));

      await tester.pumpWidget(host(2));

      expect(
        tester.getRect(find.byType(TabsIndicator)),
        _paintedRect(tester, _parts.at(2)),
      );
    });

    testWidgets('an outline indicator is under the new tab on the first '
        'frame after a selection, in either direction', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      for (final direction in StratumTabsDirection.values) {
        Widget bar(int selected) => themedHost(
          StratumTabs(
            items: [
              for (var i = 0; i < 3; i++) StratumTabItem(label: 'Tab $i'),
            ],
            selectedIndex: selected,
            style: StratumTabsStyle.outline,
            direction: direction,
          ),
          theme: theme,
        );
        await tester.pumpWidget(bar(0));

        await tester.pumpWidget(bar(2));

        expect(
          tester.getRect(find.byType(TabsIndicator)),
          _paintedRect(tester, _parts.at(2)),
          reason: direction.name,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('a bar that turns outline while its mark slides puts the '
        'mark under the selected tab at once', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      await tester.pumpWidget(_tabs(3, theme: theme));
      await tester.pumpWidget(_tabs(3, selectedIndex: 2, theme: theme));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pumpWidget(
        _tabs(
          3,
          selectedIndex: 2,
          style: StratumTabsStyle.outline,
          theme: theme,
        ),
      );

      expect(
        tester.getRect(find.byType(TabsIndicator)),
        _paintedRect(tester, _parts.at(2)),
      );
    });

    testWidgets('an outline selection paints both tabs their final fill and '
        'border on the first frame, in either direction', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      for (final direction in StratumTabsDirection.values) {
        Widget bar(int selected) => themedHost(
          StratumTabs(
            items: [
              for (var i = 0; i < 3; i++) StratumTabItem(label: 'Tab $i'),
            ],
            selectedIndex: selected,
            style: StratumTabsStyle.outline,
            direction: direction,
          ),
          theme: theme,
        );
        await tester.pumpWidget(bar(0));
        final tokens = _tokens(tester);

        await tester.pumpWidget(bar(2));

        expect(
          paintedFill(tester, _parts.at(0)),
          tokens.color.background.control.tab,
          reason: direction.name,
        );
        expect(
          _paintedBorder(tester, _parts.at(0)),
          TabPart.outsideBorder(tokens.color.border.defaults.normal),
          reason: direction.name,
        );
        expect(
          paintedFill(tester, _parts.at(2)),
          isNull,
          reason: direction.name,
        );
        expect(
          _paintedBorder(tester, _parts.at(2)),
          isNull,
          reason: direction.name,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('a hover on an outline tab still eases its fill, also after '
        'a selection moved off it', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      Widget bar(int selected) => _tabs(
        3,
        selectedIndex: selected,
        style: StratumTabsStyle.outline,
        theme: theme,
      );
      await tester.pumpWidget(bar(0));
      final tokens = _tokens(tester);
      final base = tokens.color.background.control.tab;
      final hovered = Color.alphaBlend(tokens.color.state.hoverLight, base);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      Future<void> expectEasedHover(int index) async {
        await mouse.moveTo(tester.getCenter(_parts.at(index)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          paintedFill(tester, _parts.at(index)),
          isNot(anyOf(base, hovered)),
        );
        await tester.pumpAndSettle();
        expect(paintedFill(tester, _parts.at(index)), hovered);
      }

      await expectEasedHover(1);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      await tester.pumpWidget(bar(2));
      await expectEasedHover(0);
    });

    testWidgets('a vertical bar slides its indicator down the column', (
      tester,
    ) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      Widget bar(int selected) => themedHost(
        StratumTabs(
          items: [for (var i = 0; i < 3; i++) StratumTabItem(label: 'Tab $i')],
          selectedIndex: selected,
          direction: StratumTabsDirection.vertical,
        ),
        theme: theme,
      );
      await tester.pumpWidget(bar(0));

      await tester.pumpWidget(bar(2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final middle = tester.getRect(find.byType(TabsIndicator));

      expect(middle.top, greaterThan(tester.getRect(_parts.at(0)).top));
      expect(middle.top, lessThan(tester.getRect(_parts.at(2)).top));
      expect(middle.left, tester.getRect(_parts.at(0)).left);
    });

    testWidgets('a right-to-left bar lays its tabs from the right a set gap '
        'apart', (tester) async {
      await tester.pumpWidget(
        _tabs(3, size: WidgetSize.medium, textDirection: TextDirection.rtl),
      );

      final first = tester.getRect(_parts.at(0));
      final second = tester.getRect(_parts.at(1));
      final third = tester.getRect(_parts.at(2));

      expect(first.left, greaterThan(second.left));
      expect(second.left, greaterThan(third.left));
      expect(first.left - second.right, _tokens(tester).space.xs3);
      expect(second.left - third.right, _tokens(tester).space.xs3);
    });

    testWidgets('a right-to-left overflowing bar scrolls its last tab into '
        'view', (tester) async {
      await tester.pumpWidget(
        themedHost(const _NarrowBar(), textDirection: TextDirection.rtl),
      );
      await tester.pumpWidget(
        themedHost(
          const _NarrowBar(selected: 9),
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();

      final viewport = tester.getRect(_viewport);
      final last = tester.getRect(_parts.at(9));

      expect(last.left, greaterThanOrEqualTo(viewport.left - 0.01));
      expect(last.right, lessThanOrEqualTo(viewport.right + 0.01));
    });
  });
}

void _pressFill() {
  fillMotionTests(
    subject: 'a pressable tab',
    build: (theme) => themedHost(
      StratumTabs(
        items: const [
          StratumTabItem(label: 'Tab 0'),
          StratumTabItem(label: 'Tab 1'),
        ],
        selectedIndex: 0,
        style: StratumTabsStyle.underline,
        onSelected: (_) {},
      ),
      theme: theme,
    ),
    part: _parts.at(1),
    hoverFill: (tester) =>
        StratumTheme.of(tester.element(_parts.first)).color.state.hoverLight,
    pressFill: (tester) =>
        StratumTheme.of(tester.element(_parts.first)).color.state.pressLight,
  );
}

/// A bar in the focus scope a window gives it, with the keys a Tab press and
/// an arrow need; it logs every callback in [events], and drops a closed item
/// as a Developer's list does.
class _KeyedBar extends StatefulWidget {
  const new({
    required this.events,
    this.count = 4,
    this.selected = 0,
    this.direction = StratumTabsDirection.horizontal,
    this.closable = false,
    this.withClose = false,
    this.disabled = const {},
  });

  final List<String> events;
  final int count;
  final int selected;
  final StratumTabsDirection direction;
  final bool closable;
  final bool withClose;
  final Set<int> disabled;

  @override
  State<_KeyedBar> createState() => _KeyedBarState();
}

class _KeyedBarState extends State<_KeyedBar> {
  late List<String> labels = [for (var i = 0; i < widget.count; i++) 'Tab $i'];
  late int selected = widget.selected;

  @override
  Widget build(BuildContext context) {
    final vertical = widget.direction == StratumTabsDirection.vertical;
    return Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: StratumTabs(
            items: [
              for (final (index, label) in labels.indexed)
                StratumTabItem(
                  label: label,
                  closable: widget.closable,
                  disabled: widget.disabled.contains(index),
                ),
            ],
            selectedIndex: selected,
            direction: widget.direction,
            style: vertical
                ? StratumTabsStyle.filled
                : StratumTabsStyle.underline,
            onSelected: (index) => setState(() {
              widget.events.add('selected $index');
              selected = index;
            }),
            onClose: widget.withClose
                ? (index) {
                    widget.events.add('close $index');
                    setState(() => labels = [...labels]..removeAt(index));
                  }
                : null,
          ),
        ),
      ),
    );
  }
}

/// The focus ring state of the tab labelled [label].
FullWidgetState _ringOf(WidgetTester tester, String label) {
  final part = find.ancestor(of: find.text(label), matching: _parts).first;
  return tester
      .widget<StratumFocusBorder>(
        find
            .descendant(
              of: _faceOf(part),
              matching: find.byType(StratumFocusBorder),
            )
            .first,
      )
      .state;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

/// The tab a [_PagedBar] selects at the start: in the middle, so either end of
/// the bar leaves it out of the scroll view.
const _pagedSelected = 5;

/// A bar of ten tabs inside a scroll view of the page, smaller than the bar,
/// with a focusable before it that holds the focus at the start.
class _PagedBar extends StatefulWidget {
  const new({
    required this.page,
    this.direction = StratumTabsDirection.horizontal,
    this.bar,
    this.barWidth,
    this.panel,
    this.movesFocusAfterFrame = false,
    this.count = 10,
  });

  final ScrollController page;

  /// The number of tabs in the bar.
  final int count;
  final StratumTabsDirection direction;

  /// The focus node of the bar's surroundings, for focus moved by code.
  final FocusNode? bar;

  /// The width the bar is held to; null lets it take its natural width.
  final double? barWidth;

  /// The focus node of a control far after the bar, which a selection scrolls
  /// to and focuses; null adds no such control.
  final FocusNode? panel;

  /// Whether a selection focuses [panel] only after the next frame, as for a
  /// panel that mounts with the new tab.
  final bool movesFocusAfterFrame;

  @override
  State<_PagedBar> createState() => _PagedBarState();
}

class _PagedBarState extends State<_PagedBar> {
  int selected = _pagedSelected;

  void _select(int index) {
    setState(() => selected = index);
    final panel = widget.panel;
    if (panel == null) return;
    void moveFocus() {
      panel.requestFocus();
      Scrollable.ensureVisible(panel.context!);
    }

    if (widget.movesFocusAfterFrame) {
      WidgetsBinding.instance.addPostFrameCallback((_) => moveFocus());
    } else {
      moveFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final direction = widget.direction;
    final vertical = direction == StratumTabsDirection.vertical;
    return Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          child: SizedBox(
            width: 200,
            height: 120,
            child: SingleChildScrollView(
              controller: widget.page,
              scrollDirection: vertical ? Axis.vertical : Axis.horizontal,
              child: Flex(
                direction: vertical ? Axis.vertical : Axis.horizontal,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Focus(
                    autofocus: true,
                    child: SizedBox.square(dimension: 8),
                  ),
                  Focus(
                    focusNode: widget.bar,
                    canRequestFocus: false,
                    skipTraversal: true,
                    child: SizedBox(
                      width: widget.barWidth,
                      child: StratumTabs(
                        items: [
                          for (var i = 0; i < widget.count; i++)
                            StratumTabItem(label: 'Tab $i'),
                        ],
                        selectedIndex: selected,
                        direction: direction,
                        onSelected: _select,
                      ),
                    ),
                  ),
                  if (widget.panel case final panel?) ...[
                    const SizedBox.square(dimension: 2000),
                    Focus(
                      focusNode: panel,
                      child: const SizedBox.square(dimension: 8),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void _focusReveal() {
  group('a bar larger than the scroll view around it', () {
    for (final (name, direction, textDirection) in const [
      ('a horizontal bar', StratumTabsDirection.horizontal, TextDirection.ltr),
      (
        'a right-to-left bar',
        StratumTabsDirection.horizontal,
        TextDirection.rtl,
      ),
      ('a vertical bar', StratumTabsDirection.vertical, TextDirection.ltr),
    ]) {
      testWidgets('keyboard and focus: $name shows its selected tab whole when '
          'it takes the keyboard focus', (tester) async {
        final page = ScrollController();
        addTearDown(page.dispose);
        await tester.pumpWidget(
          themedHost(
            _PagedBar(page: page, direction: direction),
            textDirection: textDirection,
          ),
        );
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(_barHasFocus(), isTrue);
        final viewport = tester.getRect(
          find.byType(SingleChildScrollView).first,
        );
        final selected = tester.getRect(_parts.at(_pagedSelected));
        expect(viewport.expandToInclude(selected), viewport);
      });
    }

    testWidgets('keyboard and focus: End and Home in a focused bar show the '
        'newly selected tab whole', (tester) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(themedHost(_PagedBar(page: page)));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final viewport = tester.getRect(find.byType(SingleChildScrollView).first);

      for (final (key, index) in [
        (LogicalKeyboardKey.end, 9),
        (LogicalKeyboardKey.home, 0),
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();

        final selected = tester.getRect(_parts.at(index));
        expect(viewport.expandToInclude(selected), viewport, reason: '$key');
      }
    });

    testWidgets('a pointer tap on a tab leaves the page where it was', (
      tester,
    ) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(themedHost(_PagedBar(page: page)));
      page.jumpTo(150);
      await tester.pump();
      final viewport = tester.getRect(find.byType(SingleChildScrollView).first);
      final cutOff = List.generate(10, (index) => index).firstWhere(
        (index) => tester.getRect(_parts.at(index)).right > viewport.right,
      );
      final shown = tester.getRect(_parts.at(cutOff)).intersect(viewport);
      expect(shown.width, greaterThan(0));

      await tester.tapAt(shown.center);
      await tester.pumpAndSettle();

      final bar = tester.widget<StratumTabs>(find.byType(StratumTabs));
      expect(bar.selectedIndex, cutOff);
      expect(page.offset, 150);
    });

    testWidgets('a resize of a focused bar leaves the page where it was', (
      tester,
    ) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(themedHost(_PagedBar(page: page, barWidth: 600)));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      page.jumpTo(0);
      await tester.pump();

      await tester.pumpWidget(themedHost(_PagedBar(page: page, barWidth: 400)));
      await tester.pumpAndSettle();

      expect(_barHasFocus(), isTrue);
      expect(page.offset, 0);
    });

    testWidgets('keyboard and focus: a key that moves no selection shows the '
        'selected tab whole, and a key the bar ignores moves nothing', (
      tester,
    ) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(themedHost(_PagedBar(page: page)));
      await tester.pump();
      for (final key in [LogicalKeyboardKey.tab, LogicalKeyboardKey.home]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }
      final viewport = tester.getRect(find.byType(SingleChildScrollView).first);

      Future<void> scrollAway() async {
        page.jumpTo(page.position.maxScrollExtent);
        await tester.pump();
      }

      Future<void> expectHomeShowsFirstTab(String reason) async {
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pumpAndSettle();
        final first = tester.getRect(_parts.first);
        expect(viewport.expandToInclude(first), viewport, reason: reason);
      }

      await tester.tapAt(tester.getRect(_parts.first).center);
      await tester.pumpAndSettle();
      await scrollAway();
      await expectHomeShowsFirstTab('after a pointer press');

      await scrollAway();
      await expectHomeShowsFirstTab('with the ring already shown');

      await scrollAway();
      final offset = page.offset;
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pumpAndSettle();
      expect(page.offset, offset);
    });

    testWidgets(
      'focus taken while no ring shows leaves the page where it was',
      (tester) async {
        final page = ScrollController();
        final around = FocusNode();
        addTearDown(page.dispose);
        addTearDown(around.dispose);
        await tester.pumpWidget(themedHost(_PagedBar(page: page, bar: around)));
        page.jumpTo(150);
        await tester.pump();

        around.descendants
            .firstWhere((node) => node.debugLabel == 'StratumTabs')
            .requestFocus();
        await tester.pumpAndSettle();

        expect(_barHasFocus(), isTrue);
        expect(page.offset, 150);
      },
    );

    testWidgets('keyboard and focus: a selection that moves the focus away '
        'leaves the page on the control that took it', (tester) async {
      final page = ScrollController();
      final panel = FocusNode();
      addTearDown(page.dispose);
      addTearDown(panel.dispose);
      await tester.pumpWidget(themedHost(_PagedBar(page: page, panel: panel)));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(panel.hasPrimaryFocus, isTrue);
      final viewport = tester.getRect(find.byType(SingleChildScrollView).first);
      final control = panel.rect;
      expect(viewport.expandToInclude(control), viewport);
    });

    testWidgets('keyboard and focus: a selection that moves the focus after '
        'the frame leaves the page on the control that took it', (
      tester,
    ) async {
      final page = ScrollController();
      final panel = FocusNode();
      addTearDown(page.dispose);
      addTearDown(panel.dispose);
      await tester.pumpWidget(
        themedHost(
          _PagedBar(page: page, panel: panel, movesFocusAfterFrame: true),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(panel.hasPrimaryFocus, isTrue);
      final viewport = tester.getRect(find.byType(SingleChildScrollView).first);
      final control = panel.rect;
      expect(viewport.expandToInclude(control), viewport);
    });

    testWidgets('keyboard and focus: a selection that moves the focus away '
        'still shows its tab in the bar', (tester) async {
      final page = ScrollController();
      final panel = FocusNode();
      addTearDown(page.dispose);
      addTearDown(panel.dispose);
      await tester.pumpWidget(
        themedHost(_PagedBar(page: page, barWidth: 300, panel: panel)),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();

      expect(panel.hasPrimaryFocus, isTrue);
      final viewport = tester.getRect(find.byType(SingleChildScrollView).first);
      final control = panel.rect;
      expect(viewport.expandToInclude(control), viewport);
      final barViewport = tester.getRect(
        find.descendant(
          of: find.byType(StratumTabs),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      final selected = tester.getRect(_parts.at(9));
      expect(barViewport.expandToInclude(selected), barViewport);
    });

    testWidgets('keyboard and focus: an arrow brings the newly selected tab to '
        'the middle of its bar, and the page around the bar shows it', (
      tester,
    ) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(themedHost(_PagedBar(page: page, barWidth: 300)));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      page.jumpTo(0);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      const index = _pagedSelected + 1;
      final barViewport = tester.getRect(
        find.descendant(
          of: find.byType(StratumTabs),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      final selected = tester.getRect(_parts.at(index));
      expect(selected.center.dx, closeTo(barViewport.center.dx, 0.5));
      final viewport = tester.getRect(find.byType(SingleChildScrollView).first);
      expect(viewport.expandToInclude(selected), viewport);
    });

    testWidgets('keyboard and focus: a tab added while the ring shows brings '
        'the selected tab into view, in its bar and in the page', (
      tester,
    ) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      Widget host(int count) =>
          themedHost(_PagedBar(page: page, barWidth: 300, count: count));
      await tester.pumpWidget(host(10));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final barViewport = find.descendant(
        of: find.byType(StratumTabs),
        matching: find.byType(SingleChildScrollView),
      );
      final bar = tester.state<ScrollableState>(
        find.descendant(of: barViewport, matching: find.byType(Scrollable)),
      );
      bar.position.jumpTo(0);
      page.jumpTo(0);
      await tester.pump();

      await tester.pumpWidget(host(11));
      await tester.pumpAndSettle();

      final selected = tester.getRect(_parts.at(_pagedSelected));
      final inBar = tester.getRect(barViewport);
      expect(inBar.expandToInclude(selected), inBar);
      final viewport = tester.getRect(find.byType(SingleChildScrollView).first);
      expect(viewport.expandToInclude(selected), viewport);
    });

    testWidgets('keyboard and focus: with no ring, End and Home scroll the bar '
        'to the selected tab and leave the page where it was', (tester) async {
      final strategy = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(() => FocusManager.instance.highlightStrategy = strategy);
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(themedHost(_PagedBar(page: page, barWidth: 300)));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_barHasFocus(), isTrue);
      final barViewport = find.descendant(
        of: find.byType(StratumTabs),
        matching: find.byType(SingleChildScrollView),
      );

      for (final (key, index) in [
        (LogicalKeyboardKey.end, 9),
        (LogicalKeyboardKey.home, 0),
      ]) {
        final offset = page.offset;

        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();

        expect(page.offset, offset, reason: '$key');
        final viewport = tester.getRect(barViewport);
        final selected = tester.getRect(_parts.at(index));
        expect(viewport.expandToInclude(selected), viewport, reason: '$key');
      }

      // A key that moves no selection still brings its tab back into the bar.
      final bar = tester.state<ScrollableState>(
        find.descendant(of: barViewport, matching: find.byType(Scrollable)),
      );
      bar.position.jumpTo(bar.position.maxScrollExtent);
      await tester.pump();
      final offset = page.offset;

      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();

      expect(page.offset, offset);
      final viewport = tester.getRect(barViewport);
      final first = tester.getRect(_parts.first);
      expect(viewport.expandToInclude(first), viewport);
    });
  });
}

void _keyboard() {
  group('the keyboard on a tab bar', () {
    testWidgets('keyboard and focus: Tab enters on the selected tab and gives '
        'it a focus look the others lack', (tester) async {
      await tester.pumpWidget(
        themedHost(const _KeyedBar(events: [], selected: 2)),
      );
      expect(_ringOf(tester, 'Tab 2'), FullWidgetState.normal);

      await _press(tester, LogicalKeyboardKey.tab);

      expect(_barHasFocus(), isTrue);
      expect(_ringOf(tester, 'Tab 2'), FullWidgetState.focused);
      expect(_ringOf(tester, 'Tab 0'), FullWidgetState.normal);
      expect(_ringOf(tester, 'Tab 3'), FullWidgetState.normal);
    });

    testWidgets('the right arrow selects the next tab and the focus look '
        'follows it', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(themedHost(_KeyedBar(events: events)));
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.arrowRight);

      expect(events, ['selected 1']);
      expect(_ringOf(tester, 'Tab 1'), FullWidgetState.focused);
      expect(_ringOf(tester, 'Tab 0'), FullWidgetState.normal);
    });

    testWidgets('the right arrow selects the previous tab in a '
        'right-to-left bar', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          _KeyedBar(events: events, selected: 2),
          textDirection: TextDirection.rtl,
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.arrowRight);

      expect(events, ['selected 1']);
    });

    testWidgets('the down arrow selects the next tab of a vertical bar', (
      tester,
    ) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          _KeyedBar(events: events, direction: StratumTabsDirection.vertical),
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.arrowDown);

      expect(events, ['selected 1']);
    });

    testWidgets('the down arrow does nothing on a horizontal bar', (
      tester,
    ) async {
      final events = <String>[];
      await tester.pumpWidget(themedHost(_KeyedBar(events: events)));
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.arrowDown);

      expect(events, isEmpty);
    });

    testWidgets('the arrows skip a disabled tab, and Home and End reach the '
        'first and last enabled tabs', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(_KeyedBar(events: events, disabled: const {1, 3})),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.home);
      await _press(tester, LogicalKeyboardKey.end);

      expect(events, ['selected 2', 'selected 0', 'selected 2']);
    });

    testWidgets('Delete on the selected middle closable tab closes it, '
        'selects its neighbor, and keeps the focus on it', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          _KeyedBar(
            events: events,
            count: 3,
            selected: 1,
            closable: true,
            withClose: true,
          ),
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.delete);

      expect(events, ['close 1', 'selected 1']);
      expect(find.text('Tab 1'), findsNothing);
      expect(_barHasFocus(), isTrue);
      expect(_ringOf(tester, 'Tab 2'), FullWidgetState.focused);
    });

    testWidgets('Delete does nothing without an onClose', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          _KeyedBar(events: events, count: 3, selected: 1, closable: true),
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.delete);

      expect(events, isEmpty);
      expect(find.text('Tab 1'), findsOneWidget);
    });

    testWidgets('Delete does nothing on a tab that is not closable', (
      tester,
    ) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          _KeyedBar(events: events, count: 3, selected: 1, withClose: true),
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.delete);

      expect(events, isEmpty);
    });

    testWidgets('Delete does nothing on a disabled closable tab', (
      tester,
    ) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          _KeyedBar(
            events: events,
            count: 3,
            selected: 1,
            closable: true,
            withClose: true,
            disabled: const {1},
          ),
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.delete);

      expect(events, isEmpty);
      expect(find.text('Tab 1'), findsOneWidget);
    });

    testWidgets('a held Delete closes one tab', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          _KeyedBar(
            events: events,
            count: 4,
            selected: 1,
            closable: true,
            withClose: true,
          ),
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.delete);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.delete);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.delete);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.delete);
      await tester.pump();

      expect(events, ['close 1', 'selected 1']);
    });

    testWidgets('keyboard and focus: a bar whose tabs are all disabled takes '
        'no Tab stop', (tester) async {
      await tester.pumpWidget(
        themedHost(const _KeyedBar(events: [], count: 3, disabled: {0, 1, 2})),
      );

      final scope = FocusScope.of(tester.element(find.byType(StratumTabs)));
      final stops = scope.traversalDescendants.where(
        (node) => node.canRequestFocus,
      );

      expect(stops, isEmpty);
    });

    testWidgets('an arrow held with Control moves nothing', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(themedHost(_KeyedBar(events: events)));
      await _press(tester, LogicalKeyboardKey.tab);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(events, isEmpty);
    });

    testWidgets('a vertical bar keeps up and down in order under '
        'right-to-left', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          _KeyedBar(
            events: events,
            selected: 1,
            direction: StratumTabsDirection.vertical,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.arrowUp);

      expect(events, ['selected 2', 'selected 1']);
    });

    testWidgets('keyboard and focus: a close by pointer moves the focus '
        'without a ring and a key brings the ring back', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          _KeyedBar(
            events: events,
            count: 3,
            selected: 1,
            closable: true,
            withClose: true,
          ),
        ),
      );

      await tester.tap(_closeButton(1));
      await tester.pump();
      await tester.pump();

      expect(_barHasFocus(), isTrue);
      expect(_ringOf(tester, 'Tab 2'), FullWidgetState.normal);

      await _press(tester, LogicalKeyboardKey.arrowLeft);

      expect(_ringOf(tester, 'Tab 0'), FullWidgetState.focused);
    });
  });
}

/// [child] under an app whose language is [locale].
Widget _localized(Locale locale, Widget child) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  ),
);

/// The semantics node a tab's label text reads under: the tab's own node.
SemanticsNode _tabNode(WidgetTester tester, int index) =>
    tester.getSemantics(find.text('Tab $index'));

/// The semantics node the tab bar builds.
SemanticsNode _barNode(WidgetTester tester) => tester.getSemantics(
  find.byWidgetPredicate(
    (widget) =>
        widget is Semantics && widget.properties.role == SemanticsRole.tabBar,
  ),
);

/// The labels a node reads, one per line.
List<String> _lines(SemanticsNode node) => node.label.split('\n');

void _announcements() {
  group('what a screen reader hears from the bar', () {
    for (final (locale, position) in const [
      (Locale('en'), 'tab 2 of 3'),
      (Locale('th'), 'แท็บที่ 2 จาก 3'),
    ]) {
      testWidgets('screen reader: a selected tab with a counter badge is one '
          'tab node reading label, position, and badge in '
          '${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _localized(
            locale,
            StratumTabs(
              items: const [
                StratumTabItem(label: 'Tab 0'),
                StratumTabItem(label: 'Tab 1', badge: StratumCounter(count: 5)),
                StratumTabItem(label: 'Tab 2', disabled: true),
              ],
              selectedIndex: 1,
              onSelected: (_) {},
            ),
          ),
        );

        final tab = _tabNode(tester, 1).getSemanticsData();

        expect(_barNode(tester).getSemanticsData().role, SemanticsRole.tabBar);
        expect(tab.role, SemanticsRole.tab);
        expect(tab.label, 'Tab 1, $position\n5');
        expect(tab.flagsCollection.isSelected, Tristate.isTrue);
        expect(tab.flagsCollection.isEnabled, Tristate.isTrue);
        expect(
          _tabNode(tester, 0).getSemanticsData().flagsCollection.isSelected,
          Tristate.isFalse,
        );
        expect(
          _tabNode(tester, 2).getSemanticsData().flagsCollection.isEnabled,
          Tristate.isFalse,
        );
        expect(find.bySemanticsLabel(RegExp('Tab 1')), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('screen reader: a counter that sets semanticsLabel joins its '
        'label after the position', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _tabs(
          3,
          selectedIndex: 1,
          badge: const StratumCounter(
            count: 5,
            semanticsLabel: '5 unread messages',
          ),
        ),
      );

      expect(_lines(_tabNode(tester, 1)), [
        'Tab 1, tab 2 of 3',
        '5 unread messages',
      ]);
      handle.dispose();
    });

    testWidgets('screen reader: a badge joins its label after the position', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _tabs(3, selectedIndex: 1, badge: const StratumBadge(label: 'New')),
      );

      expect(_lines(_tabNode(tester, 1)), ['Tab 1, tab 2 of 3', 'New']);
      handle.dispose();
    });

    testWidgets('screen reader: a closable tab with a badge is one tab node '
        'and its close button is a separate button node that closes the '
        'tab', (tester) async {
      final handle = tester.ensureSemantics();
      final closed = <int>[];
      await tester.pumpWidget(
        themedHost(
          StratumTabs(
            items: const [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(
                label: 'Tab 1',
                closable: true,
                badge: StratumCounter(count: 5),
              ),
            ],
            selectedIndex: 0,
            onSelected: (_) {},
            onClose: closed.add,
          ),
        ),
      );

      final tab = _tabNode(tester, 1);
      final close = tester.getSemantics(_closeGlyph(1));

      expect(_lines(tab), ['Tab 1, tab 2 of 2', '5']);
      expect(close.id, isNot(tab.id));
      expect(close.label, 'Close');
      expect(close.getSemanticsData().flagsCollection.isButton, isTrue);
      tester.semantics.performAction(
        find.semantics.byLabel('Close'),
        SemanticsAction.tap,
      );
      expect(closed, [1]);
      handle.dispose();
    });

    testWidgets('screen reader: a positionLabel builder replaces the built-in '
        'position and gets the place and the tab count', (tester) async {
      final handle = tester.ensureSemantics();
      final calls = <(int, int)>[];
      await tester.pumpWidget(
        _localized(
          const Locale('en'),
          StratumTabs(
            items: const [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(label: 'Tab 1'),
              StratumTabItem(label: 'Tab 2'),
            ],
            selectedIndex: 0,
            positionLabel: (position, count) {
              calls.add((position, count));
              return 'No. $position/$count';
            },
          ),
        ),
      );

      expect(_tabNode(tester, 0).label, 'Tab 0, No. 1/3');
      expect(_tabNode(tester, 2).label, 'Tab 2, No. 3/3');
      expect(calls, containsAll(const [(1, 3), (2, 3), (3, 3)]));
      handle.dispose();
    });

    testWidgets('a positionLabel builder that returns empty text asserts and '
        'names the prop', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumTabs(
            items: const [StratumTabItem(label: 'Tab 0')],
            selectedIndex: 0,
            positionLabel: (_, _) => '',
          ),
        ),
      );

      expect(
        tester.takeException(),
        isAssertionNaming('StratumTabs.positionLabel'),
      );
    });

    testWidgets('screen reader: a read-only bar announces no tab as disabled '
        'and raises no semantics error', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_tabs(3, selectedIndex: 1));

      for (var i = 0; i < 3; i++) {
        expect(
          _tabNode(tester, i).getSemanticsData().flagsCollection.isEnabled,
          isNot(Tristate.isFalse),
        );
      }
      expect(_tabNode(tester, 1).label, 'Tab 1, tab 2 of 3');
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: a disabled tab of a read-only bar still '
        'announces disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumTabs(
            items: [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(label: 'Tab 1', disabled: true),
            ],
            selectedIndex: 0,
          ),
        ),
      );

      expect(
        _tabNode(tester, 1).getSemanticsData().flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('color-only meaning: with high contrast on the selected tab '
        'differs from an unselected one by an indicator shape, a weight, and '
        'a selected flag, not a color', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: StratumTabs(
                items: [
                  StratumTabItem(label: 'Tab 0'),
                  StratumTabItem(label: 'Tab 1'),
                ],
                selectedIndex: 1,
              ),
            ),
          ),
        ),
      );

      final shape = _styleOf(tester, find.byType(TabsIndicator));
      final indicator = tester.getRect(find.byType(TabsIndicator));

      expect(indicator, _paintedRect(tester, _parts.at(1)));
      expect(indicator, isNot(_paintedRect(tester, _parts.at(0))));
      expect(shape.border, isNotNull);
      expect(
        _labelWeight(tester, 'Tab 1'),
        isNot(_labelWeight(tester, 'Tab 0')),
      );
      expect(
        _tabNode(tester, 1).getSemanticsData().flagsCollection.isSelected,
        Tristate.isTrue,
      );
      expect(
        _tabNode(tester, 0).getSemanticsData().flagsCollection.isSelected,
        Tristate.isFalse,
      );
      handle.dispose();
    });
  });
}

void _iconOnlyTabs() {
  group('an icon-only tab', () {
    testWidgets('screen reader: an icon-only tab reads its semanticsLabel '
        'and draws no label text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          StratumTabs(
            items: const [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(
                label: 'Tab 1',
                icon: Icon(PhosphorIconsRegular.gear),
                showLabel: false,
                semanticsLabel: 'Settings',
              ),
            ],
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
      );

      expect(find.text('Tab 1'), findsNothing);
      expect(find.byIcon(PhosphorIconsRegular.gear), findsOneWidget);
      expect(
        tester.getSemantics(find.byIcon(PhosphorIconsRegular.gear)).label,
        'Settings, tab 2 of 2',
      );
      handle.dispose();
    });

    testWidgets('screen reader: a labelled tab with a semanticsLabel reads '
        'it in place of its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumTabs(
            items: [
              StratumTabItem(label: 'Tab 0', semanticsLabel: 'First tab'),
            ],
            selectedIndex: 0,
          ),
        ),
      );

      expect(find.text('Tab 0'), findsOneWidget);
      expect(_tabNode(tester, 0).label, 'First tab, tab 1 of 1');
      handle.dispose();
    });

    testWidgets('a tab that hides its label and sets no semanticsLabel '
        'asserts and names its index', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumTabs(
            items: [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(
                label: 'Tab 1',
                icon: Icon(PhosphorIconsRegular.gear),
                showLabel: false,
              ),
            ],
            selectedIndex: 0,
          ),
        ),
      );

      expect(tester.takeException(), isAssertionNaming('items[1]'));
    });

    testWidgets('a tab that hides its label and has no icon asserts and '
        'names its index', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumTabs(
            items: [
              StratumTabItem(label: 'Tab 0'),
              StratumTabItem(
                label: 'Tab 1',
                showLabel: false,
                semanticsLabel: 'Tab one',
              ),
            ],
            selectedIndex: 0,
          ),
        ),
      );

      expect(tester.takeException(), isAssertionNaming('items[1]'));
    });

    test('an empty semanticsLabel asserts and names the prop', () {
      expect(
        () => StratumTabItem(label: 'Tab', semanticsLabel: ''),
        throwsAssertionNaming('StratumTabItem.semanticsLabel'),
      );
    });
  });
}

/// The platform whose tap size adds no footprint padding around a tab, for
/// the tests that measure the space between tabs.
final TargetPlatformVariant _macOnly = TargetPlatformVariant.only(
  TargetPlatform.macOS,
);

/// The styles a vertical bar draws.
const List<StratumTabsStyle> _verticalStyles = [
  StratumTabsStyle.filled,
  StratumTabsStyle.outline,
  StratumTabsStyle.shaded,
];

/// The style and step pairs of a vertical tab whose height, padding, or gap
/// differ: shaded keeps only its own gap, and outline at medium draws the
/// padding of small.
const List<(StratumTabsStyle, WidgetSize)> _verticalLooks = [
  (StratumTabsStyle.filled, WidgetSize.small),
  (StratumTabsStyle.filled, WidgetSize.medium),
  (StratumTabsStyle.filled, WidgetSize.large),
  (StratumTabsStyle.outline, WidgetSize.small),
  (StratumTabsStyle.outline, WidgetSize.medium),
  (StratumTabsStyle.outline, WidgetSize.large),
  (StratumTabsStyle.shaded, WidgetSize.medium),
];

/// The style and step pairs of a vertical tab whose target size or gap to the
/// next tab differ: a step changes the tab height, and shaded keeps no gap.
const List<(StratumTabsStyle, WidgetSize)> _targetLooks = [
  (StratumTabsStyle.filled, WidgetSize.small),
  (StratumTabsStyle.filled, WidgetSize.medium),
  (StratumTabsStyle.filled, WidgetSize.large),
  (StratumTabsStyle.outline, WidgetSize.small),
  (StratumTabsStyle.shaded, WidgetSize.small),
];

/// The width of a vertical bar's column.
const _columnWidth = 128.0;

/// The height of one vertical tab at each step of each style.
double _verticalHeight(StratumTabsStyle style, WidgetSize step) =>
    switch (style) {
      StratumTabsStyle.filled => switch (step) {
        WidgetSize.small => 32,
        WidgetSize.medium => 44,
        _ => 48,
      },
      _ => switch (step) {
        WidgetSize.small => 32,
        WidgetSize.medium => 40,
        _ => 48,
      },
    };

/// The space in px between two vertical tabs of [style].
double _verticalGap(StratumTabsStyle style) => switch (style) {
  StratumTabsStyle.filled => 2,
  StratumTabsStyle.outline => 1,
  _ => 0,
};

/// The padding of one vertical tab at [step] of [style], in px.
EdgeInsetsDirectional _verticalPadding(
  StratumTabsStyle style,
  WidgetSize step,
) => switch (style) {
  StratumTabsStyle.filled => switch (step) {
    WidgetSize.large => const EdgeInsetsDirectional.symmetric(
      vertical: 12,
      horizontal: 16,
    ),
    WidgetSize.medium => const EdgeInsetsDirectional.symmetric(
      vertical: 10,
      horizontal: 8,
    ),
    _ => const EdgeInsetsDirectional.all(8),
  },
  _ => switch (step) {
    WidgetSize.large => const EdgeInsetsDirectional.symmetric(
      vertical: 12,
      horizontal: 16,
    ),
    _ => const EdgeInsetsDirectional.symmetric(vertical: 8, horizontal: 10),
  },
};

/// A vertical bar of [count] tabs at the top left of the page; the labels are
/// short so that none wraps in the column of the test font.
Widget _verticalBar(
  int count, {
  StratumTabsStyle style = StratumTabsStyle.filled,
  WidgetSize? size,
  int selectedIndex = 0,
  double? customHeight,
  StratumTabsMetrics? metrics,
  StratumThemeData? theme,
  bool interactive = false,
}) => themedHost(
  Align(
    alignment: Alignment.topLeft,
    child: StratumTabs(
      direction: StratumTabsDirection.vertical,
      items: [for (var i = 0; i < count; i++) StratumTabItem(label: 'T$i')],
      selectedIndex: selectedIndex,
      style: style,
      size: size,
      customHeight: customHeight,
      metrics: metrics,
      onSelected: interactive ? (_) {} : null,
    ),
  ),
  theme: theme,
);

void _verticalBarLook() {
  group('vertical bar look', () {
    for (final (style, step) in _verticalLooks) {
      testWidgets(
        'a ${style.name} ${step.name} bar is the column wide, its tabs fill '
        'it less the bar padding, and each tab is as tall as its step',
        (tester) async {
          await tester.pumpWidget(
            _verticalBar(3, style: style, size: step, selectedIndex: 1),
          );

          final padding = style == StratumTabsStyle.filled ? 4.0 : 0.0;
          expect(tester.getSize(find.byType(StratumTabs)).width, _columnWidth);
          for (var index = 0; index < 3; index++) {
            final size = _paintedSize(tester, _parts.at(index));
            expect(size.width, _columnWidth - 2 * padding);
            expect(size.height, _verticalHeight(style, step));
          }
        },
        variant: _macOnly,
      );

      testWidgets(
        'a ${style.name} ${step.name} bar keeps its tabs a set gap apart '
        'and pads each tab by its step',
        (tester) async {
          await tester.pumpWidget(_verticalBar(3, style: style, size: step));

          for (var index = 0; index < 2; index++) {
            expect(
              _paintedRect(tester, _parts.at(index + 1)).top -
                  _paintedRect(tester, _parts.at(index)).bottom,
              _verticalGap(style),
            );
          }
          for (var index = 0; index < 3; index++) {
            expect(
              _faceStyleOf(tester, _parts.at(index)).padding,
              _verticalPadding(style, step),
            );
          }
        },
        variant: _macOnly,
      );
    }

    for (final style in const [
      StratumTabsStyle.filled,
      StratumTabsStyle.outline,
    ]) {
      testWidgets('a custom height halfway between two steps draws each '
          '${style.name} vertical tab at that height with the text of the '
          'smaller step', (tester) async {
        final height =
            (_verticalHeight(style, WidgetSize.medium) +
                _verticalHeight(style, WidgetSize.large)) /
            2;
        await tester.pumpWidget(
          _verticalBar(3, style: style, customHeight: height),
        );

        for (var index = 0; index < 3; index++) {
          final part = _parts.at(index);
          expect(
            _paintedSize(tester, part).height,
            moreOrLessEquals(height, epsilon: 0.5),
          );
          expect(
            tester
                .widget<Text>(
                  find.descendant(of: part, matching: find.byType(Text)),
                )
                .style!
                .fontSize,
            _fontSize(tester, WidgetSize.medium),
          );
        }
      });
    }

    for (final style in _verticalStyles) {
      testWidgets(
        'theme look: the ${style.name} vertical bar follows the tokens of '
        'each theme for its track, fills, and borders',
        (tester) async {
          for (final theme in [defaultThemeSet.light, defaultThemeSet.dark]) {
            await tester.pumpWidget(
              _verticalBar(3, style: style, selectedIndex: 1, theme: theme),
            );
            await tester.pumpAndSettle();

            final color = _tokens(tester).color;
            final selected = _styleOf(tester, find.byType(TabsIndicator));
            final idle = _faceStyleOf(tester, _parts.at(0));
            switch (style) {
              case StratumTabsStyle.filled:
                expect(
                  _trackDecoration(tester)!.color,
                  isSameColorAs(color.background.control.inputShaded),
                );
                expect(
                  selected.backgroundColor,
                  isSameColorAs(color.background.control.tab),
                );
                expect(
                  selected.border,
                  Border.all(color: color.border.defaults.normal),
                );
                expect(idle.backgroundColor, isNull);
              case StratumTabsStyle.shaded:
                expect(_trackDecoration(tester)?.color, isNull);
                expect(
                  selected.backgroundColor,
                  isSameColorAs(color.state.pressLight),
                );
                expect(
                  selected.border,
                  Border.all(color: color.border.control.shaded),
                );
                expect(idle.backgroundColor, isNull);
              case StratumTabsStyle.outline:
                expect(
                  selected.backgroundColor,
                  isSameColorAs(
                    Color.alphaBlend(
                      color.state.pressLight,
                      color.background.control.tab,
                    ),
                  ),
                );
                expect(
                  selected.border,
                  TabPart.outsideBorder(color.border.defaults.hover),
                );
                expect(
                  idle.backgroundColor,
                  isSameColorAs(color.background.control.tab),
                );
                expect(
                  idle.border,
                  TabPart.outsideBorder(color.border.defaults.normal),
                );
              case StratumTabsStyle.underline:
                fail('a vertical bar draws no underline');
            }
          }
        },
      );
    }

    for (final (step, track, tab) in [
      (
        WidgetSize.small,
        (StratumTheme t) => t.radius.md,
        (StratumTheme t) => t.radius.sm,
      ),
      (
        WidgetSize.medium,
        (StratumTheme t) => t.radius.lg,
        (StratumTheme t) => t.radius.md,
      ),
    ]) {
      testWidgets('a filled ${step.name} vertical bar rounds its track and '
          'its tabs by their radii', (tester) async {
        await tester.pumpWidget(_verticalBar(3, size: step, selectedIndex: 1));

        final theme = _tokens(tester);
        expect(
          _trackDecoration(tester)!.borderRadius,
          BorderRadius.circular(track(theme)),
        );
        expect(
          _faceStyleOf(tester, _parts.at(0)).borderRadius,
          BorderRadiusDirectional.all(Radius.circular(tab(theme))),
        );
      });
    }

    testWidgets('a metrics row that sets only the column width widens the '
        'bar and keeps the tab heights and the gap', (tester) async {
      await tester.pumpWidget(
        _verticalBar(
          3,
          style: StratumTabsStyle.outline,
          size: WidgetSize.medium,
          metrics:
              StratumTabsMetrics.of(
                WidgetSize.medium,
                StratumTabsStyle.outline,
                StratumTabIconPosition.top,
              ).copyWith(
                verticalColumnWidth: 200,
                verticalTabHeight: null,
                verticalTabGap: null,
              ),
        ),
      );

      expect(tester.getSize(find.byType(StratumTabs)).width, 200);
      for (var index = 0; index < 3; index++) {
        expect(_paintedSize(tester, _parts.at(index)).width, 200);
        expect(
          _paintedSize(tester, _parts.at(index)).height,
          _verticalHeight(StratumTabsStyle.outline, WidgetSize.medium),
        );
      }
      expect(
        _paintedRect(tester, _parts.at(1)).top -
            _paintedRect(tester, _parts.at(0)).bottom,
        1,
      );
    }, variant: _macOnly);

    for (final style in const [
      StratumTabsStyle.filled,
      StratumTabsStyle.outline,
    ]) {
      testWidgets('a ${style.name} vertical tab whose label outgrows the '
          'column wraps it and grows taller, never clipping', (tester) async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: StratumTabs(
                direction: StratumTabsDirection.vertical,
                items: const [
                  StratumTabItem(
                    label: 'A rather long tab label',
                    closable: true,
                  ),
                  StratumTabItem(label: 'Short'),
                ],
                selectedIndex: 0,
                style: style,
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          _paintedSize(tester, _parts.at(0)).height,
          greaterThan(_verticalHeight(style, WidgetSize.medium)),
        );
        expect(tester.getSize(find.byType(StratumTabs)).width, _columnWidth);
      });
    }

    testWidgets('a vertical bar of the column width reports that width as its '
        'minimum and maximum intrinsic width', (tester) async {
      await tester.pumpWidget(_verticalBar(3));

      final bar = tester.renderObject<RenderBox>(find.byType(StratumTabs));
      expect(bar.getMinIntrinsicWidth(double.infinity), _columnWidth);
      expect(bar.getMaxIntrinsicWidth(double.infinity), _columnWidth);
    });

    testWidgets('a metrics row that sets the column width, tab height, and '
        'gap of a vertical bar with the icon above the label is read', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Align(
            alignment: Alignment.topLeft,
            child: StratumTabs(
              direction: StratumTabsDirection.vertical,
              iconPosition: StratumTabIconPosition.top,
              items: const [
                StratumTabItem(label: 'T0'),
                StratumTabItem(label: 'T1'),
              ],
              selectedIndex: 0,
              style: StratumTabsStyle.shaded,
              metrics:
                  StratumTabsMetrics.of(
                    WidgetSize.medium,
                    StratumTabsStyle.shaded,
                    StratumTabIconPosition.top,
                  ).copyWith(
                    verticalColumnWidth: 150,
                    verticalTabHeight: 70,
                    verticalTabGap: 9,
                  ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(StratumTabs)).width, 150);
      expect(_paintedSize(tester, _parts.at(0)).height, 70);
      expect(
        _paintedRect(tester, _parts.at(1)).top -
            _paintedRect(tester, _parts.at(0)).bottom,
        9,
      );
    }, variant: _macOnly);

    testWidgets(
      'target size: every vertical tab meets the platform size and no two '
      'tabs hit areas overlap',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final (style, step) in _targetLooks) {
          await tester.pumpWidget(
            _verticalBar(
              4,
              style: style,
              size: step,
              selectedIndex: 1,
              interactive: true,
            ),
          );
          await tester.pumpAndSettle();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
          for (var index = 0; index < 3; index++) {
            expect(
              tester.getRect(_parts.at(index)).bottom,
              lessThanOrEqualTo(tester.getRect(_parts.at(index + 1)).top),
            );
          }
        }
        handle.dispose();
      },
      variant: _tapSizePlatforms,
    );
  });
}

/// The width in px of a vertical bar's column with the icon above the label.
const _iconColumnWidth = 88.0;

/// The height in px of one icon-above-label tab at each step.
double _iconTabHeight(WidgetSize step) => switch (step) {
  WidgetSize.small => 50,
  WidgetSize.medium => 60,
  _ => 68,
};

/// The side in px of the icon box at each step.
double _iconBoxPx(WidgetSize step) => switch (step) {
  WidgetSize.small => 16,
  WidgetSize.medium => 20,
  _ => 24,
};

/// The width in px a vertical icon tab paints in [style]: a filled bar keeps
/// 4 px of track around its tabs.
double _iconTabWidth(StratumTabsStyle style) =>
    style == StratumTabsStyle.filled ? 80 : 88;

/// A vertical bar of [count] tabs with the icon above the label at the top
/// left of the page; the labels are short so that none wraps in the column of
/// the test font.
Widget _verticalIconBar(
  int count, {
  StratumTabsStyle style = StratumTabsStyle.filled,
  WidgetSize? size,
  int selectedIndex = 0,
  Widget icon = const Icon(PhosphorIconsRegular.gear, key: Key('icon')),
  StratumThemeData? theme,
  bool interactive = false,
}) => themedHost(
  Align(
    alignment: Alignment.topLeft,
    child: StratumTabs(
      direction: StratumTabsDirection.vertical,
      iconPosition: StratumTabIconPosition.top,
      items: [
        for (var i = 0; i < count; i++)
          StratumTabItem(label: 'T$i', icon: icon),
      ],
      selectedIndex: selectedIndex,
      style: style,
      size: size,
      onSelected: interactive ? (_) {} : null,
    ),
  ),
  theme: theme,
);

void _verticalIconBarLook() {
  group('vertical icon bar look', () {
    final iconFinder = find.byKey(const Key('icon'));

    for (final (style, step) in const [
      (StratumTabsStyle.filled, WidgetSize.small),
      (StratumTabsStyle.filled, WidgetSize.medium),
      (StratumTabsStyle.filled, WidgetSize.large),
      (StratumTabsStyle.outline, WidgetSize.medium),
    ]) {
      testWidgets(
        'a ${style.name} ${step.name} icon bar is the icon column wide and '
        'each tab is as tall as its step and fills the column less the '
        'bar padding',
        (tester) async {
          await tester.pumpWidget(
            _verticalIconBar(3, style: style, size: step, selectedIndex: 1),
          );

          expect(
            tester.getSize(find.byType(StratumTabs)).width,
            _iconColumnWidth,
          );
          for (var index = 0; index < 3; index++) {
            final size = _paintedSize(tester, _parts.at(index));
            expect(size.width, _iconTabWidth(style));
            expect(size.height, _iconTabHeight(step));
          }
        },
        variant: _macOnly,
      );
    }

    for (final style in _verticalStyles) {
      testWidgets('a ${style.name} icon bar keeps its tabs a set gap apart', (
        tester,
      ) async {
        await tester.pumpWidget(_verticalIconBar(3, style: style));

        for (var index = 0; index < 2; index++) {
          expect(
            _paintedRect(tester, _parts.at(index + 1)).top -
                _paintedRect(tester, _parts.at(index)).bottom,
            _verticalGap(style),
          );
        }
      }, variant: _macOnly);
    }

    for (final step in _steps) {
      testWidgets(
        'a ${step.name} icon tab draws the icon box of its step above the '
        'label, both centered on the tab',
        (tester) async {
          await tester.pumpWidget(
            _verticalIconBar(3, size: step, selectedIndex: 1),
          );

          for (var index = 0; index < 3; index++) {
            final part = _parts.at(index);
            final icon = find.descendant(of: part, matching: iconFinder);
            final label = find.descendant(
              of: part,
              matching: find.text('T$index'),
            );
            final tabCenter = _paintedRect(tester, part).center.dx;
            expect(tester.getSize(icon), Size.square(_iconBoxPx(step)));
            expect(
              tester.getRect(icon).bottom,
              lessThanOrEqualTo(tester.getRect(label).top),
            );
            expect(tester.getCenter(icon).dx, tabCenter);
            expect(tester.getCenter(label).dx, tabCenter);
          }
        },
      );
    }

    for (final style in _verticalStyles) {
      testWidgets(
        'a ${style.name} icon bar paints the tokens of each theme for its '
        'track, fills, and borders',
        (tester) async {
          for (final theme in [defaultThemeSet.light, defaultThemeSet.dark]) {
            await tester.pumpWidget(
              _verticalIconBar(3, style: style, selectedIndex: 1, theme: theme),
            );
            await tester.pumpAndSettle();

            final color = _tokens(tester).color;
            final selected = _styleOf(tester, find.byType(TabsIndicator));
            final idle = _faceStyleOf(tester, _parts.at(0));
            switch (style) {
              case StratumTabsStyle.filled:
                expect(
                  _trackDecoration(tester)!.color,
                  isSameColorAs(color.background.control.inputShaded),
                );
                expect(
                  selected.backgroundColor,
                  isSameColorAs(color.background.control.tab),
                );
                expect(
                  selected.border,
                  Border.all(color: color.border.defaults.normal),
                );
                expect(idle.backgroundColor, isNull);
              case StratumTabsStyle.shaded:
                expect(_trackDecoration(tester)?.color, isNull);
                expect(
                  selected.backgroundColor,
                  isSameColorAs(color.state.pressLight),
                );
                expect(
                  selected.border,
                  Border.all(color: color.border.control.shaded),
                );
                expect(idle.backgroundColor, isNull);
              case StratumTabsStyle.outline:
                expect(
                  selected.backgroundColor,
                  isSameColorAs(
                    Color.alphaBlend(
                      color.state.pressLight,
                      color.background.control.tab,
                    ),
                  ),
                );
                expect(
                  selected.border,
                  TabPart.outsideBorder(color.border.defaults.hover),
                );
                expect(
                  idle.backgroundColor,
                  isSameColorAs(color.background.control.tab),
                );
                expect(
                  idle.border,
                  TabPart.outsideBorder(color.border.defaults.normal),
                );
              case StratumTabsStyle.underline:
                fail('a vertical bar draws no underline');
            }
          }
        },
      );
    }

    for (final (step, track, tab) in [
      (WidgetSize.small, 10.0, 8.0),
      (WidgetSize.medium, 12.0, 10.0),
    ]) {
      testWidgets(
        'a filled ${step.name} icon bar rounds its track by $track and its '
        'tabs by $tab',
        (tester) async {
          await tester.pumpWidget(
            _verticalIconBar(3, size: step, selectedIndex: 1),
          );

          expect(
            _trackDecoration(tester)!.borderRadius,
            BorderRadius.circular(track),
          );
          expect(
            _faceStyleOf(tester, _parts.at(0)).borderRadius,
            BorderRadiusDirectional.all(Radius.circular(tab)),
          );
        },
      );
    }

    for (final (count, step) in _cornerCases) {
      testWidgets(
        'an outline icon bar of $count ${step.name} tabs paints every tab '
        'with the corners its place gives',
        (tester) async {
          for (final selected in count > 2 ? [1] : [0, 1]) {
            await tester.pumpWidget(
              _verticalIconBar(
                count,
                style: StratumTabsStyle.outline,
                size: step,
                selectedIndex: selected,
              ),
            );
            await tester.pumpAndSettle();

            final corner = Radius.circular(_outlineCornerPx[step]!);
            expect(
              _styleOf(tester, find.byType(TabsIndicator)).borderRadius,
              _faceStyleOf(tester, _parts.at(selected)).borderRadius,
            );
            for (var index = 0; index < count; index++) {
              final expected = _ruleCorners(
                vertical: true,
                index: index,
                count: count,
                corner: corner,
              );
              expect(
                _faceStyleOf(tester, _parts.at(index)).borderRadius,
                expected,
              );
              if (index == selected) continue;
              final box = find
                  .descendant(
                    of: _parts.at(index),
                    matching: find.byType(DecoratedBox),
                  )
                  .first;
              final resolved = expected.resolve(TextDirection.ltr);
              expect(
                tester.renderObject(box),
                paints..rrect(
                  rrect: RRect.fromRectAndCorners(
                    Offset.zero & tester.getSize(box),
                    topLeft: resolved.topLeft,
                    topRight: resolved.topRight,
                    bottomLeft: resolved.bottomLeft,
                    bottomRight: resolved.bottomRight,
                  ),
                ),
              );
            }
          }
        },
      );
    }

    for (final style in const [
      StratumTabsStyle.filled,
      StratumTabsStyle.outline,
    ]) {
      testWidgets('a ${style.name} icon tab whose label outgrows the column '
          'at twice the text size wraps it and grows taller, keeping the '
          'column, the icon box, and the centers', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              Align(
                alignment: Alignment.topLeft,
                child: StratumTabs(
                  direction: StratumTabsDirection.vertical,
                  iconPosition: StratumTabIconPosition.top,
                  items: const [
                    StratumTabItem(
                      label: 'A rather long tab label',
                      icon: Icon(PhosphorIconsRegular.gear, key: Key('icon')),
                    ),
                    StratumTabItem(
                      label: 'Short',
                      icon: Icon(PhosphorIconsRegular.gear),
                    ),
                  ],
                  selectedIndex: 0,
                  style: style,
                  size: WidgetSize.medium,
                ),
              ),
            ),
          ),
        );

        final first = _parts.at(0);
        final icon = find.descendant(of: first, matching: iconFinder);
        final label = find.descendant(
          of: first,
          matching: find.text('A rather long tab label'),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(StratumTabs)).width,
          _iconColumnWidth,
        );
        expect(
          _paintedSize(tester, first).height,
          greaterThan(_iconTabHeight(WidgetSize.medium)),
        );
        expect(tester.getSize(icon), const Size.square(20));
        expect(
          tester.getCenter(icon).dx,
          _paintedRect(tester, first).center.dx,
        );
        expect(
          tester.getCenter(label).dx,
          _paintedRect(tester, first).center.dx,
        );
        expect(
          tester.getRect(label).right,
          lessThanOrEqualTo(_paintedRect(tester, first).right),
        );
      });
    }

    testWidgets('screen reader: a tab that hides its label reads its '
        'semanticsLabel and no node holds the icon', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          Align(
            alignment: Alignment.topLeft,
            child: StratumTabs(
              direction: StratumTabsDirection.vertical,
              iconPosition: StratumTabIconPosition.top,
              items: [
                StratumTabItem(
                  label: 'Inbox',
                  showLabel: false,
                  semanticsLabel: 'Mail',
                  icon: Semantics(
                    label: 'Gear picture',
                    child: const Icon(PhosphorIconsRegular.gear),
                  ),
                ),
              ],
              selectedIndex: 0,
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Gear picture'), findsNothing);
      expect(find.text('Inbox'), findsNothing);
      expect(find.bySemanticsLabel('Mail, tab 1 of 1'), findsOneWidget);
      handle.dispose();
    });

    testWidgets(
      'target size: every icon tab meets the platform size and no two tabs '
      'hit areas overlap',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final (style, step) in _targetLooks) {
          await tester.pumpWidget(
            _verticalIconBar(
              4,
              style: style,
              size: step,
              selectedIndex: 1,
              interactive: true,
            ),
          );
          await tester.pumpAndSettle();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          for (var index = 0; index < 3; index++) {
            expect(
              tester.getRect(_parts.at(index)).bottom,
              lessThanOrEqualTo(tester.getRect(_parts.at(index + 1)).top),
            );
          }
        }
        handle.dispose();
      },
      variant: _tapSizePlatforms,
    );
  });
}

/// The tab counts and steps of an outline bar whose corners differ: two tabs
/// leave no middle tab, four leave two, and small rounds 8 px where the larger
/// steps round 10.
const List<(int, WidgetSize)> _cornerCases = [
  (2, WidgetSize.small),
  (4, WidgetSize.large),
];

/// The corner radius in px of an outline tab at each step.
const Map<WidgetSize, double> _outlineCornerPx = {
  WidgetSize.small: 8,
  WidgetSize.medium: 10,
  WidgetSize.large: 10,
};

/// The corners the rule gives the outline tab at [index] of [count] (at least
/// two): the first takes its leading corners and the last its trailing ones.
BorderRadiusDirectional _ruleCorners({
  required bool vertical,
  required int index,
  required int count,
  required Radius corner,
}) {
  final first = index == 0 ? corner : Radius.zero;
  final last = index == count - 1 ? corner : Radius.zero;
  return vertical
      ? BorderRadiusDirectional.only(
          topStart: first,
          topEnd: first,
          bottomStart: last,
          bottomEnd: last,
        )
      : BorderRadiusDirectional.only(
          topStart: first,
          bottomStart: first,
          topEnd: last,
          bottomEnd: last,
        );
}

void _outlineCornersEitherAxis() {
  group('outline corners along either axis', () {
    final bars =
        <(String, StratumTabsDirection, StratumTabIconPosition, TextDirection)>[
          (
            'a vertical bar with the icon before the label',
            StratumTabsDirection.vertical,
            StratumTabIconPosition.start,
            TextDirection.ltr,
          ),
          (
            'a left-to-right horizontal bar with the icon above the label',
            StratumTabsDirection.horizontal,
            StratumTabIconPosition.top,
            TextDirection.ltr,
          ),
          (
            'a right-to-left horizontal bar with the icon above the label',
            StratumTabsDirection.horizontal,
            StratumTabIconPosition.top,
            TextDirection.rtl,
          ),
        ];

    for (final (name, direction, iconPosition, textDirection) in bars) {
      for (final (count, step) in _cornerCases) {
        testWidgets('$name of $count ${step.name} outline tabs paints every '
            'tab with the corners its place gives', (tester) async {
          for (final selected in count > 2 ? [1] : [0, 1]) {
            await tester.pumpWidget(
              themedHost(
                Align(
                  alignment: Alignment.topLeft,
                  child: StratumTabs(
                    direction: direction,
                    iconPosition: iconPosition,
                    items: [
                      for (var i = 0; i < count; i++)
                        StratumTabItem(label: 'Tab $i'),
                    ],
                    selectedIndex: selected,
                    style: StratumTabsStyle.outline,
                    size: step,
                  ),
                ),
                textDirection: textDirection,
              ),
            );
            await tester.pumpAndSettle();

            final corner = Radius.circular(_outlineCornerPx[step]!);
            expect(
              _styleOf(tester, find.byType(TabsIndicator)).borderRadius,
              _faceStyleOf(tester, _parts.at(selected)).borderRadius,
            );
            for (var index = 0; index < count; index++) {
              final expected = _ruleCorners(
                vertical: direction == StratumTabsDirection.vertical,
                index: index,
                count: count,
                corner: corner,
              );
              expect(
                _faceStyleOf(tester, _parts.at(index)).borderRadius,
                expected,
              );
              if (index == selected) continue;
              final box = find
                  .descendant(
                    of: _parts.at(index),
                    matching: find.byType(DecoratedBox),
                  )
                  .first;
              final resolved = expected.resolve(textDirection);
              expect(
                tester.renderObject(box),
                paints..rrect(
                  rrect: RRect.fromRectAndCorners(
                    Offset.zero & tester.getSize(box),
                    topLeft: resolved.topLeft,
                    topRight: resolved.topRight,
                    bottomLeft: resolved.bottomLeft,
                    bottomRight: resolved.bottomRight,
                  ),
                ),
              );
            }
          }
        });
      }
    }

    final drawnBars =
        <(String, WidgetSize, StratumTabIconPosition, int, List<List<bool>>)>[
          (
            'a small bar of 2 tabs with the icon before the label',
            WidgetSize.small,
            StratumTabIconPosition.start,
            2,
            [
              [true, false, false, true],
              [false, true, true, false],
            ],
          ),
          (
            'a large bar of 9 tabs with the icon above the label',
            WidgetSize.large,
            StratumTabIconPosition.top,
            9,
            [
              [true, false, false, true],
              for (var i = 1; i < 8; i++) [false, false, false, false],
              [false, true, true, false],
            ],
          ),
        ];

    for (final (name, step, iconPosition, count, rounded) in drawnBars) {
      testWidgets('$name rounds exactly the corners the design draws', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: StratumTabs(
                iconPosition: iconPosition,
                items: [
                  for (var i = 0; i < count; i++)
                    StratumTabItem(label: 'Tab $i'),
                ],
                selectedIndex: 0,
                style: StratumTabsStyle.outline,
                size: step,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final corner = Radius.circular(_outlineCornerPx[step]!);
        for (var index = 0; index < count; index++) {
          final cells = rounded[index];
          expect(
            _faceStyleOf(tester, _parts.at(index)).borderRadius,
            BorderRadiusDirectional.only(
              topStart: cells[0] ? corner : Radius.zero,
              topEnd: cells[1] ? corner : Radius.zero,
              bottomEnd: cells[2] ? corner : Radius.zero,
              bottomStart: cells[3] ? corner : Radius.zero,
            ),
          );
        }
      });
    }
  });
}

void _finalFixes() {
  group('closing, focus, and nesting in a tab bar', () {
    testWidgets('closing the selected tab never selects a disabled '
        'neighbor', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        themedHost(
          StratumTabs(
            items: const [
              StratumTabItem(label: 'A'),
              StratumTabItem(label: 'B', closable: true),
              StratumTabItem(label: 'C', disabled: true),
            ],
            selectedIndex: 1,
            onSelected: (index) => events.add('selected $index'),
            onClose: (index) => events.add('close $index'),
          ),
        ),
      );

      await tester.tap(_closeButton(1));

      expect(events, ['close 1', 'selected 0']);
    });

    testWidgets('a focused bar that empties and refills shows no ring', (
      tester,
    ) async {
      Widget bar(int count) => themedHost(
        Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: FocusScope(
              autofocus: true,
              child: StratumTabs(
                items: [
                  for (var i = 0; i < count; i++)
                    StratumTabItem(label: 'Tab $i'),
                ],
                selectedIndex: 0,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(bar(3));
      await _press(tester, LogicalKeyboardKey.tab);
      expect(_ringOf(tester, 'Tab 0'), FullWidgetState.focused);

      await tester.pumpWidget(bar(0));
      await tester.pumpWidget(bar(3));

      expect(_ringOf(tester, 'Tab 0'), FullWidgetState.normal);
    });

    testWidgets(
      'a tap in the close spill of a closable tab whose badge has its own '
      'close button closes the tab, not the badge',
      (tester) async {
        final events = <String>[];
        await tester.pumpWidget(
          themedHost(
            StratumTabs(
              items: [
                StratumTabItem(
                  label: 'Tab 0',
                  closable: true,
                  badge: StratumBadge(
                    label: '3',
                    onRemove: () => events.add('badge removed'),
                  ),
                ),
                const StratumTabItem(label: 'Tab 1'),
              ],
              selectedIndex: 0,
              onSelected: (index) => events.add('selected $index'),
              onClose: (index) => events.add('close $index'),
            ),
          ),
        );
        final target = tester.renderObject<RenderCloseTarget>(
          find.descendant(
            of: _closeButton(0),
            matching: find.byType(CloseTargetBox),
          ),
        );
        final hit = MatrixUtils.transformRect(
          target.getTransformTo(null),
          target.hitRect,
        );

        await tester.tapAt(hit.center + const Offset(0, 14));

        expect(events, ['close 0', 'selected 0']);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  });

  group('the end inset of a vertical tab with a badge or a close button', () {
    Widget bar({
      required String label,
      Widget? badge,
      bool closable = false,
      double scale = 1,
    }) => themedHost(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Align(
          alignment: Alignment.topLeft,
          child: StratumTabs(
            direction: StratumTabsDirection.vertical,
            size: WidgetSize.large,
            items: [
              StratumTabItem(label: label, badge: badge, closable: closable),
            ],
            selectedIndex: 0,
          ),
        ),
      ),
    );

    testWidgets('a badge with no close button asks for the end inset after '
        'it and a close button takes it itself', (tester) async {
      await tester.pumpWidget(
        bar(label: 'Inbox', badge: const SizedBox(width: 16, height: 16)),
      );
      final inset = _tokens(tester).space.xs4;
      final badgeOnly = tester.widget<TabTrailingFlow>(
        find.byType(TabTrailingFlow),
      );

      await tester.pumpWidget(
        bar(
          label: 'Inbox',
          badge: const SizedBox(width: 16, height: 16),
          closable: true,
        ),
      );
      final withClose = tester.widget<TabTrailingFlow>(
        find.byType(TabTrailingFlow),
      );

      expect(badgeOnly.besideEndInset, inset);
      expect(withClose.besideEndInset, 0);
    });

    testWidgets('a flow side by side ends the end inset after its trail', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Align(
            alignment: Alignment.topLeft,
            child: TabTrailingFlow(
              gap: 2,
              besideEndInset: 4,
              lead: const SizedBox(width: 30, height: 10),
              trail: const SizedBox(width: 16, height: 10),
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(TabTrailingFlow)).width,
        30 + 2 + 16 + 4,
      );
    });

    testWidgets('a stacked label keeps the end inset when it wraps to the '
        'content end', (tester) async {
      await tester.pumpWidget(
        bar(
          label: 'Inbox from the whole team today',
          badge: const StratumBadge(label: '99+'),
          closable: true,
          scale: 2,
        ),
      );

      final flow = tester.getRect(find.byType(TabTrailingFlow));
      final label = tester.getRect(
        find.text('Inbox from the whole team today'),
      );
      expect(
        tester.getRect(find.byType(StratumBadge)).top,
        greaterThanOrEqualTo(label.bottom),
        reason: 'the badge and close button sit under the label',
      );
      expect(
        flow.right - label.right,
        greaterThanOrEqualTo(_tokens(tester).space.xs4),
      );
    });
  });

  group('a vertical tab with an icon, a badge, and a close button', () {
    for (final scale in [1.0, 2.0]) {
      testWidgets('at text scale $scale it overflows nothing and puts the '
          'badge and close button under the label when they do not fit '
          'beside it', (tester) async {
        await tester.pumpWidget(
          themedHost(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: const Align(
                alignment: Alignment.topLeft,
                child: StratumTabs(
                  direction: StratumTabsDirection.vertical,
                  size: WidgetSize.large,
                  items: [
                    StratumTabItem(
                      label: 'Inbox',
                      icon: Icon(PhosphorIconsRegular.x),
                      badge: StratumBadge(label: '99+'),
                      closable: true,
                    ),
                  ],
                  selectedIndex: 0,
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final tab = tester.getRect(_parts.first);
        final label = tester.getRect(find.text('Inbox'));
        final badge = tester.getRect(find.byType(StratumBadge));
        final close = tester.getRect(_closeButton(0));
        expect(tab.contains(badge.center), isTrue);
        expect(tab.contains(close.center), isTrue);
        if (scale > 1) {
          expect(badge.top, greaterThanOrEqualTo(label.bottom));
          expect(close.top, greaterThanOrEqualTo(label.bottom));
          expect(
            (badge.left + close.right) / 2,
            moreOrLessEquals(tab.center.dx, epsilon: 1),
            reason: 'the badge and close button sit centered under the label',
          );
        }
      });
    }
  });

  group('a tab and its close button', () {
    testWidgets('mouse cursor: a mouse on a tab and on its close button shows '
        'the enabled tap cursor, the forbidden cursor on a disabled tab', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        themedHost(
          withCursorSentinel(
            StratumTabs(
              items: const [
                StratumTabItem(label: 'Open', closable: true),
                StratumTabItem(label: 'Locked', closable: true, disabled: true),
              ],
              selectedIndex: 0,
              onSelected: (_) {},
              onClose: (_) {},
            ),
          ),
        ),
      );

      final targets = <(String, Offset, SystemMouseCursor)>[
        ('enabled tab', tester.getCenter(find.text('Open')), enabledTapCursor),
        (
          'enabled close button',
          tester.getCenter(_closeButton(0)),
          enabledTapCursor,
        ),
        (
          'disabled tab',
          tester.getCenter(find.text('Locked')),
          SystemMouseCursors.forbidden,
        ),
        (
          'disabled close button',
          tester.getCenter(_closeButton(1)),
          SystemMouseCursors.forbidden,
        ),
      ];
      for (final (name, at, cursor) in targets) {
        expect(await cursorAt(tester, at), cursor, reason: name);
      }
    });
  });
}
