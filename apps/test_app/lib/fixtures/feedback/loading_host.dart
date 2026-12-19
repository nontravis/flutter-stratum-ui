import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// How long the timed run waits before it shows the widget, so a screen
/// reader turned on after the click is ready for the first announcement.
const loadingFixtureStartDelay = Duration(seconds: 10);

/// How long the timed run waits between its steps: negative, back to null,
/// then positive.
const loadingFixtureStepDelay = Duration(seconds: 4);

/// Label of the button that shows the widget.
const loadingFixtureStartLabel = 'Start work';

/// Label of the button that turns the outcome negative.
const loadingFixtureFailLabel = 'Fail work';

/// Label of the button that turns the outcome positive.
const loadingFixtureSucceedLabel = 'Succeed work';

/// Label of the button that returns the outcome to null.
const loadingFixtureRetryLabel = 'Retry work';

/// Label of the button that moves the value up one tick.
const loadingFixtureTickLabel = 'Advance value';

/// Label of the button that runs the whole sequence on timers.
const loadingFixtureSequenceLabel = 'Run sequence';

/// Builds the loading widget under test for the host's current outcome and
/// value.
typedef LoadingFixtureBuilder =
    Widget Function(
      BuildContext context,
      FeedbackState? feedbackState,
      double value,
    );

/// Host for a loading fixture: a page of buttons that show the widget and
/// drive its outcome and value, with English built-in labels only.
///
/// `Start work` shows the widget, `Fail work` and `Succeed work` turn its
/// outcome, `Retry work` returns it to null, and `Advance value` moves its
/// value one tick. `Run sequence` does the same on timers: it shows the
/// widget after [loadingFixtureStartDelay], then turns negative, back to null,
/// and positive, each [loadingFixtureStepDelay] apart; a screen reader that
/// swallows a touch needs it. A host with [hasOutcome] false shows only the
/// start and sequence buttons.
class LoadingFixtureHost extends StatefulWidget {
  const LoadingFixtureHost({
    required this.builder,
    this.hasOutcome = true,
    super.key,
  });

  /// Builds the widget under test.
  final LoadingFixtureBuilder builder;

  /// Whether the widget takes an outcome and a value.
  final bool hasOutcome;

  @override
  State<LoadingFixtureHost> createState() => _LoadingFixtureHostState();
}

class _LoadingFixtureHostState extends State<LoadingFixtureHost> {
  bool _shown = false;
  FeedbackState? _feedbackState;
  double _value = 0;
  final List<Timer> _timers = [];

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  void _show() => setState(() => _shown = true);

  void _setOutcome(FeedbackState? state) =>
      setState(() => _feedbackState = state);

  void _tick() => setState(() => _value = (_value + 0.1).clamp(0.0, 1.0));

  void _runSequence() {
    final steps = <FeedbackState?>[
      if (widget.hasOutcome) ...[
        FeedbackState.negative,
        null,
        FeedbackState.positive,
      ],
    ];
    _timers.add(Timer(loadingFixtureStartDelay, _show));
    for (var i = 0; i < steps.length; i++) {
      _timers.add(
        Timer(
          loadingFixtureStartDelay + loadingFixtureStepDelay * (i + 1),
          () => _setOutcome(steps[i]),
        ),
      );
    }
  }

  Widget _button(String label, VoidCallback onPressed) =>
      FilledButton(onPressed: onPressed, child: Text(label));

  @override
  Widget build(BuildContext context) {
    return ColumnLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      gap: 8,
      children: [
        _button(loadingFixtureStartLabel, _show),
        if (widget.hasOutcome) ...[
          _button(
            loadingFixtureFailLabel,
            () => _setOutcome(FeedbackState.negative),
          ),
          _button(
            loadingFixtureSucceedLabel,
            () => _setOutcome(FeedbackState.positive),
          ),
          _button(loadingFixtureRetryLabel, () => _setOutcome(null)),
          _button(loadingFixtureTickLabel, _tick),
        ],
        _button(loadingFixtureSequenceLabel, _runSequence),
        if (_shown) widget.builder(context, _feedbackState, _value),
      ],
    );
  }
}
