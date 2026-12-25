import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_duration_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_horizontal_slider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_vertical_slider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// The sizes the design draws a slider in.
const sliderSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The name of a slider that the story gives none, as each must have one.
const sliderName = SampleText(th: 'ระดับเสียง', en: 'Volume');

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

/// The label of a horizontal slider.
final sliderLabels = <Preset<String>>[
  _sample(const SampleText(th: 'ระดับเสียง', en: 'Volume')),
  const Preset.none(),
  _sample(const SampleText(th: 'ราคา', en: 'Price')),
];

/// The helper text of a horizontal slider.
final sliderHelperTexts = <Preset<String>>[
  const Preset.none(),
  _sample(
    const SampleText(
      th: 'ปรับความดังของการแจ้งเตือน',
      en: 'Sets how loud notifications play.',
    ),
  ),
];

/// The text of the minimum end.
final sliderMinLabels = <Preset<String>>[
  Preset('0', (context) => '0'),
  const Preset.none(),
  Preset(r'$0', (context) => r'$0'),
];

/// The text of the maximum end.
final sliderMaxLabels = <Preset<String>>[
  Preset('100', (context) => '100'),
  const Preset.none(),
  Preset(r'$500', (context) => r'$500'),
];

/// The semantic label, `None` first, which leaves the label as the name.
final sliderSemanticLabels = <Preset<String>>[
  const Preset.none(),
  _sample(sliderName),
];

/// The start handle's word on a range.
final sliderMinimumNames = <Preset<String>>[
  const Preset.none(),
  _sample(const SampleText(th: 'ราคาต่ำสุด', en: 'Lowest price')),
];

/// The end handle's word on a range.
final sliderMaximumNames = <Preset<String>>[
  const Preset.none(),
  _sample(const SampleText(th: 'ราคาสูงสุด', en: 'Highest price')),
];

const _frequencies = [
  SampleText(th: 'ทุกวัน', en: 'Daily'),
  SampleText(th: 'ทุกสัปดาห์', en: 'Weekly'),
  SampleText(th: 'ทุกเดือน', en: 'Monthly'),
  SampleText(th: 'ไม่เคย', en: 'Never'),
];

/// The texts that take the place of the tick lines.
final sliderTickLabels = <Preset<List<String>>>[
  const Preset.none(),
  Preset(
    'Frequency words',
    (context) => [for (final word in _frequencies) word.of(context)],
  ),
  Preset('Numbers', (context) => const ['0', '25', '50', '75', '100']),
];

/// How a value reads in the tooltip and to a screen reader.
final sliderValueTexts = <Preset<String Function(double value)>>[
  const Preset.none(),
  Preset(
    'Percent',
    (context) =>
        (value) => '${value.round()}%',
  ),
  Preset(
    'Dollars',
    (context) =>
        (value) => '\$${value.round()}',
  ),
];

/// `None`, then words a screen reader reads in place of the value text.
final sliderSpokenTexts = <Preset<String Function(double value)>>[
  const Preset.none(),
  Preset('Minutes and seconds', (context) {
    final labels = builtInLabelsOf(context);
    return (value) =>
        mediaDurationWords(labels, Duration(seconds: value.round()));
  }),
];

/// `None`, then lengths in px for a track's long side.
final sliderLengthPresets = customSizePresets(const [120.0, 200.0, 320.0]);

/// `None`, then rail thicknesses in px.
final sliderThicknessPresets = customSizePresets(const [2.0, 6.0, 12.0]);

/// `None`, which leaves the step of the size, then two models built by
/// `copyWith` on the medium step.
final sliderMetricsPresets = <Preset<StratumSliderMetrics>>[
  const Preset.none(),
  Preset(
    'Large handles',
    (context) =>
        StratumSliderMetrics.of(WidgetSize.medium)
            .copyWith(handle: 24, rangeHandle: 14),
  ),
  Preset(
    'Thick rail',
    (context) =>
        StratumSliderMetrics.of(WidgetSize.medium)
            .copyWith(thickness: 12, railRadius: 6),
  ),
];

/// The instance styles of the two bare tracks.
final trackCustomStylePresets = <Preset<StratumTrackCustomStyle>>[
  const Preset.none(),
  Preset(
    'Positive colors',
    (context) => StratumTrackCustomStyle(
      fill: context.theme.color.icon.color.positive,
      handle: context.theme.color.icon.color.positive,
    ),
  ),
];

/// The instance styles of the horizontal slider.
final horizontalSliderCustomStylePresets =
    <Preset<StratumHorizontalSliderCustomStyle>>[
      const Preset.none(),
      Preset(
        'Positive colors',
        (context) => StratumHorizontalSliderCustomStyle(
          fill: context.theme.color.icon.color.positive,
          handle: context.theme.color.icon.color.positive,
          label: context.theme.color.text.color.positive,
          marks: context.theme.color.icon.color.positive,
        ),
      ),
    ];

/// The instance styles of the vertical slider.
final verticalSliderCustomStylePresets =
    <Preset<StratumVerticalSliderCustomStyle>>[
      const Preset.none(),
      Preset(
        'Positive colors',
        (context) => StratumVerticalSliderCustomStyle(
          fill: context.theme.color.icon.color.positive,
          handle: context.theme.color.icon.color.positive,
          boundaryLabel: context.theme.color.text.color.positive,
          marks: context.theme.color.icon.color.positive,
        ),
      ),
    ];

