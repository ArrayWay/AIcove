import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_logger.dart';
import '../media/media_index.dart';
import 'data_directory_path_provider.dart';

/// Root directory for the app's own data (database, logs, wallpapers, ...).
///
/// A desktop install keeps everything in `data` next to the executable, so the
/// whole thing can be copied or moved and nothing large lands in the user
/// profile. [DataDirectoryConfig] moves it somewhere else when the user asks
/// for that. Mobile apps keep their sandboxed documents directory; the
/// unsandboxed macOS app (ADR0106) and any install whose executable folder
/// cannot be written keep using the per-user application support directory.
/// Files the user exports on purpose still go to Documents; they are not
/// resolved through here.
Future<Directory> appDataDirectory() async {
  final resolved = AppDataMigration._resolvedDirectory;
  if (resolved != null) return resolved;
  final legacy = AppDataMigration._legacyDirectory;
  if (legacy != null) return legacy;
  if (!AppDataMigration.usesSupportDirectory) {
    return getApplicationDocumentsDirectory();
  }
  return getApplicationSupportDirectory();
}

/// Moves data that older builds wrote elsewhere to [appDataDirectory], and
/// rewrites stored absolute paths that point at it:
/// - Windows/Linux builds wrote into Documents;
/// - sandboxed macOS builds wrote into their container, both its Documents
///   and its application support directory (preferences are copied natively
///   in `MainFlutterWindow.swift` before Flutter starts).
///
/// Runs once per launch before anything touches app data. Moving is skipped
/// when nothing is left in the old place; path rewriting runs until it
/// succeeded once (marker in preferences and in the database).
class AppDataMigration {
  AppDataMigration._();

  /// Entries older builds created directly under Documents.
  static const databaseFiles = [
    'aicove.db',
    'aicove.db-wal',
    'aicove.db-shm',
    'aicove.db-journal',
  ];
  static const directories = [
    'aicove',
    'blurred_backgrounds',
    'chat_message_list_cache',
    'contact_edit_snapshots',
    'generated_images',
    'imported_files',
    'log_history',
    'logs',
    'voice_presets',
    'voices',
    'wallpapers',
  ];

  /// Bumped when the data moved out of the application support directory:
  /// installs that already rewrote for the Documents move run this one too.
  static const databaseMarker = 'data_dir_paths_v2';
  static const preferencesMarker = 'aicove.storage.$databaseMarker';

  @visibleForTesting
  static bool? debugUsesSupportDirectory;

  /// A sandboxed process always has this variable; the unsandboxed one never.
  static bool get _unsandboxedMac =>
      Platform.isMacOS &&
      !Platform.environment.containsKey('APP_SANDBOX_CONTAINER_ID');

  static bool get usesSupportDirectory =>
      debugUsesSupportDirectory ??
      (Platform.isWindows || Platform.isLinux || _unsandboxedMac);

  static Directory? _resolvedDirectory;
  static Directory? _legacyDirectory;
  static PathRewrites? _rewrites;

  /// The application support directory as it was before this launch redirected
  /// the path providers. `storage.json` stays there, so it must be read from
  /// there too, even after the redirect.
  static Directory? _configDirectory;

  /// Where this launch keeps its data; null on mobile and before [run] or
  /// [attach] resolved it.
  static Directory? get resolvedDirectory => _resolvedDirectory;

  /// The data directory setting, or null where the app has no such file
  /// (mobile).
  static Future<DataDirectoryConfig?> dataDirectoryConfig() async {
    final support = _configDirectory ?? await _platformSupportDirectory();
    if (support == null) return null;
    return DataDirectoryConfig(
      File(p.join(support.path, DataDirectoryConfig.fileName)),
    );
  }

  /// The application support directory as the platform reports it, before any
  /// redirect of this launch.
  static Future<Directory?> _platformSupportDirectory() =>
      _asDirectory(PathProviderPlatform.instance.getApplicationSupportPath);

