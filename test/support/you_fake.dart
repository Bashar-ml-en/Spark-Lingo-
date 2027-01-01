import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spark_lingo/app/providers.dart';
import 'package:spark_lingo/data/services/learner_database.dart' show UnreadableProgress;

/// The learner's choices without a database.
class FakeYou extends YouNotifier {
  FakeYou({this.saves = true, this.broken = false, this.targetChosen = true});

  final bool saves;
  final bool broken;
  final bool targetChosen;

  @override
  Future<YouView> build() async =>
      broken
      ? throw const UnreadableProgress('broken')
      : YouView(weeklyTarget: 4, dailyNewLimit: 19, reduceMotion: false, targetChosen: targetChosen);

  Future<bool> _set(YouView v) async {
    if (saves) state = AsyncData(v);
    return saves;
  }

  @override
  Future<bool> setWeeklyTarget(int target) => _set(state.requireValue.copyWith(weeklyTarget: target, targetChosen: true));
  @override
  Future<bool> setDailyNewLimit(int limit) => _set(state.requireValue.copyWith(dailyNewLimit: limit));
  @override
  Future<bool> setReduceMotion(bool on) => _set(state.requireValue.copyWith(reduceMotion: on));

  /// What the backup steps do; a test sets them.
  Future<({FileSave result, int skipped})> Function() onSave = () async => (result: FileSave.saved, skipped: 0);
  Future<PickedBackup?> Function() onPick = () async => const PickedBackup(file: '{}', answers: 12);
  Future<void> Function() onRestore = () async {};
  var restored = 0;

  @override
  Future<({FileSave result, int skipped})> saveBackup() => onSave();
  @override
  Future<PickedBackup?> pickBackup() => onPick();
  @override
  Future<void> restoreBackup(PickedBackup picked) async {
    await onRestore();
    restored++;
  }
}
