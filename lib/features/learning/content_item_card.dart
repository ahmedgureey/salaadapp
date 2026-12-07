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
            if (item.classification != null) ...<Widget>[
              ClassificationBadge(item.classification!, showArabicTerm: true),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(item.title, style: t.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(item.body, style: t.bodyLarge),
            if (item.points.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              for (final String p in item.points)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: 9,
                          end: AppSpacing.sm,
                        ),
                        child: Icon(Icons.circle, size: 6, color: s.primary),
                      ),
                      Expanded(child: Text(p, style: t.bodyLarge)),
                    ],
                  ),
                ),
            ],
            for (final ContentNote n in item.notes) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              NoteBlock(note: n),
            ],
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
  const ContentItemList({
    super.key,
    required this.items,
    this.intro,
    this.bannerMessage,
    this.showBanner = true,
  });

  final List<ContentItemData> items;
  final String? intro;

  /// Text of the top banner; defaults to the development-sample notice.
  final String? bannerMessage;

  /// False when the screen shows its own banner above this list.
  final bool showBanner;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showBanner) DevContentBanner(message: bannerMessage),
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

/// A labelled note (e.g. "What is required (minimum)") used by content cards
/// and learning pages.
class NoteBlock extends StatelessWidget {
  const NoteBlock({super.key, required this.note});

  final ContentNote note;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: s.surfaceContainerLow,
        borderRadius: AppRadius.smAll,
        border: BorderDirectional(
          start: BorderSide(color: s.primary, width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (note.icon != null) ...<Widget>[
            Icon(note.icon, size: 20, color: s.primary),
            const SizedBox(width: AppSpacing.xs),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (note.label != null) ...<Widget>[
                  Text(note.label!, style: t.labelLarge),
                  const SizedBox(height: AppSpacing.xxs),
                ],
                Text(note.body, style: t.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