  /// `data` next to the executable: where a desktop install keeps its data
  /// unless the user picked another folder.
  static Directory? portableDataDirectory([String? executable]) {
    final directory = _executableDirectory(executable);
    return directory == null ? null : Directory(p.join(directory.path, 'data'));
  }

  /// The folder the running executable lives in, or null when writing next to
  /// it makes no sense: on mobile, and under `flutter test` (the tester binary
  /// sits in the Flutter SDK cache).
  static Directory? _executableDirectory([String? executable]) {
    if (!usesSupportDirectory) return null;
    final exe = executable ?? Platform.resolvedExecutable;
    final name = p.basenameWithoutExtension(exe).toLowerCase();
    if (name == 'flutter_tester' || name == 'dart') return null;
    final directory = p.dirname(exe);
    if (directory.isEmpty) return null;
    return Directory(directory);
  }

  /// The directory this launch uses: the folder picked in settings, otherwise
  /// `data` next to the executable, otherwise [fallback] for installs whose
  /// executable folder cannot be written (a per-machine install under Program
  /// Files, for example).
  @visibleForTesting
  static Future<Directory> resolveTargetDirectory(
    Directory fallback, {
    String? picked,
  }) async {
    if (picked != null) {
      final directory = Directory(picked);
      if (await _isWritable(directory)) return directory;
      AppLogger.warning('AppDataMigration', '自定义数据目录不可用，改用默认位置：$picked');
    }
    final portable = portableDataDirectory();
    if (portable != null && await _isWritable(portable)) return portable;
    return fallback;
  }

