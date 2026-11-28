import 'package:flutter/widgets.dart';

/// Which side of its row a `StratumTextSkeleton` bar sits on; the start and
/// end sides mirror in right-to-left text.
enum StratumTextSkeletonAlign {
  /// The start side of the row.
  start(AlignmentDirectional.centerStart),

  /// The middle of the row.
  center(AlignmentDirectional.center),

  /// The end side of the row.
  end(AlignmentDirectional.centerEnd);

  new(this.alignment);

  /// The alignment of the bar inside its row.
  final AlignmentDirectional alignment;
}
