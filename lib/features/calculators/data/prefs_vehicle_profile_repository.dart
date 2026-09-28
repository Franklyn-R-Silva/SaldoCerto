// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/logging/app_logger.dart';
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/features/calculators/domain/models/vehicle_profile.dart';
import 'package:saldocerto/features/calculators/domain/ports/vehicle_profile_repository.dart';

/// Device-local [VehicleProfileRepository]: one JSON string per account in
/// SharedPreferences, under a user-scoped key so accounts sharing the device
/// never see each other's car. Not synced — mileage is a convenience default,
/// not financial data.
class PrefsVehicleProfileRepository implements VehicleProfileRepository {
  const PrefsVehicleProfileRepository();

  static const baseKey = 'calculators_vehicle_profile';

  @override
  Future<VehicleProfile> load(String userId) async {
    final key = userScopedKey(baseKey, userId);
    if (key == null) return VehicleProfile.empty;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return VehicleProfile.empty;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) return VehicleProfile.fromMap(decoded);
    } on FormatException catch (e) {
      // A corrupt entry just means "no saved car" — never block the calculator.
      log.w('Ignoring corrupt vehicle profile', error: e);
    }
    return VehicleProfile.empty;
  }

  @override
  Future<void> save(String userId, VehicleProfile profile) async {
    final key = userScopedKey(baseKey, userId);
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(profile.toMap()));
  }
}

final vehicleProfileRepositoryProvider = Provider<VehicleProfileRepository>(
  (ref) => const PrefsVehicleProfileRepository(),
);
