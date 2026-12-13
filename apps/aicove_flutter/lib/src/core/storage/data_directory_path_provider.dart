import 'dart:io';

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:path_provider_windows/path_provider_windows.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_windows/shared_preferences_windows.dart';

/// Points the app data locations at [root] for the rest of this process, so
/// the plugins that resolve their own files follow the custom data directory
/// instead of the user profile.
///
/// Everything else keeps resolving through the platform implementation: the
/// user's Documents folder stays the user's Documents folder.
void installDataDirectoryPathProviders(Directory root) {
  final current = PathProviderPlatform.instance;
  if (current is! DataDirectoryPathProvider) {
    PathProviderPlatform.instance = DataDirectoryPathProvider(root, current);
  }
  // shared_preferences resolves its file through its own concrete path
  // provider rather than through the platform interface above.
  final store = SharedPreferencesStorePlatform.instance;
  if (store is SharedPreferencesWindows) {
    // ignore: invalid_use_of_visible_for_testing_member
    store.pathProvider = DataDirectoryWindowsPathProvider(root);
  }
}

/// The application support directory is where the app keeps its own data, so
/// the custom data directory takes its place.
class DataDirectoryPathProvider extends PathProviderPlatform {
  DataDirectoryPathProvider(this.root, this._fallback);

  final Directory root;
  final PathProviderPlatform _fallback;

  @override
  Future<String?> getApplicationSupportPath() async => root.path;

  @override
  Future<String?> getApplicationDocumentsPath() =>
      _fallback.getApplicationDocumentsPath();

  @override
  Future<String?> getApplicationCachePath() =>
      _fallback.getApplicationCachePath();

  @override
  Future<String?> getTemporaryPath() => _fallback.getTemporaryPath();

  @override
  Future<String?> getLibraryPath() => _fallback.getLibraryPath();

  @override
  Future<String?> getExternalStoragePath() =>
      _fallback.getExternalStoragePath();

  @override
  Future<String?> getDownloadsPath() => _fallback.getDownloadsPath();
}

/// The same redirect for `shared_preferences`, which asks its own
/// [PathProviderWindows] instance where the support directory is.
class DataDirectoryWindowsPathProvider extends PathProviderWindows {
  DataDirectoryWindowsPathProvider(this.root);

  final Directory root;

  @override
  Future<String?> getApplicationSupportPath() async => root.path;
}
