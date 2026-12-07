import 'package:flutter/material.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/app_typography.dart';
import 'learning_models.dart';

/// Arabic recitation or supplication with its translation (FR-LRN-04/05).
///
/// The Arabic line is always RTL and tagged with the Arabic locale for
/// screen readers (NFR-A11Y-06), whatever the UI language. The translation
/// follows the UI direction.
class ArabicTextBlock extends StatelessWidget {
  const ArabicTextBlock({super.key, required this.data, this.footer});

  final ArabicTextData data;

  /// Optional widget under the text, e.g. [AudioPlayerControls].
  final Widget? footer;

  static const Locale _arabic = Locale('ar');

  @override
  Widget build(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    final TextTheme t = Theme.of(context).textTheme;
    final l = context.l10n;
    final bool uiIsArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: s.surfaceContainerLow,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: s.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l.arabicLabel, style: t.labelSmall),
          const SizedBox(height: AppSpacing.xs),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text.rich(
              TextSpan(text: data.arabic, locale: _arabic),
              style: AppTypography.arabicRecitation(s),
              textAlign: TextAlign.center,
            ),
          ),
          if (!uiIsArabic) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            Text(l.translationLabel, style: t.labelSmall),
            const SizedBox(height: AppSpacing.xxs),
            Text(data.translation, style: t.bodyLarge),
          ],
          if (footer != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            footer!,
          ],
        ],
      ),
    );
  }
}
