import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/time/yadnegar_temporal_engine.dart';

void main() {
  group('calendarDayDifference', () {
    test('counts spring-forward adjacent calendar dates as one day', () {
      final beforeTransition = DateTime(2026, 3, 28, 12);
      final afterTransition = DateTime(2026, 3, 29, 12);

      expect(
        YadNegarTemporalEngine.calendarDayDifference(
          beforeTransition,
          afterTransition,
        ),
        1,
      );
    });

    test('counts fall-back adjacent calendar dates as one day', () {
      final beforeTransition = DateTime(2026, 10, 24, 12);
      final afterTransition = DateTime(2026, 10, 25, 12);

      expect(
        YadNegarTemporalEngine.calendarDayDifference(
          beforeTransition,
          afterTransition,
        ),
        1,
      );
    });

    test('preserves same-day and signed calendar differences', () {
      final reference = DateTime(2026, 12, 27, 23, 55);

      expect(
        YadNegarTemporalEngine.calendarDayDifference(
          reference,
          DateTime(2026, 12, 27, 0, 5),
        ),
        0,
      );
      expect(
        YadNegarTemporalEngine.calendarDayDifference(
          reference,
          DateTime(2026, 12, 29),
        ),
        2,
      );
      expect(
        YadNegarTemporalEngine.calendarDayDifference(
          reference,
          DateTime(2026, 12, 25),
        ),
        -2,
      );
    });
  });
}
