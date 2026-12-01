import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../core/models.dart';

class WorldOutcome {
  const WorldOutcome({required this.opened, this.imported = 0, this.message});

  final bool opened;
  final int imported;
  final String? message;
}

class WorldBridge {
  WorldBridge._();

  static const channel = MethodChannel('id.bobo/world');
  static bool? _available;
  static bool _busy = false;

  static Future<bool> available() async {
    if (_available != null) {
      return _available!;
    }
    try {
      _available = (await channel.invokeMethod<bool>('available')) ?? false;
    } on MissingPluginException {
      _available = false;
    } on PlatformException {
      _available = false;
    }
    return _available!;
  }

  static void resetForTest({bool? available}) {
    _available = available;
    _busy = false;
  }

  static Future<WorldOutcome> open(AppState app, {int? topicId, String? building}) async {
    if (_busy) {
      return const WorldOutcome(opened: false, message: 'Dunia 3D sedang dibuka.');
    }
    if (!await available()) {
      return const WorldOutcome(opened: false, message: 'Dunia 3D belum tersedia di perangkat ini.');
    }
    _busy = true;
    try {
      await importPending(app);
      final query = <String, String>{if (topicId != null) 'topic_id': '$topicId', if (building != null) 'building': building};
      final ctx = asMap(await app.student('GET', '/student/world/context', query: query));
      await channel.invokeMethod<Object?>('open', {'context': jsonEncode(ctx)});
      final n = await importPending(app);
      return WorldOutcome(opened: true, imported: n);
    } on PlatformException catch (e) {
      final n = await importPending(app);
      return WorldOutcome(opened: false, imported: n, message: e.message ?? 'Dunia 3D tidak bisa dibuka.');
    } finally {
      _busy = false;
    }
  }

  static Future<int> importPending(AppState app) async {
    if (!await available() || app.child == null) {
      return 0;
    }
    List<Object?> lines;
    try {
      lines = (await channel.invokeMethod<List<Object?>>('events')) ?? const [];
    } on PlatformException {
      return 0;
    }
    if (lines.isEmpty) {
      return 0;
    }
    final byChild = <String, List<Map<String, dynamic>>>{};
    for (final raw in lines) {
      try {
        final decoded = jsonDecode(raw.toString());
        if (decoded is Map) {
          final ev = Map<String, dynamic>.from(decoded);
          byChild.putIfAbsent((ev['child_id'] as String?) ?? app.child!.id, () => []).add(ev);
        }
      } catch (_) {}
    }
    var total = 0;
    for (final entry in byChild.entries) {
      if (entry.key != app.child!.id) {
        continue;
      }
      final r = asMap(await app.student('POST', '/student/world/events', body: {'events': entry.value}));
      total += ((r['imported'] as num?) ?? 0).toInt();
    }
    if (byChild.keys.every((k) => k == app.child!.id)) {
      await channel.invokeMethod<Object?>('clear', {'count': lines.length});
    }
    return total;
  }
}

class WorldLauncher {
  static Future<void> launch(BuildContext context, AppState app, {int? topicId, String? building}) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final r = await WorldBridge.open(app, topicId: topicId, building: building);
    if (r.message != null) {
      messenger?.showSnackBar(SnackBar(content: Text(r.message!)));
    } else if (r.imported > 0) {
      messenger?.showSnackBar(const SnackBar(content: Text('Kemajuan dari Dunia 3D sudah tersimpan.')));
    }
    app.refresh();
  }
}
