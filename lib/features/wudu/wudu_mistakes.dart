import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/content/content_models.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/classification.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/responsive.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learning/content_item_card.dart';
import '../learning/learning_models.dart';
import '../learning/reference_section.dart';
import 'data/wudu_repository.dart';
import 'wudu_widgets.dart';

/// Phase 6: common Wudu mistakes (overview, comparison and detail).
///
/// Every ruling, correction and reference comes from the content bundle
/// (assets/content/mistakes/wudu_mistakes.json via
/// tool/build_app_content.dart). This file only decides how it is shown.

String mistakeCategoryLabel(AppLocalizations l, String category) =>
    switch (category) {
      'intention' => l.mistakeCatIntention,
      'hands' => l.mistakeCatHands,
      'face' => l.mistakeCatFace,
      'arms' => l.mistakeCatArms,
      'head' => l.mistakeCatHead,
      'feet' => l.mistakeCatFeet,
      'sequence' => l.mistakeCatSequence,
      'boundaries' => l.mistakeCatBoundaries,
      'water_usage' => l.mistakeCatWaterUsage,
      'water_blocking' => l.mistakeCatWaterBlocking,
      _ => l.mistakeCatOther,
    };

IconData mistakeCategoryIcon(String category) => switch (category) {
  'intention' => Icons.lightbulb_outline,
  'hands' => Icons.back_hand_outlined,
  'face' => Icons.face_outlined,
  'arms' => Icons.front_hand_outlined,
  'head' => Icons.person_outline,
  'feet' => Icons.directions_walk,
  'sequence' => Icons.format_list_numbered,
  'boundaries' => Icons.crop_free,
  'water_usage' => Icons.water_drop_outlined,
  'water_blocking' => Icons.layers_outlined,
  _ => Icons.help_outline,
};

String mistakeGroupLabel(AppLocalizations l, MistakeGroup g) => switch (g) {
  MistakeGroup.invalidating => l.mistakeGroupInvalidating,
  MistakeGroup.correctable => l.mistakeGroupCorrectable,
  MistakeGroup.sunnah => l.mistakeGroupSunnah,
  MistakeGroup.disliked => l.mistakeGroupDisliked,
};

/// Badge for a mistake group: icon + text, never colour alone.
class MistakeGroupBadge extends StatelessWidget {
  const MistakeGroupBadge(this.group, {super.key});

  final MistakeGroup group;

