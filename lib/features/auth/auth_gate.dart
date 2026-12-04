import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/security/nila_auth_service.dart';
import '../security/security_gate.dart';
import 'auth_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = NilaAuthService.instance;
    final currentSession = Supabase.instance.client.auth.currentSession;

    return StreamBuilder<AuthState>(
      initialData: AuthState(
        AuthChangeEvent.initialSession,
        currentSession,
      ),
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        final session = snapshot.data?.session;

        if (session != null) {
          return SecurityGate(
            key: ValueKey('security_gate_${session.user.id}'),
          );
        }

        return const AuthScreen();
      },
    );
  }
}