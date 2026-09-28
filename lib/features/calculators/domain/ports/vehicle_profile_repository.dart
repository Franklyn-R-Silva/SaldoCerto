// Project imports:
import 'package:saldocerto/features/calculators/domain/models/vehicle_profile.dart';

/// Outbound port: where the user's vehicle profile is kept.
///
/// Keyed by [userId] so an implementation can never hand one account's car to
/// another on a shared device (CLAUDE.md § "Account isolation"). The default
/// adapter is device-local (`PrefsVehicleProfileRepository`); a synced one
/// could replace it without touching the calculator.
abstract interface class VehicleProfileRepository {
  /// The saved profile, or [VehicleProfile.empty] when nothing was saved.
  Future<VehicleProfile> load(String userId);

  Future<void> save(String userId, VehicleProfile profile);
}
