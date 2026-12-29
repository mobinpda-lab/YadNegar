/// Canonical, app-wide visual tokens for YadNegar.
///
/// Feature code should consume these tokens (or Theme.of(context)) rather
/// than introducing local spacing, shape, typography or motion constants.
abstract final class YadNegarSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

abstract final class YadNegarRadii {
  static const double small = 8;
  static const double control = 12;
  static const double input = 14;
  static const double featuredControl = 18;
  static const double card = 16;
  static const double dialog = 20;
  static const double sheet = 24;
  static const double pill = 999;
  static const double snackBar = 14;
  static const double popupMenu = 14;
}

abstract final class YadNegarBorders {
  /// Shared outline width for canonical floating and themed cards.
  static const double card = 0.8;
}

abstract final class YadNegarControlMetrics {
  static const double minimumTouchTarget = 48;
  static const double standardIcon = 20;
  static const double compactIcon = 18;
  static const double prominentIcon = 24;
  static const double largeIcon = 32;
}

abstract final class YadNegarTypography {
  static const double caption = 12;
  static const double bodySmall = 14;
  static const double body = 16;
  static const double titleSmall = 18;
  static const double titleMedium = 20;
  static const double titleLarge = 24;
}

abstract final class YadNegarMotion {
  static const Duration standardDuration = Duration(milliseconds: 250);
  static const Duration quickDuration = Duration(milliseconds: 200);
  static const Duration deliberateDuration = Duration(milliseconds: 300);
}
