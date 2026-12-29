import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/yadnegar_design_tokens.dart';

/// Brand and surface tokens shared by Light and Dark themes.
abstract final class YadNegarBrandColors {
  static const primary = Color(0xFF4169A1);
  static const secondary = Color(0xFF7595B5);
  static const accent = Color(0xFFD5A45C);
  static const darkPrimaryForeground = Color(0xFFB7D0F2);
  static const homeHeader = Color(0xFF007A55);
}

/// Persisted color choices offered when users create projects and taxonomy.
abstract final class YadNegarProductColors {
  static const defaultIdentity = 0xFF5B4BDB;

  /// Project colors retain their existing final brown swatch.
  static const projectPalette = <int>[
    defaultIdentity,
    0xFF3176D5,
    0xFF25A55A,
    0xFFE69A17,
    0xFFD9516A,
    0xFF8A56C6,
    0xFF258D8B,
    0xFF795548,
  ];

  /// Category and tag colors retain their existing final blue-grey swatch.
  static const taxonomyPalette = <int>[
    defaultIdentity,
    0xFF3176D5,
    0xFF25A55A,
    0xFFE69A17,
    0xFFD9516A,
    0xFF8A56C6,
    0xFF258D8B,
    0xFF607D8B,
  ];
}

abstract final class YadNegarSurfaceColors {
  static const lightBackground = Color(0xFFF5F7FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceVariant = Color(0xFFEAF0F6);
  static const lightTextPrimary = Color(0xFF27364B);
  static const lightTextSecondary = Color(0xFF64748B);
  static const lightOutline = Color(0xFFDFE6ED);
  static const lightDisabled = Color(0xFFEEF1F5);

  static const darkBackground = Color(0xFF1D2935);
  static const darkSurface = Color(0xFF293847);
  static const darkSurfaceVariant = Color(0xFF344656);
  static const darkPrimary = Color(0xFF91B5D0);
  static const darkSecondary = Color(0xFF9AB8D2);
  static const darkAccent = Color(0xFFD5B77E);
  static const darkTextPrimary = Color(0xFFE8EFF4);
  static const darkTextSecondary = Color(0xFFB7C5CE);
  static const darkOutline = Color(0xFF405163);
  static const darkDisabled = Color(0xFF34414D);
}

abstract final class YadNegarElevation {
  static const double card = 1.5;
  static const double darkCard = 1;
  static const double bottomSheet = 4;
  static const double modalBottomSheet = 6;
  static const double dialog = 6;
  static const double popupMenu = 3;
}

abstract final class YadNegarShadowOpacity {
  static const double cardLight = 0.12;
  static const double cardDark = 0.20;
  static const double modalLight = 0.16;
  static const double modalDark = 0.24;
  static const double floatingActionLight = 0.16;
  static const double floatingActionDark = 0.22;
}

/// The shared semantic design system for every YadNegar screen.
/// Feature screens should use Theme.of(context), not local page palettes.
@immutable
class YadNegarSemanticColors extends ThemeExtension<YadNegarSemanticColors> {
  const YadNegarSemanticColors({
    required this.warningForeground,
    required this.warningIcon,
    required this.warningBackground,
    required this.warningBorder,
    required this.dangerForeground,
    required this.dangerIcon,
    required this.dangerBackground,
    required this.dangerBorder,
    required this.successForeground,
    required this.successIcon,
    required this.successBackground,
    required this.successBorder,
    required this.earlyDoseForeground,
    required this.earlyDoseIcon,
    required this.earlyDoseBackground,
    required this.earlyDoseBorder,
  });

