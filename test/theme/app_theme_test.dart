import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

void main() {
  group('YadNegarTheme — binding D-021 font policy', () {
    test('canonical visual tokens define shared layout and motion scales', () {
      expect(YadNegarSpacing.sm, 8);
      expect(YadNegarBrandColors.homeHeader, const Color(0xFF4169A1));
      expect(YadNegarProductColors.defaultIdentity, 0xFF4169A1);
      expect(YadNegarSpacing.lg, 16);
      expect(YadNegarRadii.card, 16);
      expect(YadNegarBorders.card, 0.8);
      expect(YadNegarRadii.control, 12);
      expect(YadNegarControlMetrics.minimumTouchTarget, 48);
      expect(YadNegarTypography.body, 16);
      expect(
        YadNegarMotion.standardDuration,
        const Duration(milliseconds: 250),
      );
    });

    test('approved Vazirmatn weights are centralized', () {
      expect(AppFontWeights.light, FontWeight.w300);
      expect(AppFontWeights.regular, FontWeight.w400);
      expect(AppFontWeights.medium, FontWeight.w500);
      expect(AppFontWeights.semiBold, FontWeight.w600);
      expect(AppFontWeights.bold, FontWeight.w700);
    });

    test('Vazirmatn is the only application font constant', () {
      expect(AppFonts.vazirmatnFamily, 'Vazirmatn');
    });

    test('Vazirmatn Light face is bundled for the canonical 300 weight',
        () async {
      expect(AppFontWeights.light, FontWeight.w300);
      final font = await rootBundle.load(
        'assets/fonts/vazirmatn/Vazirmatn-UI-FD-Light.ttf',
      );
      expect(font.lengthInBytes, greaterThan(0));
    });

    testWidgets('semantic color accessor follows host theme brightness',
        (tester) async {
      late YadNegarSemanticColors colors;
      late Brightness brightness;

      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: ThemeMode.light,
        home: Builder(builder: (context) {
          brightness = Theme.of(context).brightness;
          colors = YadNegarTheme.semanticColorsOf(context);
          return const SizedBox.shrink();
        }),
      ));
      expect(brightness, Brightness.light);
      expect(
        colors.dangerForeground,
        YadNegarSemanticColors.light.dangerForeground,
      );

      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: ThemeMode.dark,
        home: Builder(builder: (context) {
          brightness = Theme.of(context).brightness;
          colors = YadNegarTheme.semanticColorsOf(context);
          return const SizedBox.shrink();
        }),
      ));
      // MaterialApp animates the Theme transition; inspect the settled theme.
      await tester.pumpAndSettle();
      expect(brightness, Brightness.dark);
      expect(
        colors.dangerForeground,
        YadNegarSemanticColors.dark.dangerForeground,
      );
    });

    test('light theme fixes Vazirmatn across global text and controls', () {
      final theme = YadNegarTheme.light();

      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, const Color(0xFF4169A1));
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Vazirmatn');
      expect(theme.textTheme.titleLarge?.fontFamily, 'Vazirmatn');
      expect(theme.appBarTheme.titleTextStyle?.fontFamily, 'Vazirmatn');
      expect(theme.filledButtonTheme.style?.textStyle?.resolve({})?.fontFamily,
          'Vazirmatn');
      expect(
          theme.outlinedButtonTheme.style?.textStyle?.resolve({})?.fontFamily,
          'Vazirmatn');
      expect(theme.textButtonTheme.style?.textStyle?.resolve({})?.fontFamily,
          'Vazirmatn');
      expect(
          theme.filledButtonTheme.style?.minimumSize?.resolve({}),
          const Size(
            YadNegarControlMetrics.minimumTouchTarget,
            YadNegarControlMetrics.minimumTouchTarget,
          ));
      expect(
          theme.outlinedButtonTheme.style?.minimumSize?.resolve({}),
          const Size(
            YadNegarControlMetrics.minimumTouchTarget,
            YadNegarControlMetrics.minimumTouchTarget,
          ));
      expect(
        theme.textButtonTheme.style?.minimumSize?.resolve({}),
        const Size(
          YadNegarControlMetrics.minimumTouchTarget,
          YadNegarControlMetrics.minimumTouchTarget,
        ),
      );
      expect(theme.snackBarTheme.contentTextStyle?.fontFamily, 'Vazirmatn');
      expect(theme.navigationBarTheme.labelTextStyle?.resolve({})?.fontFamily,
          'Vazirmatn');
      expect(theme.scaffoldBackgroundColor, const Color(0xFFF5F7FA));
      expect(theme.colorScheme.surfaceContainerLow, const Color(0xFFFFFFFF));
      expect(
          theme.colorScheme.surfaceContainerHighest, const Color(0xFFEAF0F6));
      expect(theme.colorScheme.onSurface, const Color(0xFF27364B));
      expect(theme.appBarTheme.backgroundColor, const Color(0xFF4169A1));
      expect(theme.appBarTheme.foregroundColor, const Color(0xFFFFFFFF));
      expect(theme.appBarTheme.titleTextStyle?.color, const Color(0xFFFFFFFF));
      expect(theme.cardTheme.color, const Color(0xFFFFFFFF));
      expect(theme.cardTheme.margin, EdgeInsets.zero);
      expect(theme.cardTheme.elevation, YadNegarElevation.card);
      final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(
        cardShape.borderRadius,
        BorderRadius.circular(YadNegarRadii.card),
      );
      expect(cardShape.side.width, YadNegarBorders.card);
      expect(
        theme.dialogTheme.backgroundColor,
        theme.colorScheme.surfaceContainerLow,
      );
      expect(theme.floatingActionButtonTheme.elevation, 2);
      expect(theme.floatingActionButtonTheme.focusElevation, 4);
      expect(theme.floatingActionButtonTheme.hoverElevation, 4);
      expect(theme.floatingActionButtonTheme.highlightElevation, 4);
    });

    test(
        'light theme provides distinct pastel warning, danger and success '
        'tokens', () {
      final colors = YadNegarTheme.light().extension<YadNegarSemanticColors>()!;
      expect(colors.warningBackground, const Color(0xFFFFF8D6));
      expect(colors.warningIcon, const Color(0xFF8A6D00));
      expect(colors.dangerBackground, const Color(0xFFFDECEC));
      expect(colors.dangerForeground, const Color(0xFFB42318));
      expect(colors.successBackground, const Color(0xFFEAF6EE));
      expect(colors.successForeground, const Color(0xFF237A45));
    });
    test('early medication dose has dedicated canary tokens in both themes',
        () {
      final light = YadNegarTheme.light().extension<YadNegarSemanticColors>()!;
      final dark = YadNegarTheme.dark().extension<YadNegarSemanticColors>()!;
      expect(light.earlyDoseForeground, const Color(0xFF514900));
      expect(light.earlyDoseIcon, const Color(0xFF8A7600));
      expect(light.earlyDoseBackground, const Color(0xFFFFFBD1));
      expect(light.earlyDoseBorder, const Color(0xFFE9D900));
      expect(dark.earlyDoseBackground, const Color(0xFF403A12));
      expect(dark.earlyDoseForeground, const Color(0xFFFFF2A6));
    });

    test('dark theme provides readable semantic status tokens', () {
      final colors = YadNegarTheme.dark().extension<YadNegarSemanticColors>()!;
      expect(colors.warningBackground, const Color(0xFF3E351B));
      expect(colors.warningForeground, const Color(0xFFFFE38A));
      expect(colors.dangerBackground, const Color(0xFF44282A));
      expect(colors.dangerForeground, const Color(0xFFFFB4AB));
      expect(colors.successBackground, const Color(0xFF1F382A));
      expect(colors.successForeground, const Color(0xFFA6DDB6));
    });
    test('dark theme also fixes Vazirmatn across global typography', () {
      final theme = YadNegarTheme.dark();

      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, const Color(0xFF91B5D0));
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Vazirmatn');
      expect(theme.textTheme.titleLarge?.fontFamily, 'Vazirmatn');
      expect(theme.appBarTheme.titleTextStyle?.fontFamily, 'Vazirmatn');
      expect(theme.snackBarTheme.contentTextStyle?.fontFamily, 'Vazirmatn');
      expect(theme.scaffoldBackgroundColor, const Color(0xFF1D2935));
      expect(theme.colorScheme.surfaceContainerLow, const Color(0xFF293847));
      expect(
          theme.colorScheme.surfaceContainerHighest, const Color(0xFF344656));
      expect(
        theme.bottomSheetTheme.backgroundColor,
        theme.colorScheme.surfaceContainerLow,
      );
      expect(theme.cardTheme.margin, EdgeInsets.zero);
      expect(theme.cardTheme.elevation, YadNegarElevation.darkCard);
      final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(YadNegarRadii.card));
      expect(cardShape.side.width, YadNegarBorders.card);
    });
  });
}
