import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Registers the Atkinson Hyperlegible Next font license (OFL) in the
/// Flutter [LicenseRegistry] so it appears in AboutDialog / showLicensePage.
Future<void> registerAtkinsonLicense() async {
  final license = await rootBundle.loadString(
    'packages/design_system/fonts/OFL.txt',
  );
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Atkinson Hyperlegible Next'], license);
  });
}
