// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(supabaseClientProvider));
});

class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  String get _uid => requireUserId(_client);

  /// Fetches the current user's profile. The row is created by a DB trigger on
  /// signup; if it is somehow missing we upsert a default so the app recovers.
  Future<Profile> fetchProfile() async {
    try {
      final row = await _client
          .from('profiles')
          .select()
          .eq('id', _uid)
          .maybeSingle();
      if (row == null) {
        final inserted = await _client
            .from('profiles')
            .insert({'id': _uid, 'monthly_salary': 0})
            .select()
            .single();
        return Profile.fromMap(inserted);
      }
      return Profile.fromMap(row);
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<Profile> updateSalary(double salary, {String? fullName}) async {
    try {
      final payload = <String, dynamic>{
        'monthly_salary': salary,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };
      if (fullName != null) payload['full_name'] = fullName;
      final row = await _client
          .from('profiles')
          .update(payload)
          .eq('id', _uid)
          .select()
          .single();
      return Profile.fromMap(row);
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Persists the user's display currency (ISO code, e.g. `USD`).
  Future<Profile> updateCurrency(String currencyCode) async {
    try {
      final row = await _client
          .from('profiles')
          .update({
            'currency': currencyCode,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', _uid)
          .select()
          .single();
      return Profile.fromMap(row);
    } catch (e) {
      throw mapError(e);
    }
  }
}

/// Current user's profile. Kept fresh; invalidate after editing salary.
final profileProvider = FutureProvider<Profile>((ref) {
  return ref.watch(profileRepositoryProvider).fetchProfile();
});
