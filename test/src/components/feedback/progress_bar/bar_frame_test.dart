import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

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
});

final List<(String, _BarBuilder)> _bars = [
  (
    'progress bar',
    (outcome, {successMessage, errorMessage, showErrorText = true}) =>
        StratumProgressBar(
          value: 0.3,
          label: _label,
          feedbackState: outcome,
          successMessage: successMessage,
          errorMessage: errorMessage,
          showErrorText: showErrorText,
        ),
  ),
  (
    'indeterminate progress bar',
    (outcome, {successMessage, errorMessage, showErrorText = true}) =>
        StratumIndeterminateProgressBar(
          label: _label,
          feedbackState: outcome,
          successMessage: successMessage,
          errorMessage: errorMessage,
          showErrorText: showErrorText,
        ),
  ),
  (
    'segmented bar',
    (outcome, {successMessage, errorMessage, showErrorText = true}) =>
        StratumSegmentedBar(
          completedCount: 2,
          label: _label,
          feedbackState: outcome,
          successMessage: successMessage,
          errorMessage: errorMessage,
          showErrorText: showErrorText,
        ),
  ),
  (
    'buffering bar',
    (outcome, {successMessage, errorMessage, showErrorText = true}) =>
        StratumBufferingBar(
          value: 0.3,
          label: _label,
          feedbackState: outcome,
          successMessage: successMessage,
          errorMessage: errorMessage,
          showErrorText: showErrorText,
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
  }
}
