// Project imports:
import 'package:saldocerto/features/calculators/domain/models/fuel_comparison.dart';

/// What the fuel calculator remembers about the user's car, so the next visit
/// to the pump starts pre-filled. Every field is optional: the user may only
/// know the tank size, or nothing at all.
class VehicleProfile {
  const VehicleProfile({this.ethanolKmPerLiter, this.gasolineKmPerLiter, this.tankLiters});

  static const empty = VehicleProfile();

  final double? ethanolKmPerLiter;
  final double? gasolineKmPerLiter;
  final double? tankLiters;

  /// Real mileage for the custom parity, or null until both fuels are known.
  VehicleEfficiency? get efficiency {
    final ethanol = ethanolKmPerLiter;
    final gasoline = gasolineKmPerLiter;
    if (ethanol == null || gasoline == null) return null;
    return VehicleEfficiency(ethanolKmPerLiter: ethanol, gasolineKmPerLiter: gasoline);
  }

  Map<String, Object?> toMap() => {
    'ethanolKmPerLiter': ethanolKmPerLiter,
    'gasolineKmPerLiter': gasolineKmPerLiter,
    'tankLiters': tankLiters,
  };

  /// Lenient on purpose: a missing, non-numeric or non-positive value becomes
  /// null instead of failing the whole profile.
  factory VehicleProfile.fromMap(Map<String, Object?> map) {
    double? read(String key) {
      final v = map[key];
      if (v is! num) return null;
      final d = v.toDouble();
      return d.isFinite && d > 0 ? d : null;
    }

    return VehicleProfile(
      ethanolKmPerLiter: read('ethanolKmPerLiter'),
      gasolineKmPerLiter: read('gasolineKmPerLiter'),
      tankLiters: read('tankLiters'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is VehicleProfile &&
      other.ethanolKmPerLiter == ethanolKmPerLiter &&
      other.gasolineKmPerLiter == gasolineKmPerLiter &&
      other.tankLiters == tankLiters;

  @override
  int get hashCode => Object.hash(ethanolKmPerLiter, gasolineKmPerLiter, tankLiters);

  @override
  String toString() => 'VehicleProfile(E=$ethanolKmPerLiter km/l, G=$gasolineKmPerLiter km/l, tank=$tankLiters L)';
}
