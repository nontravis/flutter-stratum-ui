import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// The `feedbackState` knob of a loading component: none, negative, or
/// positive, the three looks it supports.
NullableEnumArg<FeedbackState> loadingFeedbackKnob() =>
    NullableEnumArg<FeedbackState>(
      null,
      name: 'feedbackState',
      values: const [FeedbackState.negative, FeedbackState.positive],
    );