  @override
  Widget build(BuildContext context) {
    final ClassificationStyle st = group.badge.style(context);
    final String label = mistakeGroupLabel(context.l10n, group);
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

Widget _badges(WuduMistake m) => Wrap(
  spacing: AppSpacing.xs,
  runSpacing: AppSpacing.xxs,
  children: <Widget>[
    for (final MistakeGroup g in MistakeGroup.values)
      if (m.groups.contains(g)) MistakeGroupBadge(g),
  ],
);

/// W06: the mistakes overview, grouped by category, filterable by group.
class WuduMistakesScreen extends StatefulWidget {
  const WuduMistakesScreen({super.key});

  @override
  State<WuduMistakesScreen> createState() => _WuduMistakesScreenState();
}

class _WuduMistakesScreenState extends State<WuduMistakesScreen> {
  MistakeGroup? _filter;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    return AppScaffold(
      title: l.wuduMistakes,
      body: WuduContentGate(
        hasContent: (WuduContent c) => c.mistakes.isNotEmpty,
        builder: (BuildContext context, WuduContent content) {
          final String lang = langOf(context);
          final List<WuduMistake> all = content.mistakes;
          final List<MistakeGroup> groups = <MistakeGroup>[
            for (final MistakeGroup g in MistakeGroup.values)
              if (all.any((WuduMistake m) => m.groups.contains(g))) g,
          ];
          final MistakeGroup? filter = _filter;
          final List<WuduMistake> shown = filter == null
              ? all
              : all
                    .where((WuduMistake m) => m.groups.contains(filter))
                    .toList();
          final String? intro = content
              .topic(WuduIds.topicMistakes)
              ?.description
              ?.of(lang);
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              if (intro != null) ...<Widget>[
                Text(intro, style: t.bodyLarge),
                const SizedBox(height: AppSpacing.md),
              ],
              Semantics(
                container: true,
                label: l.mistakeFilterLabel,
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    FilterChip(
                      label: Text(l.mistakeGroupAll),
                      selected: filter == null,
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                    for (final MistakeGroup g in groups)
                      FilterChip(
                        avatar: Icon(g.badge.icon, size: 18),
                        label: Text(mistakeGroupLabel(l, g)),
                        selected: filter == g,
                        onSelected: (_) =>
                            setState(() => _filter = filter == g ? null : g),
                      ),
                  ],
                ),
              ),
              for (final String cat in kWuduMistakeCategories)
                if (shown.any(
                  (WuduMistake m) => m.category == cat,
                )) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  Semantics(
                    header: true,
                    child: Row(
                      children: <Widget>[
                        Icon(mistakeCategoryIcon(cat), size: 20),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            mistakeCategoryLabel(l, cat),
                            style: t.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final WuduMistake m in shown)
                    if (m.category == cat) _MistakeCard(mistake: m),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _MistakeCard extends StatelessWidget {
  const _MistakeCard({required this.mistake});

  final WuduMistake mistake;

  @override
  Widget build(BuildContext context) {
    final String lang = langOf(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: () => context.push(Routes.wuduMistakeDetail(mistake.id)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kMinTouchTarget),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        mistake.title.of(lang),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      _badges(mistake),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _PanelKind { correct, incorrect, caution }

/// Correct vs incorrect, side by side when there is room, else stacked.
/// Each panel carries an icon and a word (not colour alone) and the method
/// text from the content. A panel without a manifest entry shows text only;
/// a manifest entry without approved art shows the pending placeholder.
class MistakeComparison extends StatelessWidget {
  const MistakeComparison({
    super.key,
    required this.art,
    this.correctText,
    this.incorrectText,
  });

  /// Width from which the two panels sit side by side.
  static const double sideBySideWidth = 560;

  final MistakeArt art;
  final String? correctText;
  final String? incorrectText;

  @override
  Widget build(BuildContext context) {
    final List<Widget> panels = <Widget>[
      if (art.correct != null || correctText != null)
        _ComparisonPanel(
          kind: _PanelKind.correct,
          asset: art.correct,
          caption: correctText,
        ),
      if (art.incorrect != null || incorrectText != null)
        _ComparisonPanel(
          kind: art.incorrect?.marker == 'caution'
              ? _PanelKind.caution
              : _PanelKind.incorrect,
          asset: art.incorrect,
          caption: incorrectText,
        ),
    ];
    if (panels.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        if (panels.length == 2 && c.maxWidth >= sideBySideWidth) {
          return Row(
            key: const ValueKey<String>('comparison-side-by-side'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: panels[0]),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: panels[1]),
            ],
          );
        }
        return Column(
          key: const ValueKey<String>('comparison-stacked'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < panels.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              panels[i],
            ],
          ],
        );
      },
    );
  }
}

class _ComparisonPanel extends StatelessWidget {
  const _ComparisonPanel({required this.kind, this.asset, this.caption});

  final _PanelKind kind;
  final IllustrationAsset? asset;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ColorScheme s = Theme.of(context).colorScheme;
    final AppSemanticColors x = AppSemanticColors.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final (IconData icon, Color color, String label) = switch (kind) {
      _PanelKind.correct => (
        Icons.check_circle,
        x.success,
        l.comparisonCorrect,
      ),
      _PanelKind.incorrect => (Icons.cancel, s.error, l.comparisonIncorrect),
      _PanelKind.caution => (Icons.error, x.warning, l.comparisonCaution),
    };
    final IllustrationAsset? a = asset;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (a != null) ...<Widget>[
            WuduIllustration(
              assets: <IllustrationAsset>[a],
              fallbackLabel: caption ?? label,
              maxHeight: 200,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Semantics(
            label: caption == null ? label : '$label: $caption',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(icon, color: color, size: 24),
                    const SizedBox(width: AppSpacing.xs),
                    Text(label, style: t.titleSmall),
                  ],
                ),
                if (caption != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(caption!, style: t.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// W07: one mistake: comparison, classification, effect, correction,
/// references and previous / next.
class WuduMistakeDetailScreen extends StatelessWidget {
  const WuduMistakeDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: l.wuduMistakes,
      body: WuduContentGate(
        hasContent: (WuduContent c) => c.mistake(id) != null,
        builder: (BuildContext context, WuduContent content) {
          final String lang = langOf(context);
          final TextTheme t = Theme.of(context).textTheme;
          final List<WuduMistake> list = content.mistakes;
          final int index = list.indexWhere((WuduMistake m) => m.id == id);
          final WuduMistake m = list[index];
          final MistakeArt art = content.artFor(id);
          const Widget gap = SizedBox(height: AppSpacing.sm);
          final (
            IconData validIcon,
            String validLabel,
          ) = switch (m.remainsValid) {
            Validity.yes => (Icons.check_circle_outline, l.mistakeValidYes),
            Validity.no => (Icons.cancel_outlined, l.mistakeValidNo),
            _ => (Icons.help_outline, l.mistakeValidDepends),
          };
          final String? consequence = m.consequence?.of(lang);
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              Text(l.mistakeCount(index + 1, list.length), style: t.labelLarge),
              const SizedBox(height: AppSpacing.xxs),
              Semantics(
                header: true,
                child: Text(m.title.of(lang), style: t.headlineSmall),
              ),
              const SizedBox(height: AppSpacing.xs),
              _badges(m),
              const SizedBox(height: AppSpacing.md),
              MistakeComparison(
                art: art,
                correctText: m.correctMethod?.of(lang),
                incorrectText: m.incorrectMethod?.of(lang),
              ),
              for (final IllustrationAsset e in art.explainers) ...<Widget>[
                gap,
                WuduIllustration(
                  assets: <IllustrationAsset>[e],
                  fallbackLabel: m.title.of(lang),
                  maxHeight: 200,
                ),
              ],
              if (m.description != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                NoteBlock(
                  note: ContentNote(
                    label: l.mistakeExplanation,
                    body: m.description!.of(lang),
                    icon: Icons.info_outline,
                  ),
                ),
              ],
              gap,
              NoteBlock(
                note: ContentNote(
                  label: '${l.mistakeEffect}: $validLabel',
                  body: consequence ?? validLabel,
                  icon: validIcon,
                ),
              ),
              if (m.correction != null) ...<Widget>[
                gap,
                NoteBlock(
                  note: ContentNote(
                    label: l.mistakeCorrection,
                    body: m.correction!.of(lang),
                    icon: Icons.build_outlined,
                  ),
                ),
              ],
              if (m.repetitionNote != null) ...<Widget>[
                gap,
                NoteBlock(
                  note: ContentNote(
                    label: l.mistakeRepeat,
                    body: m.repetitionNote!.of(lang),
                    icon: Icons.replay,
                  ),
                ),
              ],
              if (m.intentionality != null) ...<Widget>[
                gap,
                NoteBlock(
                  note: ContentNote(
                    label: l.mistakeIntentionality,
                    body: m.intentionality!.of(lang),
                    icon: Icons.psychology_outlined,
                  ),
                ),
              ],
              for (final KhilafNote k in m.khilaf) ...<Widget>[
                gap,
                NoteBlock(
                  note: ContentNote(
                    label: l.classScholarlyDifference,
                    body: k.summary.of(lang),
                    icon: Icons.balance,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              ReferenceSection(
                references: referencesOf(context, content, m.citationIds),
              ),
              const SizedBox(height: AppSpacing.lg),
              _PrevNext(list: list, index: index),
            ],
          );
        },
      ),
    );
  }
}

class _PrevNext extends StatelessWidget {
  const _PrevNext({required this.list, required this.index});

  final List<WuduMistake> list;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Replacing keeps the back stack: "back" still returns to the screen the
    // learner came from (overview or a learning step).
    void open(int i) =>
        context.pushReplacement(Routes.wuduMistakeDetail(list[i].id));
    return Row(
      children: <Widget>[
        Expanded(
          child: OutlinedButton.icon(
            onPressed: index > 0 ? () => open(index - 1) : null,
            icon: const Icon(Icons.chevron_left),
            label: Text(l.mistakePrevious),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: FilledButton.icon(
            onPressed: index < list.length - 1 ? () => open(index + 1) : null,
            icon: const Icon(Icons.chevron_right),
            iconAlignment: IconAlignment.end,
            label: Text(l.mistakeNext),
          ),
        ),
      ],
    );
  }
}

/// Links from a learning step to its common mistakes (Phase 6 §12). Opening
/// one pushes the detail on top of the step, so "back" returns to the same
/// step with its progress intact.
class RelatedMistakes extends StatelessWidget {
  const RelatedMistakes({super.key, required this.mistakes});

  final List<WuduMistake> mistakes;

  @override
  Widget build(BuildContext context) {
    if (mistakes.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final String lang = langOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            l.relatedMistakes,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final WuduMistake m in mistakes)
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: ListTile(
              leading: const Icon(Icons.report_outlined),
              title: Text(m.title.of(lang)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.wuduMistakeDetail(m.id)),
            ),
          ),
      ],
    );
  }
}
