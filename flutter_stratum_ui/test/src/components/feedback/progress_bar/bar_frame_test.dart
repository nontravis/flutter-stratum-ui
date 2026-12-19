import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _frame = Duration(milliseconds: 500);
const String _label = 'Uploading';
const FeedbackState? _none = null;
const FeedbackState _success = FeedbackState.positive;
const FeedbackState _error = FeedbackState.negative;

/// A bar of one of the four kinds that share the bar frame, in [outcome].
typedef _BarBuilder = Widget Function(
  FeedbackState? outcome, {
  String? successMessage,
  String? errorMessage,
  bool showErrorText,
  bool showLabel,
  double? customWidth,
  double? customHeight,
  String? helperText,
});

final List<(String, _BarBuilder)> _bars = [
  (
    'progress bar',
    (
      outcome, {
      successMessage,
      errorMessage,
      showErrorText = true,
      showLabel = false,
      customWidth,
      customHeight,
      helperText,
    }) => StratumProgressBar(
      value: 0.3,
      label: _label,
      feedbackState: outcome,
      successMessage: successMessage,
      errorMessage: errorMessage,
      showErrorText: showErrorText,
      showLabel: showLabel,
      customWidth: customWidth,
      customHeight: customHeight,
      helperText: helperText,
    ),
  ),
  (
    'indeterminate progress bar',
    (
      outcome, {
      successMessage,
      errorMessage,
      showErrorText = true,
      showLabel = false,
      customWidth,
      customHeight,
      helperText,
    }) => StratumIndeterminateProgressBar(
      label: _label,
      feedbackState: outcome,
      successMessage: successMessage,
      errorMessage: errorMessage,
      showErrorText: showErrorText,
      showLabel: showLabel,
      customWidth: customWidth,
      customHeight: customHeight,
      helperText: helperText,
    ),
  ),
  (
    'segmented bar',
    (
      outcome, {
      successMessage,
      errorMessage,
      showErrorText = true,
      showLabel = false,
      customWidth,
      customHeight,
      helperText,
    }) => StratumSegmentedBar(
      completedCount: 2,
      label: _label,
      feedbackState: outcome,
      successMessage: successMessage,
      errorMessage: errorMessage,
      showErrorText: showErrorText,
      showLabel: showLabel,
      customWidth: customWidth,
      customHeight: customHeight,
      helperText: helperText,
    ),
  ),
  (
    'buffering bar',
    (
      outcome, {
      successMessage,
      errorMessage,
      showErrorText = true,
      showLabel = false,
      customWidth,
      customHeight,
      helperText,
    }) => StratumBufferingBar(
      value: 0.3,
      label: _label,
      feedbackState: outcome,
      successMessage: successMessage,
      errorMessage: errorMessage,
      showErrorText: showErrorText,
      showLabel: showLabel,
      customWidth: customWidth,
      customHeight: customHeight,
      helperText: helperText,
    ),
  ),
];

/// [bar] under the package default theme set, in a 200 px column.
Widget _host(Widget bar, {bool offstage = false}) => TickerMode(
  enabled: !offstage,
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox(width: 200, child: bar)),
    ),
  ),
);

/// [bar] under the package default theme set, free to take its own width, at
/// [textScale].
Widget _openHost(Widget bar, {double textScale = 1.0}) =>
    StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Align(alignment: AlignmentDirectional.topStart, child: bar),
        ),
      ),
    );

/// A bar of one of the four kinds with every text prop of the frame free.
typedef _TextBarBuilder = Widget Function({
  String? label,
  bool showLabel,
  FeedbackState? outcome,
  bool showErrorText,
  bool showSuccessText,
});

