import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/not_found_screen.dart';
import '../../app/router/routes.dart';
import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import '../learning/illustration_view.dart';
import '../learning/reference_section.dart';
import 'sky_scene.dart';

/// Sky scenes shown on each prayer-time screen. DEVELOPMENT mapping, to be
/// confirmed by reviewers; the start/end wording itself is placeholder text.
const Map<Prayer, List<SkyPhase>> devPhasesForPrayer = <Prayer, List<SkyPhase>>{
  Prayer.fajr: <SkyPhase>[SkyPhase.night, SkyPhase.dawn, SkyPhase.sunrise],
  Prayer.dhuhr: <SkyPhase>[SkyPhase.midday, SkyPhase.afternoon],
  Prayer.asr: <SkyPhase>[
    SkyPhase.afternoon,
    SkyPhase.lateAfternoon,
    SkyPhase.sunset,
  ],
  Prayer.maghrib: <SkyPhase>[SkyPhase.sunset, SkyPhase.twilight],
  Prayer.isha: <SkyPhase>[SkyPhase.twilight, SkyPhase.darkNight, SkyPhase.dawn],
};

/// T00: educational overview. No clocks, GPS, cities or calculations
/// (FR-PT-04).
class TimesOverviewScreen extends StatelessWidget {
  const TimesOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ColorScheme s = Theme.of(context).colorScheme;
    final TextTheme t = Theme.of(context).textTheme;
    return AppScaffold(
      title: l.timesTitle,
      showSettings: true,
      body: PageListView(
        children: <Widget>[
          Text(
            l.timesIntro,
            style: t.bodyLarge?.copyWith(color: s.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          IllustrationView(
            aspectRatio: 2,
            semanticLabel: l.timeSignsTitle,
            child: CustomPaint(
              painter: DayArcPainter(
                lineColor: s.outline,
                markerColor: s.secondary,
                groundColor: s.surfaceContainerHighest,
                skyColor: s.surfaceContainerLow,
              ),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _Disclaimer(text: l.timesDisclaimer),
          const SizedBox(height: AppSpacing.lg),
          NavCardGrid(
            children: <Widget>[
              for (final Prayer p in Prayer.values)
                NavCard(
                  icon: p.icon,
                  title: l.timeOf(p.label(l)),
                  emphasized: true,
                  onTap: () => context.push(Routes.timeDetail(p.name)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// T01–T05: one prayer time explained with sky scenes.
class TimeDetailScreen extends StatelessWidget {
  const TimeDetailScreen({super.key, required this.prayerId});

  final String prayerId;

  @override
  Widget build(BuildContext context) {
    final Prayer? p = Prayer.fromName(prayerId);
    if (p == null) return const NotFoundScreen();
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final List<SkyPhase> phases = devPhasesForPrayer[p]!;
    return AppScaffold(
      title: l.timeOf(p.label(l)),
      body: PageListView(
        children: <Widget>[
          const DevContentBanner(),
          SectionHeader(l.timeSignsTitle),
          for (final SkyPhase phase in phases) ...<Widget>[
            _PhaseCard(phase: phase, dark: dark),
            const SizedBox(height: AppSpacing.sm),
          ],
          SectionHeader(l.timeStart),
          Text(l.devItemBody, style: t.bodyLarge),
          SectionHeader(l.timeEnd),
          Text(l.devItemBody, style: t.bodyLarge),
          const SizedBox(height: AppSpacing.lg),
          _Disclaimer(text: l.timesDisclaimer),
          const SizedBox(height: AppSpacing.lg),
          ReferenceSection(references: DevContent.references(l)),
        ],
      ),
    );
  }
}

class _PhaseCard extends StatelessWidget {
  const _PhaseCard({required this.phase, required this.dark});

  final SkyPhase phase;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final String label = phase.label(context.l10n);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          IllustrationView(
            aspectRatio: 16 / 9,
            semanticLabel: label,
            child: CustomPaint(
              painter: SkyScenePainter(phase: phase, dark: dark),
              size: Size.infinite,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: s.tertiaryContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline, color: s.onTertiaryContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: s.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
