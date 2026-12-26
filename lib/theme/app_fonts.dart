import 'package:flutter/painting.dart';

/// The one permitted font family for all YadNegar Flutter UI.
abstract final class AppFonts {
  static const String vazirmatnFamily = 'Vazirmatn';
}

/// Canonical weights shipped by the single approved font family.
abstract final class AppFontWeights {
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
}
