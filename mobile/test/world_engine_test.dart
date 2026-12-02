import 'dart:convert';
import 'dart:io';

import 'package:bobo_belajar/local/content.dart';
import 'package:bobo_belajar/local/engine.dart';
import 'package:bobo_belajar/local/store.dart';
import 'package:flutter_test/flutter_test.dart';

Content loadContent() => Content(Map<String, dynamic>.from(jsonDecode(File('test/fixtures/sample-content.json').readAsStringSync()) as Map));

Map<String, dynamic> m(Object? v) => Map<String, dynamic>.from(v as Map);

var _n = 0;
Map<String, dynamic> ev(String type, [Map<String, dynamic> data = const {}]) {
  _n++;
  return {'id': 'ev-$type-$_n', 'contract': 1, 'type': type, 'at': '2026-12-01T03:00:${(_n % 60).toString().padLeft(2, '0')}Z', ...data};
}

Future<(LocalEngine, String)> setup({MemoryStore? store}) async {
  final e = LocalEngine(store ?? MemoryStore(), loadContent(), clock: () => DateTime.utc(2026, 12, 1, 3));
  final c = m(await e.parent('POST', '/parent/children', body: {'nickname': 'Nadia', 'grade': 5}));
  return (e, c['id'] as String);
}

void main() {
  test('konteks dunia 3D memakai kurikulum yang ada dan kontrak v1', () async {
    final (e, child) = await setup();
    final ctx = m(await e.student(child, 'GET', '/student/world/context'));
    expect(ctx['contract'], 1);
    expect(m(ctx['child'])['grade'], 5);
    final subjects = (ctx['subjects'] as List).map(m).toList();
    expect(subjects, isNotEmpty);
    for (final s in subjects) {
      expect(['math', 'science', 'language', 'social', 'library'], contains(s['building']));
    }
    final topics = [for (final s in subjects) ...(s['topics'] as List).map(m)];
    final withUnit = topics.where((t) => m(t['unit']).isNotEmpty).toList();
    expect(withUnit, isNotEmpty);
    final unit = m(withUnit.first['unit']);
    expect(m(unit['lesson'])['blocks'], isA<List>());
    for (final q in (unit['questions'] as List).map(m)) {
      expect(['mc', 'tf', 'fill', 'multi'], contains(q['type']));
      expect(q['usage'], 'practice');
    }
  });

  test('event jawaban dunia 3D masuk ke riwayat latihan yang sama dan idempoten', () async {
    final (e, child) = await setup();
    final ctx = m(await e.student(child, 'GET', '/student/world/context'));
    final topic = [for (final s in (ctx['subjects'] as List).map(m)) ...(s['topics'] as List).map(m)].firstWhere((t) => m(t['unit']).isNotEmpty && (m(t['unit'])['questions'] as List).isNotEmpty);
    final q = m((m(topic['unit'])['questions'] as List).first);
    final lesson = m(m(topic['unit'])['lesson']);
    final answer = ev('answer', {'question_id': q['id'], 'topic_id': topic['id'], 'response': {'index': 0, 'text': 'x'}, 'stage': 'practice'});
    final done = ev('lesson_completed', {'lesson_id': lesson['id'], 'topic_id': topic['id'], 'score': 100});
    final result = ev('unit_result', {'topic_id': topic['id'], 'lesson_id': lesson['id'], 'score': 100, 'passed': true});
    final r1 = m(await e.student(child, 'POST', '/student/world/events', body: {'events': [answer, done, result]}));
    expect(r1['imported'], 3);
    final r2 = m(await e.student(child, 'POST', '/student/world/events', body: {'events': [answer, done, result]}));
    expect(r2['imported'], 0);
    expect(r2['skipped'], 3);
    final attempts = await e.store.load('attempts');
    final mine = attempts.values.where((a) => a['child_id'] == child).toList();
    expect(mine.length, 1);
    expect(mine.first['source'], 'dunia3d');
    final les = m(await e.student(child, 'GET', '/student/lessons/${lesson['id']}'));
    expect(les['completed'] ?? m(les['progress'] ?? {})['completed'], isTrue);
    final summary = m(await e.parent('GET', '/parent/children/$child/world'));
    expect(summary['lessons_passed'], 1);
    expect(summary['answers'], 1);
  });

  test('event tidak valid ditolak, hadiah tidak mengubah nilai akademik', () async {
    final (e, child) = await setup();
    final bad = {'id': 'x1', 'contract': 99, 'type': 'answer'};
    final bogus = ev('answer', {'question_id': 999999999, 'response': {'index': 0}});
    final reward = ev('reward', {'kind': 'badge', 'key': 'perfect', 'title': 'Nilai Sempurna'});
    final r = m(await e.student(child, 'POST', '/student/world/events', body: {'events': [bad, bogus, reward]}));
    expect(r['rejected'], 2);
    expect(r['imported'], 1);
    final attempts = await e.store.load('attempts');
    expect(attempts.values.where((a) => a['child_id'] == child), isEmpty);
  });

  test('profil, avatar, waktu belajar tersimpan; profil lama tidak menimpa yang baru', () async {
    final (e, child) = await setup();
    await e.student(child, 'POST', '/student/world/events', body: {
      'events': [
        {'id': 'p2', 'contract': 1, 'type': 'profile', 'at': '2026-12-01T05:00:00Z', 'profile': {'xp': 120, 'badges': ['first_step']}},
        {'id': 'p1', 'contract': 1, 'type': 'profile', 'at': '2026-12-01T04:00:00Z', 'profile': {'xp': 10, 'badges': []}},
        {'id': 's1', 'contract': 1, 'type': 'session', 'at': '2026-12-01T05:00:00Z', 'seconds': 600},
        {'id': 'a1', 'contract': 1, 'type': 'avatar', 'at': '2026-12-01T05:01:00Z', 'avatar': {'hair': 'hijab'}},
      ],
    });
    final ctx = m(await e.student(child, 'GET', '/student/world/context'));
    expect(m(ctx['profile'])['xp'], 120);
    expect(m(m(ctx['profile'])['avatar'])['hair'], 'hijab');
    final s = m(await e.parent('GET', '/parent/children/$child/world'));
    expect(s['seconds_total'], 600);
    expect(s['badges'], ['first_step']);
  });

  test('cadangan menyertakan data dunia 3D dan cadangan 1.10.2 tetap bisa dipulihkan', () async {
    final (e, child) = await setup();
    await e.student(child, 'POST', '/student/world/events', body: {'events': [ev('session', {'seconds': 300})]});
    final backup = m(await e.parent('GET', '/parent/export'));
    expect(m(backup['collections']).containsKey('world_profiles'), isTrue);
    final store2 = MemoryStore();
    final (e2, _) = await setup(store: store2);
    await e2.parent('POST', '/parent/import', body: {'backup': backup});
    final s = m(await e2.parent('GET', '/parent/children/$child/world'));
    expect(s['seconds_total'], 300);
    final old = m(jsonDecode(jsonEncode(backup)));
    final cols = m(old['collections']);
    cols.remove('world_events');
    cols.remove('world_profiles');
    cols.remove('world_results');
    old['collections'] = cols;
    final (e3, _) = await setup(store: MemoryStore());
    final r = m(await e3.parent('POST', '/parent/import', body: {'backup': old}));
    expect(r['restored'], isTrue);
    final s3 = m(await e3.parent('GET', '/parent/children/$child/world'));
    expect(s3['seconds_total'], 0);
  });

  test('menghapus profil anak juga menghapus data dunia 3D', () async {
    final (e, child) = await setup();
    await e.student(child, 'POST', '/student/world/events', body: {'events': [ev('session', {'seconds': 60})]});
    await e.parent('DELETE', '/parent/children/$child');
    expect((await e.store.load('world_events')).values.where((d) => d['child_id'] == child), isEmpty);
    expect((await e.store.load('world_profiles')).values.where((d) => d['child_id'] == child), isEmpty);
  });

  test('laporan orang tua dunia 3D: waktu per gedung, topik sering salah, kegiatan lain', () async {
    final (e, child) = await setup();
    final ctx = m(await e.student(child, 'GET', '/student/world/context'));
    final topic = [for (final s in (ctx['subjects'] as List).map(m)) ...(s['topics'] as List).map(m)].firstWhere((t) => m(t['unit']).isNotEmpty && (m(t['unit'])['questions'] as List).length >= 2);
    final qs = (m(topic['unit'])['questions'] as List).map(m).toList();
    final wrong = {'index': 99, 'indices': [99], 'text': 'zzz-salah'};
    final events = [
      {'id': 'r1', 'contract': 1, 'type': 'enter', 'building': 'math', 'at': '2026-12-01T03:00:00Z'},
      {'id': 'r2', 'contract': 1, 'type': 'answer', 'question_id': qs[0]['id'], 'response': wrong, 'stage': 'practice', 'at': '2026-12-01T03:01:00Z'},
      {'id': 'r3', 'contract': 1, 'type': 'answer', 'question_id': qs[1]['id'], 'response': wrong, 'stage': 'practice', 'at': '2026-12-01T03:02:00Z'},
      {'id': 'r4', 'contract': 1, 'type': 'enter', 'building': 'mengaji', 'at': '2026-12-01T03:10:00Z'},
      {'id': 'r5', 'contract': 1, 'type': 'hijaiyah', 'mode': 'tebak_bunyi', 'score': 6, 'total': 8, 'at': '2026-12-01T03:12:00Z'},
      {'id': 'r6', 'contract': 1, 'type': 'enter', 'building': 'arena', 'at': '2026-12-01T03:15:00Z'},
      {'id': 'r7', 'contract': 1, 'type': 'minigame', 'game': 'hitung', 'score': 7, 'total': 8, 'seconds': 90, 'stopped': false, 'at': '2026-12-01T03:17:00Z'},
      {'id': 'r8', 'contract': 1, 'type': 'story', 'key': 'jujur', 'title': 'Dompet di Taman', 'at': '2026-12-01T03:18:00Z'},
      {'id': 'r9', 'contract': 1, 'type': 'benchmark', 'model': 'HP Uji', 'results': [{'profile': 'high', 'title': 'Tinggi', 'outdoor_avg': 48.0, 'outdoor_min': 30.0, 'room_avg': 58.0, 'room_min': 50.0}], 'at': '2026-12-01T03:19:00Z'},
      {'id': 'r10', 'contract': 1, 'type': 'session', 'seconds': 1200, 'at': '2026-12-01T03:20:00Z'},
    ];
    final r = m(await e.student(child, 'POST', '/student/world/events', body: {'events': events}));
    expect(r['rejected'], 0);
    final s = m(await e.parent('GET', '/parent/children/$child/world'));
    final buildings = (s['buildings'] as List).map(m).toList();
    expect(buildings.firstWhere((b) => b['building'] == 'math')['seconds'], 600);
    expect(buildings.firstWhere((b) => b['building'] == 'mengaji')['seconds'], 300);
    final hard = (s['hard_topics'] as List).map(m).toList();
    expect(hard.length, 1);
    expect(hard.first['wrong'], 2);
    expect(m(s['next_topic'])['topic_id'], hard.first['topic_id']);
    expect(m(s['hijaiyah'])['best'], 6);
    expect(m(s['minigames'])['plays'], 1);
    expect(s['stories'], ['Dompet di Taman']);
    expect((m(s['benchmark'])['results'] as List).length, 1);
  });
}
