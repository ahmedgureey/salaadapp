import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/not_found_screen.dart';
import '../../app/router/routes.dart';
import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/classification.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learning/content_item_card.dart';
import '../learning/generic_screens.dart';
import '../learning/learning_models.dart';
import '../learning/step_viewer.dart';

enum SalahTopic {
  intro('intro'),
  conditions('conditions'),
  pillars('pillars'),
  sunnah('sunnah'),
  mistakes('mistakes'),
  nullifiers('nullifiers');

  const SalahTopic(this.segment);

  final String segment;

  String title(AppLocalizations l) => switch (this) {
    SalahTopic.intro => l.salahIntro,
    SalahTopic.conditions => l.salahConditions,
    SalahTopic.pillars => l.salahPillars,
    SalahTopic.sunnah => l.salahSunnah,
    SalahTopic.mistakes => l.salahMistakes,
    SalahTopic.nullifiers => l.salahNullifiers,
  };

  List<ContentItemData> devItems(AppLocalizations l) {
    final String p = 'salah.$segment';
    return switch (this) {
      SalahTopic.intro => DevContent.items(
        l,
        p,
        Classification.pending,
        count: 2,
      ),
      SalahTopic.conditions => DevContent.items(l, p, Classification.condition),
      SalahTopic.pillars => DevContent.items(l, p, Classification.pillar),
      // Shows the two Shafi'i sunnah sub-types side by side (FR-SAL-04).
      SalahTopic.sunnah => <ContentItemData>[
        ...DevContent.items(l, '$p.abad', Classification.sunnahAbad, count: 2),
        ...DevContent.items(l, '$p.hayah', Classification.sunnah, count: 2),
      ],
      SalahTopic.mistakes => DevContent.mistakes(l, p),
      SalahTopic.nullifiers => DevContent.items(
        l,
        p,
        Classification.salahInvalidator,
      ),
    };
  }
}

/// P00: Salah overview hub.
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
          icon: Icons.mosque_outlined,
          title: l.salahPrayers,
          subtitle: l.salahPrayersDesc,
          emphasized: true,
          onTap: () => push(Routes.salahPrayers),
        ),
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
          icon: Icons.auto_stories_outlined,
          title: l.salahRecitations,
          onTap: () => push(Routes.salahRecitations),
        ),
        NavCard(
          icon: Icons.format_quote_outlined,
          title: l.salahQunut,
          onTap: () => push(Routes.salahQunut),
        ),
        NavCard(
          icon: Icons.report_outlined,
          title: l.salahMistakes,
          onTap: () => push(Routes.salahMistakes),
        ),
        NavCard(
          icon: Icons.compare_outlined,
          title: l.salahCompare,
          onTap: () => push(Routes.salahCompare),
        ),
        NavCard(
          icon: Icons.cancel_outlined,
          title: l.salahNullifiers,
          onTap: () => push(Routes.salahNullifiers),
        ),
        NavCard(
          icon: Icons.replay,
          title: l.salahSahw,
          onTap: () => push(Routes.salahSahw),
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
    return TopicScreen(
      title: topic.title(l),
      intro: topic == SalahTopic.intro ? l.devIntroBody : null,
      items: topic.devItems(l),
    );
  }
}

