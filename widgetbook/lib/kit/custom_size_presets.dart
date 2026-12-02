import 'preset.dart';

/// `None`, which leaves the component at its `size` step, then each of
/// [sizes] in px.
List<Preset<double>> customSizePresets(List<double> sizes) => [
  const Preset.none(),
  for (final size in sizes) Preset('${size.round()}', (context) => size),
];
