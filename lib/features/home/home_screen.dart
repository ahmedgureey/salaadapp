import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import '../../l10n/gen/app_localizations.dart';

/// S03: Home hub with the six entry points and "continue" shortcut.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static String? continueLabel(AppLocalizations l, String key) {
    if (key == 'wudu') return l.wuduGuide;
    if (key == 'sahw') return l.salahSahw;
    return Prayer.fromName(key)?.label(l);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final LastPosition? last = ref.watch(
      settingsProvider.select((AppSettings a) => a.lastPosition),
    );
    final String? lastLabel = last == null
        ? null
        : continueLabel(l, last.titleKey);

    return AppScaffold(
      title: l.appTitle,
      showSettings: true,
      body: PageListView(
        children: <Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(l.homeGreeting, style: t.headlineMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l.homeSubtitle,
            style: t.bodyLarge?.copyWith(color: s.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l.madhhabLine, style: t.labelSmall),
          const SizedBox(height: AppSpacing.lg),
          if (last != null && lastLabel != null) ...<Widget>[
            _ContinueCard(
              label: lastLabel,
              onTap: () => context.push(last.route),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          NavCardGrid(
            children: <Widget>[
              NavCard(
                icon: Icons.water_drop_outlined,
                title: l.homeLearnWudu,
                subtitle: l.homeLearnWuduDesc,
                emphasized: true,
                onTap: () => context.go(Routes.wudu),
              ),
              NavCard(
                icon: Icons.mosque_outlined,
                title: l.homeLearnSalah,
                subtitle: l.homeLearnSalahDesc,
                emphasized: true,
                onTap: () => context.go(Routes.salah),
              ),
              NavCard(
                icon: Icons.wb_twilight_outlined,
                title: l.homePrayerTimes,
                subtitle: l.homePrayerTimesDesc,
                emphasized: true,
                onTap: () => context.go(Routes.times),
              ),
              NavCard(
                icon: Icons.report_outlined,
                title: l.homeMistakes,
                subtitle: l.homeMistakesDesc,
                onTap: () => context.push(Routes.mistakes),
              ),
              NavCard(
                icon: Icons.menu_book_outlined,
                title: l.homeReferences,
                subtitle: l.homeReferencesDesc,
                onTap: () => context.push(Routes.references),
              ),
              NavCard(
                icon: Icons.settings_outlined,
                title: l.homeSettings,
                subtitle: l.homeSettingsDesc,
                onTap: () => context.push(Routes.settings),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    final TextTheme t = Theme.of(context).textTheme;
    return Material(
      color: s.primary,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              Icon(Icons.play_circle_outline, color: s.onPrimary, size: 32),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.l10n.homeContinue,
                      style: t.labelLarge?.copyWith(color: s.onPrimary),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      label,
                      style: t.titleMedium?.copyWith(color: s.onPrimary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: s.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}
