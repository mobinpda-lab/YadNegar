import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/theme/app_theme.dart';

void main() {
  group('YadNegarTheme', () {
    test('provides one semantic light theme and preserves the selected font', () {
      final theme = YadNegarTheme.light(fontFamily: 'TestPersianFont');

      expect(theme.brightness, Brightness.light);
      expect(theme.textTheme.bodyMedium?.fontFamily, 'TestPersianFont');
      expect(theme.scaffoldBackgroundColor, theme.colorScheme.surface);
      expect(theme.cardTheme.color, theme.colorScheme.surfaceContainerLow);
      expect(theme.dialogTheme.backgroundColor, theme.colorScheme.surface);
    });

    test('provides a matching dark theme from the same semantic system', () {
      final theme = YadNegarTheme.dark(fontFamily: 'TestPersianFont');

      expect(theme.brightness, Brightness.dark);
      expect(theme.textTheme.bodyMedium?.fontFamily, 'TestPersianFont');
      expect(theme.scaffoldBackgroundColor, theme.colorScheme.surface);
      expect(theme.cardTheme.color, theme.colorScheme.surfaceContainerLow);
      expect(theme.bottomSheetTheme.backgroundColor, theme.colorScheme.surface);
    });
  });
}
