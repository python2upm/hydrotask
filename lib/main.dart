import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/hydro_viewmodel.dart';
import 'theme/app_theme.dart';
import 'screens/app_shell.dart';
import 'screens/auth_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => HydroViewModel(),
      child: const HydroTrackApp(),
    ),
  );
}

class HydroTrackApp extends StatelessWidget {
  const HydroTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HydroViewModel>();
    return MaterialApp(
      title: 'HydroTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: state.themeMode,
      home: state.isAuthenticated ? const AppShell() : const AuthScreen(),
    );
  }
}
