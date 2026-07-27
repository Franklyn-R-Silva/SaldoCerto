// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/offline/offline_entities.dart';
import 'package:saldocerto/core/offline/offline_gateway.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/profile/domain/models/profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

class ProfileRepository {
  ProfileRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;

  String get _uid => requireUserId(_client);

  /// Fetches the current user's profile. The row is created by a DB trigger on
  /// signup; if it is somehow missing we upsert a default so the app recovers.
  /// Offline, the last mirrored profile is served instead.
  Future<Profile> fetchProfile() {
    return _gateway.readOne(
      entity: kEntityProfiles,
      userId: _uid,
      id: _uid,
      remote: () async {
        final row = await _client.from('profiles').select().eq('id', _uid).maybeSingle();
        if (row == null) {
          return await _client.from('profiles').insert({'id': _uid, 'monthly_salary': 0}).select().single();
        }
        return row;
      },
      fromMap: Profile.fromMap,
    );
  }

  Future<Profile> updateSalary(double salary, {String? fullName}) async {
    final payload = <String, dynamic>{'monthly_salary': salary, 'updated_at': DateTime.now().toUtc().toIso8601String()};
    if (fullName != null) payload['full_name'] = fullName;
    await _gateway.update(kEntityProfiles, _uid, _uid, payload);
    return fetchProfile();
  }

  /// Records the set of guided tours the user has already seen. Rides the
  /// offline gateway (queued + synced when offline), so tutorial progress
  /// persists cross-device without blocking on the network.
  Future<void> setTutorialsSeen(List<String> ids) =>
      _gateway.update(kEntityProfiles, _uid, _uid, {'tutorials_seen': ids});

  /// Arms (or disarms) auto-tours, optionally resetting the seen set — used to
  /// (re)start the tutorials for a fresh run or a single replay.
  Future<void> setTutorialsArmed(bool armed, {List<String>? seen}) {
    final patch = <String, dynamic>{'tutorials_armed': armed};
    if (seen != null) patch['tutorials_seen'] = seen;
    return _gateway.update(kEntityProfiles, _uid, _uid, patch);
  }

  /// Mirrors the purchased plan (`free`/`no_ads`/`pro`) into the profile, so the
  /// entitlement is known server-side. Rides the offline gateway.
  Future<void> setPlan(String plan) => _gateway.update(kEntityProfiles, _uid, _uid, {'plan': plan});

  /// Sets the active budgeting method (`none` / `m503020`). Rides the offline
  /// gateway; callers invalidate [profileProvider] to refresh.
  Future<void> setBudgetMethod(String method) =>
      _gateway.update(kEntityProfiles, _uid, _uid, {'budget_method': method});

  /// Updates only the user's display name. Rides the offline gateway so it
  /// queues + syncs when offline like every other profile write.
  Future<Profile> updateFullName(String fullName) async {
    await _gateway.update(kEntityProfiles, _uid, _uid, {
      'full_name': fullName,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
    return fetchProfile();
  }

  /// Persists the user's display currency (ISO code, e.g. `USD`).
  Future<Profile> updateCurrency(String currencyCode) async {
    await _gateway.update(kEntityProfiles, _uid, _uid, {
      'currency': currencyCode,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
    return fetchProfile();
  }
}

/// Current user's profile. Kept fresh; invalidate after editing salary.
///
/// Watches the signed-in user's id so it re-runs on sign-in/out. Without this,
/// a fetch triggered during the sign-in transition (while `currentUser` is
/// momentarily null → `requireUserId` throws "session expired") would cache that
/// error and only clear on a manual retry. Re-keying on the id makes it
/// self-heal the instant the user becomes available.
final profileProvider = FutureProvider<Profile>((ref) {
  ref.watch(currentUserProvider.select((u) => u?.id));
  return ref.watch(profileRepositoryProvider).fetchProfile();
});
