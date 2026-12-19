import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Path of the font license in the asset bundle.
const fontLicenseAsset = 'packages/design_system/fonts/OFL.txt';

bool _registered = false;

/// Adds the SIL Open Font License of Atkinson Hyperlegible Next to the
/// [LicenseRegistry], so it shows on the licenses page. Call it once in
/// `main`; extra calls do nothing. The text is read only when the licenses
/// are listed.
void registerDesignSystemLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Atkinson Hyperlegible Next',
    ], await rootBundle.loadString(fontLicenseAsset));
  });
}
