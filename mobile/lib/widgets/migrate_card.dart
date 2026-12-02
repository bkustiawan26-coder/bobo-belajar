import 'package:flutter/material.dart';

import '../core/data_migrate.dart';
import '../core/theme.dart';
import 'common.dart';

class MigrateCard extends StatefulWidget {
  const MigrateCard({super.key, required this.importer, this.onDone, this.probe, this.runner});

  final BackupImporter importer;
  final Future<void> Function(MigrateResult result)? onDone;
  final Future<bool> Function()? probe;
  final Future<MigrateResult> Function(BackupImporter importer)? runner;

  @override
  State<MigrateCard> createState() => _MigrateCardState();
}

class _MigrateCardState extends State<MigrateCard> {
  bool _installed = false;
  bool _busy = false;
  MigrateResult? _result;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final installed = await (widget.probe ?? DataMigrate.oldAppInstalled)();
    if (mounted) {
      setState(() => _installed = installed);
    }
  }

  Future<void> _run() async {
    setState(() => _busy = true);
    final r = await (widget.runner ?? DataMigrate.fromOldApp)(widget.importer);
    await widget.onDone?.call(r);
    if (mounted) {
      setState(() {
        _busy = false;
        _result = r;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_installed) {
      return const SizedBox.shrink();
    }
    final r = _result;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Text('📦', style: TextStyle(fontSize: 28)),
            SizedBox(width: 10),
            Expanded(child: Text('Lanjutkan data dari BOBO Belajar?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Palette.ink))),
          ]),
          const SizedBox(height: 8),
          const Text('BOBO Belajar terpasang di HP ini. Salin profil anak dan riwayat belajarnya ke BOBO Belajar 3D supaya bisa langsung lanjut.', style: TextStyle(fontSize: 14, color: Palette.muted, height: 1.4)),
          if (r != null) ...[
            const SizedBox(height: 10),
            Notice(r.message, fg: r.ok ? const Color(0xFF14532D) : Palette.warnInk, bg: r.ok ? const Color(0xFFDCFCE7) : Palette.warnSoft),
          ],
          if (r == null || !r.ok) ...[
            const SizedBox(height: 12),
            PrimaryButton(label: 'Ambil data dari BOBO Belajar', icon: Icons.download_rounded, busy: _busy, onPressed: _busy ? null : _run),
          ],
        ]),
      ),
    );
  }
}
