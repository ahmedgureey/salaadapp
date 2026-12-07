import 'package:flutter/material.dart';

import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/classification.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/states.dart';
import '../learning/arabic_text_block.dart';
import '../learning/audio_controls.dart';
import '../learning/comparison_view.dart';
import '../learning/illustration_view.dart';

/// DEBUG-ONLY catalogue of every design-system component (not reachable in
/// release builds). Section titles are developer-facing English by design.
class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  late final Map<AudioPlaybackStatus, SimulatedAudioController> _audio =
      <AudioPlaybackStatus, SimulatedAudioController>{
        for (final AudioPlaybackStatus s in <AudioPlaybackStatus>[
          AudioPlaybackStatus.ready,
          AudioPlaybackStatus.loading,
          AudioPlaybackStatus.completed,
          AudioPlaybackStatus.error,
        ])
          s: SimulatedAudioController(initial: s),
      };

  @override
  void dispose() {
    for (final SimulatedAudioController c in _audio.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ColorScheme s = Theme.of(context).colorScheme;
    final AppSemanticColors x = AppSemanticColors.of(context);
    final TextTheme t = Theme.of(context).textTheme;

    Widget swatch(String name, Color bg, Color fg) => Container(
      width: 104,
      height: 64,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: s.outlineVariant),
      ),
      child: Text(name, style: t.labelSmall?.copyWith(color: fg)),
    );

    return AppScaffold(
      title: l.settingsDesignGallery,
      body: PageListView(
        children: <Widget>[
          const SectionHeader('Colours'),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              swatch('primary', s.primary, s.onPrimary),
              swatch(
                'primaryContainer',
                s.primaryContainer,
                s.onPrimaryContainer,
              ),
              swatch('secondary', s.secondary, s.onSecondary),
              swatch(
                'secondaryCont.',
                s.secondaryContainer,
                s.onSecondaryContainer,
              ),
              swatch('surface', s.surface, s.onSurface),
              swatch('surfaceCont.', s.surfaceContainer, s.onSurface),
              swatch('success', x.success, x.onSuccess),
              swatch('warning', x.warning, x.onWarning),
              swatch('error', s.error, s.onError),
              swatch('info', s.tertiary, s.onTertiary),
            ],
          ),
          const SectionHeader('Typography'),
          Text('Headline medium', style: t.headlineMedium),
          Text('Headline small', style: t.headlineSmall),
          Text('Title large', style: t.titleLarge),
          Text('Title medium', style: t.titleMedium),
          Text('Body large — comfortable reading text.', style: t.bodyLarge),
          Text('Body medium — secondary text.', style: t.bodyMedium),
          Text('Label small', style: t.labelSmall),
          const SectionHeader('Buttons'),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              FilledButton(onPressed: () {}, child: Text(l.next)),
              OutlinedButton(onPressed: () {}, child: Text(l.previous)),
              TextButton(onPressed: () {}, child: Text(l.reviewAgain)),
              const FilledButton(onPressed: null, child: Text('Disabled')),
            ],
          ),
          const SectionHeader('Classification badges'),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final Classification c in Classification.values)
                ClassificationBadge(c),
            ],
          ),
          const SectionHeader('Cards'),
          NavCard(
            icon: Icons.water_drop_outlined,
            title: l.homeLearnWudu,
            subtitle: l.homeLearnWuduDesc,
            emphasized: true,
            onTap: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          const DevContentBanner(),
          const SectionHeader('Progress'),
          const LinearProgressIndicator(value: 0.4),
          const SizedBox(height: AppSpacing.md),
          const Center(child: CircularProgressIndicator()),
          const SectionHeader('Illustration placeholder'),
          IllustrationView(semanticLabel: l.illustrationPending),
          const SectionHeader('Arabic block + audio (silent simulator)'),
          ArabicTextBlock(
            data: DevContent.arabic(l),
            footer: AudioPlayerControls(
              controller: _audio[AudioPlaybackStatus.ready],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final AudioPlaybackStatus st in <AudioPlaybackStatus>[
            AudioPlaybackStatus.loading,
            AudioPlaybackStatus.completed,
            AudioPlaybackStatus.error,
          ]) ...<Widget>[
            AudioPlayerControls(controller: _audio[st]),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text('Unavailable state renders nothing:', style: t.bodySmall),
          const AudioPlayerControls(controller: null),
          const SectionHeader('Comparison'),
          ComparisonView(data: DevContent.comparisons(l, 'gallery').first),
          const SectionHeader('Empty and error states'),
          SizedBox(
            height: 300,
            child: EmptyState(title: l.emptyTitle, message: l.emptyBody),
          ),
          SizedBox(
            height: 320,
            child: ErrorState(
              title: l.errorTitle,
              actionLabel: l.retry,
              onAction: () {},
            ),
          ),
        ],
      ),
    );
  }
}
