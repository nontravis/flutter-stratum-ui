// ignore_for_file: implementation_imports
import 'package:flutter_stratum_ui/src/src.dart';

const _windowWidth = 1920.0;
const _skeletonRows = 8;

/// S8: every running Loading indicator at once at a 1920 px width: each
/// bar at small, medium, and large, plain and colored, and a column of
/// skeleton shapes on the shared shimmer, so every traced frame animates.
class LoadingIndicators extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return OverflowBox(
      alignment: Alignment.topLeft,
      minWidth: _windowWidth,
      maxWidth: _windowWidth,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            for (final size in const [
              WidgetSize.small,
              WidgetSize.medium,
              WidgetSize.large,
            ])
              for (final colored in const [false, true]) ...[
                StratumBufferingBar(size: size, colored: colored),
                StratumBufferingBar(size: size, colored: colored, value: 0.6),
                StratumIndeterminateProgressBar(size: size, colored: colored),
              ],
            const StratumSpinnerIndeterminate(),
            StratumSkeleton(
              child: Column(
                children: [
                  for (var row = 0; row < _skeletonRows; row++)
                    const Row(
                      children: [
                        StratumOvalSkeleton(dimension: 24),
                        Expanded(
                          child: StratumTextSkeleton(
                            length: StratumTextSkeletonLength.half,
                          ),
                        ),
                        StratumSquareSkeleton(dimension: 24),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
