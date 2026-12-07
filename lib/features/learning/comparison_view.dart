import 'package:flutter/material.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/cards.dart';
import 'illustration_view.dart';
import 'learning_models.dart';
import 'reference_section.dart';

/// Correct vs. incorrect comparison (Phase 2 §6). Correct/incorrect are
/// shown with an icon AND a text label AND colour, never colour alone.
class ComparisonView extends StatelessWidget {
  const ComparisonView({super.key, required this.data});

  final ComparisonData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final Widget correct = _Side(isCorrect: true, caption: data.correctCaption);
    final Widget incorrect = _Side(
      isCorrect: false,
      caption: data.incorrectCaption,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            if (c.maxWidth >= 560) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: correct),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: incorrect),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                correct,
                const SizedBox(height: AppSpacing.md),
                incorrect,
              ],
            );
          },
        ),
        SectionHeader(l.compareExplanation),
        Text(data.explanation, style: t.bodyLarge),
        SectionHeader(l.compareConsequence),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ClassificationBadge(data.verdict),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(data.consequence, style: t.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        ReferenceSection(references: data.references),
      ],
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.isCorrect, required this.caption});

  final bool isCorrect;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    final AppSemanticColors x = AppSemanticColors.of(context);
    final l = context.l10n;
    final Color accent = isCorrect ? x.success : s.error;
    final Color bg = isCorrect ? x.successContainer : s.errorContainer;
    final Color fg = isCorrect ? x.onSuccessContainer : s.onErrorContainer;
    final String label = isCorrect ? l.compareCorrect : l.compareIncorrect;
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: accent, width: 2),
      ),
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          IllustrationView(semanticLabel: '$label. ${l.illustrationPending}'),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadius.smAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      isCorrect ? Icons.check_circle : Icons.cancel,
                      size: 20,
                      color: fg,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: fg),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            child: Text(caption, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
