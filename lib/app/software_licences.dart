import 'package:flutter/foundation.dart' show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;

/// Licence texts that no package brings along, by what they cover (spec 5.3, 11).
const softwareLicences = {
  'py-fsrs': 'lib/engine/fsrs/LICENSE-py-fsrs.txt',
  'Bitter': 'assets/fonts/OFL-Bitter.txt',
  'Golos Text': 'assets/fonts/OFL-GolosText.txt',
};

/// Adds them to the page that lists every package's licence.
void registerSoftwareLicences() => LicenseRegistry.addLicense(() async* {
  for (final MapEntry(key: name, value: file) in softwareLicences.entries) {
    yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(file));
  }
});
