import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  bool _busy = false;

  Future<bool> _askPin() async {
    final app = context.read<AppState>();
    final ctl = TextEditingController();
    String? error;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('PIN orang tua'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Tanda tangan aplikasi tidak sama. Masukkan PIN orang tua untuk mengizinkan penyalinan data.'),
            const SizedBox(height: 12),
            TextField(
              controller: ctl,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              autofocus: true,
              decoration: InputDecoration(labelText: 'PIN', counterText: '', errorText: error),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                try {
                  await app.engine.verifyPin(ctl.text);
                  if (ctx.mounted) {
                    Navigator.pop(ctx, true);
                  }
                } on ApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Izinkan'),
            ),
          ],
        ),
      ),
    );
    ctl.dispose();
    return ok == true;
  }

  Future<void> _answer(bool allow) async {
    if (_busy) {
      return;
    }
    final app = context.read<AppState>();
    final req = app.exportRequest;
    if (req == null) {
      return;
    }
    if (allow && req.needsPin && !await _askPin()) {
      return;
    }
    setState(() => _busy = true);
    await app.answerExport(allow);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final req = app.exportRequest;
    final kids = app.children;
    final empty = kids.isEmpty;
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: kFormMaxWidth,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 24),
            const Center(child: Text('📦', style: TextStyle(fontSize: 64))),
            const SizedBox(height: 16),
            Text(
              empty ? 'Belum ada data untuk disalin' : 'BOBO Belajar 3D ingin menyalin data belajar',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Palette.ink),
            ),
            const SizedBox(height: 10),
            Text(
              empty
                  ? 'Belum ada profil anak di BOBO Belajar. Buat profil di BOBO Belajar 3D saja.'
                  : '${kids.length} profil anak: ${kids.map((c) => c.nickname).join(', ')}. Izinkan?',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, color: Palette.inkSoft),
            ),
            const SizedBox(height: 16),
            if (!empty)
              const Notice('Profil, riwayat belajar, dan nilai akan disalin ke BOBO Belajar 3D di HP ini. Data di BOBO Belajar tetap ada.', fg: Palette.inkSoft, bg: Color(0xFFF1F5F9)),
            if (!empty && req != null && req.needsPin) ...[
              const SizedBox(height: 10),
              const Notice('Perlu PIN orang tua karena tanda tangan kedua aplikasi berbeda.'),
            ],
            const SizedBox(height: 24),
            if (!empty) PrimaryButton(label: 'Izinkan', icon: Icons.check_rounded, busy: _busy, onPressed: () => _answer(true)),
            const SizedBox(height: 10),
            SecondaryButton(label: empty ? 'Tutup' : 'Tolak', onPressed: _busy ? null : () => _answer(false)),
          ]),
        ),
      ),
    );
  }
}
