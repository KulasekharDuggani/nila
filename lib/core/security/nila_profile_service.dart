import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/social/services/nila_identity_service.dart';

class NilaProfileService {
  NilaProfileService._();

  static final NilaProfileService instance = NilaProfileService._();

  final NilaIdentityService _identityService = NilaIdentityService();

  SupabaseClient get _supabase => Supabase.instance.client;

  /// Returns the currently authenticated user's profile.
  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final user = _supabase.auth.currentUser;

    debugPrint('NILA: Supabase auth user ID = ${user?.id}');

    if (user == null) {
      return null;
    }

    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return response;
  }

  /// Creates a cloud profile using the existing NILA ID.
  Future<Map<String, dynamic>> createProfile({
    String? username,
    String? displayName,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user.');
    }

    final existingProfile = await getCurrentProfile();

    if (existingProfile != null) {
      return existingProfile;
    }

    final nilaId = await _identityService.getOrCreateNilaId();

    final response = await _supabase
        .from('profiles')
        .insert({
          'id': user.id,
          'nila_id': nilaId,
          'username': username,
          'display_name': displayName,
        })
        .select()
        .single();

    return response;
  }

  /// Updates the currently authenticated user's profile.
  /// If the profile row does not exist yet, it creates it cleanly.
  Future<Map<String, dynamic>> updateProfile({
    String? username,
    String? displayName,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user.');
    }

    final currentProfile = await getCurrentProfile();

    // If profile does not exist for this authenticated user, create it.
    if (currentProfile == null) {
      debugPrint('NILA: No profile found for ${user.id}. Creating new profile row.');
      return await createProfile(
        username: username,
        displayName: displayName,
      );
    }

    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    if (username != null) {
      updates['username'] = username;
    }

    if (displayName != null) {
      updates['display_name'] = displayName;
    }

    await _supabase
        .from('profiles')
        .update(updates)
        .eq('id', user.id);

    final updatedProfile = await getCurrentProfile();

    debugPrint(
      'NILA: Profile after update = $updatedProfile',
    );

    if (updatedProfile == null) {
      throw Exception('Profile could not be loaded after updating.');
    }

    return updatedProfile;
  }
}