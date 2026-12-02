import 'dart:convert';
import 'dart:io';

import 'package:bobo_belajar/core/api.dart';
import 'package:bobo_belajar/core/data_migrate.dart';
import 'package:bobo_belajar/local/content.dart';
import 'package:bobo_belajar/local/engine.dart';
import 'package:bobo_belajar/local/store.dart';
import 'package:bobo_belajar/widgets/migrate_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Content loadContent() => Content(Map<String, dynamic>.from(jsonDecode(File('test/fixtures/sample-content.json').readAsStringSync()) as Map));

String backupWith(int kids) => jsonEncode({
      'app': 'bobo-belajar',
      'backup_format': 1,
      'collections': {
        'children': {for (var i = 0; i < kids; i++) 'c$i': {'id': 'c$i', 'nickname': 'Anak $i', 'grade': 4}},
      },
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  Future<Map<String, dynamic>> okImporter(Map<String, dynamic> b) async => {'restored': true, 'children': (b['collections']['children'] as Map).length};

  tearDown(() => messenger.setMockMethodCallHandler(DataMigrate.channel, null));

  test('hasil impor dari berbagai isi data', () async {
    expect((await DataMigrate.importRaw(null, okImporter)).status, MigrateStatus.cancelled);
    expect((await DataMigrate.importRaw('bukan json', okImporter)).status, MigrateStatus.invalid);
    expect((await DataMigrate.importRaw('[1,2]', okImporter)).status, MigrateStatus.invalid);
    expect((await DataMigrate.importRaw(jsonEncode({'app': 'lain', 'collections': {}}), okImporter)).status, MigrateStatus.invalid);
    expect((await DataMigrate.importRaw(backupWith(0), okImporter)).status, MigrateStatus.empty);
    final done = await DataMigrate.importRaw(backupWith(2), okImporter);
    expect(done.ok, isTrue);
    expect(done.children, 2);
    expect(done.message, contains('2 profil anak'));
    final bad = await DataMigrate.importRaw(backupWith(1), (_) async => throw ApiException(422, 'rusak'));
    expect(bad.status, MigrateStatus.invalid);
  });

  test('data BOBO Belajar pindah utuh ke mesin 3D', () async {
    final oldApp = LocalEngine(MemoryStore(), loadContent());
    await oldApp.parent('POST', '/parent/children', body: {'nickname': 'Kenzie', 'grade': 4});
    await oldApp.parent('POST', '/parent/children', body: {'nickname': 'Raka', 'grade': 2});
    final raw = jsonEncode(await oldApp.exportBackup());
    final newApp = LocalEngine(MemoryStore(), loadContent());
    final r = await DataMigrate.importRaw(raw, newApp.importBackup);
    expect(r.status, MigrateStatus.done);
    expect(r.children, 2);
    final kids = (await newApp.parent('GET', '/parent/children') as Map)['children'] as List;
    expect(kids.map((k) => (k as Map)['nickname']), containsAll(['Kenzie', 'Raka']));
  });

  test('kanal native: terpasang, versi lama, dibatalkan, berhasil', () async {
    expect(await DataMigrate.oldAppInstalled(), isFalse);
    expect((await DataMigrate.fromOldApp(okImporter)).status, MigrateStatus.notInstalled);
    Object? reply = backupWith(1);
    messenger.setMockMethodCallHandler(DataMigrate.channel, (call) async {
      if (call.method == 'installed') {
        return true;
      }
      if (reply is PlatformException) {
        throw reply as PlatformException;
      }
      return reply;
    });
    expect(await DataMigrate.oldAppInstalled(), isTrue);
    expect((await DataMigrate.fromOldApp(okImporter)).status, MigrateStatus.done);
    reply = null;
    expect((await DataMigrate.fromOldApp(okImporter)).status, MigrateStatus.cancelled);
    reply = PlatformException(code: 'old_version');
    final old = await DataMigrate.fromOldApp(okImporter);
    expect(old.status, MigrateStatus.oldVersion);
    expect(old.message, contains('1.10.3'));
    reply = PlatformException(code: 'read_failed');
    expect((await DataMigrate.fromOldApp(okImporter)).status, MigrateStatus.failed);
  });

  testWidgets('kartu migrasi tersembunyi bila aplikasi lama tidak ada', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: MigrateCard(importer: okImporter, probe: () async => false))));
    await tester.pump();
    expect(find.text('Lanjutkan data dari BOBO Belajar?'), findsNothing);
  });

  testWidgets('kartu migrasi memindahkan data dan menampilkan hasil', (tester) async {
    MigrateResult? got;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MigrateCard(
          importer: okImporter,
          probe: () async => true,
          runner: (imp) => DataMigrate.importRaw(backupWith(3), imp),
          onDone: (r) async => got = r,
        ),
      ),
    ));
    await tester.pump();
    expect(find.text('Lanjutkan data dari BOBO Belajar?'), findsOneWidget);
    await tester.tap(find.text('Ambil data dari BOBO Belajar'));
    await tester.pumpAndSettle();
    expect(got?.ok, isTrue);
    expect(find.text('3 profil anak dari BOBO Belajar sudah dipindahkan.'), findsOneWidget);
    expect(find.text('Ambil data dari BOBO Belajar'), findsNothing);
  });
}
