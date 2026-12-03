// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/calculators/application/vehicle_profile_controller.dart';
import 'package:saldocerto/features/calculators/data/prefs_vehicle_profile_repository.dart';
import 'package:saldocerto/features/calculators/domain/models/vehicle_profile.dart';

String _keyFor(String uid) => userScopedKey(PrefsVehicleProfileRepository.baseKey, uid) ?? '';

ProviderContainer _containerFor(String? uid) {
  final c = ProviderContainer(overrides: [authUserIdProvider.overrideWithValue(uid)]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('empty profile when signed out', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor(null);
    expect(await c.read(vehicleProfileProvider.future), VehicleProfile.empty);
  });

  test('loads the account saved profile', () async {
    SharedPreferences.setMockInitialValues({
      _keyFor('user-a'): '{"ethanolKmPerLiter":7.5,"gasolineKmPerLiter":10.8,"tankLiters":50}',
    });
    final c = _containerFor('user-a');
    final p = await c.read(vehicleProfileProvider.future);
    expect(p.ethanolKmPerLiter, 7.5);
    expect(p.gasolineKmPerLiter, 10.8);
    expect(p.tankLiters, 50);
    expect(p.efficiency?.ethanolKmPerLiter, 7.5);
  });

  test('save persists to the scoped key and account B does not see account A car', () async {
    SharedPreferences.setMockInitialValues({});
    final a = _containerFor('user-a');
    await a.read(vehicleProfileProvider.future);
    const profile = VehicleProfile(ethanolKmPerLiter: 7, gasolineKmPerLiter: 10, tankLiters: 45);

    await a.read(vehicleProfileProvider.notifier).save(profile);

    expect(a.read(vehicleProfileProvider).asData?.value, profile);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(_keyFor('user-a')), isNotNull);

    final b = _containerFor('user-b');
    expect(await b.read(vehicleProfileProvider.future), VehicleProfile.empty);
  });

  test('save while signed out writes nothing', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor(null);
    await c.read(vehicleProfileProvider.future);
    await c.read(vehicleProfileProvider.notifier).save(const VehicleProfile(tankLiters: 50));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });

  test('corrupted JSON becomes an empty profile instead of an error', () async {
    SharedPreferences.setMockInitialValues({_keyFor('user-a'): '{nope'});
    final c = _containerFor('user-a');
    expect(await c.read(vehicleProfileProvider.future), VehicleProfile.empty);
  });

  test('fromMap ignores non-positive or non-numeric values', () {
    final p = VehicleProfile.fromMap({'ethanolKmPerLiter': -3, 'gasolineKmPerLiter': 'x', 'tankLiters': 0});
    expect(p, VehicleProfile.empty);
    expect(p.efficiency, isNull);
  });
}
