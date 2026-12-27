import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// Pin the default test environment to the product's canonical 24-hour
/// baseline. Tests for the device's 12-hour preference opt in explicitly.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher.alwaysUse24HourFormatTestValue = true;
  await testMain();
}
