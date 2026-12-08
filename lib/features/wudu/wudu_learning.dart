import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/content/content_models.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/classification.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/responsive.dart';
import '../learning/content_item_card.dart';
import '../learning/learning_models.dart';
import '../learning/reference_section.dart';
import '../learning/step_viewer.dart';
import 'data/wudu_progress.dart';
import 'data/wudu_repository.dart';
import 'wudu_mistakes.dart';
import 'wudu_widgets.dart';

/// W04: "Sida Loo Weysaysto": pick a mode, continue, restart or open any
/// step directly.
class WuduLearnScreen extends ConsumerStatefulWidget {
  const WuduLearnScreen({super.key, this.initialMode = WuduMode.complete});

  final WuduMode initialMode;

  @override
  ConsumerState<WuduLearnScreen> createState() => _WuduLearnScreenState();
}

class _WuduLearnScreenState extends ConsumerState<WuduLearnScreen> {
  late WuduMode _mode = widget.initialMode;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: l.wuduGuide,
      body: WuduContentGate(
        hasContent: (WuduContent c) => c.sequence(WuduMode.complete).isNotEmpty,
        builder: (BuildContext context, WuduContent content) =>
            _body(context, content),
      ),
    );
  }

  Widget _body(BuildContext context, WuduContent content) {
    final l = context.l10n;
    final String lang = langOf(context);
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final List<WuduStep> steps = content.sequence(_mode);
    final WuduProgress progress = ref.watch(
      wuduProgressProvider.select(
        (Map<WuduMode, WuduProgress> m) => m[_mode] ?? const WuduProgress(),
      ),
    );
    final int resume = progress.lastIndex.clamp(0, steps.length - 1);
    final String? description = content.guideFor(_mode)?.description?.of(lang);

    return PageListView(
      children: <Widget>[
        PreviewBanner(content: content),
        Text(l.wuduModeHeading, style: t.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<WuduMode>(
          segments: <ButtonSegment<WuduMode>>[
            ButtonSegment<WuduMode>(
              value: WuduMode.essential,
              label: Text(l.wuduModeEssential, textAlign: TextAlign.center),
            ),
            ButtonSegment<WuduMode>(
              value: WuduMode.complete,
              label: Text(l.wuduModeComplete, textAlign: TextAlign.center),
            ),
          ],
          selected: <WuduMode>{_mode},
          showSelectedIcon: false,
          onSelectionChanged: (Set<WuduMode> v) =>
              setState(() => _mode = v.first),
        ),
        if (description != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            style: t.bodyMedium?.copyWith(color: s.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          onPressed: () =>
              context.push(Routes.wuduLearnStep(_mode.segment, resume)),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(
            progress.lastIndex > 0 && !progress.finished
                ? l.wuduContinueAt(resume + 1)
                : l.wuduStart,
          ),
        ),
        if (progress.isStarted) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(wuduProgressProvider.notifier).restart(_mode);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l.wuduRestarted)));
            },
            icon: const Icon(Icons.restart_alt),
            label: Text(l.wuduRestart),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          '${l.wuduStepsHeading} · ${l.wuduStepCount(steps.length)}',
          style: t.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        for (int i = 0; i < steps.length; i++)
          _StepRow(
            index: i,
            step: steps[i],
            done: progress.completedIds.contains(steps[i].id),
            onTap: () => context.push(Routes.wuduLearnStep(_mode.segment, i)),
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.index,
    required this.step,
    required this.done,
    required this.onTap,
  });

  final int index;
  final WuduStep step;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ColorScheme s = Theme.of(context).colorScheme;
    final Classification? badge = step.ruling.badge;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: ListTile(
        minTileHeight: kMinTouchTarget + AppSpacing.sm,
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: done ? s.primary : s.surfaceContainerHighest,
          foregroundColor: done ? s.onPrimary : s.onSurfaceVariant,
          child: done
              ? Icon(Icons.check, semanticLabel: l.wuduStepDone)
              : Text('${index + 1}'),
        ),
        title: Text(step.title.of(langOf(context))),
        subtitle: badge == null
            ? null
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: ClassificationBadge(badge, showArabicTerm: true),
                ),
              ),
        trailing: const Icon(Icons.arrow_forward),
      ),
    );
  }
}

