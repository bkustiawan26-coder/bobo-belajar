import 'package:bobo_belajar/app_state.dart';
import 'package:bobo_belajar/core/theme.dart';
import 'package:bobo_belajar/world/world_bridge.dart';
import 'package:bobo_belajar/world/world_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final theme = BandTheme.forGrade(4);

  Widget host(Widget child) => ChangeNotifierProvider(create: (_) => AppState(), child: MaterialApp(home: Scaffold(body: child)));

  testWidgets('kartu Dunia 3D tersembunyi jika paket 3D tidak ada', (tester) async {
    WorldBridge.resetForTest();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(WorldBridge.channel, null);
    await tester.pumpWidget(host(WorldCard(theme: theme)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('world-card')), findsNothing);
  });

  testWidgets('kartu dan tombol Dunia 3D muncul jika paket 3D tersedia', (tester) async {
    WorldBridge.resetForTest();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(WorldBridge.channel, (call) async {
      if (call.method == 'available') {
        return true;
      }
      return null;
    });
    await tester.pumpWidget(host(Column(children: [WorldCard(theme: theme), WorldButton(topicId: 1, theme: theme)])));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('world-card')), findsOneWidget);
    expect(find.byKey(const Key('world-lesson-button')), findsOneWidget);
    expect(find.text('Dunia Belajar 3D'), findsOneWidget);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(WorldBridge.channel, null);
  });

  testWidgets('ringkasan orang tua memisahkan penghargaan dari nilai', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: WorldInsights(data: const {
      'seconds_total': 1800, 'seconds_today': 600, 'seconds_week': 1800, 'lessons_passed': 2, 'answers': 10, 'answers_correct': 8, 'xp': 140, 'level': 2, 'badges': ['first_step'],
      'results': [{'topic': 'Mengenal pecahan', 'best_score': 100, 'last_score': 80, 'passed': true, 'attempts': 2}],
    }))));
    expect(find.textContaining('terpisah dari nilai'), findsOneWidget);
    expect(find.textContaining('Mengenal pecahan'), findsOneWidget);
    expect(find.textContaining('8 benar dari 10'), findsOneWidget);
  });
}
