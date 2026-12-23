// Phones and desktop: a file in the app's support folder. Android's backup
// rules leave it out (android/app/src/main/res/xml/).
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'error_log.dart';

Future<void> appendError(String entry, {String? directory}) async {
  final file = File('${directory ?? (await getApplicationSupportDirectory()).path}/$errorLogName');
  final before = await file.exists() ? await file.readAsString() : '';
  await file.writeAsString(cappedLog(before + entry), flush: true);
}
