import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App-wide theme. The primary color and font are chosen in the builder.
class AppTheme {
  AppTheme._();

  /// Brand / accent color used across all screens.
  static const Color primary = Color(0xFFE53935);

  /// Global corner radius (0 = sharp), matching the app's appearance setting.
  /// Fixed screens (login / register / notifications) use this so their buttons
  /// and fields share the app's rounding.
  static const double radius = 12.0;

  /// The app-wide Google Font family chosen in App Settings.
  static const String fontFamily = 'Roboto';

  /// A Google Font [TextStyle], falling back to [base] on any error.
  static TextStyle font([TextStyle base = const TextStyle()]) {
    try {
      return GoogleFonts.getFont(fontFamily, textStyle: base);
    } catch (_) {
      return base;
    }
  }

  /// The app's [ThemeData] with the chosen Google Font applied app-wide.
  static ThemeData themeData() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: primary),
      useMaterial3: true,
    );
    try {
      return base.copyWith(
        textTheme: GoogleFonts.getTextTheme(fontFamily, base.textTheme),
      );
    } catch (_) {
      return base;
    }
  }
}
