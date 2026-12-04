import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

class NilaAuthService {
  NilaAuthService._();

  static final NilaAuthService instance = NilaAuthService._();

  SupabaseClient get _supabase => Supabase.instance.client;

  String? _sessionEmail;
  String? _sessionPassword;
  bool _authenticatedThisLaunch = false;

  /// Currently signed-in Supabase user.
  User? get currentUser {
    try {
      return _supabase.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Whether a Supabase user is currently signed in.
  bool get isSignedIn => currentUser != null;

  /// In-memory password from the current sign-in/sign-up, used only to bind
  /// biometric login without asking the user to re-enter it in the same session.
  String? get sessionPassword => _sessionPassword;

  String? get sessionEmail => _sessionEmail;

  /// True after an explicit sign-in/sign-up on AuthScreen in this app launch.
  bool get authenticatedThisLaunch => _authenticatedThisLaunch;

  void markAuthenticatedThisLaunch() {
    _authenticatedThisLaunch = true;
  }

  /// Stream of authentication state changes.
  Stream<AuthState> get authStateChanges =>
      _supabase.auth.onAuthStateChange;

  /// Create a new account using email and password.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final response = await _supabase.auth.signUp(
      email: trimmedEmail,
      password: password,
    );

    if (response.user != null) {
      _sessionEmail = trimmedEmail;
      _sessionPassword = password;
      if (response.session != null) {
        _authenticatedThisLaunch = true;
      }
    }

    return response;
  }

  /// Sign in using email and password.
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final response = await _supabase.auth.signInWithPassword(
      email: trimmedEmail,
      password: password,
    );

    if (response.user != null) {
      _sessionEmail = trimmedEmail;
      _sessionPassword = password;
      _authenticatedThisLaunch = true;
    }

    return response;
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    _sessionEmail = null;
    _sessionPassword = null;
    _authenticatedThisLaunch = false;
    await _supabase.auth.signOut();
  }

  /// Send a password recovery email.
  Future<void> sendPasswordReset({
    required String email,
  }) async {
    await _supabase.auth.resetPasswordForEmail(
      email.trim(),
    );
  }
}