/// W05: one learning sequence on the shared step viewer.
class WuduStepScreen extends ConsumerStatefulWidget {
  const WuduStepScreen({super.key, required this.mode, this.initialStep = 0});

  final WuduMode mode;
  final int initialStep;

  @override
  ConsumerState<WuduStepScreen> createState() => _WuduStepScreenState();
}

class _WuduStepScreenState extends ConsumerState<WuduStepScreen> {
  WuduProgressController get _progress =>
      ref.read(wuduProgressProvider.notifier);

  /// The start step already recorded. The screen rebuilds whenever the
  /// settings change (e.g. the saved "continue" position), and recording
  /// the start again then would overwrite the learner's progress.
  int? _recordedStart;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String title = widget.mode == WuduMode.essential
        ? l.wuduModeEssential
        : l.wuduModeComplete;
    return ref
        .watch(wuduContentProvider)
        .when(
          loading: () => AppScaffold(
            title: title,
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (Object e, StackTrace _) =>
              AppScaffold(title: title, body: const ContentPendingState()),
          data: (WuduContent content) {
            final List<WuduStep> steps = content.sequence(widget.mode);
            if (steps.isEmpty) {
              return AppScaffold(
                title: title,
                body: const ContentPendingState(),
              );
            }
            final int start = widget.initialStep.clamp(0, steps.length - 1);
            if (_recordedStart != start) {
              _recordedStart = start;
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _progress.visit(widget.mode, start),
              );
            }
            return StepViewerScreen(
              // A new start step (e.g. a jump to another rak'ah) opens a new
              // viewer at that step.
              key: ValueKey<String>('wudu.${widget.mode.segment}.$start'),
              title: title,
              stepCount: steps.length,
              initialIndex: start,
              positionKey: 'wudu',
              routeForIndex: (int i) =>
                  Routes.wuduLearnStep(widget.mode.segment, i),
              onStepChanged: (int i) => _progress.visit(widget.mode, i),
              onAdvance: (int i) =>
                  _progress.markCompleted(widget.mode, steps[i].id),
              onFinish: () async {
                await _progress.finish(
                  widget.mode,
                  steps.map((WuduStep s) => s.id),
                );
                await ref.read(settingsProvider.notifier).setLastPosition(null);
                if (!context.mounted) return;
                context.pushReplacement(
                  Routes.wuduLearnDone(widget.mode.segment),
                );
              },
              pageBuilder: (BuildContext context, int i) => WuduStepPage(
                content: content,
                mode: widget.mode,
                step: steps[i],
                index: i,
                total: steps.length,
              ),
            );
          },
        );
  }
}

/// Content of one Wudu step (Phase 5 §4), top to bottom: step number and
/// title, illustration, classification, explanation, minimum / complete,
/// boundaries, Arabic + translation + optional audio, references.
class WuduStepPage extends StatelessWidget {
  const WuduStepPage({
    super.key,
    required this.content,
    required this.mode,
    required this.step,
    required this.index,
    required this.total,
  });

  final WuduContent content;
  final WuduMode mode;
  final WuduStep step;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String lang = langOf(context);
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final Classification? badge = step.ruling.badge;
    final List<IllustrationAsset> art = content.illustrationsFor(step.id);
    final bool hasArtwork = art.any((IllustrationAsset a) => a.displayable);

    // What the classification means, taken from the topic records so the
    // wording stays in the reviewed content (not hard-coded here).
    final String? rulingNote = switch (step.ruling) {
      RulingKind.fard =>
        content.topic(WuduIds.topicObligatory)?.description?.of(lang),
      RulingKind.sunnah =>
        content.topic(WuduIds.topicSunnah)?.description?.of(lang),
      _ => null,
    };

    final List<ContentNote> notes = <ContentNote>[
      if (step.minimum != null)
        ContentNote(
          label: l.wuduMinimumLabel,
          body: step.minimum!.of(lang),
          icon: Icons.priority_high,
        ),
      if (mode == WuduMode.complete && step.complete != null)
        ContentNote(
          label: l.wuduCompleteLabel,
          body: step.complete!.of(lang),
          icon: Icons.star_outline,
        ),
      if (step.validity != null)
        ContentNote(
          label: l.wuduValidityLabel,
          body: step.validity!.of(lang),
          icon: Icons.straighten,
        ),
      if (!hasArtwork && step.movement != null)
        ContentNote(
          label: l.wuduMovementLabel,
          body: step.movement!.of(lang),
          icon: Icons.swipe_outlined,
        ),
      for (final KhilafNote k in step.khilaf)
        ContentNote(
          label: l.classScholarlyDifference,
          body: k.summary.of(lang),
          icon: Icons.balance,
        ),
    ];

