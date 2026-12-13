import 'dart:convert';
import 'dart:io';

import 'package:aicove_flutter/src/core/database/database.dart';
import 'package:aicove_flutter/src/core/media/media_index.dart';
import 'package:aicove_flutter/src/core/storage/app_data_directory.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

const oldDocs = r'C:\Users\amy\Documents';
const newDir = r'C:\Users\amy\AppData\Roaming\com.example\aicove_flutter';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PathRewrites', () {
    final rewrites = PathRewrites(oldDocs, newDir);

    test('rewrites native, JSON-escaped and forward-slash spellings', () {
      expect(
        rewrites.apply(r'C:\Users\amy\Documents\wallpapers\a.png'),
        r'C:\Users\amy\AppData\Roaming\com.example\aicove_flutter\wallpapers\a.png',
      );
      expect(
        rewrites.apply(r'C:\Users\amy\Documents/voices/v.wav'),
        r'C:\Users\amy\AppData\Roaming\com.example\aicove_flutter/voices/v.wav',
      );
      final stored = jsonEncode({
        'path': r'C:\Users\amy\Documents\generated_images\p\m\1.png',
      });
      expect(
        jsonDecode(rewrites.apply(stored))['path'],
        r'C:\Users\amy\AppData\Roaming\com.example\aicove_flutter\generated_images\p\m\1.png',
      );
      // Built from the constants so the source never spells a forward-slash
      // home path, which the public release sanitizer rewrites.
      String fileUri(String dir, String rest) =>
          'file:///${dir.replaceAll(r'\', '/')}/$rest';
      expect(
        rewrites.apply(fileUri(oldDocs, 'imported_files/x.jpg')),
        fileUri(newDir, 'imported_files/x.jpg'),
      );
    });

    test('leaves the user\'s own Documents files alone', () {
      for (final value in [
        r'C:\Users\amy\Documents\notes.txt',
        r'C:\Users\amy\Documents\logsheet.xlsx',
        r'C:\Users\amy\Documents\AIcove-export.zip',
        'no path here',
      ]) {
        expect(rewrites.apply(value), value);
      }
    });
  });

  group('moveEntries', () {
    late Directory root, from, to;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('app_data_move');
      from = await Directory(p.join(root.path, 'Documents')).create();
      to = Directory(p.join(root.path, 'support'));
    });
    tearDown(() => root.delete(recursive: true));

    Future<void> write(Directory dir, String relative, String content) async {
      final file = File(p.join(dir.path, relative));
      await file.parent.create(recursive: true);
      await file.writeAsString(content);
    }

    test('moves database and known folders, leaves other files', () async {
      await write(from, 'aicove.db', 'db');
      await write(from, 'aicove.db-wal', 'wal');
      await write(from, 'wallpapers/w.png', 'w');
      await write(from, 'aicove/sillytavern_presets/a.json', 'a');
      await write(from, 'my_thesis.docx', 'mine');

      expect(await AppDataMigration.moveEntries(from, to), isTrue);

      expect(await File(p.join(to.path, 'aicove.db')).readAsString(), 'db');
      expect(await File(p.join(to.path, 'aicove.db-wal')).readAsString(), 'wal');
      expect(await File(p.join(to.path, 'wallpapers/w.png')).exists(), isTrue);
      expect(
        await File(p.join(to.path, 'aicove/sillytavern_presets/a.json')).exists(),
        isTrue,
      );
      expect(await File(p.join(from.path, 'aicove.db')).exists(), isFalse);
      expect(await Directory(p.join(from.path, 'wallpapers')).exists(), isFalse);
      expect(await File(p.join(from.path, 'my_thesis.docx')).exists(), isTrue);
    });

    test('merges into existing folders without overwriting', () async {
      await write(from, 'logs/old.log', 'old');
      await write(from, 'logs/same.log', 'from-documents');
      await write(to, 'logs/same.log', 'already-new');

      expect(await AppDataMigration.moveEntries(from, to), isTrue);

      expect(await File(p.join(to.path, 'logs/old.log')).readAsString(), 'old');
      expect(
        await File(p.join(to.path, 'logs/same.log')).readAsString(),
        'already-new',
      );
      expect(
        await File(p.join(from.path, 'logs/same.log')).readAsString(),
        'from-documents',
      );
    });

    test('keeps both databases when the new location already has one', () async {
      await write(from, 'aicove.db', 'old');
      await write(to, 'aicove.db', 'new');

      expect(await AppDataMigration.moveEntries(from, to), isTrue);

      expect(await File(p.join(to.path, 'aicove.db')).readAsString(), 'new');
      expect(await File(p.join(from.path, 'aicove.db')).readAsString(), 'old');
    });

    test('rolls back when the old database cannot be removed', () async {
      await write(from, 'aicove.db', 'db');
      await write(from, 'aicove.db-wal', 'wal');
      // Read-only folder: copying works, deleting fails (like a file another
      // running copy of the app still holds open on Windows).
      await Process.run('chmod', ['555', from.path]);
      addTearDown(() => Process.run('chmod', ['755', from.path]));

      expect(await AppDataMigration.moveEntries(from, to), isFalse);

      expect(await File(p.join(from.path, 'aicove.db')).readAsString(), 'db');
      expect(await File(p.join(to.path, 'aicove.db')).exists(), isFalse);
      expect(await File(p.join(to.path, 'aicove.db-wal')).exists(), isFalse);
    }, skip: Platform.isWindows);

    test('nothing to move is a success', () async {
      expect(await AppDataMigration.moveEntries(from, to), isTrue);
    });
  });

  test('rewritePreferences rewrites strings and lists once', () async {
    SharedPreferences.setMockInitialValues({
      'wallpaper': r'C:\Users\amy\Documents\wallpapers\w.png',
      'paths': [r'C:\Users\amy\Documents\voices\a.wav', 'other'],
      'count': 3,
    });
    final preferences = await SharedPreferences.getInstance();
    final rewrites = PathRewrites(oldDocs, newDir);

    await AppDataMigration.rewritePreferences(preferences, rewrites);

    expect(preferences.getString('wallpaper'), '$newDir\\wallpapers\\w.png');
    expect(preferences.getStringList('paths'), ['$newDir\\voices\\a.wav', 'other']);
    expect(preferences.getInt('count'), 3);
    expect(preferences.getBool(AppDataMigration.preferencesMarker), isTrue);

    await preferences.setString('wallpaper', r'C:\Users\amy\Documents\wallpapers\b.png');
    await AppDataMigration.rewritePreferences(preferences, rewrites);
    expect(
      preferences.getString('wallpaper'),
      r'C:\Users\amy\Documents\wallpapers\b.png',
      reason: 'runs only once',
    );
  });

  test('rewriteDatabase rewrites paths without marking rows for sync', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get(); // open: installs sync tracking

    final columns = await db.customSelect('PRAGMA table_info(conversations)').get();
    final values = <String, Object>{};
    for (final column in columns) {
      final name = column.data['name'] as String;
      if (column.data['notnull'] == 1 && column.data['dflt_value'] == null) {
        final type = (column.data['type'] as String).toUpperCase();
        values[name] = type.contains('INT') ? 0 : 'x';
      }
    }
    values['id'] = 'c1';
    values['avatar_url'] = r'C:\Users\amy\Documents\voices\..\wallpapers\a.png';
    await db.customStatement(
      'INSERT INTO conversations(${values.keys.join(',')}) '
      'VALUES(${values.keys.map((_) => '?').join(',')})',
      values.values.toList(),
    );
    await db.customStatement('DELETE FROM cloud_dirty');
    await db.customStatement('DELETE FROM cloud_setting_times');

    await AppDataMigration.rewriteDatabase(db, PathRewrites(oldDocs, newDir));

    final row = await db
        .customSelect("SELECT avatar_url FROM conversations WHERE id='c1'")
        .getSingle();
    expect(row.data['avatar_url'], '$newDir\\voices\\..\\wallpapers\\a.png');
    expect(await db.customSelect('SELECT * FROM cloud_dirty').get(), isEmpty);
    expect(await db.customSelect('SELECT * FROM cloud_setting_times').get(), isEmpty);
    final state = await db
        .customSelect('SELECT suspended FROM cloud_client_state WHERE id=1')
        .getSingle();
    expect(state.data['suspended'], 0);

    // Marked done: a second pass leaves later values alone.
    await db.customUpdate(
      "UPDATE conversations SET avatar_url=? WHERE id='c1'",
      variables: [Variable.withString(r'C:\Users\amy\Documents\wallpapers\b.png')],
    );
    await AppDataMigration.rewriteDatabase(db, PathRewrites(oldDocs, newDir));
    final again = await db
        .customSelect("SELECT avatar_url FROM conversations WHERE id='c1'")
        .getSingle();
    expect(again.data['avatar_url'], r'C:\Users\amy\Documents\wallpapers\b.png');
  });

  test('appDataDirectory keeps Documents where it is sandboxed', () {
    final previous = AppDataMigration.debugUsesSupportDirectory;
    AppDataMigration.debugUsesSupportDirectory = false;
    addTearDown(() => AppDataMigration.debugUsesSupportDirectory = previous);
    expect(AppDataMigration.usesSupportDirectory, isFalse);
  });

  group('sandboxed macOS container (ADR0106)', () {
    // MacContainer joins with the host separator, so the expectations are
    // built the same way and the group also runs on Windows.
    final home = p.join('path', 'to', 'home');
    const bundle = 'com.example.aicoveFlutter';
    final container = MacContainer(home, bundle);
    final newSupport = p.join(home, 'Library', 'Application Support', bundle);

    test('locates the old documents and support directories', () {
      expect(
        container.documents.path,
        p.join(home, 'Library', 'Containers', bundle, 'Data', 'Documents'),
      );
      expect(
        container.support.path,
        p.join(
          home,
          'Library',
          'Containers',
          bundle,
          'Data',
          'Library',
          'Application Support',
          bundle,
        ),
      );
    });

    test('rewrites paths below both old directories, in the database too', () async {
      final rewrites = PathRewrites(
        container.documents.path,
        newSupport,
        extra: [(container.support.path, newSupport)],
      );
      expect(
        rewrites.apply('${container.documents.path}/wallpapers/w.png'),
        '$newSupport/wallpapers/w.png',
      );
      expect(
        rewrites.apply('${container.support.path}/cloud_media/m/1.jpg'),
        '$newSupport/cloud_media/m/1.jpg',
      );
      expect(
        jsonDecode(rewrites.apply(jsonEncode({
          'p': '${container.support.path}/voice_call/a.wav',
        })))['p'],
        '$newSupport/voice_call/a.wav',
      );
      for (final untouched in [
        '${container.documents.path}/notes.txt',
        '/path/to/home/Documents/wallpapers/w.png',
        container.support.path,
      ]) {
        expect(rewrites.apply(untouched), untouched);
      }

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.customSelect('SELECT 1').get();
      await db.customStatement('CREATE TABLE t (v TEXT)');
      await db.customStatement('INSERT INTO t VALUES (?)', [
        '${container.support.path}/cloud_media/x.png',
      ]);
      await AppDataMigration.rewriteDatabase(db, rewrites);
      final row = await db.customSelect('SELECT v FROM t').getSingle();
      expect(row.data['v'], '$newSupport/cloud_media/x.png');
    });

    test('moveSupport moves every entry and removes the emptied folder', () async {
      final root = await Directory.systemTemp.createTemp('mac_container');
      addTearDown(() => root.delete(recursive: true));
      final from = Directory(p.join(root.path, 'old'));
      final to = Directory(p.join(root.path, 'new'));
      for (final (path, content) in [
        ('local_credentials/key', 'k'),
        ('cloud_media/a/1.png', 'img'),
        ('top.json', '{}'),
      ]) {
        final file = File(p.join(from.path, path));
        await file.parent.create(recursive: true);
        await file.writeAsString(content);
      }
      await File(p.join(to.path, 'top.json')).create(recursive: true);

      await AppDataMigration.moveSupport(from, to);

      expect(await File(p.join(to.path, 'local_credentials/key')).readAsString(), 'k');
      expect(await File(p.join(to.path, 'cloud_media/a/1.png')).readAsString(), 'img');
      expect(await File(p.join(to.path, 'top.json')).readAsString(), '',
          reason: 'existing files in the new place win');
      expect(await File(p.join(from.path, 'top.json')).readAsString(), '{}');
      expect(await Directory(p.join(from.path, 'cloud_media')).exists(), isFalse);

      await AppDataMigration.moveSupport(Directory(p.join(root.path, 'none')), to);
    });

    test('rewrites the moved media index independently of the main database', () async {
      final root = await Directory.systemTemp.createTemp('media_index_move');
      addTearDown(() => root.delete(recursive: true));
      final oldSupport = Directory(p.join(root.path, 'container', 'support'));
      final oldDocuments = Directory(p.join(root.path, 'container', 'Documents'));
      final support = Directory(p.join(root.path, 'support'));
      final mediaRoot = await Directory(p.join(oldSupport.path, 'cloud_media')).create(recursive: true);
      final index = MediaIndex(mediaRoot);
      // Stored spellings mix native separators with literal forward slashes.
      // Only the old prefix is rewritten, so the expectations swap it the
      // same way instead of rebuilding the whole path.
      final oldRecord = {
        'original_path': '${mediaRoot.path}/assets/id/original.png',
        'thumbnail_path': '${mediaRoot.path}/assets/id/thumbnail.jpg',
      };
      final generatedRecord = <String, dynamic>{
        'original_path': '${oldDocuments.path}/generated_images/a.png',
        'thumbnail_path': null,
      };
      String afterMove(String oldPath) => oldPath
          .replaceFirst(oldSupport.path, support.path)
          .replaceFirst(oldDocuments.path, support.path);
      await index.put('assets', 'id', oldRecord);
      await index.put('assets', 'generated', generatedRecord);
      await index.close();
      await AppDataMigration.moveSupport(oldSupport, support);
      final rewrites = PathRewrites(
        oldDocuments.path,
        support.path,
        extra: [(oldSupport.path, support.path)],
      );

      await AppDataMigration.rewriteMediaIndex(support, rewrites);

      final moved = MediaIndex(Directory(p.join(support.path, 'cloud_media')));
      try {
        expect(await moved.read('assets', 'id'), {
          'original_path': afterMove(oldRecord['original_path']!),
          'thumbnail_path': afterMove(oldRecord['thumbnail_path']!),
        });
        expect(await moved.read('assets', 'generated'), {
          'original_path':
              afterMove(generatedRecord['original_path'] as String),
          'thumbnail_path': null,
        });
        await moved.put('assets', 'later', oldRecord);
      } finally {
        await moved.close();
      }
      await AppDataMigration.rewriteMediaIndex(support, rewrites);
      final again = MediaIndex(Directory(p.join(support.path, 'cloud_media')));
      try {
        expect(await again.read('assets', 'later'), oldRecord,
            reason: 'uses the existing migration marker, not a new data migration');
      } finally {
        await again.close();
      }
    });

    test('does not create a media index when there is none', () async {
      final root = await Directory.systemTemp.createTemp('no_media_index');
      addTearDown(() => root.delete(recursive: true));
      await AppDataMigration.rewriteMediaIndex(root, PathRewrites(oldDocs, newDir));
      expect(await Directory(p.join(root.path, 'cloud_media')).exists(), isFalse);
    });
  });

  group('portable data directory', () {
    late Directory root;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('portable_data');
      // flutter_test_config keeps the whole suite on Documents (no support
      // directory); these tests are about the desktop behaviour.
      AppDataMigration.debugUsesSupportDirectory = true;
    });
    tearDown(() async {
      AppDataMigration.debugUsesSupportDirectory = null;
      await root.delete(recursive: true);
    });

    test('lives in a data folder next to the executable', () {
      final exe = p.join(root.path, 'aicove_flutter.exe');
      expect(
        AppDataMigration.portableDataDirectory(exe)?.path,
        p.join(root.path, 'data'),
      );
    });

    test('has no portable location under flutter test', () {
      // The tester binary sits in the Flutter SDK cache; writing next to it
      // would scatter test data through the SDK.
      expect(AppDataMigration.portableDataDirectory(), isNull);
    });

    test('a folder the user picked wins over the portable one', () async {
      final picked = Directory(p.join(root.path, 'picked'));
      final resolved = await AppDataMigration.resolveTargetDirectory(
        root,
        picked: picked.path,
      );
      expect(resolved.path, picked.path);
      expect(await picked.exists(), isTrue);
    });

    test('an unusable folder falls back to the default location', () async {
      final file = File(p.join(root.path, 'not-a-folder'));
      await file.writeAsString('');
      final fallback = Directory(p.join(root.path, 'fallback'));
      final resolved = await AppDataMigration.resolveTargetDirectory(
        fallback,
        picked: p.join(file.path, 'data'),
      );
      expect(resolved.path, fallback.path);
    });

    test('a directory moved as a whole rewrites every name below it', () {
      final rewrites = PathRewrites.named(
        {},
        whole: [(oldDocs, newDir)],
        marker: 'data_dir_paths_move_2',
      );
      expect(rewrites.marker, 'data_dir_paths_move_2');
      expect(
        rewrites.apply(r'C:\Users\amy\Documents\stickers\a.webp'),
        '$newDir\\stickers\\a.webp',
      );
      expect(
        rewrites.apply(r'C:\Users\amy\Documents\cloud_media\index.db'),
        '$newDir\\cloud_media\\index.db',
      );
      // Everything below a whole directory moved, not just the names builds
      // created there.
      expect(
        rewrites.apply(r'C:\Users\amy\Documents\notes.txt'),
        '$newDir\\notes.txt',
      );
      expect(
        rewrites.apply(r'C:\Users\amy\Documents2\notes.txt'),
        r'C:\Users\amy\Documents2\notes.txt',
        reason: 'a shared prefix is not the moved directory',
      );
    });
  });

  group('data directory setting', () {
    late Directory root;
    late DataDirectoryConfig config;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('data_dir_setting');
      config = DataDirectoryConfig(File(p.join(root.path, 'storage.json')));
    });
    tearDown(() => root.delete(recursive: true));

    test('starts with no choice, so the portable folder is used', () async {
      final settings = await config.load();
      expect(settings.target, isNull);
      expect(settings.previous, isNull);
      expect(settings.generation, 1);
      expect(settings.marker, 'data_dir_paths_move_1');
    });

    test('records the folder and the move the next launch performs', () async {
      await config.save(target: 'D:\\AIcoveData', current: 'C:\\Apps\\AIcove\\data');

      final saved = await config.load();
      expect(saved.target, 'D:\\AIcoveData');
      expect(saved.previous, 'C:\\Apps\\AIcove\\data');
      expect(saved.generation, 2);
      expect(
        saved.marker,
        isNot(AppDataMigration.databaseMarker),
        reason: 'a later move still rewrites the stored paths',
      );

      await config.clearPending();
      final moved = await config.load();
      expect(moved.target, 'D:\\AIcoveData');
      expect(moved.previous, isNull);
      expect(moved.generation, 2);
    });

    test('going back to the default keeps the folder it leaves', () async {
      await config.save(target: null, current: 'D:\\AIcoveData');
      final back = await config.load();
      expect(back.target, isNull);
      expect(back.previous, 'D:\\AIcoveData');
      expect(back.generation, 2);
    });

    test('a broken file keeps the app on the default location', () async {
      await config.file.writeAsString('{not json');
      final settings = await config.load();
      expect(settings.target, isNull);
      expect(settings.generation, 1);
    });
  });
}
