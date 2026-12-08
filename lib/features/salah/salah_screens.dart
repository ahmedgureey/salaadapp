import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/not_found_screen.dart';
import '../../app/router/routes.dart';
import '../../core/content/content_models.dart';
import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/classification.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/states.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learning/content_item_card.dart';
import '../learning/generic_screens.dart';
import '../learning/learning_models.dart';
import '../learning/reference_section.dart';
import '../learning/step_viewer.dart';
import '../wudu/wudu_screens.dart' show wuduItemCard;
import '../wudu/wudu_widgets.dart';
import 'data/salah_progress.dart';
import 'data/salah_repository.dart';

/// Salah topic screens; each reads one or more topics of the bundle.
enum SalahTopic {
  intro('intro', <String>[SalahIds.topicIntro]),
  conditions('conditions', <String>[
    SalahIds.topicObligation,
    SalahIds.topicConditions,
  ]),
  pillars('pillars', <String>[SalahIds.topicPillars, SalahIds.topicTumaninah]),
  sunnah('sunnah', <String>[SalahIds.topicSunnah]),
  nullifiers('nullifiers', <String>[
    SalahIds.topicNullifiers,
    SalahIds.topicDisliked,
  ]);

  const SalahTopic(this.segment, this.topicIds);

  final String segment;

  /// Content record ids, in display order.
  final List<String> topicIds;

  String title(AppLocalizations l) => switch (this) {
    SalahTopic.intro => l.salahIntro,
    SalahTopic.conditions => l.salahConditions,
    SalahTopic.pillars => l.salahPillars,
    SalahTopic.sunnah => l.salahSunnah,
    SalahTopic.nullifiers => l.salahNullifiers,
  };
}

/// Waits for the Salah bundle and shows loading, error and "awaiting
/// approval" states. [builder] runs only when there is content to show.
class SalahContentGate extends ConsumerWidget {
  const SalahContentGate({super.key, required this.builder, this.hasContent});

  final Widget Function(BuildContext context, SalahContent content) builder;
  final bool Function(SalahContent content)? hasContent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ref
        .watch(salahContentProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object e, StackTrace _) => ErrorState(
            title: l.errorTitle,
            actionLabel: l.retry,
            onAction: () => ref.invalidate(salahContentProvider),
          ),
          data: (SalahContent c) {
            final bool ok = hasContent?.call(c) ?? !c.isEmpty;
            if (!ok) return const ContentPendingState();
            return builder(context, c);
          },
        );
  }
}

/// S00: Salah overview with the eight sections of the Phase 7 brief.
class SalahHubScreen extends StatelessWidget {
  const SalahHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    void push(String route) => context.push(route);
    return HubScreen(
      title: l.salahTitle,
      intro: l.salahHubIntro,
      cards: <Widget>[
        NavCard(
          icon: Icons.info_outline,
          title: l.salahIntro,
          onTap: () => push(Routes.salahIntro),
        ),
        NavCard(
          icon: Icons.rule,
          title: l.salahConditions,
          onTap: () => push(Routes.salahConditions),
        ),
        NavCard(
          icon: Icons.foundation_outlined,
          title: l.salahPillars,
          onTap: () => push(Routes.salahPillars),
        ),
        NavCard(
          icon: Icons.star_outline,
          title: l.salahSunnah,
          onTap: () => push(Routes.salahSunnah),
        ),
        NavCard(
          icon: Icons.format_list_numbered,
          title: l.salahHowTo,
          subtitle: l.salahHowToDesc,
          emphasized: true,
          onTap: () => push(Routes.salahPrayers),
        ),
        NavCard(
          icon: Icons.report_outlined,
          title: l.salahMistakes,
          onTap: () => push(Routes.salahMistakes),
        ),
        NavCard(
          icon: Icons.cancel_outlined,
          title: l.salahNullifiers,
          onTap: () => push(Routes.salahNullifiers),
        ),
        NavCard(
          icon: Icons.replay_circle_filled_outlined,
          title: l.salahSahw,
          onTap: () => push(Routes.salahSahw),
        ),
        NavCard(
          icon: Icons.record_voice_over_outlined,
          title: l.salahRecitations,
          onTap: () => push(Routes.salahRecitations),
        ),
        NavCard(
          icon: Icons.front_hand_outlined,
          title: l.salahQunut,
          onTap: () => push(Routes.salahQunut),
        ),
      ],
    );
  }
}

