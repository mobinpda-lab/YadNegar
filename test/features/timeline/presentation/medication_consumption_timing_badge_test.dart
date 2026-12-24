import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';
import 'package:yadnegar/features/timeline/presentation/medication_consumption_timing_badge.dart';
import 'package:yadnegar/theme/app_theme.dart';

void main() {
  testWidgets('early consumption uses accessible canary yellow in dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: YadNegarTheme.dark(),
        home: Scaffold(
          body: Center(
            child: MedicationConsumptionTimingBadge(
              recordId: 'dark-early',
              scheduledAt: DateTime(2026, 12, 20, 10),
              actualTakenAt: DateTime(2026, 12, 20, 9),
              durationFormatter: const PersianDurationFormatter(),
            ),
          ),
        ),
      ),
    );

    final pill = tester.widget<DecoratedBox>(
      find.byKey(
        const Key('tracked-subject-medication-timing-pill-dark-early'),
      ),
    );
    final decoration = pill.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFF403A12));
    expect(
      (decoration.border! as Border).top.color,
      const Color(0xFFA58F28),
    );

    final label = tester.widget<Text>(
      find.byKey(const Key('tracked-subject-medication-timing-dark-early')),
    );
    expect(label.data, startsWith('زودتر از موعد'));
    expect(label.style?.color, const Color(0xFFFFF2A6));

    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(
          const Key('tracked-subject-medication-timing-pill-dark-early'),
        ),
        matching: find.byIcon(Icons.schedule_rounded),
      ),
    );
    expect(icon.color, const Color(0xFFFFE34D));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'early consumption uses accessible canary yellow in light theme',
    (
      tester,
    ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: YadNegarTheme.light(),
        home: Scaffold(
          body: Center(
            child: MedicationConsumptionTimingBadge(
              recordId: 'light-early',
              scheduledAt: DateTime(2026, 12, 20, 10),
              actualTakenAt: DateTime(2026, 12, 20, 9),
              durationFormatter: const PersianDurationFormatter(),
            ),
          ),
        ),
      ),
    );

    final pill = tester.widget<DecoratedBox>(
      find.byKey(
        const Key('tracked-subject-medication-timing-pill-light-early'),
      ),
    );
    final decoration = pill.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFFFFBD1));
    expect(
      (decoration.border! as Border).top.color,
      const Color(0xFFE9D900),
    );
    // The early-dose surface must remain canary yellow, not the generic
    // warning/orange palette.
    expect(decoration.color, isNot(const Color(0xFFFFF8D6)));

    final label = tester.widget<Text>(
      find.byKey(const Key('tracked-subject-medication-timing-light-early')),
    );
    expect(label.data, startsWith('زودتر از موعد'));
    expect(label.style?.color, const Color(0xFF514900));

    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(
          const Key('tracked-subject-medication-timing-pill-light-early'),
        ),
        matching: find.byIcon(Icons.schedule_rounded),
      ),
    );
    expect(icon.color, const Color(0xFF8A7600));
    expect(tester.takeException(), isNull);
  });
}
