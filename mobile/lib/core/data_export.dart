import 'dart:convert';

import 'package:flutter/services.dart';

import '../local/engine.dart';

const boboBelajar3dPackage = 'id.bobo.bobo_belajar3d';

class ExportRequest {
  const ExportRequest({required this.caller, required this.trusted});

  final String caller;
  final bool trusted;

  bool get needsPin => !trusted;
}

class DataExport {
  static const channel = MethodChannel('id.bobo/export');

  static Future<ExportRequest?> pending() async {
    try {
      final r = await channel.invokeMapMethod<String, dynamic>('pending');
      if (r == null) {
        return null;
      }
      final caller = '${r['caller'] ?? ''}';
      if (caller != boboBelajar3dPackage) {
        return null;
      }
      return ExportRequest(caller: caller, trusted: r['trusted'] == true);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<String> payload(LocalEngine engine) async => jsonEncode(await engine.exportBackup());

  static Future<bool> deliver(String json) async {
    try {
      return await channel.invokeMethod<bool>('deliver', {'json': json}) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> cancel() async {
    try {
      await channel.invokeMethod<bool>('cancel');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}
