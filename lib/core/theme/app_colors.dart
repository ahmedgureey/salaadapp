import 'package:flutter/material.dart';

/// Raw colour palette. Widgets should read colours from [ColorScheme] or
/// [AppSemanticColors], never from this class directly.
abstract final class AppPalette {
  // Light: deep emerald + warm off-white + restrained neutrals.
  static const Color emerald = Color(0xFF0B6B4F);
  static const Color emeraldContainer = Color(0xFFD6EDE3);
  static const Color onEmeraldContainer = Color(0xFF003827);
  static const Color sand = Color(0xFF7A5C2E);
  static const Color sandContainer = Color(0xFFF1E6D2);
  static const Color onSandContainer = Color(0xFF2B1E08);
  static const Color offWhite = Color(0xFFFAF7F0);
  static const Color ink = Color(0xFF1D1C19);
  static const Color inkMuted = Color(0xFF5A564E);
  static const Color outline = Color(0xFF8A857B);
  static const Color outlineSoft = Color(0xFFDDD7CB);

  // Dark.
  static const Color emeraldLight = Color(0xFF6FD3AC);
  static const Color onEmeraldLight = Color(0xFF00382A);
  static const Color emeraldDeep = Color(0xFF0B513C);
  static const Color onEmeraldDeep = Color(0xFFC9F0DF);
  static const Color sandLight = Color(0xFFE3C590);
  static const Color onSandLight = Color(0xFF3F2D0B);
  static const Color sandDeep = Color(0xFF5A4420);
  static const Color onSandDeep = Color(0xFFFBE9C9);
  static const Color night = Color(0xFF111412);
  static const Color nightInk = Color(0xFFE7E3DA);
  static const Color nightInkMuted = Color(0xFFBEB8AD);
  static const Color nightOutline = Color(0xFF8F8A80);
  static const Color nightOutlineSoft = Color(0xFF3E433F);
}

ColorScheme buildColorScheme(Brightness brightness) {
  if (brightness == Brightness.light) {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: AppPalette.emerald,
      onPrimary: Colors.white,
      primaryContainer: AppPalette.emeraldContainer,
      onPrimaryContainer: AppPalette.onEmeraldContainer,
      secondary: AppPalette.sand,
      onSecondary: Colors.white,
      secondaryContainer: AppPalette.sandContainer,
      onSecondaryContainer: AppPalette.onSandContainer,
      tertiary: Color(0xFF2C5F8A),
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFD6E6F5),
      onTertiaryContainer: Color(0xFF0B2740),
      error: Color(0xFFB3261E),
      onError: Colors.white,
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF410E0B),
      surface: AppPalette.offWhite,
      onSurface: AppPalette.ink,
      onSurfaceVariant: AppPalette.inkMuted,
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF6F2EA),
      surfaceContainer: Color(0xFFF1ECE3),
      surfaceContainerHigh: Color(0xFFEBE6DC),
      surfaceContainerHighest: Color(0xFFE5DFD4),
      outline: AppPalette.outline,
      outlineVariant: AppPalette.outlineSoft,
      inverseSurface: Color(0xFF32302C),
      onInverseSurface: Color(0xFFF5F0E7),
      inversePrimary: AppPalette.emeraldLight,
      shadow: Colors.black,
      scrim: Colors.black,
    );
  }
  return const ColorScheme(
    brightness: Brightness.dark,
    primary: AppPalette.emeraldLight,
    onPrimary: AppPalette.onEmeraldLight,
    primaryContainer: AppPalette.emeraldDeep,
    onPrimaryContainer: AppPalette.onEmeraldDeep,
    secondary: AppPalette.sandLight,
    onSecondary: AppPalette.onSandLight,
    secondaryContainer: AppPalette.sandDeep,
    onSecondaryContainer: AppPalette.onSandDeep,
    tertiary: Color(0xFFA3C9EE),
    onTertiary: Color(0xFF0B2740),
    tertiaryContainer: Color(0xFF1C4466),
    onTertiaryContainer: Color(0xFFD6E6F5),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: AppPalette.night,
    onSurface: AppPalette.nightInk,
    onSurfaceVariant: AppPalette.nightInkMuted,
    surfaceContainerLowest: Color(0xFF0C0F0D),
    surfaceContainerLow: Color(0xFF191D1A),
    surfaceContainer: Color(0xFF1D221F),
    surfaceContainerHigh: Color(0xFF272C29),
    surfaceContainerHighest: Color(0xFF323734),
    outline: AppPalette.nightOutline,
    outlineVariant: AppPalette.nightOutlineSoft,
    inverseSurface: AppPalette.nightInk,
    onInverseSurface: Color(0xFF2B2E2C),
    inversePrimary: AppPalette.emerald,
    shadow: Colors.black,
    scrim: Colors.black,
  );
}

/// Semantic colours that Material's [ColorScheme] has no slot for.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.illustrationBackground,
    required this.devNotice,
    required this.onDevNotice,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  /// Neutral panel behind every instructional illustration.
  final Color illustrationBackground;

  /// "Development-only content" banner.
  final Color devNotice;
  final Color onDevNotice;

  static const AppSemanticColors light = AppSemanticColors(
    success: Color(0xFF1B7A4A),
    onSuccess: Colors.white,
    successContainer: Color(0xFFD3F0DF),
    onSuccessContainer: Color(0xFF00391D),
    warning: Color(0xFF8A5300),
    onWarning: Colors.white,
    warningContainer: Color(0xFFFFE3BF),
    onWarningContainer: Color(0xFF2D1700),
    illustrationBackground: Color(0xFFF1ECE3),
    devNotice: Color(0xFFFFF1CC),
    onDevNotice: Color(0xFF4A3400),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: Color(0xFF7BD9A2),
    onSuccess: Color(0xFF00391D),
    successContainer: Color(0xFF0F5232),
    onSuccessContainer: Color(0xFFD3F0DF),
    warning: Color(0xFFF5BF6B),
    onWarning: Color(0xFF2D1700),
    warningContainer: Color(0xFF6A4100),
    onWarningContainer: Color(0xFFFFE3BF),
    illustrationBackground: Color(0xFF1D221F),
    devNotice: Color(0xFF4A3A12),
    onDevNotice: Color(0xFFFFE9B0),
  );

  static AppSemanticColors of(BuildContext context) =>
      Theme.of(context).extension<AppSemanticColors>()!;

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? illustrationBackground,
    Color? devNotice,
    Color? onDevNotice,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      illustrationBackground:
          illustrationBackground ?? this.illustrationBackground,
      devNotice: devNotice ?? this.devNotice,
      onDevNotice: onDevNotice ?? this.onDevNotice,
    );
  }

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      illustrationBackground: Color.lerp(
        illustrationBackground,
        other.illustrationBackground,
        t,
      )!,
      devNotice: Color.lerp(devNotice, other.devNotice, t)!,
      onDevNotice: Color.lerp(onDevNotice, other.onDevNotice, t)!,
    );
  }
}
