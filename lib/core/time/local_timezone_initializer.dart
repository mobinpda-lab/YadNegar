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
    throw ArgumentError.value(maxAttempts, 'maxAttempts', 'Must be at least 1.');
  }
  Object? lastError;
  StackTrace? lastStackTrace;
  for (var attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      final identifier = (await loadIdentifier()).trim();
      if (identifier.isEmpty) {
        throw StateError('The device returned an empty timezone identifier.');
      }
      applyIdentifier(identifier);
      return true;
    } catch (error, stackTrace) {
      lastError = error;
      lastStackTrace = stackTrace;
      onFailure?.call(error, stackTrace);
      if (attempt < maxAttempts && retryDelay > Duration.zero) {
        await Future<void>.delayed(retryDelay);
      }
    }
  }
  if (lastError != null && lastStackTrace != null && onFailure == null) {
    // Keep the failure observable to diagnostics without crashing startup.
    Zone.current.handleUncaughtError(lastError, lastStackTrace);
  }
  return false;
}
