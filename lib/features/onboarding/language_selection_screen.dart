import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/responsive.dart';
import 'splash_screen.dart';

/// S02: first-launch language choice (FR-ONB-02..04). The screen previews
/// itself in the highlighted language before the user confirms.
class LanguageSelectionScreen extends ConsumerStatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  ConsumerState<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState
    extends ConsumerState<LanguageSelectionScreen> {
  AppLanguage? _selected;

  @override
  Widget build(BuildContext context) {
    final AppLanguage selected =
        _selected ??
        AppLanguage.suggestFrom(
          WidgetsBinding.instance.platformDispatcher.locale,
        );
    return Localizations.override(
      context: context,
      locale: selected.locale,
      child: Builder(
        builder: (BuildContext context) {
          final l = context.l10n;
          final TextTheme t = Theme.of(context).textTheme;
          final ColorScheme s = Theme.of(context).colorScheme;
          return Scaffold(
            body: SafeArea(
              child: ReadableWidth(
                maxWidth: 520,
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: <Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    const Align(child: AppMark()),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l.languageTitle,
                      style: t.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l.languageSubtitle,
                      style: t.bodyMedium?.copyWith(color: s.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    LanguageOptionList(
                      selected: selected,
                      onChanged: (AppLanguage l) =>
                          setState(() => _selected = l),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      onPressed: () async {
                        await ref
                            .read(settingsProvider.notifier)
                            .setLanguage(selected);
                        if (context.mounted) context.go(Routes.home);
                      },
                      child: Text(l.continueButton),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Three large selectable language cards. Each name is written in its own
/// script and direction. Shared by onboarding and Language Settings.
class LanguageOptionList extends StatelessWidget {
  const LanguageOptionList({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AppLanguage? selected;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    final TextTheme t = Theme.of(context).textTheme;
    return RadioGroup<AppLanguage>(
      groupValue: selected,
      onChanged: (AppLanguage? v) {
        if (v != null) onChanged(v);
      },
      child: Column(
        children: <Widget>[
          for (final AppLanguage lang in AppLanguage.values) ...<Widget>[
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.mdAll,
                side: BorderSide(
                  color: lang == selected ? s.primary : s.outlineVariant,
                  width: lang == selected ? 2 : 1,
                ),
              ),
              color: lang == selected
                  ? s.primaryContainer.withValues(alpha: 0.45)
                  : null,
              child: RadioListTile<AppLanguage>(
                value: lang,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xxs,
                ),
                title: Text(
                  lang.nativeName,
                  style: t.titleMedium,
                  textDirection: lang.isRtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  locale: lang.locale,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