/// P05: prayer selection.
class PrayerListScreen extends StatelessWidget {
  const PrayerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: l.salahPrayers,
      body: PageListView(
        children: <Widget>[
          const DevContentBanner(),
          NavCardGrid(
            children: <Widget>[
              for (final Prayer p in Prayer.values)
                NavCard(
                  icon: p.icon,
                  title: p.label(l),
                  subtitle: l.rakahCount(p.devRakahCount),
                  emphasized: true,
                  onTap: () => context.push(Routes.prayer(p.name)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// P05a: one prayer's overview (Fajr, Dhuhr, Asr, Maghrib, Isha).
class PrayerOverviewScreen extends StatelessWidget {
  const PrayerOverviewScreen({super.key, required this.prayerId});

  final String prayerId;

  @override
  Widget build(BuildContext context) {
    final Prayer? p = Prayer.fromName(prayerId);
    if (p == null) return const NotFoundScreen();
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    return AppScaffold(
      title: p.label(l),
      body: PageListView(
        children: <Widget>[
          const DevContentBanner(),
          SurfaceCard(
            child: Row(
              children: <Widget>[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: s.primaryContainer,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Icon(p.icon, color: s.onPrimaryContainer, size: 30),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(p.label(l), style: t.titleLarge),
                      Text(
                        l.rakahCount(p.devRakahCount),
                        style: t.bodyLarge?.copyWith(color: s.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l.devRakahNote, style: t.bodySmall),
          const SizedBox(height: AppSpacing.lg),
          Text(l.devIntroBody, style: t.bodyLarge),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () => context.push(Routes.prayerGuide(p.name)),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l.prayerStart),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => context.push(Routes.prayerRakahs(p.name)),
            icon: const Icon(Icons.format_list_numbered),
            label: Text(l.prayerChooseRakah),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: () => context.go(Routes.timeDetail(p.name)),
            icon: Icon(p.icon),
            label: Text(l.prayerTimeLink),
          ),
        ],
      ),
    );
  }
}

const List<IconData> _rakahIcons = <IconData>[
  Icons.looks_one_outlined,
  Icons.looks_two_outlined,
  Icons.looks_3_outlined,
  Icons.looks_4_outlined,
];

/// Rak'ah selection: jump into the guide at a chosen rak'ah.
class RakahSelectionScreen extends StatelessWidget {
  const RakahSelectionScreen({super.key, required this.prayerId});

  final String prayerId;

  @override
  Widget build(BuildContext context) {
    final Prayer? p = Prayer.fromName(prayerId);
    if (p == null) return const NotFoundScreen();
    final l = context.l10n;
    return AppScaffold(
      title: '${p.label(l)} · ${l.prayerChooseRakah}',
      body: PageListView(
        children: <Widget>[
          const DevContentBanner(),
          for (int r = 1; r <= p.devRakahCount; r++) ...<Widget>[
            if (r > 1) const SizedBox(height: AppSpacing.sm),
            NavCard(
              icon: _rakahIcons[(r - 1) % _rakahIcons.length],
              title: l.rakahLabel(r),
              emphasized: r == 1,
              onTap: () => context.push(
                Routes.prayerGuide(p.name, Prayer.firstStepOfRakah(r)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// P06: step-by-step Salah learning for one prayer.
class PrayerGuideScreen extends StatelessWidget {
  const PrayerGuideScreen({
    super.key,
    required this.prayerId,
    this.initialStep = 0,
  });

  final String prayerId;
  final int initialStep;

  @override
  Widget build(BuildContext context) {
    final Prayer? p = Prayer.fromName(prayerId);
    if (p == null) return const NotFoundScreen();
    final l = context.l10n;
    final Prayer? next = p.next;
    return StepViewerScreen(
      title: p.label(l),
      steps: p.devSteps(l),
      initialIndex: initialStep,
      positionKey: p.name,
      routeForIndex: (int i) => Routes.prayerGuide(p.name, i),
      completionAction: next == null
          ? null
          : StepViewerAction(
              label: '${l.nextPrayer}: ${next.label(l)}',
              onPressed: () => context.go(Routes.prayer(next.name)),
            ),
    );
  }
}

class RecitationsScreen extends StatelessWidget {
  const RecitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TopicScreen(
      title: l.salahRecitations,
      items: <ContentItemData>[
        for (int i = 1; i <= 3; i++)
          ContentItemData(
            id: 'recitation.dev_$i',
            title: l.devItemTitle(i),
            body: l.devItemBody,
            classification: Classification.pending,
            arabic: DevContent.arabic(l),
            references: DevContent.references(l, 1),
          ),
      ],
    );
  }
}

class QunutScreen extends StatelessWidget {
  const QunutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ArabicDetailScreen(
      title: l.salahQunut,
      arabic: DevContent.arabic(l),
      body: l.devItemBody,
      references: DevContent.references(l),
    );
  }
}

/// P11: Sujud al-Sahw explanation with a link to its step guide.
class SahwScreen extends StatelessWidget {
  const SahwScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScaffold(
      title: l.salahSahw,
      body: PageListView(
        children: <Widget>[
          ContentItemList(
            intro: l.devIntroBody,
            items: DevContent.items(
              l,
              'salah.sahw',
              Classification.pending,
              count: 2,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () => context.push(Routes.salahSahwGuide()),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l.salahSahwGuide),
          ),
        ],
      ),
    );
  }
}

class SahwGuideScreen extends StatelessWidget {
  const SahwGuideScreen({super.key, this.initialStep = 0});

  final int initialStep;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return StepViewerScreen(
      title: l.salahSahw,
      steps: DevContent.steps(l, 'salah.sahw.step', count: 3),
      initialIndex: initialStep,
      positionKey: 'sahw',
      routeForIndex: Routes.salahSahwGuide,
    );
  }
}

class SalahComparisonListScreen extends StatelessWidget {
  const SalahComparisonListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ComparisonListScreen(
      title: l.salahCompare,
      items: DevContent.comparisons(l, 'salah.comparison'),
      detailRoute: Routes.salahCompareDetail,
    );
  }
}

class SalahComparisonDetailScreen extends StatelessWidget {
  const SalahComparisonDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => ComparisonDetailScreen(
    data: DevContent.comparisonById(context.l10n, 'salah.comparison', id),
  );
}
