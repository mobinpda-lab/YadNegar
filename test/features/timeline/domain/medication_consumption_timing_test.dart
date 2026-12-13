import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/medication_consumption_timing.dart';

void main() {
  final scheduled = DateTime.utc(2026, 12, 12, 8);

  test('classifies a dose taken before its planned time as early', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.subtract(const Duration(minutes: 12)),
      ),
      MedicationConsumptionTiming.early,
    );
  });

  test('keeps exactly ten minutes early green/on time', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.subtract(const Duration(minutes: 10)),
      ),
      MedicationConsumptionTiming.onTime,
    );
  });

  test('keeps exactly ten minutes late green/on time', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(minutes: 10)),
      ),
      MedicationConsumptionTiming.onTime,
    );
  });

  test('classifies more than ten minutes early as warning', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.subtract(const Duration(minutes: 11)),
      ),
      MedicationConsumptionTiming.early,
    );
  });

  test('classifies more than ten minutes late as danger', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(minutes: 11)),
      ),
      MedicationConsumptionTiming.late,
    );
  });

  test('classifies an exact match as on time', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled,
      ),
      MedicationConsumptionTiming.onTime,
    );
  });

  test('classifies a dose taken after its planned time as late', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(minutes: 17)),
      ),
      MedicationConsumptionTiming.late,
    );
  });

  test('does not guess when the planned time is missing', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: null,
        actualTakenAt: scheduled,
      ),
      MedicationConsumptionTiming.unknown,
    );
  });

  test('compares instants across UTC and local representations', () {
    final localEquivalent = scheduled.toLocal();
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: localEquivalent,
      ),
      MedicationConsumptionTiming.onTime,
    );
  });

  test('returns an absolute difference for early and late doses', () {
    expect(
      medicationConsumptionTimingDifference(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.subtract(const Duration(minutes: 12)),
      ),
      const Duration(minutes: 12),
    );
    expect(
      medicationConsumptionTimingDifference(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(minutes: 17)),
      ),
      const Duration(minutes: 17),
    );
  });
}