final List<(String, _TextBarBuilder)> _textBars = [
  (
    'progress bar',
    ({
      label,
      showLabel = false,
      outcome,
      showErrorText = true,
      showSuccessText = true,
    }) => StratumProgressBar(
      value: 0.3,
      label: label,
      showLabel: showLabel,
      feedbackState: outcome,
      showErrorText: showErrorText,
      showSuccessText: showSuccessText,
    ),
  ),
  (
    'indeterminate progress bar',
    ({
      label,
      showLabel = false,
      outcome,
      showErrorText = true,
      showSuccessText = true,
    }) => StratumIndeterminateProgressBar(
      label: label,
      showLabel: showLabel,
      feedbackState: outcome,
      showErrorText: showErrorText,
      showSuccessText: showSuccessText,
    ),
  ),
  (
    'segmented bar',
    ({
      label,
      showLabel = false,
      outcome,
      showErrorText = true,
      showSuccessText = true,
    }) => StratumSegmentedBar(
      completedCount: 2,
      label: label,
      showLabel: showLabel,
      feedbackState: outcome,
      showErrorText: showErrorText,
      showSuccessText: showSuccessText,
    ),
  ),
  (
    'buffering bar',
    ({
      label,
      showLabel = false,
      outcome,
      showErrorText = true,
      showSuccessText = true,
    }) => StratumBufferingBar(
      value: 0.3,
      label: label,
      showLabel: showLabel,
      feedbackState: outcome,
      showErrorText: showErrorText,
      showSuccessText: showSuccessText,
    ),
  ),
];

/// [bar] under the default theme set in [locale], at [textScale].
Widget _localizedHost(
  Widget bar, {
  required Locale locale,
  double textScale = 1.0,
  double width = 200,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Center(
          child: SizedBox(width: width, child: bar),
        ),
      ),
    ),
  ),
);

