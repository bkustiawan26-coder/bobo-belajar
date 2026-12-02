import 'dart:convert';
import 'dart:io';

import 'package:bobo_belajar/app_state.dart';
import 'package:bobo_belajar/core/data_export.dart';
import 'package:bobo_belajar/local/content.dart';
import 'package:bobo_belajar/local/engine.dart';
import 'package:bobo_belajar/local/store.dart';
import 'package:flutter_test/flutter_test.dart';

Content loadContent() => Content(Map<String, dynamic>.from(jsonDecode(File('test/fixtures/sample-content.json').readAsStringSync()) as Map));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(DataExport.channel, null));

  test('payload ekspor berisi cadangan lengkap', () async {
    final e = LocalEngine(MemoryStore(), loadContent());
    await e.parent('POST', '/parent/children', body: {'nickname': 'Nadia', 'grade': 4});
    final data = jsonDecode(await DataExport.payload(e)) as Map;
    expect(data['app'], 'bobo-belajar');
    expect(data['backup_format'], backupFormat);
    expect((data['collections']['children'] as Map).length, 1);
  });

  test('permintaan hanya diterima dari BOBO Belajar 3D', () async {
    var reply = <String, dynamic>{'caller': boboBelajar3dPackage, 'trusted': true};
    messenger.setMockMethodCallHandler(DataExport.channel, (call) async => call.method == 'pending' ? reply : null);
    final ok = await DataExport.pending();
    expect(ok?.trusted, isTrue);
    expect(ok?.needsPin, isFalse);
    reply = {'caller': 'com.lain', 'trusted': true};
    expect(await DataExport.pending(), isNull);
    reply = {'caller': boboBelajar3dPackage, 'trusted': false};
    expect((await DataExport.pending())?.needsPin, isTrue);
  });

  test('tanpa kanal native tidak ada permintaan', () async {
    expect(await DataExport.pending(), isNull);
    expect(await DataExport.deliver('{}'), isFalse);
  });

  test('izinkan mengirim data, tolak membatalkan', () async {
    final calls = <String>[];
    String? sent;
    messenger.setMockMethodCallHandler(DataExport.channel, (call) async {
      calls.add(call.method);
      if (call.method == 'deliver') {
        sent = (call.arguments as Map)['json'] as String;
      }
      return true;
    });
    final app = AppState(
      store: MemoryStore(),
      contentLoader: () async => loadContent(),
      exportProbe: () async => const ExportRequest(caller: boboBelajar3dPackage, trusted: true),
    );
    await app.init();
    expect(app.exportRequest, isNotNull);
    await app.engine.parent('POST', '/parent/children', body: {'nickname': 'Raka', 'grade': 4});
    await app.loadChildren();
    expect(await app.answerExport(true), isTrue);
    expect(app.exportRequest, isNull);
    expect(calls, ['deliver']);
    expect(((jsonDecode(sent!) as Map)['collections']['children'] as Map).length, 1);

    calls.clear();
    app.exportRequest = const ExportRequest(caller: boboBelajar3dPackage, trusted: true);
    expect(await app.answerExport(false), isFalse);
    expect(calls, ['cancel']);
  });

  test('tanpa profil anak, izinkan tetap membatalkan', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(DataExport.channel, (call) async {
      calls.add(call.method);
      return true;
    });
    final app = AppState(
      store: MemoryStore(),
      contentLoader: () async => loadContent(),
      exportProbe: () async => const ExportRequest(caller: boboBelajar3dPackage, trusted: true),
    );
    await app.init();
    expect(await app.answerExport(true), isFalse);
    expect(calls, ['cancel']);
  });
}
