import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:smart_traveler/screens/splash_screen_with_logo.dart';

import 'providers/theme_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/travel_provider.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/about_screen.dart';
import 'screens/overlay_screen.dart';
import 'screens/result_screen.dart';

class SmartTravelerApp extends StatefulWidget {
  const SmartTravelerApp({super.key});

  @override
  State<SmartTravelerApp> createState() => _SmartTravelerAppState();
}

class _SmartTravelerAppState extends State<SmartTravelerApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();

    // Toujours démarrer par le splash
    _router = GoRouter(
      initialLocation: '/splash',
      redirect: (context, state) {
        final travel = context.read<TravelProvider>();

        // Redirection vers /result après une traduction
        if (travel.lastScanResult != null &&
            state.matchedLocation != '/result') {
          return '/result';
        }
        return null;
      },
      routes: [
        // Splash — décide vers où naviguer après
        GoRoute(
          path: '/splash',
          builder: (_, __) => const SplashScreenWithLogo(),
        ),
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/scan', builder: (_, __) => const ScanScreen()),
        GoRoute(path: '/overlay', builder: (_, __) => const OverlayScreen()),
        GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        GoRoute(path: '/about', builder: (_, __) => const AboutScreen()),
        GoRoute(
          path: '/result',
          builder: (_, state) {
            final travel = context.read<TravelProvider>();
            final scan = travel.lastScanResult!;
            travel.setLastScanResult(null);
            return ResultScreen(result: scan);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeP = context.watch<ThemeProvider>();
    final settingsP = context.watch<SettingsProvider>();

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Smart Traveler',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr'),
        Locale('en'),
        Locale('ar'),
      ],
      locale: settingsP.appLocale,
      themeMode: themeP.mode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2563EB),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2563EB),
        brightness: Brightness.dark,
      ),
      routerConfig: _router,
    );
  }
}