void main() {
  for (final (name, build) in _textBars) {
    group('the $name label and outcome text', () {
      testWidgets('hides the label text while the node still reads it', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(build(label: _label, showLabel: false)));
        expect(find.text(_label), findsNothing);
        expect(find.bySemanticsLabel(RegExp(_label)), findsOneWidget);
        handle.dispose();
      });

      testWidgets('shows the built-in loading label above the bar, in English '
          'and Thai', (tester) async {
        for (final (locale, text) in [
          (const Locale('en'), 'Loading'),
          (const Locale('th'), 'กำลังโหลด'),
        ]) {
          await tester.pumpWidget(
            _localizedHost(build(showLabel: true), locale: locale),
          );
          expect(find.text(text), findsOneWidget);
        }
      });

      testWidgets('lays out a shown Thai built-in label at a 200% text scale '
          'in a narrow bar', (tester) async {
        await tester.pumpWidget(
          _localizedHost(
            build(showLabel: true),
            locale: const Locale('th'),
            textScale: 2.0,
            width: 80,
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('lays out a Thai built-in outcome text at a 200% text scale '
          'in a narrow bar', (tester) async {
        for (final outcome in [_error, _success]) {
          await tester.pumpWidget(
            _localizedHost(
              build(outcome: outcome),
              locale: const Locale('th'),
              textScale: 2.0,
              width: 80,
            ),
          );
          expect(tester.takeException(), isNull);
        }
      });

      testWidgets('shows the built-in failed and done label under the bar '
          'when no message is given', (tester) async {
        for (final (outcome, text) in [
          (_error, 'Failed'),
          (_success, 'Done'),
        ]) {
          await tester.pumpWidget(
            _localizedHost(build(outcome: outcome), locale: const Locale('en')),
          );
          expect(find.text(text), findsOneWidget);
        }
      });

      testWidgets('shows the glyph alone when the outcome text is hidden', (
        tester,
      ) async {
        await tester.pumpWidget(
          _localizedHost(
            build(outcome: _error, showErrorText: false),
            locale: const Locale('en'),
          ),
        );
        expect(find.text('Failed'), findsNothing);
        expect(find.byType(Icon), findsOneWidget);
        await tester.pumpWidget(
          _localizedHost(
            build(outcome: _success, showSuccessText: false),
            locale: const Locale('en'),
          ),
        );
        expect(find.text('Done'), findsNothing);
        expect(find.byType(Icon), findsOneWidget);
      });

      testWidgets('announces the same outcome text shown or hidden', (
        tester,
      ) async {
        final announced = announceRecorder(tester);
        for (final showText in [true, false]) {
          for (final outcome in [_none, _error]) {
            await tester.pumpWidget(
              _localizedHost(
                build(outcome: outcome, showErrorText: showText),
                locale: const Locale('en'),
              ),
            );
            await tester.pump(_frame);
          }
        }
        expect(announced, ['Loading', 'Failed', 'Loading', 'Failed']);
      });
    });
  }

  for (final (name, build) in _bars) {
    group('the $name announcement', () {
      testWidgets('announces nothing when it leaves before its first frame '
          'ends', (tester) async {
        final announced = announceRecorder(tester);
        // Registered before the bar's own callback, so it runs first and
        // unmounts the bar.
        tester.binding.addPostFrameCallback((_) {
          tester.binding.attachRootWidget(
            tester.binding.wrapWithDefaultView(const SizedBox.shrink()),
          );
          tester.binding.drawFrame();
        });
        await tester.pumpWidget(_host(build(_none)));
        await tester.pump();
        expect(announced, isEmpty);
        expect(tester.takeException(), isNull);
      });

      testWidgets('announces three outcome changes in a row once each', (
        tester,
      ) async {
        final announced = announceRecorder(tester);
        Future<void> show(FeedbackState? outcome) async {
          await tester.pumpWidget(
            _host(
              build(
                outcome,
                successMessage: 'Uploaded',
                errorMessage: 'Upload failed',
              ),
            ),
          );
          await tester.pump(_frame);
        }

        await show(_none);
        await show(_error);
        await show(_success);
        await show(_error);
        expect(announced, [
          _label,
          'Upload failed',
          'Uploaded',
          'Upload failed',
        ]);
      });

      testWidgets('announces the error message even when its text is hidden', (
        tester,
      ) async {
        final announced = announceRecorder(tester);
        Widget host(FeedbackState? outcome) => _host(
          build(outcome, errorMessage: 'Upload failed', showErrorText: false),
        );
        await tester.pumpWidget(host(_none));
        await tester.pump();
        await tester.pumpWidget(host(_error));
        await tester.pump(_frame);
        expect(announced, [_label, 'Upload failed']);
        expect(find.text('Upload failed'), findsNothing);
      });

      testWidgets('announces the loading start again when the feedback state '
          'returns to null, and nothing when it stays the same', (
        tester,
      ) async {
        final announced = announceRecorder(tester);
        await tester.pumpWidget(_host(build(_none)));
        await tester.pump();
        await tester.pumpWidget(_host(build(_success)));
        await tester.pump();
        await tester.pumpWidget(_host(build(_success, successMessage: 'Up')));
        await tester.pumpWidget(_host(build(_none)));
        await tester.pump(_frame);
        await tester.pumpWidget(_host(build(_error)));
        await tester.pump();
        await tester.pumpWidget(_host(build(_none)));
        await tester.pump(_frame);
        expect(announced, [_label, 'Done', _label, 'Failed', _label]);
      });

      testWidgets('announces nothing for an outcome while its subtree is '
          'offstage', (tester) async {
        final announced = announceRecorder(tester);
        await tester.pumpWidget(_host(build(_none), offstage: true));
        await tester.pump();
        await tester.pumpWidget(_host(build(_error), offstage: true));
        await tester.pump(_frame);
        expect(announced, isEmpty);
      });
    });

    group('the $name custom thickness', () {
      // The track, which a segmented bar draws as its first segment.
      final track = find
          .descendant(
            of: find.byType(BarFrame),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is ContainerLayout &&
                  widget.style?.borderRadius != null,
            ),
          )
          .first;

      final light = defaultThemeSet.light;
      double thickness(WidgetSize step) =>
          StratumProgressBarMetrics.of(step).thickness;
      double radius(WidgetSize step) => switch (step) {
        WidgetSize.small => 0,
        WidgetSize.medium => 6,
        _ => 8,
      };
      // A thickness half way between two steps takes the lower step's
      // radius; one under the smallest step takes the smallest step's.
      final rows = <(String, double, WidgetSize)>[
        (
          'between two steps',
          (thickness(WidgetSize.medium) + thickness(WidgetSize.large)) / 2,
          WidgetSize.medium,
        ),
        (
          'below the smallest step',
          thickness(WidgetSize.small) / 2,
          WidgetSize.small,
        ),
      ];
      for (final (place, custom, step) in rows) {
        testWidgets('draws a track as thick as a custom size $place, with '
            'the corner radius of the ${step.name} step', (tester) async {
          await tester.pumpWidget(_host(build(_none, customHeight: custom)));
          expect(tester.getSize(track).height, custom);
          expect(
            tester.widget<ContainerLayout>(track).style?.borderRadius,
            BorderRadius.circular(radius(step)),
          );
        });
      }

      for (final MapEntry(key: step, value: token) in {
        WidgetSize.medium: 'xs',
        WidgetSize.large: 'sm',
      }.entries) {
        testWidgets("the ${step.name} track takes the theme's radius.$token "
            'token', (tester) async {
          final themed = StratumThemeSet(
            light: light.copyWith(
              radius: {
                ...light.radius,
                token: const StratumByWindowSize.all(StratumDimension.fixed(3)),
              },
            ),
          );
          await tester.pumpWidget(
            StratumThemeApplication(
              themes: themed,
              themeMode: ThemeMode.light,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Center(
                  child: SizedBox(
                    width: 200,
                    child: build(_none, customHeight: thickness(step)),
                  ),
                ),
              ),
            ),
          );
          expect(
            tester.widget<ContainerLayout>(track).style?.borderRadius,
            BorderRadius.circular(3),
          );
        });
      }

      testWidgets('text scale: at twice the text size with a label and '
          'helper text shown, keeps the custom thickness and overflows '
          'nothing', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _host(
              build(
                _none,
                showLabel: true,
                customHeight: 16,
                helperText: 'Almost',
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(track).height, 16);
        expect(find.text(_label), findsOneWidget);
        expect(find.text('Almost'), findsOneWidget);
      });
    });

    group('the $name custom width', () {
      final frame = find.byType(BarFrame);
      Finder track(WidgetTester tester) =>
          find.byWidget(tester.widget<BarFrame>(frame).bar);

      for (final custom in [120.0, 300.0]) {
        testWidgets('draws the track and the bar $custom px long when '
            'customWidth is $custom, with the thickness of the size step', (
          tester,
        ) async {
          await tester.pumpWidget(_openHost(build(_none)));
          final thickness = tester.getSize(track(tester)).height;
          await tester.pumpWidget(_openHost(build(_none, customWidth: custom)));
          expect(tester.takeException(), isNull);
          expect(tester.getSize(frame).width, custom);
          expect(tester.getSize(track(tester)).width, custom);
          expect(tester.getSize(track(tester)).height, thickness);
        });
      }

      testWidgets('text scale: at twice the text size with a label and '
          'helper text shown at a narrow customWidth, wraps the text inside '
          'the width and overflows nothing', (tester) async {
        await tester.pumpWidget(
          _openHost(
            build(
              _error,
              showLabel: true,
              customWidth: 80,
              helperText: 'Almost there, keep waiting',
            ),
            textScale: 2,
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(frame).width, 80);
        final text = find.text('Almost there, keep waiting');
        expect(tester.getSize(text).width, lessThanOrEqualTo(80));
        expect(tester.getSize(find.text(_label)).width, lessThanOrEqualTo(80));
      });
    });
  }
}
