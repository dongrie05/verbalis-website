import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:verbalis/core/providers/puzzle_controller.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/l10n/app_localizations.dart';
import 'package:verbalis/pages/calendar_page.dart';
import 'package:verbalis/pages/daily_page.dart';
import 'package:verbalis/pages/history_page.dart';
import 'package:verbalis/pages/home_page.dart';
import 'package:verbalis/pages/settings_page.dart';
import 'package:verbalis/pages/word_search_page.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    
            final router = GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(path: '/', builder: (c, s) => const HomePage()),
                GoRoute(path: '/calendar', builder: (c, s) => const CalendarPage()),
                GoRoute(path: '/daily', builder: (c, s) => const DailyPage()),
                GoRoute(path: '/wordsearch', builder: (c, s) => const WordSearchPage()),
                GoRoute(path: '/history', builder: (c, s) => const HistoryPage()),
                GoRoute(path: '/settings', builder: (c, s) => const SettingsPage()),
              ],
            );

    return MaterialApp.router(
      title: 'Verbalis',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        brightness: settings.isDarkMode ? Brightness.dark : Brightness.light,
      ),
      locale: settings.currentLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        final init = ref.watch(hiveInitProvider);
        return init.when(
          data: (_) => child!,
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Scaffold(
            body: Center(child: Text('Erro de inicialização: $e')),
          ),
        );
      },
    );
  }
}