  static const light = YadNegarSemanticColors(
    warningForeground: Color(0xFF665000),
    warningIcon: Color(0xFF8A6D00),
    warningBackground: Color(0xFFFFF8D6),
    warningBorder: Color(0xFFE6D36A),
    dangerForeground: Color(0xFFB42318),
    dangerIcon: Color(0xFFB42318),
    dangerBackground: Color(0xFFFDECEC),
    dangerBorder: Color(0xFFE8B0AD),
    successForeground: Color(0xFF237A45),
    successIcon: Color(0xFF237A45),
    successBackground: Color(0xFFEAF6EE),
    successBorder: Color(0xFFB7DCC3),
    earlyDoseForeground: Color(0xFF514900),
    earlyDoseIcon: Color(0xFF8A7600),
    earlyDoseBackground: Color(0xFFFFFBD1),
    earlyDoseBorder: Color(0xFFE9D900),
  );

  static const dark = YadNegarSemanticColors(
    warningForeground: Color(0xFFFFE38A),
    warningIcon: Color(0xFFF3D45B),
    warningBackground: Color(0xFF3E351B),
    warningBorder: Color(0xFF806A2B),
    dangerForeground: Color(0xFFFFB4AB),
    dangerIcon: Color(0xFFFF7770),
    dangerBackground: Color(0xFF44282A),
    dangerBorder: Color(0xFF854247),
    successForeground: Color(0xFFA6DDB6),
    successIcon: Color(0xFF75D394),
    successBackground: Color(0xFF1F382A),
    successBorder: Color(0xFF356B4A),
    earlyDoseForeground: Color(0xFFFFF2A6),
    earlyDoseIcon: Color(0xFFFFE34D),
    earlyDoseBackground: Color(0xFF403A12),
    earlyDoseBorder: Color(0xFFA58F28),
  );

  final Color warningForeground;
  final Color warningIcon;
  final Color warningBackground;
  final Color warningBorder;
  final Color dangerForeground;
  final Color dangerIcon;
  final Color dangerBackground;
  final Color dangerBorder;
  final Color successForeground;
  final Color successIcon;
  final Color successBackground;
  final Color successBorder;
  final Color earlyDoseForeground;
  final Color earlyDoseIcon;
  final Color earlyDoseBackground;
  final Color earlyDoseBorder;

  @override
  YadNegarSemanticColors copyWith({
    Color? warningForeground,
    Color? warningIcon,
    Color? warningBackground,
    Color? warningBorder,
    Color? dangerForeground,
    Color? dangerIcon,
    Color? dangerBackground,
    Color? dangerBorder,
    Color? successForeground,
    Color? successIcon,
    Color? successBackground,
    Color? successBorder,
    Color? earlyDoseForeground,
    Color? earlyDoseIcon,
    Color? earlyDoseBackground,
    Color? earlyDoseBorder,
  }) {
    return YadNegarSemanticColors(
      warningForeground: warningForeground ?? this.warningForeground,
      warningIcon: warningIcon ?? this.warningIcon,
      warningBackground: warningBackground ?? this.warningBackground,
      warningBorder: warningBorder ?? this.warningBorder,
      dangerForeground: dangerForeground ?? this.dangerForeground,
      dangerIcon: dangerIcon ?? this.dangerIcon,
      dangerBackground: dangerBackground ?? this.dangerBackground,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      successForeground: successForeground ?? this.successForeground,
      successIcon: successIcon ?? this.successIcon,
      successBackground: successBackground ?? this.successBackground,
      successBorder: successBorder ?? this.successBorder,
      earlyDoseForeground: earlyDoseForeground ?? this.earlyDoseForeground,
      earlyDoseIcon: earlyDoseIcon ?? this.earlyDoseIcon,
      earlyDoseBackground: earlyDoseBackground ?? this.earlyDoseBackground,
      earlyDoseBorder: earlyDoseBorder ?? this.earlyDoseBorder,
    );
  }

