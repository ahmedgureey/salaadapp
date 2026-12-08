import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/content/content_models.dart';
import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learning/arabic_text_block.dart';
import '../learning/content_item_card.dart';
import '../learning/generic_screens.dart';
import '../learning/learning_models.dart';
import '../learning/reference_section.dart';
import 'data/wudu_repository.dart';
import 'wudu_widgets.dart';

/// Wudu topic screens; each reads one topic of the content bundle.
/// The mistakes screens live in wudu_mistakes.dart (Phase 6).
enum WuduTopic {
  intro('intro', WuduIds.topicIntro),
  conditions('conditions', WuduIds.topicConditions),
  obligatory('obligatory', WuduIds.topicObligatory),
  sunnah('sunnah', WuduIds.topicSunnah),
  nullifiers('nullifiers', WuduIds.topicNullifiers),
  nonNullifiers('non-nullifiers', WuduIds.topicNonNullifiers),
  doubts('doubts', WuduIds.topicDoubts);

  const WuduTopic(this.segment, this.topicId);

  final String segment;

  /// Content record id.
  final String topicId;

  String title(AppLocalizations l) => switch (this) {
    WuduTopic.intro => l.wuduIntro,
    WuduTopic.conditions => l.wuduConditions,
    WuduTopic.obligatory => l.wuduObligatory,
    WuduTopic.sunnah => l.wuduSunnah,
    WuduTopic.nullifiers => l.wuduNullifiers,
    WuduTopic.nonNullifiers => l.wuduNonNullifiers,
    WuduTopic.doubts => l.wuduDoubts,
  };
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
  ContentLookup content,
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
      for (final LocalizedText c in item.conditions)
        ContentNote(
          label: l.nullifierConditions,
          body: c.of(lang),
          icon: Icons.rule,
        ),
      for (final LocalizedText e in item.exceptions)
        ContentNote(
          label: l.nullifierExceptions,
          body: e.of(lang),
          icon: Icons.remove_circle_outline,
        ),
      for (final LocalizedText e in item.examples)
        ContentNote(
          label: l.nullifierExamples,
          body: e.of(lang),
          icon: Icons.lightbulb_outline,
        ),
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
    final String id = topic.topicId;
    return AppScaffold(
      title: topic.title(l),
      body: WuduContentGate(
        hasContent: (WuduContent c) => c.itemsOf(id).isNotEmpty,
        builder: (BuildContext context, WuduContent content) {
          final String lang = langOf(context);
          final LocalizedText? principle = content.topic(id)?.principle;
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              if (principle != null) ...<Widget>[
                _PrincipleCard(principle: principle),
                const SizedBox(height: AppSpacing.md),
              ],
              ContentItemList(
                showBanner: false,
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
              ..._relatedLinks(context, content),
            ],
          );
        },
      ),
    );
  }

  /// Phase 6: the nullifiers screen leads to the misconceptions and doubts
  /// sections; the doubts screen leads to the waswasah mistake.
  List<Widget> _relatedLinks(BuildContext context, WuduContent content) {
    final l = context.l10n;
    final String lang = langOf(context);
    final List<Widget> cards = <Widget>[
      if (topic == WuduTopic.nullifiers || topic == WuduTopic.doubts)
        if (content.itemsOf(WuduIds.topicNonNullifiers).isNotEmpty)
          NavCard(
            icon: Icons.check_circle_outline,
            title: l.wuduNonNullifiers,
            onTap: () => context.push(Routes.wuduNonNullifiers),
          ),
      if (topic == WuduTopic.nullifiers || topic == WuduTopic.nonNullifiers)
        if (content.itemsOf(WuduIds.topicDoubts).isNotEmpty)
          NavCard(
            icon: Icons.help_outline,
            title: l.wuduDoubts,
            onTap: () => context.push(Routes.wuduDoubts),
          ),
      if (topic == WuduTopic.doubts)
        if (content.mistake(WuduIds.mistakeWaswas) case final WuduMistake m)
          NavCard(
            icon: Icons.report_outlined,
            title: m.title.of(lang),
            onTap: () => context.push(Routes.wuduMistakeDetail(m.id)),
          ),
    ];
    if (cards.isEmpty) return const <Widget>[];
    return <Widget>[
      const SizedBox(height: AppSpacing.lg),
      Semantics(
        header: true,
        child: Text(
          l.wuduNullifiersMore,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      for (final Widget c in cards) ...<Widget>[
        c,
        const SizedBox(height: AppSpacing.xs),
      ],
    ];
  }
}

/// A legal maxim: the Arabic wording (always RTL, unchanged) and its
/// translation in the UI language, both from the content bundle.
class _PrincipleCard extends StatelessWidget {
  const _PrincipleCard({required this.principle});

  final LocalizedText principle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String lang = langOf(context);
    final String? arabic = principle.values['ar'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            l.wuduPrinciple,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (arabic != null)
          ArabicTextBlock(
            data: ArabicTextData(
              arabic: arabic,
              translation: lang == 'ar' ? '' : principle.of(lang),
            ),
          )
        else
          Text(principle.of(lang)),
      ],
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