  static Future<bool> _isWritable(Directory directory) async {
    try {
      await directory.create(recursive: true);
      final probe = File(p.join(directory.path, '.aicove_write_probe'));
      await probe.writeAsString('', flush: true);
      await probe.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Moves data that builds without a custom data directory wrote elsewhere to
  /// the resolved directory, and rewrites stored absolute paths that point at
  /// it:
  /// - Windows/Linux builds wrote into Documents, then into the application
  ///   support directory;
  /// - sandboxed macOS builds wrote into their container, both its Documents
  ///   and its application support directory (preferences are copied natively
  ///   in `MainFlutterWindow.swift` before Flutter starts).
  ///
  /// Runs once per launch before anything touches app data. Moving is skipped
  /// when nothing is left in the old place; path rewriting runs until it
  /// succeeded once (marker in preferences and in the database).
  static Future<void> run() async {
    if (!usesSupportDirectory) return;
    Directory? lockedAt;
    try {
      // Read the platform locations before redirecting: they are where builds
      // that did not know about a custom directory wrote.
      final platform = PathProviderPlatform.instance;
      final support = await _asDirectory(platform.getApplicationSupportPath);
      final documents = await _asDirectory(
        platform.getApplicationDocumentsPath,
      );
      _configDirectory = support;
      final config = await dataDirectoryConfig();
      final settings = await config?.load() ?? const DataDirectorySettings();
      final target = await resolveTargetDirectory(
        support ?? await getApplicationSupportDirectory(),
        picked: settings.target,
      );
      _resolvedDirectory = target;
      await target.create(recursive: true);

      // The folder a change of the data directory moved away from is an
      // ordinary source again: everything under it is this app's data.
      final previous = settings.previous;
      final sources = <(Directory, bool)>[
        if (previous != null) (Directory(previous), true),
        if (support != null) (support, true),
        if (_unsandboxedMac) ..._sandboxContainerSources(support ?? target),
        if (!_unsandboxedMac && documents != null) (documents, false),
      ];

      // A named source only gave up the entries older builds created there;
      // a whole source belongs to the app and moves as it is.
      final named = <String, String>{};
      final whole = <(String, String)>[];
      final seen = <String>{};
      for (final (source, everyEntry) in sources) {
        if (p.equals(source.path, target.path)) continue;
        if (!seen.add(p.canonicalize(source.path))) continue;
        if (!await source.exists()) continue;
        final moved = everyEntry
            ? await _moveEveryEntry(source, target)
            : await moveEntries(source, target);
        if (!moved) {
          lockedAt = source;
          break;
        }
        if (everyEntry) {
          whole.add((source.path, target.path));
        } else {
          named[source.path] = target.path;
        }
      }
      if (lockedAt != null) {
        // The old database is still open somewhere: stay there this launch.
        _resolvedDirectory = null;
        _legacyDirectory = lockedAt;
        _rewrites = null;
        return;
      }

      installDataDirectoryPathProviders(target);
      if (named.isNotEmpty || whole.isNotEmpty) {
        final rewrites = PathRewrites.named(
          named,
          whole: whole,
          marker: previous == null ? databaseMarker : settings.marker,
        );
        _rewrites = rewrites;
        // Each store keeps its own marker: installs that migrated before the
        // media index was covered still get it rewritten once.
        await rewriteMediaIndex(target, rewrites);
        await rewritePreferences(
          await SharedPreferences.getInstance(),
          rewrites,
        );
      }
      if (previous != null) await config?.clearPending();
    } catch (error) {
      AppLogger.error('AppDataMigration', '数据目录迁移失败：$error');
      // Fall back to the platform location only while the data is not there.
      final resolved = _resolvedDirectory;
      final atTarget =
          resolved != null &&
          await File(p.join(resolved.path, databaseFiles.first)).exists();
      if (!atTarget) {
        _resolvedDirectory = null;
        _rewrites = null;
      }
      if (lockedAt != null) _legacyDirectory = lockedAt;
    }
  }

  /// Resolves and redirects the data locations without moving anything.
  /// Secondary engines (the desktop call window) use it so they never race the
  /// main engine's migration.
  static Future<void> attach() async {
    if (!usesSupportDirectory) return;
    try {
      final support = await _platformSupportDirectory();
      _configDirectory = support;
      final settings =
          await (await dataDirectoryConfig())?.load() ??
          const DataDirectorySettings();
      final target = await resolveTargetDirectory(
        support ?? await getApplicationSupportDirectory(),
        picked: settings.target,
      );
      _resolvedDirectory = target;
      await target.create(recursive: true);
      installDataDirectoryPathProviders(target);
    } catch (error) {
      AppLogger.error('AppDataMigration', '数据目录定位失败：$error');
    }
  }

  static Future<Directory?> _asDirectory(
    Future<String?> Function() read,
  ) async {
    try {
      final path = await read();
      return path == null || path.isEmpty ? null : Directory(path);
    } catch (_) {
      return null;
    }
  }

  /// The container a sandboxed build wrote to before ADR0106, addressed
  /// through the current support directory's name (the bundle id).
  static List<(Directory, bool)> _sandboxContainerSources(Directory support) {
    final home = Platform.environment['HOME'];
    if (home == null) return const [];
    final container = MacContainer(home, p.basename(support.path));
    return [(container.support, true), (container.documents, false)];
  }

  /// Moves every entry of [from] into [to]. Everything under [from] belongs to
  /// the app, so no entry has to be singled out. The database goes first, so a
  /// database another process still holds fails the move before anything else
  /// is touched.
  static Future<bool> _moveEveryEntry(Directory from, Directory to) async {
    if (!await _moveDatabase(from, to)) return false;
    await moveSupport(from, to);
    return true;
  }

  @visibleForTesting
  static void debugReset() {
    _resolvedDirectory = null;
    _legacyDirectory = null;
    _rewrites = null;
    _configDirectory = null;
  }

  /// Moves every entry of the sandboxed app's support directory; it holds
  /// nothing but this app's data. Best-effort per entry, like [moveEntries].
  static Future<void> moveSupport(Directory from, Directory to) async {
    if (!await from.exists()) return;
    await to.create(recursive: true);
    await for (final entry in from.list(followLinks: false)) {
      final name = p.basename(entry.path);
      // The data directory setting itself stays where it is: it is how the app
      // finds the data that moved.
      if (name == DataDirectoryConfig.fileName) continue;
      try {
        if (entry is Directory) {
          await _moveDirectory(entry, Directory(p.join(to.path, name)));
        } else if (entry is File &&
            !await File(p.join(to.path, name)).exists()) {
          await _moveFile(entry, File(p.join(to.path, name)));
        }
      } catch (error) {
        AppLogger.warning('AppDataMigration', '迁移 $name 未完成，下次启动重试：$error');
      }
    }
    if (await from.list().isEmpty) await from.delete();
  }

  /// Moves the database first, as one unit. Returns false when the database
  /// could not be moved; the caller then keeps using [from] for this launch
  /// and nothing else has been touched. Other entries are moved best-effort.
  static Future<bool> moveEntries(Directory from, Directory to) async {
    await to.create(recursive: true);
    if (!await _moveDatabase(from, to)) return false;
    for (final name in directories) {
      final source = Directory(p.join(from.path, name));
      if (!await source.exists()) continue;
      try {
        await _moveDirectory(source, Directory(p.join(to.path, name)));
      } catch (error) {
        AppLogger.warning('AppDataMigration', '迁移 $name 未完成，下次启动重试：$error');
      }
    }
    return true;
  }

  static Future<bool> _moveDatabase(Directory from, Directory to) async {
    final sources = [
      for (final name in databaseFiles)
        if (await File(p.join(from.path, name)).exists())
          File(p.join(from.path, name)),
    ];
    if (sources.isEmpty) return true;
    if (await File(p.join(to.path, databaseFiles.first)).exists()) {
      // Both exist: the new location is the live one; keep the old copy as is.
      AppLogger.warning('AppDataMigration', '新旧位置都有数据库，沿用新位置，旧文件保留不动');
      return true;
    }
    final parts = <File>[];
    try {
      // Copy everything first so a failure leaves the old database complete.
      for (final source in sources) {
        parts.add(await source.copy(p.join(to.path, '${p.basename(source.path)}.moving')));
      }
      for (final part in parts) {
        await part.rename(part.path.substring(0, part.path.length - '.moving'.length));
      }
    } catch (error) {
      for (final part in parts) {
        if (await part.exists()) await part.delete();
      }
      for (final name in databaseFiles) {
        final copied = File(p.join(to.path, name));
        if (await copied.exists() && sources.any((s) => p.basename(s.path) == name)) {
          await copied.delete();
        }
      }
      AppLogger.error('AppDataMigration', '数据库迁移失败，本次继续使用旧位置：$error');
      return false;
    }
    // The main file goes first: if it is still locked (an old copy of the app
    // is running and may keep writing), undo the copy so the next launch does
    // not prefer a stale snapshot.
    try {
      for (final source in sources) {
        await source.delete();
      }
    } on FileSystemException catch (error) {
      if (await sources.first.exists()) {
        for (final source in sources) {
          final copied = File(p.join(to.path, p.basename(source.path)));
          if (await copied.exists()) await copied.delete();
        }
        AppLogger.error('AppDataMigration', '旧数据库仍被占用，本次继续使用旧位置：$error');
        return false;
      }
    }
    AppLogger.info('AppDataMigration', '数据库已迁到 ${to.path}');
    return true;
  }

  /// Moves [source] into [target]. Existing files in [target] win; the old
  /// copy of such a file stays where it was.
  static Future<void> _moveDirectory(Directory source, Directory target) async {
    if (!await target.exists()) {
      try {
        await source.rename(target.path);
        return;
      } on FileSystemException {
        // Different volume: fall through to copying entry by entry.
      }
    }
    await target.create(recursive: true);
    await for (final entity in source.list(followLinks: false)) {
      final destination = p.join(target.path, p.basename(entity.path));
      if (entity is Directory) {
        await _moveDirectory(entity, Directory(destination));
      } else if (entity is File) {
        if (await File(destination).exists()) continue;
        await _moveFile(entity, File(destination));
      }
    }
    if (await source.list().isEmpty) await source.delete();
  }

  /// Moves one file. A rename only works inside one volume, so a data
  /// directory on another drive is served by a copy followed by a delete.
  static Future<void> _moveFile(File source, File target) async {
    try {
      await source.rename(target.path);
    } on FileSystemException {
      final part = '${target.path}.moving';
      await source.copy(part);
      await File(part).rename(target.path);
      await source.delete();
    }
  }

  @visibleForTesting
  static Future<void> rewritePreferences(
    SharedPreferences preferences,
    PathRewrites rewrites,
  ) async {
    final marker = 'aicove.storage.${rewrites.marker}';
    if (preferences.getBool(marker) == true) return;
    for (final key in preferences.getKeys()) {
      final value = preferences.get(key);
      if (value is String) {
        final next = rewrites.apply(value);
        if (next != value) await preferences.setString(key, next);
      } else if (value is List) {
        final list = value.cast<String>();
        final next = [for (final item in list) rewrites.apply(item)];
        if (!listEquals(next, list)) await preferences.setStringList(key, next);
      }
    }
    await preferences.setBool(marker, true);
  }

  @visibleForTesting
  static Future<void> rewriteMediaIndex(
    Directory dataDirectory,
    PathRewrites rewrites,
  ) async {
    final root = Directory(p.join(dataDirectory.path, 'cloud_media'));
    if (!await File(p.join(root.path, 'index.db')).exists()) return;
    final index = MediaIndex(root);
    try {
      await index.importLegacy(root);
      await rewriteDatabase(index, rewrites);
    } finally {
      await index.close();
    }
  }

  /// Rewrites stored paths in every text column of the app's own tables.
  /// Sync bookkeeping tables are skipped and change tracking is suspended, so
  /// this local relocation is not uploaded as user edits.
  static Future<void> rewriteDatabase(
    GeneratedDatabase db, [
    PathRewrites? rewrites,
  ]) async {
    final pairs = rewrites ?? _rewrites;
    if (pairs == null) return;
    await db.customStatement(
      'CREATE TABLE IF NOT EXISTS local_storage_migrations (name TEXT PRIMARY KEY)',
    );
    final done = await db.customSelect(
      'SELECT 1 FROM local_storage_migrations WHERE name = ?',
      variables: [Variable.withString(pairs.marker)],
    ).get();
    if (done.isNotEmpty) return;
    await db.transaction(() async {
      final suspended = <String, Object?>{};
      for (final table in const ['cloud_client_state', 'lan_state']) {
        if (!await _hasTable(db, table)) continue;
        final rows = await db.customSelect('SELECT suspended FROM $table WHERE id=1').get();
        if (rows.isEmpty) continue;
        suspended[table] = rows.single.data['suspended'];
        await db.customStatement('UPDATE $table SET suspended=1 WHERE id=1');
      }
      final tables = await db.customSelect(
        "SELECT name, sql FROM sqlite_master WHERE type='table' "
        "AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'cloud_%' "
        "AND name NOT LIKE 'lan_%' AND name <> 'local_storage_migrations'",
      ).get();
      for (final table in tables) {
        final name = table.data['name'] as String;
        if ((table.data['sql'] as String? ?? '').toUpperCase().contains('WITHOUT ROWID')) continue;
        final columns = await db.customSelect('PRAGMA table_info("$name")').get();
        for (final column in columns) {
          final type = (column.data['type'] as String? ?? '').toUpperCase();
          if (type.isNotEmpty && !type.contains('TEXT') && !type.contains('CHAR')) continue;
          final field = column.data['name'] as String;
          final rows = await db.customSelect(
            'SELECT rowid AS rid, "$field" AS value FROM "$name" '
            'WHERE ${[for (final _ in pairs.probes) 'instr("$field", ?) > 0'].join(' OR ')}',
            variables: [for (final probe in pairs.probes) Variable.withString(probe)],
          ).get();
          for (final row in rows) {
            final value = row.data['value'];
            if (value is! String) continue;
            final next = pairs.apply(value);
            if (next == value) continue;
            await db.customUpdate(
              'UPDATE "$name" SET "$field" = ? WHERE rowid = ?',
              variables: [Variable.withString(next), Variable.withInt(row.data['rid'] as int)],
            );
          }
        }
      }
      for (final entry in suspended.entries) {
        await db.customUpdate(
          'UPDATE ${entry.key} SET suspended=? WHERE id=1',
          variables: [Variable(entry.value)],
        );
      }
      await db.customStatement(
        'INSERT OR IGNORE INTO local_storage_migrations(name) VALUES(?)',
        [pairs.marker],
      );
    });
  }

  static Future<bool> _hasTable(GeneratedDatabase db, String table) async {
    final rows = await db.customSelect(
      "SELECT 1 FROM sqlite_master WHERE type='table' AND name=?",
      variables: [Variable.withString(table)],
    ).get();
    return rows.isNotEmpty;
  }
}

/// Where the sandboxed macOS app kept its data (ADR0106).
class MacContainer {
  MacContainer(String home, this.bundleId)
    : data = Directory(p.join(home, 'Library', 'Containers', bundleId, 'Data'));

  final String bundleId;
  final Directory data;

  Directory get documents => Directory(p.join(data.path, 'Documents'));
  Directory get support => Directory(
    p.join(data.path, 'Library', 'Application Support', bundleId),
  );
}

/// Old→new prefixes of moved entries, in every spelling a stored path may
/// use: native, JSON escaped and forward slashes. Directory prefixes end with
/// a separator so unrelated names sharing a prefix are left alone. [whole]
/// directories moved as a whole are rewritten below any name.
class PathRewrites {
  /// [moved] maps each directory that gave up only the entries older builds
  /// created there to its new base; [whole] lists directories that moved as a
  /// whole, so every name beneath them moved too.
  ///
  /// [marker] names this one-time rewrite, so a later move still rewrites
  /// stored paths although an earlier one is already recorded.
  PathRewrites.named(
    Map<String, String> moved, {
    List<(String, String)> whole = const [],
    this.marker = AppDataMigration.databaseMarker,
  }) : probes = [
         for (final old in [...moved.keys, for (final (dir, _) in whole) dir])
           old.split(RegExp(r'[\\/]')).lastWhere((part) => part.isNotEmpty),
       ] {
    final rewrites = <(String, String)>{};
    for (final entry in moved.entries) {
      for (final (oldBase, newBase) in _spellingsOf(entry.key, entry.value)) {
        for (final separator in const [r'\', r'\\', '/']) {
          for (final name in AppDataMigration.databaseFiles) {
            rewrites.add((
              '$oldBase$separator$name',
              '$newBase$separator$name',
            ));
          }
          for (final name in AppDataMigration.directories) {
            rewrites.add((
              '$oldBase$separator$name$separator',
              '$newBase$separator$name$separator',
            ));
          }
        }
      }
    }
    for (final (oldDir, newDir) in whole) {
      for (final (oldBase, newBase) in _spellingsOf(oldDir, newDir)) {
        for (final separator in const [r'\', r'\\', '/']) {
          rewrites.add(('$oldBase$separator', '$newBase$separator'));
        }
      }
    }
    // Longest first, so an escaped spelling is not half-rewritten by a
    // shorter one.
    pairs = rewrites.toList()
      ..sort((a, b) => b.$1.length.compareTo(a.$1.length));
  }

  /// One base directory whose entries older builds created by name.
  PathRewrites(String from, String to, {List<(String, String)> extra = const []})
    : this.named({from: to}, whole: extra);

  static Set<(String, String)> _spellingsOf(String from, String to) => {
    (from, to),
    (from.replaceAll(r'\', r'\\'), to.replaceAll(r'\', r'\\')),
    (from.replaceAll(r'\', '/'), to.replaceAll(r'\', '/')),
  };

  /// Every stored old path contains one of these; a cheap filter before
  /// [apply].
  final List<String> probes;
  late final List<(String, String)> pairs;

  /// Which one-time rewrite this is; the database and the preferences each
  /// record it, so nothing is rewritten twice.
  final String marker;

  String apply(String value) {
    if (!probes.any(value.contains)) return value;
    var result = value;
    for (final (oldPrefix, newPrefix) in pairs) {
      if (result.contains(oldPrefix)) {
        result = result.replaceAll(oldPrefix, newPrefix);
      }
    }
    return result;
  }
}

/// What the data directory setting records.
@immutable
class DataDirectorySettings {
  const DataDirectorySettings({
    this.target,
    this.previous,
    this.generation = 1,
  });

  /// The folder the user picked; null keeps `data` next to the executable.
  final String? target;

  /// Where the data still is while a change waits for the next launch.
  final String? previous;

  /// Bumped on every change, so each move rewrites stored paths once.
  final int generation;

  /// The one-time rewrite marker of the move this generation describes.
  String get marker => 'data_dir_paths_move_$generation';

  /// The same settings pointed at [target], with the data that is in [from]
  /// waiting to be moved on the next launch.
  DataDirectorySettings changeTo(String? target, {String? from}) =>
      DataDirectorySettings(
        target: target,
        previous: from,
        generation: generation + 1,
      );

  /// The same target with the pending move dropped.
  DataDirectorySettings settled() =>
      DataDirectorySettings(target: target, generation: generation);
}

/// The `storage.json` that says where the app keeps its data.
///
/// It cannot live inside the data directory, because it is how the app finds
/// that directory, and it cannot live beside the executable, because a
/// per-machine install has a read-only folder there. The user profile keeps
/// this one small file; everything large moves to the data directory.
class DataDirectoryConfig {
  DataDirectoryConfig(this.file);

  static const fileName = 'storage.json';

  static const _targetKey = 'data_directory';
  static const _previousKey = 'data_directory_previous';
  static const _generationKey = 'data_directory_generation';

  final File file;

  Future<DataDirectorySettings> load() async {
    Object? decoded;
    try {
      if (await file.exists()) decoded = jsonDecode(await file.readAsString());
    } catch (error) {
      AppLogger.warning('DataDirectoryConfig', '读取 ${file.path} 失败：$error');
    }
    if (decoded is! Map<String, Object?>) return const DataDirectorySettings();
    // A final local, so the closure below keeps the type promotion.
    final values = decoded;
    String? text(String key) {
      final value = values[key];
      return value is String && value.trim().isNotEmpty ? value.trim() : null;
    }

    final generation = values[_generationKey];
    return DataDirectorySettings(
      target: text(_targetKey),
      previous: text(_previousKey),
      generation: generation is int && generation > 0 ? generation : 1,
    );
  }

  /// Points the next launch at [target] and moves the data that is in
  /// [current]; a null [target] goes back to the default location.
  Future<void> save({required String? target, required String? current}) async {
    final settings = await load();
    await _write(settings.changeTo(target, from: current));
  }

  /// Drops the pending move now that it happened, keeping the chosen folder.
  Future<void> clearPending() async {
    final settings = await load();
    if (settings.previous == null) return;
    await _write(settings.settled());
  }

  Future<void> _write(DataDirectorySettings settings) async {
    final data = <String, Object?>{
      _targetKey: settings.target,
      _previousKey: settings.previous,
      _generationKey: settings.generation,
    }..removeWhere((_, value) => value == null);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(data), flush: true);
  }
}
