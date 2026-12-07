import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/somali_fallback_localizations.dart';
import '../core/settings/app_settings.dart';
import '../core/settings/settings_controller.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/app_tokens.dart';
import '../l10n/gen/app_localizations.dart';
import 'router/app_router.dart';

class BarosalaadaApp extends ConsumerWidget {
  const BarosalaadaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    final GoRouter router = ref.watch(routerProvider);
    final bool arabicUi = settings.language == AppLanguage.arabic;

    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (BuildContext c) => AppLocalizations.of(c).appTitle,
      theme: AppTheme.light(arabicUi: arabicUi),
      darkTheme: AppTheme.dark(arabicUi: arabicUi),
      themeMode: settings.themeMode,
      // Before onboarding the device locale is used if supported.
      locale: settings.language?.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        ...somaliFallbackDelegates,
      ],
      builder: (BuildContext context, Widget? child) {
        // Effective text scale = system x app setting, clamped
        // (SCREEN_FLOW.md §6, FR-SET-04).
        final MediaQueryData mq = MediaQuery.of(context);
        final double system = mq.textScaler.scale(1);
        final double effective = (system * settings.textScale).clamp(
          kMinEffectiveTextScale,
          kMaxEffectiveTextScale,
        );
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(effective)),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