    return StepPageLayout(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l.stepProgress(index + 1, total),
            style: t.labelLarge?.copyWith(color: s.primary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Semantics(
            header: true,
            child: Text(step.title.of(lang), style: t.headlineSmall),
          ),
        ],
      ),
      illustration: (double maxHeight) => WuduIllustration(
        assets: art,
        fallbackLabel: step.movement?.of(lang) ?? l.illustrationPending,
        maxHeight: maxHeight,
      ),
      details: <Widget>[
        if (badge != null) ...<Widget>[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ClassificationBadge(badge, showArabicTerm: true),
          ),
          if (rulingNote != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              rulingNote,
              style: t.bodySmall?.copyWith(color: s.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
        if (step.description != null)
          Text(step.description!.of(lang), style: t.bodyLarge),
        for (final ContentNote n in notes) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          NoteBlock(note: n),
        ],
        for (final Recitation r in content.recitationsOf(
          step.recitationIds,
        )) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          RecitationBlock(recitation: r, content: content),
        ],
        if (content.mistakesForStep(step.id)
            case final List<WuduMistake> related
            when related.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          RelatedMistakes(mistakes: related),
        ],
        const SizedBox(height: AppSpacing.md),
        ReferenceSection(
          references: referencesOf(context, content, step.citationIds),
        ),
        const SizedBox(height: AppSpacing.lg),
        PreviewBanner(content: content),
      ],
    );
  }
}

/// W06: completion screen with the supplication after Wudu.
class WuduCompletionScreen extends ConsumerWidget {
  const WuduCompletionScreen({super.key, required this.mode});

  final WuduMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    return AppScaffold(
      title: l.wuduGuide,
      body: WuduContentGate(
        hasContent: (WuduContent c) => c.sequence(mode).isNotEmpty,
        builder: (BuildContext context, WuduContent content) {
          final WuduItem? dua = content.item(WuduIds.duaItem);
          final List<IllustrationAsset> art = content.illustrationsFor(
            WuduIds.completeGuide,
          );
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              Icon(
                Icons.check_circle,
                size: 64,
                color: s.primary,
                semanticLabel: l.wuduStepDone,
              ),
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                header: true,
                child: Text(
                  l.wuduCompleteTitle,
                  style: t.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              NoteBlock(
                note: ContentNote(
                  body: l.wuduCompleteDisclaimer,
                  icon: Icons.info_outline,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              WuduIllustration(
                assets: art,
                fallbackLabel: l.illustrationPending,
                maxHeight: 240,
              ),
              if (dua != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                Text(l.wuduDua, style: t.titleMedium),
                for (final Recitation r in content.recitationsOf(
                  dua.recitationIds,
                )) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  RecitationBlock(recitation: r, content: content),
                ],
                const SizedBox(height: AppSpacing.md),
                ReferenceSection(
                  references: referencesOf(context, content, dua.citationIds),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: () async {
                  await ref.read(wuduProgressProvider.notifier).restart(mode);
                  if (!context.mounted) return;
                  context.pushReplacement(Routes.wuduLearnStep(mode.segment));
                },
                icon: const Icon(Icons.replay),
                label: Text(l.wuduRepeatGuide),
              ),
              const SizedBox(height: AppSpacing.xs),
              OutlinedButton.icon(
                onPressed: () => context.go(Routes.salah),
                icon: const Icon(Icons.arrow_forward),
                label: Text(l.wuduGoToSalah),
              ),
              const SizedBox(height: AppSpacing.xs),
              OutlinedButton(
                onPressed: () => context.go(Routes.wudu),
                child: Text(l.backToOverview),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: () => context.go(Routes.home),
                child: Text(l.goHome),
              ),
            ],
          );
        },
      ),
    );
  }
}
