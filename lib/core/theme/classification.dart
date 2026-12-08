import 'package:flutter/material.dart';

import 'app_colors.dart';

/// UI categories for religious classification badges (SCREEN_FLOW.md §5,
/// DATA_MODEL.md §4). Which category applies to an item is decided only by
/// reviewers; [pending] is used for unreviewed development content.
enum Classification {
  pillar,
  obligatory,
  condition,
  sunnahEmphasised,
  sunnahAbad,
  sunnahHayah,
  sunnah,
  recommended,
  disliked,
  wuduNullifier,
  salahInvalidator,
  invalidatingMistake,
  correctableMistake,
  scholarlyDifference,
  pending,
}

/// Background / foreground / icon for a badge, derived from the theme so
/// contrast holds in light and dark modes.
@immutable
class ClassificationStyle {
  const ClassificationStyle(this.background, this.foreground, this.icon);

  final Color background;
  final Color foreground;
  final IconData icon;
}

extension ClassificationVisuals on Classification {
  /// The fiqh term in Arabic for the three core categories, else null.
  String? get arabicTerm => switch (this) {
    Classification.obligatory => 'فرض',
    Classification.sunnah => 'سنة',
    Classification.condition => 'شرط',
    Classification.pillar => 'ركن',
    Classification.sunnahAbad => 'سنة بعض',
    Classification.sunnahHayah => 'سنة هيئة',
    _ => null,
  };

  IconData get icon => switch (this) {
    Classification.pillar => Icons.foundation_outlined,
    Classification.obligatory => Icons.priority_high,
    Classification.condition => Icons.rule,
    Classification.sunnahEmphasised => Icons.star,
    Classification.sunnahAbad => Icons.star_half,
    Classification.sunnahHayah => Icons.star_border_purple500_outlined,
    Classification.sunnah => Icons.star_outline,
    Classification.recommended => Icons.thumb_up_off_alt,
    Classification.disliked => Icons.do_not_disturb_on_outlined,
    Classification.wuduNullifier => Icons.block,
    Classification.salahInvalidator => Icons.cancel_outlined,
    Classification.invalidatingMistake => Icons.error_outline,
    Classification.correctableMistake => Icons.build_circle_outlined,
    Classification.scholarlyDifference => Icons.balance,
    Classification.pending => Icons.hourglass_empty,
  };

  ClassificationStyle style(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    final AppSemanticColors x = AppSemanticColors.of(context);
    final (Color bg, Color fg) = switch (this) {
      Classification.pillar ||
      Classification.obligatory => (s.primaryContainer, s.onPrimaryContainer),
      Classification.condition || Classification.scholarlyDifference => (
        s.tertiaryContainer,
        s.onTertiaryContainer,
      ),
      Classification.sunnahEmphasised ||
      Classification.sunnahAbad ||
      Classification.sunnahHayah ||
      Classification.sunnah ||
      Classification.recommended => (
        s.secondaryContainer,
        s.onSecondaryContainer,
      ),
      Classification.disliked || Classification.correctableMistake => (
        x.warningContainer,
        x.onWarningContainer,
      ),
      Classification.wuduNullifier ||
      Classification.salahInvalidator ||
      Classification.invalidatingMistake => (
        s.errorContainer,
        s.onErrorContainer,
      ),
      Classification.pending => (s.surfaceContainerHighest, s.onSurfaceVariant),
    };
    return ClassificationStyle(bg, fg, icon);
  }
}
