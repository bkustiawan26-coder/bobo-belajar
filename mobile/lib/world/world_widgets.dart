import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../core/theme.dart';
import 'world_bridge.dart';

class WorldCard extends StatelessWidget {
  const WorldCard({super.key, required this.theme});

  final BandTheme theme;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: WorldBridge.available(),
      builder: (context, snap) {
        if (snap.data != true) {
          return const SizedBox.shrink();
        }
        final app = context.read<AppState>();
        return Material(
          color: const Color(0xFF1E3A8A),
          borderRadius: BorderRadius.circular(theme.radius),
          child: InkWell(
            key: const Key('world-card'),
            borderRadius: BorderRadius.circular(theme.radius),
            onTap: () => WorldLauncher.launch(context, app),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: const Color(0xFFFBBF24), borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.travel_explore_rounded, color: Color(0xFF1E3A8A), size: 32),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Dunia Belajar 3D', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                    SizedBox(height: 4),
                    Text('Jelajahi sekolah BOBO, temui guru, dan belajar lewat peraga 3D.', style: TextStyle(fontSize: 13, color: Color(0xFFDBEAFE), height: 1.4)),
                  ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ]),
            ),
          ),
        );
      },
    );
  }
}

class WorldButton extends StatelessWidget {
  const WorldButton({super.key, required this.topicId, required this.theme});

  final int topicId;
  final BandTheme theme;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: WorldBridge.available(),
      builder: (context, snap) {
        if (snap.data != true) {
          return const SizedBox.shrink();
        }
        final app = context.read<AppState>();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: FilledButton.icon(
            key: const Key('world-lesson-button'),
            onPressed: () => WorldLauncher.launch(context, app, topicId: topicId),
            icon: const Icon(Icons.view_in_ar_rounded, size: 20),
            label: const Text('Belajar topik ini di Dunia 3D'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: const Color(0xFF1E3A8A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(theme.radiusSmall)),
            ),
          ),
        );
      },
    );
  }
}

class WorldInsights extends StatelessWidget {
  const WorldInsights({super.key, required this.data});

  final Map<String, dynamic> data;

  String _dur(int s) {
    final m = (s / 60).round();
    if (m < 60) {
      return '$m menit';
    }
    return '${m ~/ 60} jam ${m % 60} menit';
  }

  @override
  Widget build(BuildContext context) {
    final results = (data['results'] as List? ?? const []).cast<Map>();
    final badges = (data['badges'] as List? ?? const []).length;
    final total = (data['seconds_total'] as num? ?? 0).toInt();
    if (total == 0 && results.isEmpty) {
      return const Text('Anak belum masuk Dunia Belajar 3D.', style: TextStyle(fontSize: 14, color: Palette.muted));
    }
    final answers = (data['answers'] as num? ?? 0).toInt();
    final correct = (data['answers_correct'] as num? ?? 0).toInt();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Waktu belajar: hari ini ${_dur((data['seconds_today'] as num? ?? 0).toInt())} · 7 hari ${_dur((data['seconds_week'] as num? ?? 0).toInt())} · total ${_dur(total)}', style: const TextStyle(fontSize: 14, height: 1.5)),
      const SizedBox(height: 4),
      Text('Pelajaran tuntas di dunia 3D: ${data['lessons_passed']} · Jawaban: $correct benar dari $answers', style: const TextStyle(fontSize: 14, height: 1.5)),
      const SizedBox(height: 4),
      Text('Penghargaan permainan (terpisah dari nilai): Level ${data['level']} · ${data['xp']} XP · $badges lencana', style: const TextStyle(fontSize: 13, color: Palette.muted, height: 1.5)),
      if (results.isNotEmpty) ...[
        const SizedBox(height: 10),
        const Text('Hasil asesmen unit terbaru', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        for (final r in results.take(5))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              Icon(r['passed'] == true ? Icons.check_circle_rounded : Icons.timelapse_rounded, size: 18, color: r['passed'] == true ? const Color(0xFF15803D) : const Color(0xFFB45309)),
              const SizedBox(width: 8),
              Expanded(child: Text('${r['topic']}', style: const TextStyle(fontSize: 14))),
              Text('terbaik ${r['best_score']} · ${r['attempts']}x', style: const TextStyle(fontSize: 13, color: Palette.muted)),
            ]),
          ),
      ],
    ]);
  }
}
