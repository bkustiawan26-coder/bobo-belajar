import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'core/theme.dart';
import 'screens/child/child_shell.dart';
import 'screens/export_screen.dart';
import 'screens/parent/parent_shell.dart';
import 'screens/profiles_screen.dart';
import 'screens/setup_screens.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final views = WidgetsBinding.instance.platformDispatcher.views;
  final view = views.isEmpty ? null : views.first;
  final tablet = view != null && isTabletSize(view.physicalSize / view.devicePixelRatio);
  SystemChrome.setPreferredOrientations(tablet ? DeviceOrientation.values : [DeviceOrientation.portraitUp]);
  runApp(ChangeNotifierProvider(create: (_) => AppState()..init(), child: const BoboApp()));
}

class BoboApp extends StatelessWidget {
  const BoboApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BOBO Belajar',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _Root(),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final mode = context.select<AppState, AppMode>((s) => s.mode);
    final error = context.select<AppState, Object?>((s) => s.loadError);
    final exporting = context.select<AppState, bool>((s) => s.exportRequest != null && s.mode != AppMode.loading);
    if (exporting) {
      return const ExportScreen();
    }
    final Widget screen = switch (mode) {
      AppMode.loading => Scaffold(body: Center(child: error == null ? const CircularProgressIndicator() : Padding(padding: const EdgeInsets.all(24), child: Text('Materi aplikasi gagal dimuat: $error', textAlign: TextAlign.center)))),
      AppMode.setup => const SetupScreen(),
      AppMode.profiles => const ProfilesScreen(),
      AppMode.child => const ChildShell(),
      AppMode.parent => const ParentShell(),
    };
    return AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: KeyedSubtree(key: ValueKey(mode), child: screen));
  }
}
