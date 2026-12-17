import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_fonts.dart';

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
      dangerForeground: Color.lerp(dangerForeground, other.dangerForeground, t)!,
      dangerIcon: Color.lerp(dangerIcon, other.dangerIcon, t)!,
      dangerBackground: Color.lerp(dangerBackground, other.dangerBackground, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      successForeground:
          Color.lerp(successForeground, other.successForeground, t)!,
      successIcon: Color.lerp(successIcon, other.successIcon, t)!,
      successBackground:
          Color.lerp(successBackground, other.successBackground, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
    );
  }
}

@immutable
class YadNegarPriorityColors extends ThemeExtension<YadNegarPriorityColors> {
  const YadNegarPriorityColors({
    required this.p1,
    required this.p2,
    required this.p3,
    required this.p4,
  });

  static const light = YadNegarPriorityColors(
    p1: Color(0xFFDC2626),
    p2: Color(0xFFD97706),
    p3: Color(0xFF2563EB),
    p4: Color(0xFF80829C),
  );

  static const dark = YadNegarPriorityColors(
    p1: Color(0xFFFF7770),
    p2: Color(0xFFFFB454),
    p3: Color(0xFF82AFFF),
    p4: Color(0xFFB0B2C7),
  );

  final Color p1;
  final Color p2;
  final Color p3;
  final Color p4;

  Color colorFor(String priority) => switch (priority) {
        'p1' => p1,
        'p2' => p2,
        'p3' => p3,
        'p4' => p4,
        _ => p3,
      };

  @override
  YadNegarPriorityColors copyWith({
    Color? p1,
    Color? p2,
    Color? p3,
    Color? p4,
  }) => YadNegarPriorityColors(
        p1: p1 ?? this.p1,
        p2: p2 ?? this.p2,
        p3: p3 ?? this.p3,
        p4: p4 ?? this.p4,
      );

  @override
  YadNegarPriorityColors lerp(
    covariant YadNegarPriorityColors? other,
    double t,
  ) {
    if (other == null) return this;
    return YadNegarPriorityColors(
      p1: Color.lerp(p1, other.p1, t)!,
      p2: Color.lerp(p2, other.p2, t)!,
      p3: Color.lerp(p3, other.p3, t)!,
      p4: Color.lerp(p4, other.p4, t)!,
    );
  }
}

abstract final class YadNegarTheme {
  static const Color _seed = Color(0xFF4169A1);

  static ThemeData light() => _build(brightness: Brightness.light);

  static ThemeData dark() => _build(brightness: Brightness.dark);

  static ThemeData _build({required Brightness brightness}) {
    // Deliberately not configurable: D-021 requires Vazirmatn everywhere.
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    ).copyWith(primary: _seed);
    final isLight = brightness == Brightness.light;
    final outline = scheme.outlineVariant;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: <ThemeExtension<dynamic>>[
        brightness == Brightness.light
            ? YadNegarSemanticColors.light
            : YadNegarSemanticColors.dark,
        brightness == Brightness.light
            ? YadNegarPriorityColors.light
            : YadNegarPriorityColors.dark,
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
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.vazirmatnFamily,
          color: scheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: outline.withValues(alpha: isLight ? 0.7 : 0.45),
            width: 1,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: isLight ? 0.48 : 0.65),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: TextStyle(fontFamily: AppFonts.vazirmatnFamily, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: BorderSide(color: outline),
          textStyle: TextStyle(fontFamily: AppFonts.vazirmatnFamily, fontWeight: FontWeight.w600),
        ),
      ),
      // Keep primary floating actions visually quiet and consistent across screens.
      // Explicit elevations avoid the heavy Material 3 default shadow in dense RTL layouts.
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        elevation: 2,
        focusElevation: 4,
        hoverElevation: 4,
        highlightElevation: 4,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: TextStyle(fontFamily: AppFonts.vazirmatnFamily, fontWeight: FontWeight.w600),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontFamily: AppFonts.vazirmatnFamily, color: scheme.onSurfaceVariant, fontSize: 12),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(fontFamily: AppFonts.vazirmatnFamily, color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(color: outline, thickness: 1, space: 1),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
