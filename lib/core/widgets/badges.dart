import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/classification.dart';

/// Religious classification badge: icon + text + colour, never colour alone
/// (FR-LRN-06, NFR-A11Y-05).
class ClassificationBadge extends StatelessWidget {
  const ClassificationBadge(
    this.classification, {
    super.key,
    this.showArabicTerm = false,
  });

  final Classification classification;

  /// Adds the Arabic term (e.g. "فرض") after the label when the UI is not
  /// Arabic, so learners connect the label with the fiqh term.
  final bool showArabicTerm;

  @override
  Widget build(BuildContext context) {
    final ClassificationStyle st = classification.style(context);
    final String? term = classification.arabicTerm;
    final bool addTerm =
        showArabicTerm &&
        term != null &&
        Localizations.localeOf(context).languageCode != 'ar';
    final String label = addTerm
        ? '${classification.label(context.l10n)} · $term'
        : classification.label(context.l10n);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xs,
          AppSpacing.xxs,
          AppSpacing.sm,
          AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: st.background,
          borderRadius: AppRadius.smAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(st.icon, size: 16, color: st.foreground),
            const SizedBox(width: AppSpacing.xxs),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: st.foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner that marks development-only sample content (Phase 2 rule:
/// "clearly mark development-only content").
class DevContentBanner extends StatelessWidget {
  const DevContentBanner({super.key, this.message});

  /// Overrides the default "development sample" text, e.g. for previews of
  /// unapproved drafts.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final AppSemanticColors x = AppSemanticColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: x.devNotice,
        borderRadius: AppRadius.smAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.construction_outlined, size: 20, color: x.onDevNotice),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message ?? context.l10n.devContentBanner,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: x.onDevNotice),
            ),
          ),
        ],
      ),
    );
  }
}
