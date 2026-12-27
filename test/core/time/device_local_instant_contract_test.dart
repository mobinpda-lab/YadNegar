import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/core/time/yadnegar_temporal_engine.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';

void main() {
  const formatter = PersianDateTimeFormatter();

  test('UTC instants render using the device-local calendar and clock', () {
    final instant = DateTime.utc(2026, 12, 27, 21);
    final local = instant.toLocal();

    expect(local.timeZoneOffset, isNot(Duration.zero));
    expect(formatter.toDeviceLocal(instant), local);
    expect(formatter.toDeviceLocal(local), local);
    expect(formatter.formatDate(instant), formatter.formatDate(local));
    expect(formatter.formatTime(instant), formatter.formatTime(local));

    final instantJalali = formatter.toJalali(instant);
    final localJalali = formatter.toJalali(local);
    expect(instantJalali.year, localJalali.year);
    expect(instantJalali.month, localJalali.month);
    expect(instantJalali.day, localJalali.day);
  });

  test('temporal engine localizes UTC instants before calendar arithmetic', () {
    final now = DateTime.utc(2026, 12, 27, 21);
    final localNow = now.toLocal();
    final planned = DateTime.utc(2026, 12, 29, 14, 30);
    final localPlanned = planned.toLocal();

    expect(
      YadNegarTemporalEngine.calendarDateOffset(now, 1),
      DateTime(localNow.year, localNow.month, localNow.day + 1),
    );
    expect(
      YadNegarTemporalEngine.oneHourLater(now),
      localNow.add(const Duration(hours: 1)),
    );
    expect(
      YadNegarTemporalEngine.reminderBeforeTopic(
        planned,
        offset: const Duration(hours: 1),
      ),
      localPlanned.subtract(const Duration(hours: 1)),
    );
  });

  test('typed date/time selection constructors return device-local values', () {
    final instant = DateTime.utc(2026, 12, 27, 21, 17);
    final local = instant.toLocal();
    final dateOnly = PersianDateOnlySelection(instant);
    final dateTime = PersianDateTimeWithTimeSelection(instant);

    expect(
      dateOnly.value,
      DateTime(local.year, local.month, local.day),
    );
    expect(
      dateTime.value,
      DateTime(local.year, local.month, local.day, local.hour, local.minute),
    );
    expect(dateOnly.value.isUtc, isFalse);
    expect(dateTime.value.isUtc, isFalse);
  });

  test('elapsed presets retain the correct instant through DST fall-back', () {
    final beforeFallback = DateTime.utc(2026, 10, 25, 0, 30);
    final expectedOneHourLater =
        beforeFallback.add(const Duration(hours: 1)).toLocal();
    final actualOneHourLater =
        YadNegarTemporalEngine.oneHourLater(beforeFallback);

    expect(actualOneHourLater, expectedOneHourLater);
    expect(
      actualOneHourLater.timeZoneOffset,
      expectedOneHourLater.timeZoneOffset,
    );

    final planned = DateTime.utc(2026, 10, 25, 2, 30);
    final expectedReminder =
        planned.subtract(const Duration(hours: 1)).toLocal();
    final actualReminder = YadNegarTemporalEngine.reminderBeforeTopic(
      planned,
      offset: const Duration(hours: 1),
    );

    expect(actualReminder, expectedReminder);
    expect(actualReminder.timeZoneOffset, expectedReminder.timeZoneOffset);
  });

  test('daily medication times remain local when the actual anchor is UTC', () {
    final actualAt = DateTime.utc(2026, 12, 27, 21);
    final localActualAt = actualAt.toLocal();
    final nextMinuteOfDay = localActualAt.hour * 60 + localActualAt.minute + 30;
    final expected = DateTime(
      localActualAt.year,
      localActualAt.month,
      localActualAt.day,
      nextMinuteOfDay ~/ 60,
      nextMinuteOfDay % 60,
    );
    final item = TimelineItem(
      id: 'daily-local-after-utc-actual',
      type: TimelineItemType.activity,
      text: 'دارو',
      createdAt: actualAt,
      actualTakenAt: actualAt,
      medicationScheduleMode: MedicationScheduleMode.dailyTimes,
      medicationDailyTimesMinutes: [nextMinuteOfDay],
    );

    final nextDueAt = item.medicationDueAfter(actualAt);

    expect(nextDueAt, expected);
    expect(nextDueAt!.isUtc, isFalse);
    expect(nextDueAt.isAfter(actualAt), isTrue);
  });

  test('date-time presets localize UTC now and preserve UTC selected clock',
      () {
    final now = DateTime.utc(2026, 12, 27, 21);
    final selectedTime = DateTime.utc(2026, 12, 25, 18, 15);
    final localNow = now.toLocal();
    final localSelectedTime = selectedTime.toLocal();
    final presets = buildYadNegarDateTimePresets(
      now: now,
      firstWeekday: DateTime.saturday,
      preserveTimeFrom: selectedTime,
    );
    DateTime value(String id) =>
        presets.singleWhere((preset) => preset.id == id).value;

    expect(
      value('one-hour-later'),
      localNow.add(const Duration(hours: 1)),
    );
    expect(
      value('tomorrow'),
      DateTime(
        localNow.year,
        localNow.month,
        localNow.day + 1,
        localSelectedTime.hour,
        localSelectedTime.minute,
      ),
    );
  });

  test('reminder offsets localize a UTC planned reference before arithmetic',
      () {
    final now = DateTime.utc(2026, 12, 27, 21);
    final plannedReference = DateTime.utc(2026, 12, 29, 14, 30);
    final localReference = plannedReference.toLocal();
    final presets = buildYadNegarDatePresets(
      now: now,
      current: null,
      hasTime: false,
      relativeTo: plannedReference,
      relativeToHasTime: true,
    );
    final oneHourBefore =
        presets.singleWhere((preset) => preset.id == 'before-1-hour');

    expect(
      oneHourBefore.value,
      localReference.subtract(const Duration(hours: 1)),
    );
    expect(oneHourBefore.value.isUtc, isFalse);
  });
}
Formatted 1 file (1 changed) in 0.19 seconds.
