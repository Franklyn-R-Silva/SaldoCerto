// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/features/calculators/domain/usecases/compare_ethanol_gasoline.dart';
import 'package:saldocerto/features/calculators/domain/usecases/compare_fuel_grades.dart';
import 'package:saldocerto/features/calculators/domain/usecases/compare_unit_price.dart';

// Dependency injection for the calculators' use cases. The controllers read
// these instead of instantiating the math, so a test (or a future variant,
// e.g. a different ethanol parity for another market) can override them.

final compareUnitPriceProvider = Provider<CompareUnitPrice>((ref) => const CompareUnitPrice());

final compareEthanolGasolineProvider = Provider<CompareEthanolGasoline>((ref) => const CompareEthanolGasoline());

final compareFuelGradesProvider = Provider<CompareFuelGrades>((ref) => const CompareFuelGrades());
