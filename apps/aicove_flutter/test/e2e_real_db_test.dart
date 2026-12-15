import 'dart:io';

import 'package:aicove_flutter/src/core/database/database.dart';
import 'package:aicove_flutter/src/core/database/repositories/repositories.dart';
import 'package:aicove_flutter/src/core/media/media_store.dart';
import 'package:aicove_flutter/src/features/backup/data/conversation_exporter.dart';
import 'package:aicove_flutter/src/features/backup/data/conversation_importer.dart';
import 'package:aicove_flutter/src/features/backup/models/export_format.dart';
import 'package:aicove_flutter/src/features/stickers/sticker_library.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// 真实数据库端到端验证：复制线上 aicove.db 到临时目录，
/// 跑 ConversationExporter.exportConversations 全量导出，
/// 再把产物 ZIP 用 ConversationImporter.import 导入全新内存库。
/// 验收标准：导出不抛异常；missingItems 如实上报；导入零 ImportException。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('real-db e2e: export all conversations then re-import without exception',
      timeout: const Timeout(Duration(minutes: 20)), () async {
    const workRoot = r'F:\aicove-cache\e2e-real-db';
    final dbPath = p.join(workRoot, 'data', 'aicove.db');
    final cloudMediaPath = p.join(workRoot, 'data', 'cloud_media');

    // Stub path_provider so appDataDirectory resolves under workRoot.
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getApplicationDocumentsDirectory':
        case 'getApplicationSupportDirectory':
          return p.join(workRoot, 'data');
        case 'getTemporaryDirectory':
          return p.join(workRoot, 'temp');
      }
      return p.join(workRoot, 'data');
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));

    // Open the real DB copy (will run migrations from whatever version it's at).
    final db = AppDatabase.forTesting(NativeDatabase(File(dbPath)));
    addTearDown(() => db.close());

    // Load sticker library from the copied stickers dir so relative sticker
    // references resolve to real files instead of being misreported missing.
    // 注：导出器内部会调 StickerLibrary.ensureLoaded()，在 mock 的
    // path_provider 下它会指向 workRoot/data/stickers（即复制的真实库）。
    await StickerLibrary.ensureLoaded();

    // Set up MediaStore from copied cloud_media.
    final mediaStore = MediaStore(Directory(cloudMediaPath), 'e2e-test');
    addTearDown(() => mediaStore.close());

    // Get all live conversation IDs.
    final convs = await (db.select(db.conversations)
          ..where((t) => t.deletedAt.isNull()))
        .get();
    final convIds = convs.map((c) => c.id).toList();

    final report = <String>[];
    report.add('=== Real-DB E2E Export ===');
    report.add('Conversations found: ${convIds.length}');

    ExportResult? exportResult;
    String? exportError;
    final stopwatch = Stopwatch()..start();
    try {
      exportResult = await ConversationExporter(
        mediaStoreResolver: () async => mediaStore,
        convRepo: ConversationRepository(db),
        msgRepo: MessageRepository(db),
        blockRepo: MessageBlockRepository(db),
        temporaryDirectoryResolver: () async =>
            Directory(p.join(workRoot, 'temp'))..createSync(recursive: true),
        documentsDirectoryResolver: () async =>
            Directory(p.join(workRoot, 'docs'))..createSync(recursive: true),
        outputDirectoryResolver: () async =>
            Directory(p.join(workRoot, 'output'))..createSync(recursive: true),
        appVersionResolver: () async => 'e2e-test',
      ).exportConversations(
        conversationIds: convIds,
        options: const ExportOptions(
          scopes: [
            SyncScope.chatHistory,
            SyncScope.characterCards,
            SyncScope.characterSettings,
          ],
        ),
      );
    } catch (e, st) {
      exportError = '$e\n$st';
    }
    stopwatch.stop();
    report.add('Export elapsed: ${stopwatch.elapsed}');
    report.add('Export success: ${exportResult != null}');
    if (exportError != null) {
      report.add('Export error: $exportError');
    }

    if (exportResult != null) {
      report.add('Exported conversations: ${exportResult.conversationCount}');
      report.add('Exported messages: ${exportResult.messageCount}');
      report.add('Exported files: ${exportResult.fileCount}');
      report.add('Missing items: ${exportResult.missingItems.length}');
      report.add('Has missing items: ${exportResult.hasMissingItems}');
      if (exportResult.hasMissingItems) {
        report.add('Missing summary: ${exportResult.missingSummary}');
        for (final item in exportResult.missingItems.take(10)) {
          report.add(
              '  - ${item.kindLabel}（${item.conversationName}）: ${item.reference}');
        }
        if (exportResult.missingItems.length > 10) {
          report.add(
              '  ... and ${exportResult.missingItems.length - 10} more');
        }
      }
      report.add('Output file: ${exportResult.filePath}');
      report.add('Output size: ${exportResult.sizeBytes} bytes');

      // Importer: re-import the produced ZIP into a fresh in-memory DB.
      final importDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() => importDb.close());

      ImportResult? importResult;
      String? importError;
      try {
        importResult = await ConversationImporter(
          convRepo: ConversationRepository(importDb),
          msgRepo: MessageRepository(importDb),
          blockRepo: MessageBlockRepository(importDb),
          temporaryDirectoryResolver: () async => Directory(
              p.join(workRoot, 'import_temp'))..createSync(recursive: true),
          documentsDirectoryResolver: () async => Directory(
              p.join(workRoot, 'import_docs'))..createSync(recursive: true),
        ).import(
          file: File(exportResult.filePath),
          selectedScopes: [
            SyncScope.chatHistory,
            SyncScope.characterCards,
            SyncScope.characterSettings,
          ],
          selectedConversationIds: convIds,
        );
      } catch (e, st) {
        importError = '$e\n$st';
      }

      report.add('');
      report.add('=== Real-DB E2E Import ===');
      if (importError != null) {
        report.add('Import exception: $importError');
      }
      if (importResult != null) {
        report.add('Conflicts: ${importResult.conflicts.length}');
        report.add(
            'Import success: ${importResult.conflicts.isEmpty && importResult.conversationIds.isNotEmpty}');
        report
            .add('Imported conversations: ${importResult.conversationIds.length}');
        report.add('Imported messages: ${importResult.messagesImported}');
        report.add('Imported files: ${importResult.filesImported}');
        report.add('Skipped: ${importResult.skipped}');
      }
      // Core acceptance: import must not throw ImportException.
      expect(importError, isNull,
          reason: 'import of a self-produced export must not throw');
    }

    // Core acceptance: export must not throw on real data.
    expect(exportError, isNull,
        reason: 'export on real data must not throw');
    expect(exportResult, isNotNull);

    final reportPath = p.join(workRoot, 'e2e_report.txt');
    await File(reportPath).writeAsString(report.join('\n'));
  });
}
