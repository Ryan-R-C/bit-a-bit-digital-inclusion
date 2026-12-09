import 'package:sembast/sembast.dart';

/// Records of the app database (sembast; IndexedDB on the web). Small
/// data only: module files go to a `BlobStore`.
final appStore = StoreRef<String, Object?>('app');

/// Keys of [appStore].
abstract final class AppKeys {
  static const progress = 'progress';
  static const syncPending = 'syncPending';
  static const catalog = 'catalog';
  static const rules = 'rules';
  static const installedModules = 'installedModules';
}