class SalahTopicScreen extends StatelessWidget {
  const SalahTopicScreen({super.key, required this.topic});

  final SalahTopic topic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: topic.title(l),
      body: SalahContentGate(
        hasContent: (SalahContent c) => c.itemsOfAll(topic.topicIds).isNotEmpty,
        builder: (BuildContext context, SalahContent content) {
          final String lang = langOf(context);
          final TextTheme t = Theme.of(context).textTheme;
          final bool several = topic.topicIds.length > 1;
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              for (final String id in topic.topicIds)
                if (content.itemsOf(id).isNotEmpty) ...<Widget>[
                  if (several && content.topic(id) != null) ...<Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        content.topic(id)!.title.of(lang),
                        style: t.titleLarge,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  ContentItemList(
                    showBanner: false,
                    intro: content.topic(id)?.description?.of(lang),
                    items: <ContentItemData>[
                      for (final WuduItem item in content.itemsOf(id))
                        wuduItemCard(context, content, item),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              if (topic == SalahTopic.pillars || topic == SalahTopic.sunnah)
                FilledButton.icon(
                  onPressed: () => context.push(Routes.salahPrayers),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l.salahHowTo),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// "Recited aloud in rak'ah 1, 2; silent in the others", from the data.
String recitationSummary(AppLocalizations l, SalahPrayer p) {
  if (p.aloudRakahs.isEmpty) return l.salahAllSilent;
  if (p.aloudRakahs.length == p.rakahCount) return l.salahAllAloud;
  return l.salahAloudIn(p.aloudRakahs.join(', '));
}

IconData _prayerIcon(String key) => Prayer.fromName(key)?.icon ?? Icons.mosque;

/// S04: the five prayers with rak'ah count, short introduction, start /
/// continue and rak'ah selection.
class PrayerListScreen extends ConsumerWidget {
  const PrayerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AppScaffold(
      title: l.salahHowTo,
      body: SalahContentGate(
        hasContent: (SalahContent c) => c.prayers.isNotEmpty,
        builder: (BuildContext context, SalahContent content) {
          final Map<String, SalahProgress> progress = ref.watch(
            salahProgressProvider,
          );
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              Text(
                l.salahPrayersDesc,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final SalahPrayer p in content.prayers) ...<Widget>[
                _PrayerCard(
                  prayer: p,
                  steps: content.sequenceOf(p.key).length,
                  progress: progress[p.key] ?? const SalahProgress(),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  const _PrayerCard({
    required this.prayer,
    required this.steps,
    required this.progress,
  });

  final SalahPrayer prayer;
  final int steps;
  final SalahProgress progress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String lang = langOf(context);
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final int resume = progress.lastIndex.clamp(0, steps - 1);
    final bool canContinue = progress.lastIndex > 0 && !progress.finished;
    return Card(
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: () => context.push(Routes.prayer(prayer.key)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(_prayerIcon(prayer.key), color: s.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(prayer.title.of(lang), style: t.titleMedium),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      l.rakahCount(prayer.rakahCount),
                      textAlign: TextAlign.end,
                      style: t.labelLarge?.copyWith(color: s.primary),
                    ),
                  ),
                ],
              ),
              if (prayer.description != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  prayer.description!.of(lang),
                  style: t.bodyMedium?.copyWith(color: s.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => context.push(
                      Routes.prayerGuide(prayer.key, canContinue ? resume : 0),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      canContinue ? l.wuduContinueAt(resume + 1) : l.wuduStart,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.push(Routes.prayerRakahs(prayer.key)),
                    icon: const Icon(Icons.format_list_numbered),
                    label: Text(l.prayerChooseRakah),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// S05: one prayer: introduction, figure choice, start / continue /
/// restart, direct rak'ah and step selection.
class PrayerOverviewScreen extends ConsumerWidget {
  const PrayerOverviewScreen({super.key, required this.prayerId});

  final String prayerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (Prayer.fromName(prayerId) == null) return const NotFoundScreen();
    return AppScaffold(
      title: Prayer.fromName(prayerId)!.label(l),
      body: SalahContentGate(
        hasContent: (SalahContent c) => c.sequenceOf(prayerId).isNotEmpty,
        builder: (BuildContext context, SalahContent content) =>
            _body(context, ref, content),
      ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, SalahContent content) {
    final l = context.l10n;
    final String lang = langOf(context);
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final SalahPrayer p = content.prayer(prayerId)!;
    final List<List<SalahEntry>> rakahs = content.rakahsOf(prayerId);
    final List<SalahEntry> all = content.sequenceOf(prayerId);
    final SalahProgress progress = ref.watch(
      salahProgressProvider.select(
        (Map<String, SalahProgress> m) => m[prayerId] ?? const SalahProgress(),
      ),
    );
    final int resume = progress.lastIndex.clamp(0, all.length - 1);
    final bool canContinue = progress.lastIndex > 0 && !progress.finished;

    return PageListView(
      children: <Widget>[
        PreviewBanner(content: content),
        Semantics(
          header: true,
          child: Text(p.title.of(lang), style: t.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${l.rakahCount(p.rakahCount)} · ${recitationSummary(l, p)}',
          style: t.labelLarge?.copyWith(color: s.primary),
        ),
        if (p.description != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(p.description!.of(lang), style: t.bodyLarge),
        ],
        const SizedBox(height: AppSpacing.md),
        const GenderSelector(),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          onPressed: () => context.push(
            Routes.prayerGuide(prayerId, canContinue ? resume : 0),
          ),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(canContinue ? l.wuduContinueAt(resume + 1) : l.wuduStart),
        ),
        if (progress.isStarted) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(salahProgressProvider.notifier).restart(prayerId);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l.salahRestarted)));
            },
            icon: const Icon(Icons.restart_alt),
            label: Text(l.wuduRestart),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        OutlinedButton.icon(
          onPressed: () => context.push(Routes.timeDetail(prayerId)),
          icon: const Icon(Icons.schedule),
          label: Text(l.prayerTimeLink),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          '${l.salahRakahsHeading} · ${l.wuduStepCount(all.length)}',
          style: t.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final List<SalahEntry> rk in rakahs)
          _RakahSteps(
            prayerId: prayerId,
            entries: rk,
            all: all,
            progress: progress,
          ),
        const SizedBox(height: AppSpacing.md),
        ReferenceSection(
          references: referencesOf(context, content, p.citationIds),
        ),
      ],
    );
  }
}

/// One rak'ah of the overview: an expandable list of its steps.
class _RakahSteps extends StatelessWidget {
  const _RakahSteps({
    required this.prayerId,
    required this.entries,
    required this.all,
    required this.progress,
  });

  final String prayerId;
  final List<SalahEntry> entries;
  final List<SalahEntry> all;
  final SalahProgress progress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final int rakah = entries.first.rakah;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        title: Text(l.rakahLabel(rakah)),
        subtitle: Text(l.wuduStepCount(entries.length)),
        children: <Widget>[
          for (final SalahEntry e in entries)
            _StepRow(
              number: e.stepNumber,
              entry: e,
              done: progress.completedIds.contains(e.id),
              onTap: () =>
                  context.push(Routes.prayerGuide(prayerId, all.indexOf(e))),
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.entry,
    required this.done,
    required this.onTap,
  });

  final int number;
  final SalahEntry entry;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ColorScheme s = Theme.of(context).colorScheme;
    final Classification? badge = entry.ruling.badge;
    return ListTile(
      minTileHeight: kMinTouchTarget + AppSpacing.sm,
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: done ? s.primary : s.surfaceContainerHighest,
        foregroundColor: done ? s.onPrimary : s.onSurfaceVariant,
        child: done
            ? Icon(Icons.check, semanticLabel: l.wuduStepDone)
            : Text('$number'),
      ),
      title: Text(entry.title.of(langOf(context))),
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
    );
  }
}

/// Man / woman figure for the illustrations. Women's artwork does not exist
/// yet: choosing it shows the pending placeholder, never a man's figure.
class GenderSelector extends ConsumerWidget {
  const GenderSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final SalahGender g = ref.watch(salahGenderProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l.salahFigureHeading, style: t.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        SegmentedButton<SalahGender>(
          segments: <ButtonSegment<SalahGender>>[
            ButtonSegment<SalahGender>(
              value: SalahGender.male,
              label: Text(l.salahMale),
              icon: const Icon(Icons.man_outlined),
            ),
            ButtonSegment<SalahGender>(
              value: SalahGender.female,
              label: Text(l.salahFemale),
              icon: const Icon(Icons.woman_outlined),
            ),
          ],
          selected: <SalahGender>{g},
          showSelectedIcon: false,
          onSelectionChanged: (Set<SalahGender> v) =>
              ref.read(salahGenderProvider.notifier).set(v.first),
        ),
        if (g == SalahGender.female) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          NoteBlock(
            note: ContentNote(
              body: '${l.salahFemaleArtPending} ${l.salahFemaleTextPending}',
              icon: Icons.info_outline,
            ),
          ),
        ],
      ],
    );
  }
}

/// S05a: choose a rak'ah to start from.
class RakahSelectionScreen extends StatelessWidget {
  const RakahSelectionScreen({super.key, required this.prayerId});

  final String prayerId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (Prayer.fromName(prayerId) == null) return const NotFoundScreen();
    return AppScaffold(
      title: l.prayerChooseRakah,
      body: SalahContentGate(
        hasContent: (SalahContent c) => c.sequenceOf(prayerId).isNotEmpty,
        builder: (BuildContext context, SalahContent content) {
          final String lang = langOf(context);
          final List<List<SalahEntry>> rakahs = content.rakahsOf(prayerId);
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              Text(
                content.prayer(prayerId)!.title.of(lang),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final List<SalahEntry> rk in rakahs) ...<Widget>[
                NavCard(
                  icon: Icons.looks_one_outlined,
                  title: l.rakahLabel(rk.first.rakah),
                  subtitle: <String>[
                    l.wuduStepCount(rk.length),
                    if (_modeOf(rk) case final RecitationMode m)
                      m == RecitationMode.aloud ? l.salahAloud : l.salahSilent,
                  ].join(' · '),
                  onTap: () => context.push(
                    Routes.prayerGuide(
                      prayerId,
                      content.firstIndexOfRakah(prayerId, rk.first.rakah),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
          );
        },
      ),
    );
  }
}

RecitationMode? _modeOf(List<SalahEntry> rakah) {
  for (final SalahEntry e in rakah) {
    if (e.recitationMode != null) return e.recitationMode;
  }
  return null;
}

/// S06: the prayer on the shared step viewer.
class PrayerGuideScreen extends ConsumerStatefulWidget {
  const PrayerGuideScreen({
    super.key,
    required this.prayerId,
    this.initialStep = 0,
  });

  final String prayerId;
  final int initialStep;

  @override
  ConsumerState<PrayerGuideScreen> createState() => _PrayerGuideScreenState();
}

class _PrayerGuideScreenState extends ConsumerState<PrayerGuideScreen> {
  SalahProgressController get _progress =>
      ref.read(salahProgressProvider.notifier);

  /// The start step already recorded. The screen rebuilds whenever the
  /// settings change (e.g. the saved "continue" position), and recording
  /// the start again then would overwrite the learner's progress.
  int? _recordedStart;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String key = widget.prayerId;
    if (Prayer.fromName(key) == null) return const NotFoundScreen();
    final String fallbackTitle = Prayer.fromName(key)?.label(l) ?? l.salahTitle;
    return ref
        .watch(salahContentProvider)
        .when(
          loading: () => AppScaffold(
            title: fallbackTitle,
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (Object e, StackTrace _) => AppScaffold(
            title: fallbackTitle,
            body: const ContentPendingState(),
          ),
          data: (SalahContent content) {
            final List<SalahEntry> steps = content.sequenceOf(key);
            if (steps.isEmpty) {
              return AppScaffold(
                title: fallbackTitle,
                body: const ContentPendingState(),
              );
            }
            final SalahPrayer prayer = content.prayer(key)!;
            final String title = prayer.title.of(langOf(context));
            final int start = widget.initialStep.clamp(0, steps.length - 1);
            if (_recordedStart != start) {
              _recordedStart = start;
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _progress.visit(key, start),
              );
            }
            return StepViewerScreen(
              // A new start step (e.g. a jump to another rak'ah) opens a new
              // viewer at that step.
              key: ValueKey<String>('salah.$key.$start'),
              title: title,
              stepCount: steps.length,
              initialIndex: start,
              positionKey: key,
              routeForIndex: (int i) => Routes.prayerGuide(key, i),
              onStepChanged: (int i) => _progress.visit(key, i),
              onAdvance: (int i) => _progress.markCompleted(key, steps[i].id),
              onFinish: () async {
                await _progress.finish(key, steps.map((SalahEntry e) => e.id));
                await ref.read(settingsProvider.notifier).setLastPosition(null);
                if (!context.mounted) return;
                context.pushReplacement(Routes.prayerDone(key));
              },
              pageBuilder: (BuildContext context, int i) => SalahStepPage(
                content: content,
                prayer: prayer,
                entry: steps[i],
                index: i,
                total: steps.length,
                onJumpToRakah: (int r) => context.pushReplacement(
                  Routes.prayerGuide(key, content.firstIndexOfRakah(key, r)),
                ),
              ),
            );
          },
        );
  }
}

/// Content of one prayer step, top to bottom: rak'ah / step position,
/// title, illustration, classification and tuma'ninah, explanation,
/// recitation mode, minimum / complete / validity, Arabic + translation +
/// optional audio, references.
class SalahStepPage extends ConsumerWidget {
  const SalahStepPage({
    super.key,
    required this.content,
    required this.prayer,
    required this.entry,
    required this.index,
    required this.total,
    this.onJumpToRakah,
  });

  final SalahContent content;
  final SalahPrayer prayer;
  final SalahEntry entry;
  final int index;
  final int total;
  final ValueChanged<int>? onJumpToRakah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final String lang = langOf(context);
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final SalahGender gender = ref.watch(salahGenderProvider);
    final Classification? badge = entry.ruling.badge;
    final List<IllustrationAsset> art = content.illustrationsFor(
      entry.actionId,
      gender: gender,
    );
    final bool hasArtwork = art.any((IllustrationAsset a) => a.displayable);
    final int stepsInRakah = content
        .rakahsOf(prayer.key)[entry.rakah - 1]
        .length;

    final List<ContentNote> notes = <ContentNote>[
      if (entry.requiresTumaninah)
        ContentNote(
          label: l.salahTumaninah,
          body:
              content.item(SalahIds.itemTumaninah)?.minimum?.of(lang) ??
              l.salahTumaninah,
          icon: Icons.pause_circle_outline,
        ),
      if (entry.occurrenceNote != null)
        ContentNote(
          label: l.salahOccurrenceLabel,
          body: entry.occurrenceNote!.of(lang),
          icon: Icons.place_outlined,
        ),
      if (entry.minimum != null)
        ContentNote(
          label: l.wuduMinimumLabel,
          body: entry.minimum!.of(lang),
          icon: Icons.priority_high,
        ),
      if (entry.complete != null)
        ContentNote(
          label: l.wuduCompleteLabel,
          body: entry.complete!.of(lang),
          icon: Icons.star_outline,
        ),
      if (entry.validity != null)
        ContentNote(
          label: l.wuduValidityLabel,
          body: entry.validity!.of(lang),
          icon: Icons.straighten,
        ),
      if (!hasArtwork && entry.movement != null)
        ContentNote(
          label: l.wuduMovementLabel,
          body: entry.movement!.of(lang),
          icon: Icons.swipe_outlined,
        ),
      if (gender == SalahGender.female)
        ContentNote(body: l.salahFemaleTextPending, icon: Icons.info_outline),
    ];

    return StepPageLayout(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l.salahRakahStep(
              entry.rakah,
              prayer.rakahCount,
              entry.stepInRakah,
              stepsInRakah,
            ),
            style: t.labelLarge?.copyWith(color: s.primary),
          ),
          Text(
            l.stepProgress(index + 1, total),
            style: t.labelMedium?.copyWith(color: s.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Semantics(
            header: true,
            child: Text(entry.title.of(lang), style: t.headlineSmall),
          ),
          if (onJumpToRakah != null && prayer.rakahCount > 1) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (int r = 1; r <= prayer.rakahCount; r++)
                  ChoiceChip(
                    label: Text(l.rakahLabel(r)),
                    selected: r == entry.rakah,
                    onSelected: r == entry.rakah
                        ? null
                        : (_) => onJumpToRakah!(r),
                  ),
              ],
            ),
          ],
        ],
      ),
      illustration: (double maxHeight) => WuduIllustration(
        assets: art,
        fallbackLabel: gender == SalahGender.female
            ? l.salahFemaleArtPending
            : entry.movement?.of(lang) ?? l.illustrationPending,
        maxHeight: maxHeight,
      ),
      details: <Widget>[
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            if (badge != null) ClassificationBadge(badge, showArabicTerm: true),
            if (entry.recitationMode case final RecitationMode m)
              _ModeChip(mode: m),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (entry.description != null)
          Text(entry.description!.of(lang), style: t.bodyLarge),
        for (final ContentNote n in notes) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          NoteBlock(note: n),
        ],
        for (final Recitation r in content.recitationsOf(
          entry.recitationIds,
        )) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          RecitationBlock(recitation: r, content: content),
        ],
        const SizedBox(height: AppSpacing.md),
        ReferenceSection(
          references: referencesOf(context, content, entry.citationIds),
        ),
        const SizedBox(height: AppSpacing.lg),
        PreviewBanner(content: content),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.mode});

  final RecitationMode mode;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ColorScheme s = Theme.of(context).colorScheme;
    final bool aloud = mode == RecitationMode.aloud;
    final String label = aloud ? l.salahAloud : l.salahSilent;
    return Semantics(
      label: '${l.salahRecitationModeLabel}: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xs,
          AppSpacing.xxs,
          AppSpacing.sm,
          AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: s.surfaceContainerHighest,
          borderRadius: AppRadius.smAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              aloud ? Icons.volume_up_outlined : Icons.volume_mute_outlined,
              size: 16,
              color: s.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: s.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// S07: end of a prayer lesson. Learning only: it never says that a prayer
/// was performed or is valid.
class PrayerCompletionScreen extends ConsumerWidget {
  const PrayerCompletionScreen({super.key, required this.prayerId});

  final String prayerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    if (Prayer.fromName(prayerId) == null) return const NotFoundScreen();
    return AppScaffold(
      title: l.salahHowTo,
      body: SalahContentGate(
        hasContent: (SalahContent c) => c.sequenceOf(prayerId).isNotEmpty,
        builder: (BuildContext context, SalahContent content) {
          final String lang = langOf(context);
          final SalahPrayer p = content.prayer(prayerId)!;
          final SalahPrayer? next = content.nextPrayer(prayerId);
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
                  l.salahCompleteTitle(p.title.of(lang)),
                  style: t.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              NoteBlock(
                note: ContentNote(
                  body: l.salahCompleteDisclaimer,
                  icon: Icons.info_outline,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: () async {
                  await ref
                      .read(salahProgressProvider.notifier)
                      .restart(prayerId);
                  if (!context.mounted) return;
                  context.pushReplacement(Routes.prayerGuide(prayerId));
                },
                icon: const Icon(Icons.replay),
                label: Text(l.salahRepeat),
              ),
              if (next != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.pushReplacement(Routes.prayer(next.key)),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text('${l.nextPrayer}: ${next.title.of(lang)}'),
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              OutlinedButton(
                onPressed: () => context.go(Routes.salahPrayers),
                child: Text(l.salahChooseAnother),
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

/// S08: every recitation of the five prayers.
class RecitationsScreen extends StatelessWidget {
  const RecitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: l.salahRecitations,
      body: SalahContentGate(
        hasContent: (SalahContent c) => c.prayerRecitations.isNotEmpty,
        builder: (BuildContext context, SalahContent content) => PageListView(
          children: <Widget>[
            PreviewBanner(content: content),
            for (final Recitation r in content.prayerRecitations) ...<Widget>[
              RecitationBlock(recitation: r, content: content),
              const SizedBox(height: AppSpacing.xs),
              ReferenceSection(
                references: referencesOf(context, content, r.citationIds),
              ),
              const Divider(height: AppSpacing.xl),
            ],
          ],
        ),
      ),
    );
  }
}

/// S09: the qunut of Fajr, from the qunut action and its Fajr entry.
class QunutScreen extends StatelessWidget {
  const QunutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: l.salahQunut,
      body: SalahContentGate(
        hasContent: (SalahContent c) => c.action(SalahIds.actionQunut) != null,
        builder: (BuildContext context, SalahContent content) {
          final String lang = langOf(context);
          final TextTheme t = Theme.of(context).textTheme;
          final SalahAction a = content.action(SalahIds.actionQunut)!;
          final List<SalahEntry> fajr = content.sequenceOf('fajr');
          final int at = fajr.indexWhere(
            (SalahEntry e) => e.actionId == SalahIds.actionQunut,
          );
          final SalahEntry? entry = at < 0 ? null : fajr[at];
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              Semantics(
                header: true,
                child: Text(a.title.of(lang), style: t.headlineSmall),
              ),
              const SizedBox(height: AppSpacing.xs),
              if (a.ruling.badge case final Classification c)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ClassificationBadge(c, showArabicTerm: true),
                ),
              if (a.description != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(a.description!.of(lang), style: t.bodyLarge),
              ],
              if (entry?.occurrenceNote != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                NoteBlock(
                  note: ContentNote(
                    label: l.salahOccurrenceLabel,
                    body: entry!.occurrenceNote!.of(lang),
                    icon: Icons.place_outlined,
                  ),
                ),
              ],
              for (final Recitation r in content.recitationsOf(
                a.recitationIds,
              )) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                RecitationBlock(recitation: r, content: content),
              ],
              const SizedBox(height: AppSpacing.md),
              ReferenceSection(
                references: referencesOf(context, content, a.citationIds),
              ),
              if (at >= 0) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () => context.push(Routes.prayerGuide('fajr', at)),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(
                    '${content.prayer('fajr')!.title.of(lang)} · '
                    '${l.rakahLabel(entry!.rakah)}',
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

/// S10: Sujud al-Sahw introduction (ruling, causes, doubt) and its guide.
class SahwScreen extends StatelessWidget {
  const SahwScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: l.salahSahw,
      body: SalahContentGate(
        hasContent: (SalahContent c) =>
            c.itemsOf(SalahIds.topicSahw).isNotEmpty,
        builder: (BuildContext context, SalahContent content) {
          final String lang = langOf(context);
          return PageListView(
            children: <Widget>[
              PreviewBanner(content: content),
              ContentItemList(
                showBanner: false,
                intro: content.topic(SalahIds.topicSahw)?.description?.of(lang),
                items: <ContentItemData>[
                  for (final WuduItem item in content.itemsOf(
                    SalahIds.topicSahw,
                  ))
                    wuduItemCard(context, content, item),
                ],
              ),
              if (content.sahwSteps.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () => context.push(Routes.salahSahwGuide()),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l.salahSahwGuide),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class SahwGuideScreen extends ConsumerWidget {
  const SahwGuideScreen({super.key, this.initialStep = 0});

  final int initialStep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ref
        .watch(salahContentProvider)
        .when(
          loading: () => AppScaffold(
            title: l.salahSahw,
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (Object e, StackTrace _) => AppScaffold(
            title: l.salahSahw,
            body: const ContentPendingState(),
          ),
          data: (SalahContent content) {
            final List<WuduStep> steps = content.sahwSteps;
            if (steps.isEmpty) {
              return AppScaffold(
                title: l.salahSahw,
                body: const ContentPendingState(),
              );
            }
            return StepViewerScreen(
              title:
                  content.sahwGuide?.title.of(langOf(context)) ?? l.salahSahw,
              stepCount: steps.length,
              initialIndex: initialStep.clamp(0, steps.length - 1),
              positionKey: 'sahw',
              routeForIndex: Routes.salahSahwGuide,
              pageBuilder: (BuildContext context, int i) => _SahwStepPage(
                content: content,
                step: steps[i],
                index: i,
                total: steps.length,
              ),
            );
          },
        );
  }
}

class _SahwStepPage extends ConsumerWidget {
  const _SahwStepPage({
    required this.content,
    required this.step,
    required this.index,
    required this.total,
  });

  final SalahContent content;
  final WuduStep step;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final String lang = langOf(context);
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final SalahGender gender = ref.watch(salahGenderProvider);
    final List<IllustrationAsset> art = content.illustrationsFor(
      step.id,
      gender: gender,
    );
    final bool hasArtwork = art.any((IllustrationAsset a) => a.displayable);
    final List<ContentNote> notes = <ContentNote>[
      if (step.minimum != null)
        ContentNote(label: l.wuduMinimumLabel, body: step.minimum!.of(lang)),
      if (step.complete != null)
        ContentNote(label: l.wuduCompleteLabel, body: step.complete!.of(lang)),
      if (step.validity != null)
        ContentNote(label: l.wuduValidityLabel, body: step.validity!.of(lang)),
      if (!hasArtwork && step.movement != null)
        ContentNote(label: l.wuduMovementLabel, body: step.movement!.of(lang)),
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
        if (step.ruling.badge case final Classification c) ...<Widget>[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ClassificationBadge(c, showArabicTerm: true),
          ),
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

/// Khaladaadka: navigation entry only in Phase 7; the mistakes module is
/// Phase 8. Nothing is shown in its place.
class SalahMistakesPendingScreen extends StatelessWidget {
  const SalahMistakesPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: l.salahMistakes,
      body: EmptyState(
        icon: Icons.construction_outlined,
        title: l.salahMistakes,
        message: l.salahMistakesPending,
      ),
    );
  }
}

/// The correct / incorrect comparisons belong to the Phase 8 mistakes
/// module; the routes stay so saved links still open.
class SalahComparisonListScreen extends StatelessWidget {
  const SalahComparisonListScreen({super.key});

  @override
  Widget build(BuildContext context) => const SalahMistakesPendingScreen();
}

class SalahComparisonDetailScreen extends StatelessWidget {
  const SalahComparisonDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => const SalahMistakesPendingScreen();
}
