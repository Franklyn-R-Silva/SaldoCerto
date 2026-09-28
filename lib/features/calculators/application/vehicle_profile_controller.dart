// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/calculators/data/prefs_vehicle_profile_repository.dart';
import 'package:saldocerto/features/calculators/domain/models/vehicle_profile.dart';

/// The signed-in user's vehicle profile (mileage + tank), used to pre-fill the
/// fuel calculator. The only genuinely async state of the calculators: a
/// device-local read, so the UI shows a brief loading state on those fields.
///
/// Re-keyed on the account (CLAUDE.md § "Account isolation"): switching
/// accounts reloads that account's car instead of keeping the previous one's.
class VehicleProfileController extends AsyncNotifier<VehicleProfile> {
  /// The account this instance loaded for. Riverpod 3 recreates the notifier
  /// on every rebuild, so this never outlives an account change.
  String? _uid;

  @override
  Future<VehicleProfile> build() async {
    final uid = ref.watch(authUserIdProvider);
    _uid = uid;
    if (uid == null) return VehicleProfile.empty;
    return ref.read(vehicleProfileRepositoryProvider).load(uid);
  }

  /// Remembers [profile] for the current account. No-op when signed out or
  /// when nothing changed, so calling it on every keystroke is cheap.
  Future<void> save(VehicleProfile profile) async {
    final uid = _uid;
    if (uid == null) return;
    // Let a pending load settle first, so it can't land after (and clobber)
    // what the user just typed.
    try {
      await future;
    } on Object {
      // A failed load still lets the user save a fresh profile.
    }
    if (!ref.mounted) return;
    if (state.asData?.value == profile) return;
    state = AsyncData(profile);
    await ref.read(vehicleProfileRepositoryProvider).save(uid, profile);
  }
}

final vehicleProfileProvider = AsyncNotifierProvider<VehicleProfileController, VehicleProfile>(
  VehicleProfileController.new,
);
