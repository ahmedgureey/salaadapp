import 'package:flutter/widgets.dart';

/// 4-point spacing scale. Use these instead of raw numbers.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Horizontal page padding on phones.
  static const double page = 20;
}

/// Restrained corner radii (no pill-shaped cards).
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
}

/// Layout breakpoints (logical width), see SCREEN_FLOW.md §6.
abstract final class AppBreakpoints {
  static const double medium = 600;
  static const double expanded = 840;

  /// Maximum readable content width on large screens.
  static const double contentMaxWidth = 720;
}

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}

/// Minimum touch target (NFR-A11Y-02).
const double kMinTouchTarget = 48;

/// Allowed range for the in-app text size (FR-SET-04).
const double kMinAppTextScale = 0.85;
const double kMaxAppTextScale = 1.6;

/// Clamp for the combined system x app text scale (SCREEN_FLOW.md §6).
const double kMinEffectiveTextScale = 0.85;
const double kMaxEffectiveTextScale = 2.0;
