import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:numix/core/theme/app_theme.dart';
import 'package:numix/features/home/screens/home_screen.dart';
import 'package:numix/features/settings/providers/settings_notifier.dart'
    show settingsProvider;

class NumixApp extends ConsumerWidget {
  const NumixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch settings for theme
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Numix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: settings.theme == 'system'
          ? ThemeMode.system
          : settings.theme == 'dark'
          ? ThemeMode.dark
          : ThemeMode.light,
      home: const HomeScreen(),
    );
  }
}
