/// Where a step stands in its flow; each status draws its own mark.
enum StratumStepStatus {
  /// Not reached yet.
  incomplete,

  /// The step the user is on.
  current,

  /// Done; the mark shows a check.
  completed,

  /// Cannot be reached; the mark is faded.
  disabled,
}
