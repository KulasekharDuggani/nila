import 'package:flutter/material.dart';
import 'theme/nila_colors.dart';
import '../features/security/security_gate.dart';

class NilaApp extends StatelessWidget {
  const NilaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NILA',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: NilaColors.background,
        colorScheme: const ColorScheme.dark(
          primary: NilaColors.primaryBlue,
          secondary: NilaColors.safetyGreen,
          surface: NilaColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: NilaColors.textPrimary,
        ),
        useMaterial3: true,
      ),
      home:const SecurityGate(),
    );
  }
}

class NilaHomePage extends StatelessWidget {
  const NilaHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'NILA',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: const Center(
        child: Text(
          'Your space. Your dreams. Your people. Your safety.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            color: Colors.white70,
          ),
        ),
      ),
    );
  }
}