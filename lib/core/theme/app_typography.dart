import 'package:flutter/material.dart';

/// Type scale tuned for comfortable reading by children, adults and elderly
/// users. Fonts are the platform defaults for now (Roboto / SF Pro, and the
/// system Naskh face for Arabic). Bundled OFL fonts are a later decision
/// (REQUIREMENTS.md R-T3) and only need [fontFamily] to change here.
abstract final class AppTypography {
  static const String? fontFamily = null;

  static TextTheme textTheme(ColorScheme scheme, {required bool arabicUi}) {
    // Arabic script needs extra line height for diacritics.
    final double body = arabicUi ? 1.7 : 1.5;
    final double title = arabicUi ? 1.5 : 1.3;
    final Color ink = scheme.onSurface;
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        height: title,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
        color: ink,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        height: title,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        color: ink,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        height: title,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        height: title,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontSize: 17,
        height: title,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleSmall: TextStyle(
        fontSize: 15,
        height: title,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: TextStyle(fontSize: 17, height: body, color: ink),
      bodyMedium: TextStyle(fontSize: 15, height: body, color: ink),
      bodySmall: TextStyle(
        fontSize: 13,
        height: body,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 15,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      labelMedium: TextStyle(
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      labelSmall: TextStyle(
        fontSize: 12,
        height: 1.3,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  /// Style for Arabic recitations and supplications (FR-LRN-04). Always used
  /// inside an RTL [Directionality], whatever the UI language.
  static TextStyle arabicRecitation(ColorScheme scheme) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 2.0,
    fontWeight: FontWeight.w500,
    color: scheme.onSurface,
  );
}
