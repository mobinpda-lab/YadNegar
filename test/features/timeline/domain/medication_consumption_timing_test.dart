import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/features/timeline/domain/medication_consumption_timing.dart';

void main() {
  final scheduled = DateTime.utc(2026, 12, 12, 8);

  test('classifies different seconds in the scheduled minute as on time', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(seconds: 59)),
      ),
      MedicationConsumptionTiming.onTime,
    );
  });

  test('classifies the final second of the previous minute as early', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.subtract(const Duration(seconds: 1)),
      ),
      MedicationConsumptionTiming.early,
    );
  });

  test('classifies the first instant of the next minute as late', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(minutes: 1)),
      ),
      MedicationConsumptionTiming.late,
    );
  });

  test('classifies a ten-minute early deviation as early', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.subtract(const Duration(minutes: 10)),
      ),
      MedicationConsumptionTiming.early,
    );
  });

  test('classifies a ten-minute late deviation as late', () {
    expect(
      classifyMedicationConsumptionTiming(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(minutes: 10)),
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

  test('returns an absolute precise difference for early and late doses', () {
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
    expect(
      medicationConsumptionTimingDifference(
        scheduledAt: scheduled,
        actualTakenAt: scheduled.add(const Duration(seconds: 59)),
      ),
      const Duration(seconds: 59),
    );
  });
}
