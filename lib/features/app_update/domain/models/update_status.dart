/// Result of the minimum version check (#145).
sealed class UpdateStatus {
  const UpdateStatus();
}

/// The running version is supported, or the check could not run.
class UpdateNotRequired extends UpdateStatus {
  const UpdateNotRequired();
}

/// The running version is no longer supported: the app is blocked.
class UpdateRequired extends UpdateStatus {
  const UpdateRequired({this.storeUrl});

  /// Where to send the user; null when no store page is known.
  final String? storeUrl;
}
