import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/nila_app.dart';

const String _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://gxbsztrnupxamrzyiopz.supabase.co',
);
const String _supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
  defaultValue: 'sb_publishable_J6bWW-UOe4x9TM-_RqMtLQ_3FbuogX9',
);

/// Returns a human-readable error if Supabase build-time config is missing or
/// malformed, or `null` when both URL and key are valid.
String? validateSupabaseConfig({
  required String url,
  required String publishableKey,
}) {
  final trimmedUrl = url.trim();
  final trimmedKey = publishableKey.trim();

  if (trimmedUrl.isEmpty && trimmedKey.isEmpty) {
    return 'Missing SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.';
  }
  if (trimmedUrl.isEmpty) {
    return 'Missing SUPABASE_URL.';
  }

  final uri = Uri.tryParse(trimmedUrl);
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    return 'Invalid SUPABASE_URL: "$trimmedUrl". Expected a full http(s) URL with a host.';
  }

  if (trimmedKey.isEmpty) {
    return 'Missing SUPABASE_PUBLISHABLE_KEY.';
  }

  return null;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final configError = validateSupabaseConfig(
    url: _supabaseUrl,
    publishableKey: _supabasePublishableKey,
  );

  if (configError != null) {
    debugPrint(
      'NILA configuration error: $configError '
      'Pass --dart-define=SUPABASE_URL=... and '
      '--dart-define=SUPABASE_PUBLISHABLE_KEY=... when running or building.',
    );
    runApp(NilaApp(configurationError: configError));
    return;
  }

  await Supabase.initialize(
    url: _supabaseUrl.trim(),
    publishableKey: _supabasePublishableKey.trim(),
  );

  runApp(const NilaApp());
}