import 'dart:async';

/// Loads and applies the device's IANA timezone with bounded retries.
///
/// Returns false only after every attempt fails. The caller can safely retry
/// later (for example, when the app resumes) without restarting the process.
Future<bool> initializeLocalTimezone({
  required Future<String> Function() loadIdentifier,
  required void Function(String identifier) applyIdentifier,
  int maxAttempts = 3,
  Duration retryDelay = const Duration(milliseconds: 250),
  void Function(Object error, StackTrace stackTrace)? onFailure,
}) async {
  if (maxAttempts < 1) {
    throw ArgumentError.value(
      maxAttempts,
      'maxAttempts',
      'Must be at least 1.',
    );
  }
  for (var attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      final identifier = (await loadIdentifier()).trim();
      if (identifier.isEmpty) {
        throw StateError('The device returned an empty timezone identifier.');
      }
      applyIdentifier(normalizeIanaTimezoneIdentifier(identifier));
      return true;
    } catch (error, stackTrace) {
      onFailure?.call(error, stackTrace);
      if (attempt < maxAttempts && retryDelay > Duration.zero) {
        await Future<void>.delayed(retryDelay);
      }
    }
  }
  return false;
}

/// Normalizes Android's UTC aliases to the canonical timezone database key.
String normalizeIanaTimezoneIdentifier(String identifier) {
  final normalized = identifier.trim();
  return switch (normalized) {
    'Etc/UTC' || 'Etc/GMT' || 'Etc/GMT+0' || 'Etc/GMT-0' => 'UTC',
    _ => normalized,
  };
}
