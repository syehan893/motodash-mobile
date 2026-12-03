enum JobStatus {
  waiting,
  washing,
  drying,
  ready,
  completed,
  cancelled;

  static JobStatus fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'WAITING':
        return JobStatus.waiting;
      case 'WASHING':
        return JobStatus.washing;
      case 'DRYING':
        return JobStatus.drying;
      case 'READY':
        return JobStatus.ready;
      case 'COMPLETED':
        return JobStatus.completed;
      case 'CANCELLED':
      case 'CANCELED':
        return JobStatus.cancelled;
      default:
        throw FormatException('Unknown job status: $value');
    }
  }

  String get apiValue => switch (this) {
        JobStatus.waiting => 'WAITING',
        JobStatus.washing => 'WASHING',
        JobStatus.drying => 'DRYING',
        JobStatus.ready => 'READY',
        JobStatus.completed => 'COMPLETED',
        JobStatus.cancelled => 'CANCELLED',
      };

  String get label => switch (this) {
        JobStatus.waiting => 'Waiting',
        JobStatus.washing => 'Washing',
        JobStatus.drying => 'Drying',
        JobStatus.ready => 'Ready',
        JobStatus.completed => 'Completed',
        JobStatus.cancelled => 'Cancelled',
      };

  /// Forward-only active pipeline (excludes cancelled/completed).
  static const activePipeline = <JobStatus>[
    JobStatus.waiting,
    JobStatus.washing,
    JobStatus.drying,
    JobStatus.ready,
  ];

  bool get isTerminal =>
      this == JobStatus.completed || this == JobStatus.cancelled;

  bool get isActiveQueue =>
      this == JobStatus.waiting ||
      this == JobStatus.washing ||
      this == JobStatus.drying ||
      this == JobStatus.ready;

  JobStatus? get next {
    final i = activePipeline.indexOf(this);
    if (i < 0 || i >= activePipeline.length - 1) return null;
    return activePipeline[i + 1];
  }

  bool canTransitionTo(JobStatus next) {
    if (isTerminal) return false;
    if (next == JobStatus.cancelled) return !isTerminal;
    final from = activePipeline.indexOf(this);
    final to = activePipeline.indexOf(next);
    return from >= 0 && to == from + 1;
  }
}