  @override
  YadNegarSemanticColors lerp(
    covariant YadNegarSemanticColors? other,
    double t,
  ) {
    if (other == null) return this;
    return YadNegarSemanticColors(
      warningForeground:
          Color.lerp(warningForeground, other.warningForeground, t)!,
      warningIcon: Color.lerp(warningIcon, other.warningIcon, t)!,
      warningBackground:
          Color.lerp(warningBackground, other.warningBackground, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      dangerForeground:
          Color.lerp(dangerForeground, other.dangerForeground, t)!,
      dangerIcon: Color.lerp(dangerIcon, other.dangerIcon, t)!,
      dangerBackground:
          Color.lerp(dangerBackground, other.dangerBackground, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      successForeground:
          Color.lerp(successForeground, other.successForeground, t)!,
      successIcon: Color.lerp(successIcon, other.successIcon, t)!,
      successBackground:
          Color.lerp(successBackground, other.successBackground, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      earlyDoseForeground:
          Color.lerp(earlyDoseForeground, other.earlyDoseForeground, t)!,
      earlyDoseIcon: Color.lerp(earlyDoseIcon, other.earlyDoseIcon, t)!,
      earlyDoseBackground:
          Color.lerp(earlyDoseBackground, other.earlyDoseBackground, t)!,
      earlyDoseBorder: Color.lerp(earlyDoseBorder, other.earlyDoseBorder, t)!,
    );
  }
}

abstract final class YadNegarTheme {
  static YadNegarSemanticColors semanticColorsOf(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<YadNegarSemanticColors>() ??
        (theme.brightness == Brightness.dark
            ? YadNegarSemanticColors.dark
            : YadNegarSemanticColors.light);
  }

  static const Color _seed = YadNegarBrandColors.primary;

  static ThemeData light() => _build(brightness: Brightness.light);

  static ThemeData dark() => _build(brightness: Brightness.dark);

  static ThemeData _build({required Brightness brightness}) {
    // Deliberately not configurable: D-021 requires Vazirmatn everywhere.
    final isLight = brightness == Brightness.light;
    final generatedScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    const white = YadNegarSurfaceColors.lightSurface;
    final scheme = generatedScheme.copyWith(
      primary: isLight
          ? YadNegarBrandColors.primary
          : YadNegarSurfaceColors.darkPrimary,
      secondary: isLight
          ? YadNegarBrandColors.secondary
          : YadNegarSurfaceColors.darkSecondary,
      tertiary: isLight
          ? YadNegarBrandColors.accent
          : YadNegarSurfaceColors.darkAccent,
      surface: isLight
          ? YadNegarSurfaceColors.lightBackground
          : YadNegarSurfaceColors.darkBackground,
      onSurface: isLight
          ? YadNegarSurfaceColors.lightTextPrimary
          : YadNegarSurfaceColors.darkTextPrimary,
      onSurfaceVariant: isLight
          ? YadNegarSurfaceColors.lightTextSecondary
          : YadNegarSurfaceColors.darkTextSecondary,
      outline: isLight
          ? YadNegarSurfaceColors.lightOutline
          : YadNegarSurfaceColors.darkOutline,
      outlineVariant: isLight
          ? YadNegarSurfaceColors.lightOutline
          : YadNegarSurfaceColors.darkOutline,
      surfaceContainerLowest: isLight
          ? YadNegarSurfaceColors.lightSurface
          : YadNegarSurfaceColors.darkSurface,
      surfaceContainerLow: isLight
          ? YadNegarSurfaceColors.lightSurface
          : YadNegarSurfaceColors.darkSurface,
      surfaceContainer: isLight
          ? YadNegarSurfaceColors.lightSurfaceVariant
          : YadNegarSurfaceColors.darkSurfaceVariant,
      surfaceContainerHigh: isLight
          ? YadNegarSurfaceColors.lightDisabled
          : YadNegarSurfaceColors.darkSurfaceVariant,
      surfaceContainerHighest: isLight
          ? YadNegarSurfaceColors.lightSurfaceVariant
          : YadNegarSurfaceColors.darkSurfaceVariant,
    );
    final outline = scheme.outlineVariant;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: <ThemeExtension<dynamic>>[
        brightness == Brightness.light
            ? YadNegarSemanticColors.light
            : YadNegarSemanticColors.dark,
      ],
      fontFamily: AppFonts.vazirmatnFamily,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      dividerColor: outline,
      visualDensity: VisualDensity.standard,
      textTheme: Typography.material2021().black.apply(
            fontFamily: AppFonts.vazirmatnFamily,
            bodyColor: scheme.onSurface,
            displayColor: scheme.onSurface,
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: isLight ? _seed : scheme.surface,
        foregroundColor: isLight ? white : scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.vazirmatnFamily,
          color: isLight ? white : scheme.onSurface,
          fontSize: YadNegarTypography.titleSmall,
          fontWeight: AppFontWeights.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: isLight ? white : scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation:
            isLight ? YadNegarElevation.card : YadNegarElevation.darkCard,
        shadowColor: scheme.shadow.withValues(
          alpha: isLight
              ? YadNegarShadowOpacity.cardLight
              : YadNegarShadowOpacity.cardDark,
        ),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.card),
          side: BorderSide(
            color: outline.withValues(alpha: isLight ? 0.55 : 0.35),
            width: YadNegarBorders.card,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: YadNegarSpacing.lg,
          vertical: YadNegarSpacing.xxs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.control),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest
            .withValues(alpha: isLight ? 0.48 : 0.65),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: YadNegarSpacing.md + 2,
          vertical: YadNegarSpacing.md + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.input),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.input),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.input),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            YadNegarControlMetrics.minimumTouchTarget,
            YadNegarControlMetrics.minimumTouchTarget,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(YadNegarRadii.control),
          ),
          textStyle: TextStyle(
              fontFamily: AppFonts.vazirmatnFamily,
              fontWeight: AppFontWeights.semiBold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            YadNegarControlMetrics.minimumTouchTarget,
            YadNegarControlMetrics.minimumTouchTarget,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(YadNegarRadii.control),
          ),
          side: BorderSide(color: outline),
          textStyle: TextStyle(
              fontFamily: AppFonts.vazirmatnFamily,
              fontWeight: AppFontWeights.semiBold),
        ),
      ),
      // Floating actions retain a soft, predictable shadow in both themes.
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        focusElevation: 4,
        hoverElevation: 4,
        highlightElevation: 4,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            YadNegarControlMetrics.minimumTouchTarget,
            YadNegarControlMetrics.minimumTouchTarget,
          ),
          textStyle: TextStyle(
              fontFamily: AppFonts.vazirmatnFamily,
              fontWeight: AppFontWeights.semiBold),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
              fontFamily: AppFonts.vazirmatnFamily,
              color: scheme.onSurfaceVariant,
              fontSize: YadNegarTypography.caption),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: YadNegarElevation.bottomSheet,
        modalElevation: YadNegarElevation.modalBottomSheet,
        shadowColor: scheme.shadow.withValues(
          alpha: isLight
              ? YadNegarShadowOpacity.modalLight
              : YadNegarShadowOpacity.modalDark,
        ),
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(YadNegarRadii.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: YadNegarElevation.dialog,
        shadowColor: scheme.shadow.withValues(
          alpha: isLight
              ? YadNegarShadowOpacity.modalLight
              : YadNegarShadowOpacity.modalDark,
        ),
        insetPadding: const EdgeInsets.symmetric(
          horizontal: YadNegarSpacing.xl,
          vertical: YadNegarSpacing.xxl,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.dialog),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
            fontFamily: AppFonts.vazirmatnFamily,
            color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.snackBar),
        ),
      ),
      dividerTheme: DividerThemeData(color: outline, thickness: 1, space: 1),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerLow,
        elevation: YadNegarElevation.popupMenu,
        shadowColor: scheme.shadow.withValues(
          alpha: isLight
              ? YadNegarShadowOpacity.modalLight
              : YadNegarShadowOpacity.modalDark,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YadNegarRadii.popupMenu),
        ),
      ),
    );
  }
}
