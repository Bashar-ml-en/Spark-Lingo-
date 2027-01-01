// The learner's answers must not stay behind in the app's temporary folder.
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/platform/backup_files.dart';

base class _File extends PlatformFile {
  _File(this.size, {this.broken = false});

  final int size;
  final bool broken;
  @override
  String get name => 'backup.json';
  @override
  Uri get uri => Uri.parse('content://backup');
  @override
  get xFile => throw UnimplementedError();
  @override
  int? lengthSync() => size;
  @override
  Future<int?> length() async => size;
  @override
  Future<Uint8List> readAsBytes() async => broken ? throw StateError('gone') : Uint8List.fromList([1, 2]);
  @override
  Stream<Uint8List> readAsByteStream() => throw UnimplementedError();
}

class _Picker extends FilePickerPlatform {
  _Picker({this.file, this.saved});

  final PlatformFile? file;
  final Uri? saved;
  var cleared = 0;

  @override
  Future<void> clearTemporaryFiles() async => cleared++;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => file;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => saved;
}

void main() {
  Future<_Picker> use(_Picker p) async => FilePickerPlatform.instance = p;
  const files = BackupFiles();

  test('the temporary copy is cleared, also when reading fails', () async {
    final good = await use(_Picker(file: _File(2)));
    expect(await files.open(), [1, 2]);
    expect(good.cleared, 1);
    final bad = await use(_Picker(file: _File(2, broken: true)));
    await expectLater(files.open(), throwsStateError);
    expect(bad.cleared, 1);
  });

  test('a huge file is refused without reading it', () async {
    await use(_Picker(file: _File(BackupFiles.maxBytes + 1, broken: true)));
    await expectLater(files.open(), throwsFormatException);
  });

  test('cancelling is not saving', () async {
    await use(_Picker());
    expect(await files.open(), isNull);
    expect(await files.save('a.json', Uint8List(0)), FileSave.cancelled);
    await use(_Picker(saved: Uri.parse('content://a')));
    expect(await files.save('a.json', Uint8List(0)), FileSave.saved);
  });
}
