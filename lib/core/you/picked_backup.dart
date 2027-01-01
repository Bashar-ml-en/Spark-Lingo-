/// A backup the learner chose, read and checked but not restored yet.
class PickedBackup {
  const PickedBackup({required this.file, required this.answers});

  final String file;

  /// How many answers it holds, for the question before restoring.
  final int answers;
}

/// The chosen file is not a backup this version can read.
class NotABackup implements Exception {
  const NotABackup(this.cause);
  final Object cause;
  @override
  String toString() => 'NotABackup: $cause';
}