/// [step], or a key step, when a slider takes it; null for 0 or less and for
/// no finite number, on which a slider asserts.
double? heldSliderStep(double? step) =>
    step != null && step.isFinite && step > 0 ? step : null;

/// A scale a slider can draw, made from free number knobs that may hold any
/// number: a slider asserts on a scale with no room or a step of 0 or less.
final class SliderKnobScale {
  factory SliderKnobScale(double minimum, double maximum, double? step) {
    final kept = heldSliderStep(step);
    var min = minimum.isFinite ? minimum : 0.0;
    var max = _hasRoom(min, maximum) ? maximum : min + 100;
    // A huge minimum swallows the 100 added to it.
    if (!_hasRoom(min, max)) (min, max) = (0, 100);
    return SliderKnobScale._(min, max, kept);
  }

  const SliderKnobScale._(this.minimum, this.maximum, this.step);

  static bool _hasRoom(double min, double max) =>
      max > min && (max - min).isFinite;

  final double minimum;
  final double maximum;
  final double? step;

  /// [value] kept finite.
  double hold(double value) => value.isFinite ? value : minimum;

  /// [values] kept finite, with the start not above the end.
  RangeValues holdRange(RangeValues values) {
    final start = hold(values.start);
    final end = hold(values.end);
    return start > end ? RangeValues(end, start) : RangeValues(start, end);
  }
}

/// Keeps the values a slider shows, as an app does, and hands them to
/// [builder]; a changed [initial] replaces them. A one-value slider reads the
/// end.
class SliderHeld extends StatefulWidget {
  const SliderHeld({super.key, required this.initial, required this.builder});

  final RangeValues initial;
  final Widget Function(
    BuildContext context,
    RangeValues values,
    ValueChanged<RangeValues> hold,
  )
  builder;

  @override
  State<SliderHeld> createState() => _SliderHeldState();
}

class _SliderHeldState extends State<SliderHeld> {
  late RangeValues _values = widget.initial;

  @override
  void didUpdateWidget(SliderHeld oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initial != oldWidget.initial) _values = widget.initial;
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _values,
    (next) => setState(() => _values = next),
  );
}

/// One variant of a bare track set in the design, with its node id.
final class TrackVariant {
  const TrackVariant(
    this.id,
    this.size, {
    this.colored = true,
    this.disabled = false,
    this.range = false,
  });

  final String id;
  final WidgetSize size;
  final bool colored;
  final bool disabled;
  final bool range;

  /// The variant name the design gives it, then its node id.
  String get caption =>
      '🔘 colored=${colored ? 'True' : 'False'}, 📐 size=${_figma(size)}, '
      '🚦 state=${_state(disabled)}, 🔘 range=${range ? 'True' : 'False'} · $id';
}

/// One variant of a slider set in the design, with its node id; [position] is
/// null on the vertical set, which draws no boundary label choice.
final class SliderVariant {
  const SliderVariant(
    this.id,
    this.size, {
    this.disabled = false,
    this.position,
  });

  final String id;
  final WidgetSize size;
  final bool disabled;
  final StratumSliderMinMaxPosition? position;

  /// The variant name the design gives it, then its node id.
  String get caption {
    final side = switch (position) {
      null => '',
      StratumSliderMinMaxPosition.none => ', 📍 minMaxPosition=NONE',
      StratumSliderMinMaxPosition.top => ', 📍 minMaxPosition=TOP',
      StratumSliderMinMaxPosition.bottom => ', 📍 minMaxPosition=BOTTOM',
      StratumSliderMinMaxPosition.leftRight => ', 📍 minMaxPosition=LEFT_RIGHT',
    };
    return '📐 size=${_figma(size)}, 🚦 state=${_state(disabled)}$side · $id';
  }
}

/// A one-value slider that keeps the value the user picks, from [initial].
Widget heldSlider(
  double initial,
  Widget Function(
    BuildContext context,
    double value,
    ValueChanged<double> onChanged,
  )
  builder,
) => SliderHeld(
  initial: RangeValues(initial, initial),
  builder: (context, values, hold) =>
      builder(context, values.end, (next) => hold(RangeValues(next, next))),
);

/// The knob of a handle's value: a free number, as the scale is free too.
DoubleArg handleArg(String name, double value) => DoubleArg(value, name: name);

/// The tap and key that stand in for dragging a handle.
const railAlternative = GestureAlternative(
  gesture: SampleText(th: 'ลากปุ่มเลื่อน', en: 'Drag a handle'),
  alternative: SampleText(
    th: 'แตะราง หรือกดปุ่มลูกศร',
    en: 'Tap the rail, or press an arrow key',
  ),
);

/// Wider than the part of a handle that paints past its rail's box.
const _handleRoom = 12.0;

/// [child] with room around it for its handles, which paint past the box of a
/// bare rail and would be cut at the edge of a scrolling stage.
Widget withHandleRoom(Widget child) => ContainerLayout(
  style: const WidgetStyle(padding: EdgeInsets.all(_handleRoom)),
  child: child,
);

String _figma(WidgetSize size) => size.name.toUpperCase();

String _state(bool disabled) => disabled ? 'DISABLED' : 'NORMAL';
