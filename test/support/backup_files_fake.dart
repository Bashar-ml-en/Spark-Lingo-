import 'dart:typed_data';

import 'package:spark_lingo/platform/backup_files.dart';

/// The phone's file screens, with one file in memory.
class FakeBackupFiles extends BackupFiles {
  FakeBackupFiles({this.file, this.result = FileSave.saved});

  Uint8List? file;
  String? name;
  FileSave result;

  @override
  Future<FileSave> save(String name, Uint8List bytes) async {
    if (result != FileSave.cancelled) {
      this.name = name;
      file = bytes;
    }
    return result;
  }

  @override
  Future<Uint8List?> open() async => file;
}
