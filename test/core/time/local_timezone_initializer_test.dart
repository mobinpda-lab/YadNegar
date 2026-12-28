import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:yadnegar/core/time/local_timezone_initializer.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);
  test('retries a transient device timezone lookup failure', () async {
    var attempts = 0;
    String? applied;
    final failures = <Object>[];

    final ready = await initializeLocalTimezone(
      loadIdentifier: () async {
        attempts++;
        if (attempts == 1) throw StateError('temporary platform failure');
        return 'Europe/Berlin';
      },
      applyIdentifier: (identifier) => applied = identifier,
      maxAttempts: 3,
      retryDelay: Duration.zero,
      onFailure: (error, _) => failures.add(error),
    );

    expect(ready, isTrue);
    expect(attempts, 2);
    expect(applied, 'Europe/Berlin');
    expect(failures, hasLength(1));
  });

  test(
    'returns not-ready after bounded failures and can recover later',
    () async {
      var attempts = 0;
      String? applied;
      final failures = <Object>[];

      final initiallyReady = await initializeLocalTimezone(
        loadIdentifier: () async {
          attempts++;
          throw StateError('platform unavailable');
        },
        applyIdentifier: (identifier) => applied = identifier,
        maxAttempts: 2,
        retryDelay: Duration.zero,
        onFailure: (error, _) => failures.add(error),
      );

      expect(initiallyReady, isFalse);
      expect(attempts, 2);
      expect(applied, isNull);
      expect(failures, hasLength(2));

      final recovered = await initializeLocalTimezone(
        loadIdentifier: () async => 'Asia/Tehran',
        applyIdentifier: (identifier) => applied = identifier,
        maxAttempts: 1,
        retryDelay: Duration.zero,
      );

      expect(recovered, isTrue);
      expect(applied, 'Asia/Tehran');
    },
  );

  test('normalizes Android Etc UTC aliases to canonical UTC', () async {
    expect(normalizeIanaTimezoneIdentifier('Etc/UTC'), 'UTC');
    expect(normalizeIanaTimezoneIdentifier('Etc/GMT'), 'UTC');
    expect(normalizeIanaTimezoneIdentifier('Etc/GMT+0'), 'UTC');
    expect(normalizeIanaTimezoneIdentifier('Etc/GMT-0'), 'UTC');
    expect(normalizeIanaTimezoneIdentifier('Europe/Berlin'), 'Europe/Berlin');
    expect(
      tz.getLocation(normalizeIanaTimezoneIdentifier('Etc/UTC')).name,
      'UTC',
    );
  });

  test('rejects empty timezone identifiers and reports the failure', () async {
    final failures = <Object>[];
    final ready = await initializeLocalTimezone(
      loadIdentifier: () async => '  ',
      applyIdentifier: (_) => fail('An empty identifier must not be applied.'),
      maxAttempts: 1,
      retryDelay: Duration.zero,
      onFailure: (error, _) => failures.add(error),
    );

    expect(ready, isFalse);
    expect(failures.single, isA<StateError>());
  });
}
