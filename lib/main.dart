// lib/main.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:election_app/providers/voter_provider.dart';
import 'package:election_app/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('hi'), Locale('mr')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => VoterProvider(),
      child: MaterialApp(
        title: 'Election App',
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Poppins',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF005A9C),
            secondary: const Color(0xFFE87722),
            background: const Color(0xFFF4F7FC),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF005A9C),
            foregroundColor: Colors.white,
            elevation: 2,
            titleTextStyle: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 20,
                fontWeight: FontWeight.w600),
          ),
          // THIS IS THE ONLY LINE THAT CHANGED
          cardTheme: CardThemeData(
            elevation: 2,
            color: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          scaffoldBackgroundColor: const Color(0xFFF4F7FC),
        ),
        debugShowCheckedModeBanner: false,
        home: const HomeScreen(),
      ),
    );
  }
}
