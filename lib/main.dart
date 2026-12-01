import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'providers/favoris_provider.dart';
import 'providers/langue_provider.dart';
import 'providers/profil_provider.dart';
import 'screens/accueil_screen.dart';
import 'theme/chatt_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChattRacine());
}

class ChattRacine extends StatelessWidget {
  const ChattRacine({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => FavorisProvider()),
        ChangeNotifierProvider(create: (_) => LangueProvider()),
        ChangeNotifierProvider(create: (_) => ProfilProvider()),
      ],
      child: const ChattApp(),
    );
  }
}

class ChattApp extends StatelessWidget {
  const ChattApp({super.key});

  @override
  Widget build(BuildContext context) {
    final langue = context.watch<LangueProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'CHATT',
      debugShowCheckedModeBanner: false,
      theme: Chatt.theme(),
      darkTheme: Chatt.darkTheme(),
      themeMode: themeProvider.themeMode,
      scrollBehavior: const ChattScrollBehavior(),
      locale: langue.locale,
      supportedLocales: const [
        Locale('fr'),
        Locale('en'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AccueilScreen(),
    );
  }
}
