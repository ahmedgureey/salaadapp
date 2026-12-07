import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/content/content_models.dart';
import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/classification.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learning/content_item_card.dart';
import '../learning/generic_screens.dart';
import '../learning/learning_models.dart';
import '../learning/reference_section.dart';
import 'data/wudu_repository.dart';
import 'wudu_widgets.dart';

/// Wudu topic screens.
///
/// Intro, conditions, obligatory and sunnah read the reviewed content
/// bundle. Mistakes and nullifiers are Phase 6: their navigation entries
/// exist and still show the Phase 2 development samples.
enum WuduTopic {
  intro('intro', WuduIds.topicIntro),
  conditions('conditions', WuduIds.topicConditions),
  obligatory('obligatory', WuduIds.topicObligatory),
  sunnah('sunnah', WuduIds.topicSunnah),
  mistakes('mistakes', null),
  nullifiers('nullifiers', null);

  const WuduTopic(this.segment, this.topicId);

  final String segment;

  /// Content record id, or null for Phase 6 placeholders.
  final String? topicId;

  String title(AppLocalizations l) => switch (this) {
    WuduTopic.intro => l.wuduIntro,
    WuduTopic.conditions => l.wuduConditions,
    WuduTopic.obligatory => l.wuduObligatory,
    WuduTopic.sunnah => l.wuduSunnah,
    WuduTopic.mistakes => l.wuduMistakes,
    WuduTopic.nullifiers => l.wuduNullifiers,
  };

  List<ContentItemData> devItems(AppLocalizations l) {
    final String p = 'wudu.$segment';
    return switch (this) {
      WuduTopic.mistakes => DevContent.mistakes(l, p),
      _ => DevContent.items(l, p, Classification.wuduNullifier),
    };
  }
}

/// W00: Wudu overview with the eight sections (Phase 5 §2).
class WuduHubScreen extends StatelessWidget {
  const WuduHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    void push(String route) => context.push(route);
    return HubScreen(
      title: l.wuduTitle,
      intro: l.wuduHubIntro,
      cards: <Widget>[
        NavCard(
          icon: Icons.info_outline,
          title: l.wuduIntro,
          onTap: () => push(Routes.wuduIntro),
        ),
        NavCard(
          icon: Icons.rule,
          title: l.wuduConditions,
          onTap: () => push(Routes.wuduConditions),
        ),
        NavCard(
          icon: Icons.priority_high,
          title: l.wuduObligatory,
          onTap: () => push(Routes.wuduObligatory),
        ),
        NavCard(
          icon: Icons.star_outline,
          title: l.wuduSunnah,
          onTap: () => push(Routes.wuduSunnah),
        ),
        NavCard(
          icon: Icons.format_list_numbered,
          title: l.wuduGuide,
          emphasized: true,
          onTap: () => push(Routes.wuduLearn),
        ),
        NavCard(
          icon: Icons.report_outlined,
          title: l.wuduMistakes,
          onTap: () => push(Routes.wuduMistakes),
        ),
        NavCard(
          icon: Icons.block,
          title: l.wuduNullifiers,
          onTap: () => push(Routes.wuduNullifiers),
        ),
        NavCard(
          icon: Icons.auto_stories_outlined,
          title: l.wuduDua,
          onTap: () => push(Routes.wuduDua),
        ),
      ],
    );
  }
}

/// Converts a content item to the shared card model.
ContentItemData wuduItemCard(
  BuildContext context,
  WuduContent content,
  WuduItem item,
) {
  final l = context.l10n;
  final String lang = langOf(context);
  return ContentItemData(
    id: item.id,
    title: item.title.of(lang),
    body: item.description?.of(lang) ?? '',
    classification: item.ruling.badge,
    points: <String>[for (final LocalizedText p in item.points) p.of(lang)],
    notes: <ContentNote>[
      if (item.minimum != null)
        ContentNote(label: l.wuduMinimumLabel, body: item.minimum!.of(lang)),
      if (item.complete != null)
        ContentNote(label: l.wuduCompleteLabel, body: item.complete!.of(lang)),
      for (final KhilafNote k in item.khilaf)
        ContentNote(
          label: l.classScholarlyDifference,
          body: k.summary.of(lang),
          icon: Icons.balance,
        ),
    ],
    references: referencesOf(context, content, item.citationIds),
  );
}

class WuduTopicScreen extends StatelessWidget {
  const WuduTopicScreen({super.key, required this.topic});

  final WuduTopic topic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String? id = topic.topicId;
    if (id == null) {
      // Phase 6 placeholder (development samples).
      return TopicScreen(title: topic.title(l), items: topic.devItems(l));
    }
    return AppScaffold(
      title: topic.title(l),
      body: WuduContentGate(
        hasContent: (WuduContent c) => c.itemsOf(id).isNotEmpty,
        builder: (BuildContext context, WuduContent content) {
          final String lang = langOf(context);
          return PageListView(
            children: <Widget>[
              ContentItemList(
                bannerMessage: content.isPreview
                    ? l.contentPreviewBanner
                    : null,
                intro: content.topic(id)?.description?.of(lang),
                items: <ContentItemData>[
                  for (final WuduItem item in content.itemsOf(id))
                    wuduItemCard(context, content, item),
                ],
              ),
              if (topic == WuduTopic.obligatory ||
                  topic == WuduTopic.sunnah) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () => context.push(
                    Routes.wuduLearnStep(
                      topic == WuduTopic.obligatory
                          ? WuduMode.essential.segment
                          : WuduMode.complete.segment,
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(
                    topic == WuduTopic.obligatory
                        ? l.wuduModeEssential
                        : l.wuduModeComplete,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// W09: supplication after Wudu.
class WuduDuaScreen extends StatelessWidget {
  const WuduDuaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: l.wuduDua,
      body: WuduContentGate(
        hasContent: (WuduContent c) => c.item(WuduIds.duaItem) != null,
        builder: (BuildContext context, WuduContent content) {
          final String lang = langOf(context);
          final WuduItem dua = content.item(WuduIds.duaItem)!;
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              if (dua.description != null) ...<Widget>[
                Text(
                  dua.description!.of(lang),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              for (final Recitation r in content.recitationsOf(
                dua.recitationIds,
              )) ...<Widget>[
                RecitationBlock(recitation: r, content: content),
                const SizedBox(height: AppSpacing.md),
              ],
              ReferenceSection(
                references: referencesOf(context, content, dua.citationIds),
              ),
            ],
          );
        },
      ),
    );
  }
}

class WuduComparisonListScreen extends StatelessWidget {
  const WuduComparisonListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ComparisonListScreen(
      title: l.wuduCompare,
      items: DevContent.comparisons(l, 'wudu.comparison'),
      detailRoute: Routes.wuduCompareDetail,
    );
  }
}

class WuduComparisonDetailScreen extends StatelessWidget {
  const WuduComparisonDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => ComparisonDetailScreen(
    data: DevContent.comparisonById(context.l10n, 'wudu.comparison', id),
  );
}
