enum RideStatus {
  requested,
  accepted,
  arrived,
  inProgress,
  completed,
  cancelled;

  /// The ride is still going on (not finished or cancelled).
  bool get isActive =>
      this != RideStatus.completed && this != RideStatus.cancelled;
}
