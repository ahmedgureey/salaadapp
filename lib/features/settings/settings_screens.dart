import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/dev/dev_content.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/responsive.dart';
import '../../l10n/gen/app_localizations.dart';
import '../onboarding/language_selection_screen.dart';
import '../onboarding/splash_screen.dart';

/// App version shown on About. Keep in step with `pubspec.yaml`.
const String kAppVersion = '1.0.0+1';

String themeModeLabel(AppLocalizations l, ThemeMode m) => switch (m) {
  ThemeMode.system => l.appearanceSystem,
  ThemeMode.light => l.appearanceLight,
  ThemeMode.dark => l.appearanceDark,
};

/// X01: settings hub.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final AppSettings st = ref.watch(settingsProvider);
    Widget tile(IconData icon, String title, String? sub, String route) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: sub == null ? null : Text(sub),
          trailing: const Icon(Icons.arrow_forward, size: 20),
          onTap: () => context.push(route),
        );
    return AppScaffold(
      title: l.settingsTitle,
      body: PageListView(
        children: <Widget>[
          SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: <Widget>[
                tile(
                  Icons.translate,
                  l.settingsLanguage,
                  st.language?.nativeName,
                  Routes.settingsLanguage,
                ),
                tile(
                  Icons.contrast,
                  l.settingsAppearance,
                  themeModeLabel(l, st.themeMode),
                  Routes.settingsAppearance,
                ),
                tile(
                  Icons.text_fields,
                  l.settingsTextSize,
                  l.textSizePercent((st.textScale * 100).round()),
                  Routes.settingsTextSize,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: <Widget>[
                tile(
                  Icons.info_outline,
                  l.settingsAbout,
                  null,
                  Routes.settingsAbout,
                ),
                if (kDebugMode)
                  tile(
                    Icons.palette_outlined,
                    l.settingsDesignGallery,
                    null,
                    Routes.settingsGallery,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// X02: change language at once, without restarting (FR-SET-02).
class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLanguage? current = ref.watch(
      settingsProvider.select((AppSettings s) => s.language),
    );
    return AppScaffold(
      title: context.l10n.settingsLanguage,
      body: PageListView(
        children: <Widget>[
          LanguageOptionList(
            selected: current,
            onChanged: (AppLanguage l) =>
                ref.read(settingsProvider.notifier).setLanguage(l),
          ),
        ],
      ),
    );
  }
}

/// X03: light / dark / system (FR-SET-03).
class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ThemeMode mode = ref.watch(
      settingsProvider.select((AppSettings s) => s.themeMode),
    );
    const Map<ThemeMode, IconData> icons = <ThemeMode, IconData>{
      ThemeMode.system: Icons.brightness_auto_outlined,
      ThemeMode.light: Icons.light_mode_outlined,
      ThemeMode.dark: Icons.dark_mode_outlined,
    };
    return AppScaffold(
      title: l.settingsAppearance,
      body: PageListView(
        children: <Widget>[
          SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: RadioGroup<ThemeMode>(
              groupValue: mode,
              onChanged: (ThemeMode? m) {
                if (m != null) {
                  ref.read(settingsProvider.notifier).setThemeMode(m);
                }
              },
              child: Column(
                children: <Widget>[
                  for (final ThemeMode m in ThemeMode.values)
                    RadioListTile<ThemeMode>(
                      value: m,
                      secondary: Icon(icons[m]),
                      title: Text(themeModeLabel(l, m)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// X04: text size with live preview (FR-SET-04).
class TextSizeSettingsScreen extends ConsumerWidget {
  const TextSizeSettingsScreen({super.key});

  static const double _step = 0.05;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    final double scale = ref.watch(
      settingsProvider.select((AppSettings a) => a.textScale),
    );
    final SettingsController ctrl = ref.read(settingsProvider.notifier);
    void set(double v) => ctrl.setTextScale(
      double.parse(
        v.clamp(kMinAppTextScale, kMaxAppTextScale).toStringAsFixed(2),
      ),
    );
    return AppScaffold(
      title: l.settingsTextSize,
      body: PageListView(
        children: <Widget>[
          Center(
            child: Text(
              l.textSizePercent((scale * 100).round()),
              style: t.headlineMedium?.copyWith(color: s.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              IconButton(
                tooltip: l.textSizeSmaller,
                onPressed: scale > kMinAppTextScale
                    ? () => set(scale - _step)
                    : null,
                icon: const Icon(Icons.text_decrease),
              ),
              Expanded(
                child: Slider(
                  value: scale,
                  min: kMinAppTextScale,
                  max: kMaxAppTextScale,
                  divisions: ((kMaxAppTextScale - kMinAppTextScale) / _step)
                      .round(),
                  label: l.textSizePercent((scale * 100).round()),
                  onChanged: set,
                ),
              ),
              IconButton(
                tooltip: l.textSizeLarger,
                onPressed: scale < kMaxAppTextScale
                    ? () => set(scale + _step)
                    : null,
                icon: const Icon(Icons.text_increase),
              ),
            ],
          ),
          Text(l.textSizeSystemNote, style: t.bodySmall),
          SectionHeader(l.textSizePreview),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l.homeLearnSalah, style: t.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(l.textSizeSample, style: t.bodyLarge),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      DevContent.arabicSample,
                      style: AppTypography.arabicRecitation(s),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// X05: About the application (FR-ABT-01).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final ColorScheme s = Theme.of(context).colorScheme;
    Widget section(IconData icon, String title, String body) => SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: s.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: t.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(body, style: t.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
    return AppScaffold(
      title: l.settingsAbout,
      body: PageListView(
        children: <Widget>[
          const SizedBox(height: AppSpacing.md),
          const Center(child: AppMark(size: 72)),
          const SizedBox(height: AppSpacing.md),
          Text(l.appTitle, style: t.headlineSmall, textAlign: TextAlign.center),
          Text(
            l.aboutVersion(kAppVersion),
            style: t.bodySmall,
            textAlign: TextAlign.center,
          ),
          Text(l.madhhabLine, style: t.labelLarge, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          Text(l.aboutPurpose, style: t.bodyLarge),
          const SizedBox(height: AppSpacing.lg),
          section(
            Icons.verified_outlined,
            l.aboutReviewTitle,
            l.aboutReviewBody,
          ),
          const SizedBox(height: AppSpacing.sm),
          section(Icons.lock_outline, l.aboutPrivacyTitle, l.aboutPrivacyBody),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: l.appTitle,
              applicationVersion: kAppVersion,
            ),
            icon: const Icon(Icons.description_outlined),
            label: Text(l.aboutLicenses),
          ),
        ],
      ),
    );
  }
}
