import 'dart:async';

import 'package:flutter/material.dart';

import 'theme/nila_colors.dart';
import 'theme/nila_spacing.dart';
import 'theme/nila_text_style.dart';
import 'theme/nila_appearance_service.dart';
import 'widgets/nila_logo.dart';
import '../features/auth/auth_gate.dart';

class NilaApp extends StatefulWidget {
  final String? configurationError;

  const NilaApp({
    super.key,
    this.configurationError,
  });

  @override
  State<NilaApp> createState() => _NilaAppState();
}

class _NilaAppState extends State<NilaApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(NilaAppearanceService.instance.load());
  }

  @override
  void didChangePlatformBrightness() {
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF080B10) : const Color(0xFFF5F7FA),
      colorScheme: isDark
          ? const ColorScheme.dark(
              primary: Color(0xFF2979FF),
              secondary: Color(0xFF35C759),
              surface: Color(0xFF11161D),
            )
          : const ColorScheme.light(
              primary: Color(0xFF1F66D5),
              secondary: Color(0xFF1B873B),
              surface: Color(0xFFFFFFFF),
            ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor:
            isDark ? const Color(0xFFF5F7FA) : const Color(0xFF17202B),
      ),
      useMaterial3: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<NilaThemeMode>(
      valueListenable: NilaAppearanceService.instance.mode,
      builder: (context, mode, _) {
        final systemBrightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        final brightness = switch (mode) {
          NilaThemeMode.dark => Brightness.dark,
          NilaThemeMode.light => Brightness.light,
          NilaThemeMode.system => systemBrightness,
        };
        NilaColors.setBrightness(brightness);

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'NILA',
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: switch (mode) {
            NilaThemeMode.dark => ThemeMode.dark,
            NilaThemeMode.light => ThemeMode.light,
            NilaThemeMode.system => ThemeMode.system,
          },
          home: widget.configurationError != null
              ? _SupabaseConfigErrorScreen(error: widget.configurationError!)
              : const AuthGate(),
        );
      },
    );
  }
}

class _SupabaseConfigErrorScreen extends StatelessWidget {
  final String error;

  const _SupabaseConfigErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(NilaSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: NilaSpacing.xl),
               Row(
                children: [
                  NilaLogo(size: 36),
                  SizedBox(width: NilaSpacing.sm),
                  Text('NILA', style: NilaTextStyles.appTitle),
                ],
              ),
              const SizedBox(height: NilaSpacing.xl),
               Text(
                'Configuration required.',
                style: NilaTextStyles.greeting,
              ),
              const SizedBox(height: NilaSpacing.md),
              Text(
                error,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: NilaSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(NilaSpacing.md),
                decoration: BoxDecoration(
                  color: NilaColors.surface,
                  borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
                ),
                child:  Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to fix',
                      style: NilaTextStyles.sectionTitle,
                    ),
                    SizedBox(height: NilaSpacing.sm),
                    Text(
                      'Run or build the app with your Supabase credentials:\n\n'
                      'flutter run '
                      '--dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co '
                      '--dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_KEY',
                      style: NilaTextStyles.body,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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