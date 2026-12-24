import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_marks.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';
import 'text_boxes.dart';

const _rail = Key('slider_track.rail');
const _fill = Key('slider_track.fill');
const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

const _sixLabels = ['0', '20', '40', '60', '80', '100'];

/// [child] under the region a slider needs, and under a [Localizations],
/// without which the semantics tree is not sorted.
Widget _host(
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
  double width = 320,
  double textScale = 1,
  bool disableAnimations = false,
}) => themedHost(
  Localizations(
    locale: const Locale('en'),
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: Directionality(
      textDirection: textDirection,
      child: MediaQuery(
        data: MediaQueryData(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child: HitOnlyRegion(
          child: Center(
            child: SizedBox(
              width: width,
              child: Center(heightFactor: 1, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
  theme: motionTheme(fast: const Duration(milliseconds: 200)),
);

/// The boxes the marks paint: each tick line, else each label.
List<Rect> _painted(WidgetTester tester) {
  final marks = tester.renderObject<RenderBox>(find.byType(SliderMarks));
  final canvas = TestRecordingCanvas();
  marks.paint(
    TestRecordingPaintingContext(canvas),
    marks.localToGlobal(Offset.zero),
  );
  return [
    for (final RecordedInvocation(:invocation) in canvas.invocations)
      if (invocation.memberName == #drawRect)
        invocation.positionalArguments[0] as Rect
      else if (invocation.memberName == #drawParagraph)
        (invocation.positionalArguments[1] as Offset) & const Size(1, 1),
  ];
}

Rect _rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

/// The fades above [finder] that are not fully opaque.
Iterable<AnimatedOpacity> _fadesAbove(WidgetTester tester, Finder finder) =>
    tester
        .widgetList<AnimatedOpacity>(
          find.ancestor(of: finder, matching: find.byType(AnimatedOpacity)),
        )
        .where((fade) => fade.opacity < 1);

List<String> _spoken(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.label,
];

void _ignore(double value) {}

/// [child] under the app's default Tab and activation keys, in a focused scope
/// so the first Tab press reaches them.
Widget _keys(Widget child) => Shortcuts(
  shortcuts: WidgetsApp.defaultShortcuts,
  child: Actions(
    actions: WidgetsApp.defaultActions,
    child: FocusScope(autofocus: true, child: child),
  ),
);

/// The public forms, each built with every prop it hands on set away from its
/// default. Each callback writes its name and values to `log`.
final Map<String, Widget Function(List<String> log)> _forms = {
  'a one-value slider': (log) => StratumHorizontalSlider(
    value: 50,
    step: 1,
    colored: false,
    valueText: _pounds,
    showTooltip: true,
    semanticLabel: 'Weight',
    size: WidgetSize.large,
    themeMode: ThemeMode.dark,
    onChanged: (value) => log.add('change $value'),
    onChangeEnd: (value) => log.add('end $value'),
  ),
  'a range': (log) => StratumHorizontalSlider.range(
    startValue: 20,
    endValue: 50,
    step: 1,
    colored: false,
    valueText: _pounds,
    minimumName: 'From',
    maximumName: 'To',
    showTooltip: true,
    semanticLabel: 'Weight',
    size: WidgetSize.large,
    themeMode: ThemeMode.dark,
    onChanged: (values) => log.add('change ${values.start} ${values.end}'),
    onChangeEnd: (values) => log.add('end ${values.start} ${values.end}'),
  ),
};

String _pounds(double value) => '${value.round()} lbs';

void main() {
  group('name', () {
    testWidgets('the label names the slider once, and a semantic label '
        'replaces it', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumHorizontalSlider(
            label: 'Volume',
            value: 50,
            onChanged: _ignore,
          ),
        ),
      );
      expect(_spoken(tester), ['Volume']);

      await tester.pumpWidget(
        _host(
          const StratumHorizontalSlider(
            label: 'Volume',
            semanticLabel: 'Speaker volume',
            value: 50,
            onChanged: _ignore,
          ),
        ),
      );
      expect(_spoken(tester), ['Speaker volume']);
      expect(find.text('Volume'), findsOneWidget);
      semantics.dispose();
    });

    for (final (name, label) in <(String, String?)>[
      ('no label', null),
      ('an empty label', ''),
    ]) {
      testWidgets('a slider with $name and no name stops a debug build', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(StratumHorizontalSlider(label: label, value: 50)),
        );

        expect(tester.takeException(), isAssertionNaming('semanticLabel'));
      });
    }

    testWidgets('an unusable scale and a reversed range stop a debug build', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumHorizontalSlider(
            label: 'Volume',
            value: 1,
            minimum: 5,
            maximum: 5,
          ),
        ),
      );
      expect(tester.takeException(), isAssertionNaming('minimum'));

      await tester.pumpWidget(
        _host(
          const StratumHorizontalSlider.range(
            label: 'Price',
            startValue: 80,
            endValue: 20,
          ),
        ),
      );
      expect(tester.takeException(), isAssertionNaming('startValue'));
    });

    testWidgets('a range reads each handle by name and value, and reports '
        'both values', (tester) async {
      final semantics = tester.ensureSemantics();
      final log = <RangeValues>[];
      await tester.pumpWidget(
        _host(
          StratumHorizontalSlider.range(
            label: 'Price',
            startValue: 20,
            endValue: 80,
            step: 5,
            valueText: (value) => '${value.round()} dollars',
            maximumName: 'To',
            onChanged: log.add,
          ),
        ),
      );

      expect(_spoken(tester), ['Price Minimum', 'Price To']);
      expect(find.semantics.byValue('20 dollars'), findsOne);
      tester.semantics.performAction(
        find.semantics.byLabel('Price To'),
        SemanticsAction.increase,
      );
      expect(log, [const RangeValues(20, 85)]);
      semantics.dispose();
    });
  });

  group('props', () {
    for (final MapEntry(key: form, value: build) in _forms.entries) {
      testWidgets('$form hands every prop and both callbacks on', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final log = <String>[];
        // The dark colors alone: its font is one the test host does not load.
        final dark = fakeTheme.copyWith(
          color: defaultThemeSet.dark?.color ?? fakeTheme.color,
        );
        final isRange = form == 'a range';
        await tester.pumpWidget(
          _host(
            StratumThemeApplication(
              themes: StratumThemeSet(light: fakeTheme, dark: dark),
              themeMode: ThemeMode.light,
              child: build(log),
            ),
          ),
        );

        final track = tester.widget<SliderTrack>(find.byType(SliderTrack));
        expect(track.look, SliderTrackLook.of(dark.color, colored: false));
        expect(
          track.look,
          isNot(SliderTrackLook.of(fakeTheme.color, colored: false)),
        );
        expect(
          track.lengths,
          sliderTrackLengths(StratumSliderMetrics.of(WidgetSize.large)),
        );
        expect(track.themeMode, ThemeMode.dark);
        final names = isRange ? ['Weight From', 'Weight To'] : ['Weight'];
        final texts = isRange ? ['20 lbs', '50 lbs'] : ['50 lbs'];
        for (var i = 0; i < names.length; i++) {
          final node = find.semantics.byLabel(names[i]).evaluate().single;
          expect(node.getSemanticsData().value, texts[i]);
        }

        await tester.drag(find.byKey(_endHandle), const Offset(40, 0));
        await tester.pumpAndSettle();
        expect(log.first, startsWith('change '));
        expect(log.last, startsWith('end '));
        expect(log.where((entry) => entry.startsWith('end ')), hasLength(1));

        // The app holds the values, so the key starts from 50 again.
        log.clear();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        final moved = isRange ? '20.0 51.0' : '51.0';
        expect(log, ['change $moved', 'end $moved']);
        expect(find.text('50 lbs'), findsOneWidget, reason: 'tooltip');
        semantics.dispose();
      });
    }
  });

  group('marks', () {
    testWidgets('ticks line up with the handle at each stop', (tester) async {
      for (final value in [0.0, 25.0, 50.0, 75.0, 100.0]) {
        await tester.pumpWidget(
          _host(
            StratumHorizontalSlider(label: 'Volume', value: value, step: 25),
          ),
        );
        await tester.pumpAndSettle();

        final ticks = _painted(tester);
        expect(ticks, hasLength(5));
        expect(
          _rect(tester, _endHandle).center.dx,
          closeTo(ticks[value ~/ 25].center.dx, 1),
          reason: '$value',
        );
      }
    });

    testWidgets('on a range a tick stands at the edge the two handles share', (
      tester,
    ) async {
      for (final value in [0.0, 25.0, 50.0, 75.0, 100.0]) {
        await tester.pumpWidget(
          _host(
            StratumHorizontalSlider.range(
              label: 'Price',
              startValue: value,
              endValue: value,
              step: 25,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final line = _painted(tester)[value ~/ 25].center.dx;
        expect(_rect(tester, _startHandle).right, closeTo(line, 1));
        expect(_rect(tester, _endHandle).left, closeTo(line, 1));
      }
    });

    testWidgets('tick labels take the place of the lines, with the tick '
        'marks on or off', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumHorizontalSlider(
            label: 'Volume',
            value: 50,
            showTickMark: false,
          ),
        ),
      );
      expect(find.byType(SliderMarks), findsNothing);

      for (final showTickMark in [true, false]) {
        await tester.pumpWidget(
          _host(
            StratumHorizontalSlider(
              label: 'Volume',
              value: 50,
              showTickMark: showTickMark,
              tickLabels: const ['Low', 'High'],
            ),
          ),
        );
        expect(_painted(tester), hasLength(2), reason: '$showTickMark');
      }
    });

    testWidgets('the marks end with the track at a custom length', (
      tester,
    ) async {
      for (final position in StratumSliderMinMaxPosition.values) {
        await tester.pumpWidget(
          _host(
            StratumHorizontalSlider(
              label: 'Volume',
              minLabel: 'Low',
              maxLabel: 'High',
              minMaxPosition: position,
              value: 50,
              customWidth: 200,
            ),
            width: 600,
          ),
        );

        final rail = _rect(tester, _rail);
        final marks = tester.getRect(find.byType(SliderMarks));
        expect(rail.width, 200, reason: position.name);
        expect(marks.left, rail.left, reason: position.name);
        expect(marks.right, rail.right, reason: position.name);
      }
    });

    testWidgets('a screen reader reads the slider and no mark', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumHorizontalSlider(
            label: 'Volume',
            value: 40,
            tickLabels: ['Quiet', 'Loud'],
            onChanged: _ignore,
          ),
        ),
      );

      expect(_spoken(tester), ['Volume']);
      semantics.dispose();
    });
  });

  group('layout', () {
    testWidgets('text scale: at twice the text size a narrow slider, a custom '
        'width, and a custom height cut no text and let none touch', (
      tester,
    ) async {
      // Wrapped text makes the slider taller than the default test view.
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (probe, width, customWidth, customHeight)
          in const <(String, double, double?, double?)>[
            ('a narrow parent', 200, null, null),
            ('a custom width', 600, 200, null),
            ('a custom height', 600, null, 16),
          ]) {
        for (final position in StratumSliderMinMaxPosition.values) {
          final reason = '$probe, ${position.name}';
          await tester.pumpWidget(
            _host(
              StratumHorizontalSlider(
                label: 'A label long enough to wrap over lines',
                helperText: 'A helper long enough to wrap over lines',
                minLabel: 'Quietest',
                maxLabel: 'Loudest',
                minMaxPosition: position,
                tickLabels: _sixLabels,
                value: 40,
                customWidth: customWidth,
                customHeight: customHeight,
                onChanged: _ignore,
              ),
              width: width,
              textScale: 2,
            ),
          );

          expect(tester.takeException(), isNull, reason: reason);
          expectTextsWholeAndApart(
            tester,
            find.byType(StratumHorizontalSlider),
            reason: reason,
          );
          // Where the track is 200 px long, the tick labels thin out.
          if (customHeight == null) {
            expect(
              _painted(tester).length,
              inExclusiveRange(1, 6),
              reason: reason,
            );
          }
        }
      }
    });

    testWidgets('it fills a bounded width, and takes its own with none', (
      tester,
    ) async {
      const slider = StratumHorizontalSlider(label: 'Volume', value: 50);
      await tester.pumpWidget(_host(slider, width: 420));
      expect(_rect(tester, _rail).width, 420);

      await tester.pumpWidget(_host(const UnconstrainedBox(child: slider)));
      expect(_rect(tester, _rail).width, 280);
    });

    for (final (name, customWidth, host)
        in <(String, double?, Widget Function(Widget))>[
          (
            'a custom width in a row as high as its content',
            160,
            (slider) => IntrinsicHeight(
              child: Row(children: [Expanded(child: slider)]),
            ),
          ),
          (
            'no width in a row that scrolls sideways',
            null,
            (slider) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: IntrinsicHeight(child: slider),
            ),
          ),
        ]) {
      testWidgets('with $name a text that wraps shows whole', (tester) async {
        const helper =
            'Sets how loud the speaker plays while a call or a song is on';
        await tester.pumpWidget(
          _host(
            host(
              StratumHorizontalSlider(
                label: 'Volume',
                helperText: helper,
                value: 50,
                customWidth: customWidth,
              ),
            ),
            width: 500,
          ),
        );

        expect(tester.takeException(), isNull);
        final text = tester.getRect(find.text(helper));
        final slider = tester.getRect(find.byType(StratumHorizontalSlider));
        expect(text.width, _rect(tester, _rail).width);
        expect(text.height, greaterThan(30), reason: 'wraps');
        expect(text.bottom, lessThanOrEqualTo(slider.bottom));
      });
    }

    testWidgets('it builds in a dialog, the marks as long as the track', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Localizations(
            locale: const Locale('en'),
            delegates: const [
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            child: const AlertDialog(
              content: HitOnlyRegion(
                child: StratumHorizontalSlider(label: 'Volume', value: 50),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(SliderMarks)).width,
        _rect(tester, _rail).width,
      );
    });

    testWidgets('a custom thickness picks the text step too', (tester) async {
      double? fontSize(String text) =>
          tester.widget<Text>(find.text(text)).style!.fontSize;
      Widget slider(double? customHeight) => _host(
        StratumHorizontalSlider(
          label: 'Volume',
          value: 50,
          customHeight: customHeight,
        ),
      );

      await tester.pumpWidget(slider(null));
      final medium = fontSize('Volume')!;
      await tester.pumpWidget(slider(3));

      expect(fontSize('Volume'), lessThan(medium));
    });

    testWidgets('right to left mirrors the labels, the marks, and the handles '
        'together', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumHorizontalSlider.range(
            label: 'Price',
            minLabel: 'Low',
            maxLabel: 'High',
            minMaxPosition: StratumSliderMinMaxPosition.bottom,
            tickLabels: ['A', 'B'],
            startValue: 20,
            endValue: 80,
          ),
          textDirection: TextDirection.rtl,
        ),
      );

      final rail = _rect(tester, _rail);
      expect(tester.getRect(find.text('Price')).right, rail.right);
      expect(tester.getRect(find.text('Low')).right, rail.right);
      expect(tester.getRect(find.text('High')).left, rail.left);
      final labels = _painted(tester);
      expect(labels.first.left, greaterThan(labels.last.left));
      expect(
        _rect(tester, _startHandle).left,
        greaterThan(_rect(tester, _endHandle).left),
      );
    });

    testWidgets('a disabled slider fades once and takes no input', (
      tester,
    ) async {
      final log = <double>[];
      await tester.pumpWidget(
        _host(
          _keys(
            StratumHorizontalSlider(
              label: 'Volume',
              helperText: 'Sets how loud',
              minLabel: 'Low',
              maxLabel: 'High',
              minMaxPosition: StratumSliderMinMaxPosition.top,
              value: 50,
              disabled: true,
              onChanged: log.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final part in [
        find.text('Volume'),
        find.text('Low'),
        find.text('Sets how loud'),
        find.byType(SliderMarks),
        find.byKey(_endHandle),
      ]) {
        expect(_fadesAbove(tester, part), hasLength(1), reason: '$part');
      }
      final rail = _rect(tester, _rail);
      await tester.tapAt(rail.centerRight - const Offset(20, 0));
      await tester.drag(
        find.byKey(_endHandle),
        const Offset(40, 0),
        warnIfMissed: false,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(log, isEmpty);
    });
  });

  group('accessibility', () {
    testWidgets('keyboard and focus: Tab reaches the slider, rings its handle, '
        'and an arrow moves it', (tester) async {
      final log = <double>[];
      await tester.pumpWidget(
        _host(
          _keys(
            StratumHorizontalSlider(
              label: 'Volume',
              value: 50,
              step: 5,
              onChanged: log.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(focusRingAlpha(tester, find.byKey(_endHandle)), 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusRingAlpha(tester, find.byKey(_endHandle)), greaterThan(0));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(log, [55.0]);
    });

    testWidgets('pointer and drag: a tap alone moves the handle, change first '
        'and then change end', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        _host(
          StratumHorizontalSlider(
            label: 'Volume',
            value: 0,
            onChanged: (value) => log.add('change'),
            onChangeEnd: (value) => log.add('end'),
          ),
        ),
      );

      await tester.tapAt(_rect(tester, _rail).center);

      expect(log, ['change', 'end']);
    });

    testWidgets('screen reader: one slider with its name, value, states, and '
        'actions', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumHorizontalSlider(
            label: 'Volume',
            value: 40,
            step: 10,
            onChanged: _ignore,
          ),
        ),
      );

      expect(
        tester.semantics.find(find.byKey(_endHandle)),
        matchesSemantics(
          label: 'Volume',
          value: '40',
          increasedValue: '50',
          decreasedValue: '30',
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      semantics.dispose();
    });

    for (final (platform, reach) in const [
      (TargetPlatform.iOS, 22.0),
      (TargetPlatform.android, 24.0),
      (TargetPlatform.macOS, 12.0),
    ]) {
      testWidgets('target size: a tap takes up to ${reach.toInt()} px from the '
          "track's center line on ${platform.name}, over the texts beside "
          'it', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        try {
          for (final (position, showTickMark) in [
            (StratumSliderMinMaxPosition.none, true),
            (StratumSliderMinMaxPosition.leftRight, true),
            (StratumSliderMinMaxPosition.none, false),
            (StratumSliderMinMaxPosition.top, false),
            (StratumSliderMinMaxPosition.bottom, false),
          ]) {
            final log = <double>[];
            await tester.pumpWidget(
              _host(
                StratumHorizontalSlider(
                  label: 'Volume',
                  helperText: 'Sets how loud',
                  minLabel: 'Low',
                  maxLabel: 'High',
                  minMaxPosition: position,
                  showTickMark: showTickMark,
                  value: 0,
                  onChanged: log.add,
                ),
              ),
            );
            final line = _rect(tester, _rail).center;
            final where = '${position.name} $showTickMark';

            await tester.tapAt(line + Offset(0, reach + 0.5));
            await tester.tapAt(line - Offset(0, reach + 0.5));
            expect(log, isEmpty, reason: where);
            await tester.tapAt(line + Offset(0, reach - 0.5));
            expect(log, hasLength(1), reason: 'below, $where');
            await tester.tapAt(line - Offset(0, reach - 0.5));
            expect(log, hasLength(2), reason: 'above, $where');
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }

    for (final (source, app, platform) in const [
      ('app disableAnimations', true, false),
      ('platform reduceMotion', false, true),
    ]) {
      testWidgets('reduced motion: one frame after a new value the handle is '
          'there under $source', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget slider(double value) => _host(
          StratumHorizontalSlider(label: 'Volume', value: value),
          disableAnimations: app,
        );
        await tester.pumpWidget(slider(0));
        await tester.pumpWidget(slider(100));
        await tester.pump();

        expect(
          _rect(tester, _endHandle).center.dx,
          closeTo(_rect(tester, _rail).right - 8, 1),
        );
      });
    }

    testWidgets('mouse cursor: the tap surface cursor enabled, forbidden '
        'disabled, and the arrow when it only shows its value', (tester) async {
      Future<SystemMouseCursor> cursor({
        bool disabled = false,
        ValueChanged<double>? onChanged = _ignore,
      }) async {
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              StratumHorizontalSlider(
                label: 'Volume',
                value: 50,
                disabled: disabled,
                onChanged: onChanged,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return cursorAt(tester, _rect(tester, _rail).center);
      }

      expect(await cursor(), enabledTapCursor);
      expect(await cursor(disabled: true), SystemMouseCursors.forbidden);
      expect(await cursor(onChanged: null), SystemMouseCursors.basic);
    });

    testWidgets('color-only meaning: a value shows by the handle and the fill, '
        'and disabled by its flag and cursor', (tester) async {
      final semantics = tester.ensureSemantics();
      Widget slider(double value, {bool disabled = false}) =>
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            highContrast: StratumHighContrastMode.on,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: HitOnlyRegion(
                child: Center(
                  child: StratumHorizontalSlider(
                    label: 'Volume',
                    value: value,
                    disabled: disabled,
                    onChanged: _ignore,
                  ),
                ),
              ),
            ),
          );

      await tester.pumpWidget(slider(20));
      final handle = _rect(tester, _endHandle);
      final fill = _rect(tester, _fill);
      await tester.pumpWidget(slider(80));
      await tester.pumpAndSettle();
      expect(_rect(tester, _endHandle).left, greaterThan(handle.left));
      expect(_rect(tester, _fill).width, greaterThan(fill.width));

      await tester.pumpWidget(slider(80, disabled: true));
      await tester.pumpAndSettle();
      expect(
        tester.semantics.find(find.byKey(_endHandle)).flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      expect(
        await cursorAt(tester, _rect(tester, _rail).center),
        SystemMouseCursors.forbidden,
      );
      semantics.dispose();
    });
  });
}
