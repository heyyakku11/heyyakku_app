enum PollStatus {
  inactive(0),
  active(1),

  /// Made but not shared yet (`created` or `draft` on the server).
  draft(2);

  const PollStatus(this.value);

  final int value;

  bool get isActive => this == PollStatus.active;
  bool get isDraft => this == PollStatus.draft;

  static PollStatus fromValue(int value) {
    return PollStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => PollStatus.inactive,
    );
  }
}
