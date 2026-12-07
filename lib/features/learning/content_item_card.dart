import 'package:flutter/material.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/badges.dart';
import 'arabic_text_block.dart';
import 'learning_models.dart';
import 'reference_section.dart';

/// Card for one item on a topic screen: classification, title, body,
/// optional Arabic, optional correction (mistakes) and references.
class ContentItemCard extends StatelessWidget {
  const ContentItemCard({super.key, required this.item});

  final ContentItemData item;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ClassificationBadge(item.classification),
            const SizedBox(height: AppSpacing.sm),
            Text(item.title, style: t.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(item.body, style: t.bodyLarge),
            if (item.correction != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.check_circle_outline, size: 20, color: s.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      item.correction!,
                      style: t.bodyMedium?.copyWith(color: s.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ],
            if (item.arabic != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ArabicTextBlock(data: item.arabic!),
              ),
            ],
            if (item.references.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ReferenceSection(references: item.references),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Convenience: a list of [ContentItemCard]s with spacing, preceded by the
/// development banner. Used by every topic screen.
class ContentItemList extends StatelessWidget {
  const ContentItemList({super.key, required this.items, this.intro});

  final List<ContentItemData> items;
  final String? intro;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const DevContentBanner(),
        if (intro != null) ...<Widget>[
          Text(intro!, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.md),
        ],
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          ContentItemCard(item: items[i]),
        ],
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(context.l10n.emptyBody, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}
