import 'dart:convert';

import 'package:flutter/services.dart';

import 'api.dart';

const boboBelajarPackage = 'id.bobo.bobo_belajar';

enum MigrateStatus { done, cancelled, empty, invalid, oldVersion, notInstalled, failed }

typedef BackupImporter = Future<Map<String, dynamic>> Function(Map<String, dynamic> backup);

class MigrateResult {
  const MigrateResult(this.status, {this.children = 0, this.detail});

  final MigrateStatus status;
  final int children;
  final String? detail;

  bool get ok => status == MigrateStatus.done;

  String get message => switch (status) {
        MigrateStatus.done => '$children profil anak dari BOBO Belajar sudah dipindahkan.',
        MigrateStatus.cancelled => 'Pemindahan data dibatalkan.',
        MigrateStatus.empty => 'BOBO Belajar belum punya profil anak untuk dipindahkan.',
        MigrateStatus.invalid => 'Data dari BOBO Belajar tidak bisa dibaca.',
        MigrateStatus.oldVersion => 'Perbarui BOBO Belajar ke versi 1.10.3 dulu, lalu coba lagi. Bisa juga pakai Buat cadangan di BOBO Belajar lalu Pulihkan dari cadangan di sini.',
        MigrateStatus.notInstalled => 'BOBO Belajar tidak ditemukan di HP ini.',
        MigrateStatus.failed => 'Pemindahan data gagal. Coba lagi atau pakai cadangan manual.',
      };
}

class DataMigrate {
  static const channel = MethodChannel('id.bobo/migrate');

  static Future<bool> oldAppInstalled() async {
    try {
      return await channel.invokeMethod<bool>('installed') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<MigrateResult> fromOldApp(BackupImporter importer) async {
    final String? raw;
    try {
      raw = await channel.invokeMethod<String>('request');
    } on MissingPluginException {
      return const MigrateResult(MigrateStatus.notInstalled);
    } on PlatformException catch (e) {
      return switch (e.code) {
        'old_version' => const MigrateResult(MigrateStatus.oldVersion),
        'not_installed' => const MigrateResult(MigrateStatus.notInstalled),
        _ => MigrateResult(MigrateStatus.failed, detail: e.message),
      };
    }
    return importRaw(raw, importer);
  }

  static Future<MigrateResult> importRaw(String? raw, BackupImporter importer) async {
    if (raw == null) {
      return const MigrateResult(MigrateStatus.cancelled);
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return const MigrateResult(MigrateStatus.invalid);
    }
    if (decoded is! Map || decoded['app'] != 'bobo-belajar') {
      return const MigrateResult(MigrateStatus.invalid);
    }
    final backup = Map<String, dynamic>.from(decoded);
    final cols = backup['collections'];
    final kids = cols is Map ? cols['children'] : null;
    if (kids is! Map || kids.isEmpty) {
      return const MigrateResult(MigrateStatus.empty);
    }
    try {
      final r = await importer(backup);
      return MigrateResult(MigrateStatus.done, children: (r['children'] as num?)?.toInt() ?? kids.length);
    } on ApiException catch (e) {
      return MigrateResult(MigrateStatus.invalid, detail: e.message);
    }
  }
}
